*==============================================================================
* new_cohab_desc_build.do
* Input files for new_cohab_desc.do: everything it builds from the raw
* extracts and saves in outdir.
*
* Not a file to run on its own. new_cohab_desc.do includes it (its sections
* 0-2a) with -include-, so it uses that file's settings: paths, sample years,
* use2020, units (minshare, addmsa, remainders), pages, empages, mincell_all,
* mincell_mkt, migshare and msupp (section 1e), the ZORI files and rebuild.
* Each file is built once and then reused; set rebuild = 1 in
* new_cohab_desc.do to rebuild them all (after changing the extracts,
* crosswalks, minshare, addmsa or pages). Prices (nc_fhfa) and ZORI (nc_zori)
* are rebuilt every run, which is quick, and nc_smcells whenever migshare or
* where MARRINYR comes from changes, or when it lacks any of its counts.
*
* Raw inputs, in root (the same as new_cohab.do)
*   hextract   IPUMS USA household extract: year serial hhwt gq stateicp
*              met2013 cpuma0010 ownershp rentgrs bedrooms cpi99
*   pextracts  IPUMS USA person extracts: year serial perwt gq age marst
*              sploc relate cpuma0010 migrate1d migrate1d_sp migplac1
*              migpuma1 migplac1_sp migpuma1_sp; optional: incwage ind1990
*              (Bartik shock, employment rate), movedin (idx2), incwage and
*              inctot (income rows), marrinyr (m_amb in the same-metro rows,
*              ACS 2008 on)
*   hpi_file   FHFA annual CBSA index (sheet "cbsa", data from row 7)
* Optional
*   msupp      only if the person extracts lack MARRINYR: a separate extract
*              with year serial pernum marrinyr (as in new_cohab_marriage.do);
*              the person extracts then need pernum
*   hpi_rem    FHFA State Nonmetropolitan Areas, all-transactions index, as
*              downloaded (.xls, .xlsx or .csv): the header row is found
*              automatically and quarters are averaged
*   xw_msa, xw_cpuma  Census 2013 MSA x PUMA crosswalk and IPUMS CPUMA0010
*              summary: the MSAs MET2013 doesn't identify, and the MSA names
*              for matching ZORI
*   zori_files Zillow monthly metro files, with one name each in zori_names.
*              Without them there are no lnZ rows.
*
* Sections
*   0. Inputs: crosswalk (0a), units: metros and state remainders (0b),
*      divisions (0c), FHFA prices (0d), ZORI (0e)
*   1. Person pass: new cohabitations by unit x year x single year of age;
*      householders' MOVEDIN; workers by industry (the Bartik shock in
*      new_cohab_desc_checks.do)
*      1b. Comparison move counts (the moves rows)
*      1c. Income by unit and year (the income rows)
*      1d. Couples who both moved from different states (the 2012 geography
*          check in new_cohab_desc_checks.do)
*      1e. New cohabitations whose movers all moved within the unit, and
*          couples who both moved from the same MIGPUMA within it, cohabiting
*          and married (the same-metro rows)
*      1f. Householders' MOVEDIN, whether they live with an unmarried
*          partner, and tenure (nc_hhinfo: the continuing-tenant and cleaned
*          market indexes in 2a, and new_cohab_marriage.do's D rows)
*   2a. ACS rent indexes (lnR_all, idx2; with nc_hhinfo also idxstay, the
*       continuing-tenant index, and idx2c, idx2 without cohabiting
*       householders)
*
* Writes to outdir. Also built by new_cohab.do, so either file builds them
* once: nc_cpuma_msa, nc_msa_titles, nc_metros, nc_metro_division,
* nc_popcells, nc_hhmovedin, nc_employment, nc_rents. Built only here:
* nc_plcells, nc_income, nc_stcells, nc_smcells, nc_hhinfo. Rebuilt every
* run: nc_fhfa, nc_zori. nc_rents is also rebuilt when nc_hhinfo exists but
* nc_rents lacks idxstay or idx2c (for example, when new_cohab.do built it).
* (new_cohab.do also builds nc_persons, the stayers for its section B, in
* its person pass; nothing here uses them.) Names end in 0010, or 0010r with
* remainders.
*==============================================================================
if "`outdir'" == "" | "`hextract'" == "" {
    di as error "new_cohab_desc_build.do is part of new_cohab_desc.do, which includes it:"
    di as error "run new_cohab_desc.do."
    exit 198
}

*------------------------------------------------------------------------------
* Programs (used only here)
*------------------------------------------------------------------------------
* city|state key for matching Zillow's metro names ("Dallas, TX") to 2013
* MSA titles ("Dallas-Fort Worth-Arlington, TX Metro Area")
capture program drop _mkey
program define _mkey
    args name
    quietly {
        tempvar pc
        gen int `pc' = strpos(`name', ",")
        gen city = lower(strtrim(substr(`name', 1, `pc' - 1)))
        foreach ch in "-" "/" {
            replace city = substr(city, 1, strpos(city, "`ch'") - 1) if strpos(city, "`ch'") > 1
        }
        gen key = strtrim(city) + "|" + substr(`name', `pc' + 2, 2)
        drop city
    }
end

* Zillow's monthly metro file -> metro x year `name' = log of the mean of the
* 12 months of each complete year, matched to 2013 MSA titles by first city
* and state (as in tenure_contrast.do, section 0e)
capture program drop _zori
program define _zori
    args f name titles
    import delimited using "`f'", varnames(nonames) stringcols(_all) clear
    foreach v of varlist _all {
        local hd = strtrim(`v'[1])
        if "`hd'" == "SizeRank"        rename `v' sizerank
        else if "`hd'" == "RegionName" rename `v' regionname
        else if "`hd'" == "RegionType" rename `v' regiontype
        else if regexm("`hd'", "^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]$") {
            local nn = subinstr("`hd'", "-", "", .)
            rename `v' z`nn'
        }
        else drop `v'
    }
    drop in 1
    keep if regiontype == "msa"
    drop regiontype
    reshape long z, i(regionname) j(date) string
    gen int year = real(substr(date, 1, 4))
    gen double zori = real(z)
    collapse (mean) zori (count) nm = zori, by(regionname sizerank year)
    keep if nm == 12
    drop nm
    _mkey regionname
    preserve
        use "`titles'", clear
        _mkey msa_title
        bysort key: drop if _N > 1                // ambiguous keys
        keep key msa
        tempfile tk
        save `tk'
    restore
    merge m:1 key using `tk', keep(master match) gen(_mz)
    preserve
        keep if _mz == 1 & real(sizerank) <= 200
        bysort regionname: keep if _n == 1
        quietly count
        if r(N) > 0 {
            di as txt "Zillow metros among the 200 largest without a 2013 MSA match (" r(N) "):"
            list regionname sizerank, noobs abbreviate(12)
        }
    restore
    keep if _mz == 3
    rename msa metro
    duplicates tag metro year, gen(_d)
    drop if _d
    gen double `name' = ln(zori)
    label var `name' "Log ZORI, annual mean (`f')"
    keep metro year `name'
end

* First of the first 40 rows that names a state, a year and an index column.
* Returns hr (0 if none) and the column variables cs (state), cy (year), cq
* (quarter, if any) and ci (index; the not-seasonally-adjusted one if the
* header says so).
capture program drop _hdr
program define _hdr
    if c(k) == 0 | _N == 0 {
        c_local hr 0
        exit
    }
    local hr 0
    local nr = min(_N, 40)
    forvalues i = 1/`nr' {
        if `hr' == 0 {
            local cs
            local cy
            local cq
            local ci
            local cin
            foreach v of varlist _all {
                local c = lower(strtrim(`v'[`i']))
                if "`cs'" == "" & strpos("`c'", "state") local cs `v'
                if "`cy'" == "" & inlist("`c'", "year", "yr") local cy `v'
                if "`cq'" == "" & (strpos("`c'", "quarter") | inlist("`c'", "qtr", "qtr.")) local cq `v'
                if strpos("`c'", "index") | strpos("`c'", "hpi") {
                    if "`ci'" == "" local ci `v'
                    if "`cin'" == "" & strpos("`c'", "nsa") local cin `v'
                }
            }
            if "`cs'" != "" & "`cy'" != "" & "`ci'" != "" local hr `i'
        }
    }
    if "`cin'" != "" local ci `cin'
    c_local hr `hr'
    c_local cs `cs'
    c_local cy `cy'
    c_local cq `cq'
    c_local ci `ci'
end

* FHFA State Nonmetropolitan Areas index -> metro (90000 + STATEICP) x year
* lnp: log of the mean of the year's quarters (all four needed when the file
* has quarters). Finds the header row on any sheet; without one, reads
* FHFA's plain layout (state, year, quarter, index). States may be postal
* codes or names. stmap: stateicp, st (postal code), sname (lower case).
capture program drop _hpirem
program define _hpirem
    args f stmap
    local ext = lower(substr("`f'", strrpos("`f'", ".") + 1, .))
    local hr 0
    if inlist("`ext'", "csv", "txt") {
        import delimited using "`f'", varnames(nonames) stringcols(_all) clear
        _hdr
    }
    else {
        quietly import excel using "`f'", describe
        local nws = r(N_worksheet)
        forvalues j = 1/`nws' {
            if `hr' == 0 {
                quietly import excel using "`f'", describe
                local sh `"`r(worksheet_`j')'"'
                import excel using "`f'", sheet(`"`sh'"') allstring clear
                _hdr
            }
        }
        if `hr' == 0 import excel using "`f'", allstring clear
    }
    if `hr' > 0 drop in 1/`hr'
    else {
        * No header row: FHFA's plain layout, if the columns look like it
        local cin
        local ok 0
        if c(k) >= 4 & _N > 0 {
            unab allv : _all
            local cs : word 1 of `allv'
            local cy : word 2 of `allv'
            local cq : word 3 of `allv'
            local ci : word 4 of `allv'
            quietly count if strlen(strtrim(`cs')) == 2 & inrange(real(`cy'), 1975, 2099) ///
                & real(`ci') < .
            if r(N) > 0 & r(N) >= 0.9 * _N local ok 1
        }
        if !`ok' {
            di as txt "Couldn't find state, year and index columns in `f'. Its first rows:"
            if _N > 0 list in 1/`=min(_N, 8)', noobs
            clear
            exit
        }
    }
    local hasq = "`cq'" != ""
    keep `cs' `cy' `ci'
    rename (`cs' `cy' `ci') (_st _yr _ix)
    gen int year = real(strtrim(_yr))
    gen double idx = real(subinstr(strtrim(_ix), ",", "", .))
    keep if year < . & idx < . & idx > 0
    gen str60 sname = lower(strtrim(_st))
    foreach w in "non-metropolitan" "nonmetropolitan" "nonmetro" "areas" "area" {
        quietly replace sname = subinstr(sname, "`w'", "", .)
    }
    foreach ch in "-" "," ":" "(" ")" {
        quietly replace sname = subinstr(sname, "`ch'", " ", .)
    }
    quietly replace sname = strtrim(stritrim(sname))
    gen str2 st = upper(sname) if strlen(sname) == 2
    merge m:1 st using "`stmap'", keepusing(stateicp) keep(master match) nogen
    rename stateicp _sic
    merge m:1 sname using "`stmap'", keepusing(stateicp) keep(master match) nogen
    quietly replace stateicp = _sic if stateicp == .
    quietly count if stateicp == .
    if r(N) > 0 di as txt "Rows of `f' with no state match, dropped (e.g. U.S. totals): " r(N)
    keep if stateicp < .
    collapse (mean) idx (count) nq = idx, by(stateicp year)
    if `hasq' keep if nq == 4
    gen long metro = 90000 + stateicp
    gen double lnp = ln(idx)
    keep metro year lnp
end

*==============================================================================
* 0. Inputs: crosswalk, units, divisions, house prices, ZORI
*    Built once and saved in outdir; set rebuild = 1 to rebuild.
*==============================================================================
di as txt _n "{hline 78}" _n "0. Inputs" _n "{hline 78}"
local hcore year serial hhwt gq stateicp met2013 cpuma0010 ownershp rentgrs bedrooms cpi99
quietly describe using "`hextract'", varlist
local hvl `r(varlist)'
foreach v of local hcore {
    local ok : list v in hvl
    if !`ok' {
        di as error "`hextract' has no `v' (needed for units, tenure or rents)"
        exit 111
    }
}

local havexw 0
if `addmsa' == 1 {
    capture confirm file "`xw_msa'"
    local r1 = _rc
    capture confirm file "`xw_cpuma'"
    if `r1' == 0 & _rc == 0 local havexw 1
    else {
        di as txt "`xw_msa' or `xw_cpuma' not found: metros come from MET2013 alone, and ZORI"
        di as txt "can't be matched."
    }
}

*------------------------------------------------------------------------------
* 0a. Census crosswalk: share of each CPUMA0010's 2020 population in each
*     2013 MSA, and the MSA titles (as in tenure_contrast.do)
*------------------------------------------------------------------------------
if `havexw' {
    local need `rebuild'
    foreach f in nc_cpuma_msa nc_msa_titles {
        capture confirm file "`outdir'/`f'`sfx'.dta"
        if _rc local need 1
    }
    if `need' {
        di as txt "0a. Census crosswalk"
        import excel using "`xw_cpuma'", sheet("cpuma0010_summary") cellrange(A2) clear
        keep A E H
        rename (A E H) (cpuma0010 puma_list cpop)
        destring cpuma0010 cpop, replace
        isid cpuma0010
        tempfile cpop cpuma_puma
        preserve
            keep cpuma0010 cpop
            save `cpop'
        restore
        split puma_list, parse(", ") generate(geoid)
        drop puma_list cpop
        reshape long geoid, i(cpuma0010) j(k)
        drop if geoid == ""
        drop k
        replace geoid = strtrim(geoid)
        isid geoid
        save `cpuma_puma'

        import excel using "`xw_msa'", sheet("MSA2013_PUMA2010_crosswalk") cellrange(A2) clear
        keep A B C E I
        rename (A B C E I) (msa_code msa_title stfips puma pop_x)
        foreach v in msa_code stfips puma {
            capture confirm numeric variable `v'
            if !_rc {
                local wd = cond("`v'" == "stfips", 2, 5)
                gen str`wd' _s = string(`v', "%0`wd'.0f")
                drop `v'
                rename _s `v'
            }
        }
        destring pop_x, replace
        gen long msa = real(msa_code)
        gen str7 geoid = stfips + puma
        merge m:1 geoid using `cpuma_puma', keep(match) nogen
        preserve
            keep msa msa_title
            bysort msa: keep if _n == 1
            label var msa_title "2013 MSA title (Census crosswalk)"
            save "`outdir'/nc_msa_titles`sfx'.dta", replace
        restore
        collapse (sum) pop_x, by(cpuma0010 msa)
        merge m:1 cpuma0010 using `cpop', keep(match) nogen
        gen double share_x = pop_x / cpop
        keep cpuma0010 msa share_x
        label var share_x "Share of the CPUMA's 2020 population inside the 2013 MSA"
        save "`outdir'/nc_cpuma_msa`sfx'.dta", replace
    }
}

*------------------------------------------------------------------------------
* 0b. Units: each CPUMA0010 goes to the MET2013 metro holding at least
*     minshare of its households; with the crosswalk files, a CPUMA left
*     unassigned goes to the 2013 MSA holding at least minshare of its 2020
*     population if MET2013 identifies no part of that MSA (as in
*     tenure_contrast.do). With remainders = 1, the CPUMAs still unassigned
*     form one unit per state, 90000 + STATEICP. Each household counts once.
* 0c. Division of each unit: the one with most of its households
*------------------------------------------------------------------------------
local need `rebuild'
foreach f in nc_metros nc_metro_division {
    capture confirm file "`outdir'/`f'`tag'.dta"
    if _rc local need 1
}
if `need' {
    di as txt "0b-0c. Units and divisions"
    use year serial hhwt gq stateicp met2013 cpuma0010 if inrange(year, `hhfirst', `lastyear') ///
        & inlist(gq, 1, 2, 5) using "`hextract'", clear
    if `use2020' == 0 drop if year == 2020
    capture isid year serial
    if _rc {
        bysort year serial: keep if _n == 1
    }
    tempfile hhgeo cst
    save `hhgeo'

    * State of each CPUMA (a CPUMA lies within one state)
    preserve
        collapse (sum) hh = hhwt, by(cpuma0010 stateicp)
        bysort cpuma0010 (hh): keep if _n == _N
        keep cpuma0010 stateicp
        save `cst'
    restore

    collapse (sum) hh = hhwt, by(cpuma0010 met2013)
    bysort cpuma0010: egen double tot = total(hh)
    gen double cpuma_share = hh / tot
    bysort cpuma0010 (cpuma_share): keep if _n == _N
    gen long metro = met2013 if met2013 > 0 & cpuma_share >= `minshare'
    gen byte src = 1 if metro < .
    keep cpuma0010 metro src
    if `havexw' {
        preserve
            keep if metro < .
            keep metro
            bysort metro: keep if _n == 1
            rename metro msa
            gen byte in_met = 1
            tempfile metset
            save `metset'
            use "`outdir'/nc_cpuma_msa`sfx'.dta", clear
            bysort cpuma0010 (share_x): keep if _n == _N
            merge m:1 msa using `metset', keep(master match) nogen
            replace in_met = 0 if in_met == .
            rename (msa share_x) (msa_census share_census)
            tempfile cen
            save `cen'
        restore
        merge 1:1 cpuma0010 using `cen', keep(master match) nogen
        gen byte add = metro == . & in_met == 0 & share_census >= `minshare' & share_census < .
        replace metro = msa_census if add
        replace src   = 2          if add
        quietly count if add
        di as txt "CPUMAs assigned to MSAs that MET2013 doesn't identify: " as res r(N)
        drop msa_census share_census in_met add
    }
    if `remainders' {
        merge 1:1 cpuma0010 using `cst', keep(master match) nogen
        gen byte add = metro == . & stateicp < . & !inlist(stateicp, 83, 96, 97, 99)
        replace metro = 90000 + stateicp if add
        replace src   = 3                if add
        quietly count if add
        di as txt "CPUMAs in state remainders: " as res r(N)
        drop add stateicp
    }
    label define src 1 "MET2013 households" 2 "Census MSA crosswalk" 3 "State remainder", replace
    label values src src
    label var metro "Unit: 2013 MSA (fixed set of CPUMA0010s) or state remainder (90000 + STATEICP)"
    label var src   "Source of the unit assignment"
    save "`outdir'/nc_metros`tag'.dta", replace

    * Divisions from STATEICP (ICPSR state codes)
    use `hhgeo', clear
    merge m:1 cpuma0010 using "`outdir'/nc_metros`tag'.dta", keepusing(metro) keep(match) nogen
    keep if metro < .
    gen byte division = .
    replace division = 1 if inlist(stateicp, 1, 2, 3, 4, 5, 6)                    // New England
    replace division = 2 if inlist(stateicp, 12, 13, 14)                          // Middle Atlantic
    replace division = 3 if inlist(stateicp, 21, 22, 23, 24, 25)                  // East North Central
    replace division = 4 if inlist(stateicp, 31, 32, 33, 34, 35, 36, 37)          // West North Central
    replace division = 5 if inlist(stateicp, 11, 40, 43, 44, 47, 48, 52, 56, 98)  // South Atlantic
    replace division = 6 if inlist(stateicp, 41, 46, 51, 54)                      // East South Central
    replace division = 7 if inlist(stateicp, 42, 45, 49, 53)                      // West South Central
    replace division = 8 if inlist(stateicp, 61, 62, 63, 64, 65, 66, 67, 68)      // Mountain
    replace division = 9 if inlist(stateicp, 71, 72, 73, 81, 82)                  // Pacific
    keep if division < .
    collapse (sum) hh = hhwt, by(metro division)
    bysort metro (hh): keep if _n == _N
    gen byte region = cond(division <= 2, 1, cond(division <= 4, 2, cond(division <= 7, 3, 4)))
    keep metro division region
    label define division 1 "New England" 2 "Middle Atlantic" 3 "East North Central" ///
        4 "West North Central" 5 "South Atlantic" 6 "East South Central"            ///
        7 "West South Central" 8 "Mountain" 9 "Pacific", replace
    label values division division
    save "`outdir'/nc_metro_division`tag'.dta", replace
}
use metro if metro < . using "`outdir'/nc_metros`tag'.dta", clear
bysort metro: keep if _n == 1
quietly count if metro < 90000
local nmet = r(N)
quietly count if metro >= 90000
di as txt "Units: " as res `nmet' as txt " metros and " as res r(N) as txt " state remainders"
tempfile mlist
save `mlist'

* States: ICPSR code, postal code and name (for FHFA's nonmetropolitan file)
local stmapl 1 CT connecticut 2 ME maine 3 MA massachusetts 4 NH new_hampshire ///
    5 RI rhode_island 6 VT vermont 11 DE delaware 12 NJ new_jersey 13 NY new_york ///
    14 PA pennsylvania 21 IL illinois 22 IN indiana 23 MI michigan 24 OH ohio ///
    25 WI wisconsin 31 IA iowa 32 KS kansas 33 MN minnesota 34 MO missouri ///
    35 NE nebraska 36 ND north_dakota 37 SD south_dakota 40 VA virginia ///
    41 AL alabama 42 AR arkansas 43 FL florida 44 GA georgia 45 LA louisiana ///
    46 MS mississippi 47 NC north_carolina 48 SC south_carolina 49 TX texas ///
    51 KY kentucky 52 MD maryland 53 OK oklahoma 54 TN tennessee ///
    56 WV west_virginia 61 AZ arizona 62 CO colorado 63 ID idaho 64 MT montana ///
    65 NV nevada 66 NM new_mexico 67 UT utah 68 WY wyoming 71 CA california ///
    72 OR oregon 73 WA washington 81 AK alaska 82 HI hawaii 98 DC district_of_columbia
local nst : word count `stmapl'
local nst = `nst' / 3
clear
quietly set obs `nst'
gen int stateicp = .
gen str2 st = ""
gen str24 sname = ""
forvalues i = 1/`nst' {
    local a : word `=3*`i'-2' of `stmapl'
    local b : word `=3*`i'-1' of `stmapl'
    local c : word `=3*`i'' of `stmapl'
    quietly replace stateicp = `a' in `i'
    quietly replace st = "`b'" in `i'
    quietly replace sname = subinstr("`c'", "_", " ", .) in `i'
}
isid st
isid sname
tempfile stmap
save `stmap'

*------------------------------------------------------------------------------
* 0d. FHFA house prices: the annual CBSA index for metros (as in
*     tenure_contrast.do; FHFA uses 2023 CBSA codes, three metros have other
*     2013 codes), and the State Nonmetropolitan Areas index for remainders.
*     Here prices enter only the price-control rows (spec0-spec1 in
*     new_cohab_desc_checks.do).
*------------------------------------------------------------------------------
* Rebuilt every run (quick), so adding hpi_rem needs no rebuild
if 1 {
    di as txt "0d. FHFA house prices"
    import excel using "`hpi_file'", sheet("cbsa") cellrange(A7) clear
    rename (A C E) (cbsa_raw year hpi)
    keep cbsa_raw year hpi
    foreach v in cbsa_raw year hpi {
        capture confirm string variable `v'
        if !_rc {
            gen double _t = real(`v')
            drop `v'
            rename _t `v'
        }
    }
    gen long metro = cbsa_raw
    keep if metro >= 10000 & metro < . & year < .
    replace metro = 17460 if metro == 17410      // Cleveland
    replace metro = 19380 if metro == 19430      // Dayton
    replace metro = 39140 if metro == 39150      // Prescott
    isid metro year
    merge m:1 metro using `mlist', keep(match) nogen
    gen double lnp = ln(hpi)
    gen byte psrc = 1
    keep metro year lnp psrc
    tempfile fh
    save `fh'
    if `remainders' {
        * FHFA serves the file as .xls or .xlsx: if hpi_rem isn't found, try
        * the other extension
        capture confirm file "`hpi_rem'"
        if _rc & "`hpi_rem'" != "" {
            local hr2 ""
            if lower(substr("`hpi_rem'", -4, .)) == ".xls" local hr2 "`hpi_rem'x"
            if lower(substr("`hpi_rem'", -5, .)) == ".xlsx" ///
                local hr2 = substr("`hpi_rem'", 1, length("`hpi_rem'") - 1)
            if "`hr2'" != "" {
                capture confirm file "`hr2'"
                if !_rc {
                    di as txt "`hpi_rem' not found; using `hr2'."
                    local hpi_rem "`hr2'"
                }
            }
        }
        capture confirm file "`hpi_rem'"
        if _rc {
            di as txt "`hpi_rem' not found: state remainders have no prices, so the price rows drop them."
        }
        else {
            capture noisily _hpirem "`hpi_rem'" "`stmap'"
            if _rc {
                di as txt "Reading `hpi_rem' failed (rc = " _rc "): state remainders have no prices."
                clear
            }
            if _N > 0 {
                merge m:1 metro using `mlist', keep(match) nogen
                gen byte psrc = 2
                append using `fh'
                save `fh', replace
            }
            else di as txt "No usable rows in `hpi_rem': state remainders have no prices."
        }
    }
    use `fh', clear
    label define psrc 1 "FHFA CBSA (annual)" 2 "FHFA state nonmetropolitan (mean of quarters)", replace
    label values psrc psrc
    label var lnp "Log FHFA house price index"
    save "`outdir'/nc_fhfa`tag'.dta", replace
}
use metro using "`outdir'/nc_fhfa`tag'.dta", clear
bysort metro: keep if _n == 1
quietly count if metro < 90000
local np1 = r(N)
quietly count if metro >= 90000
di as txt "Units with FHFA prices: " as res `np1' as txt " metros, " as res r(N) as txt " remainders"

*------------------------------------------------------------------------------
* 0e. ZORI (metros only): each file in zori_files, matched by name. Rebuilt
*     every run, so adding a file (e.g. Zillow's multifamily series) needs no
*     rebuild.
*------------------------------------------------------------------------------
if 1 {
    capture erase "`outdir'/nc_zori`tag'.dta"
    local nzf : word count `zori_files'
    local nzn : word count `zori_names'
    if `nzf' > 0 & `nzf' != `nzn' {
        di as error "zori_files and zori_names need the same number of entries"
        exit 198
    }
    tempfile zacc
    local have 0
    forvalues i = 1/`nzf' {
        local f  : word `i' of `zori_files'
        local zn : word `i' of `zori_names'
        capture confirm file "`f'"
        if _rc {
            di as txt "0e. `f' not found: `zn' skipped."
            continue
        }
        if !`havexw' {
            di as txt "0e. Matching `f' to 2013 MSAs needs the crosswalk files: `zn' skipped."
            continue
        }
        di as txt "0e. `zn' from `f', matched to 2013 MSAs by name"
        capture noisily _zori "`f'" `zn' "`outdir'/nc_msa_titles`sfx'.dta"
        if _rc {
            di as txt "0e. Reading `f' failed (rc = " _rc "): `zn' skipped."
            continue
        }
        merge m:1 metro using `mlist', keep(match) nogen
        if `have' merge 1:1 metro year using `zacc', nogen
        save `zacc', replace
        local have 1
    }
    if `have' {
        use `zacc', clear
        save "`outdir'/nc_zori`tag'.dta", replace
    }
    else {
        if `nzf' == 0 di as txt "0e. zori_files is empty: no lnZ rows."
        else {
            di as txt "0e. No ZORI, so no lnZ rows. For them, put `zori_files' in root, with"
            di as txt "    the crosswalk files."
        }
    }
}

*==============================================================================
* 1. Person pass
*    Everyone aged `pages': new cohabitations by unit x year x single year of
*    age (definitions of rent_gamma_instrument_0010.do, step 8), with the
*    tenure of the home each person lives in now; householders' MOVEDIN;
*    workers by industry (the Bartik shock in new_cohab_desc_checks.do).
*    Built once; set rebuild = 1 to rebuild.
*==============================================================================
di as txt _n "{hline 78}" _n "1. Person pass" _n "{hline 78}"
local pcore year serial perwt gq age marst sploc relate cpuma0010 migrate1d migrate1d_sp ///
    migplac1 migpuma1 migplac1_sp migpuma1_sp
local popt  incwage ind1990 movedin
local need `rebuild'
capture confirm file "`outdir'/nc_popcells`tag'.dta"
if _rc local need 1
if `need' {
    * Required variables must be in every extract; optional ones are used
    * only if every extract has them
    local pkeep `popt'
    foreach f of local pextracts {
        quietly describe using "`f'", varlist
        local vl `r(varlist)'
        foreach v of local pcore {
            local ok : list v in vl
            if !`ok' {
                di as error "`f' has no `v'"
                exit 111
            }
        }
        local pkeep : list pkeep & vl
    }
    local pmiss : list popt - pkeep
    di as txt "Optional person variables in every extract: `pkeep'"
    if "`pmiss'" != "" di as txt "  missing from at least one person extract: `pmiss'"
    local hasmov : list posof "movedin" in pkeep
    local hasind : list posof "ind1990" in pkeep
    local hasinc : list posof "incwage" in pkeep
    local doemp = `hasind' > 0 & `hasinc' > 0

    * Tenure, one record per household
    use year serial ownershp if inrange(year, `firstyear', `lastyear') using "`hextract'", clear
    bysort year serial: keep if _n == 1
    tempfile hh
    save `hh'

    tempfile popc empc erat hhm
    local k 0
    foreach f of local pextracts {
        local ++k
        di as txt "Reading `f' (" c(current_time) ")"
        use `pcore' `pkeep' if inrange(year, `firstyear', `lastyear') & inlist(gq, 1, 2, 5) ///
            & (inrange(age, `alo', `ahi') | relate == 1) using "`f'", clear
        if `use2020' == 0 drop if year == 2020
        merge m:1 cpuma0010 using "`outdir'/nc_metros`tag'.dta", keepusing(metro) ///
            keep(match) nogen
        drop if metro == .

        * Householder's MOVEDIN, householders of any age (market-rent index)
        if `hasmov' > 0 {
            preserve
                quietly {
                    keep if relate == 1
                    keep year serial movedin
                    if `k' > 1 append using `hhm'
                    save `hhm', replace
                }
            restore
        }
        keep if inrange(age, `alo', `ahi')

        * Workers by unit x year x industry (the eight groups of
        * step13_gonogo.do), and the share of 25-44 year olds with wage income
        if `doemp' {
            preserve
                quietly {
                    keep if inrange(age, `emplo', `emphi') & incwage > 0 & incwage < 999998 ///
                        & inrange(ind1990, 10, 960)
                    gen byte indg = .
                    replace indg = 1 if inrange(ind1990, 10, 50)      // agriculture, mining
                    replace indg = 2 if ind1990 == 60                 // construction
                    replace indg = 3 if inrange(ind1990, 100, 392)    // manufacturing
                    replace indg = 4 if inrange(ind1990, 400, 691)    // transport, utilities, trade
                    replace indg = 5 if inrange(ind1990, 700, 712)    // finance, insurance, real estate
                    replace indg = 6 if inrange(ind1990, 721, 810)    // business, repair, personal, recreation
                    replace indg = 7 if inrange(ind1990, 812, 893)    // health, education, other professional
                    replace indg = 8 if inrange(ind1990, 900, 960)    // public administration, military
                    drop if indg == .
                    collapse (sum) emp = perwt, by(metro year indg)
                    if `k' > 1 append using `empc'
                    save `empc', replace
                }
            restore
            preserve
                quietly {
                    keep if inrange(age, 25, 44) & incwage < 999998
                    gen byte work = incwage > 0
                    collapse (mean) emprate = work [pw = perwt], by(metro year)
                    if `k' > 1 append using `erat'
                    save `erat', replace
                }
            restore
        }

        * Tenure of the home each person lives in now
        merge m:1 year serial using `hh', keepusing(ownershp) keep(master match)
        quietly count if _merge == 1
        if r(N) > 0 di as error "  " r(N) " people have no household record (tenure missing)"
        drop _merge

        * Partners and moves. SPLOC links the householder and an unmarried
        * partner; a mover is anyone not in the same house a year ago.
        gen byte cohab    = sploc > 0 & marst > 2
        gen byte moved    = migrate1d    != 10
        gen byte moved_sp = migrate1d_sp != 10
        gen byte dorig    = migplac1 != migplac1_sp | migpuma1 != migpuma1_sp
        gen byte single   = marst > 2 & !cohab
        gen byte one_in   = cohab & (moved + moved_sp == 1)        // one partner moved in
        gen byte both_in  = cohab & moved & moved_sp & dorig       // both moved, different places
        gen byte amb      = cohab & moved & moved_sp & !dorig      // both moved, same MIGPUMA
        gen byte newc     = one_in | both_in

        * New cohabitations among everyone `alo'-`ahi', by unit x year x age.
        * In-migrants: lived in another state or abroad a year ago.
        preserve
            quietly {
                gen double w_single = perwt * single
                gen double w_one    = perwt * one_in
                gen double w_both   = perwt * both_in
                gen double w_amb    = perwt * amb
                gen double w_new_r  = perwt * newc * (ownershp == 2)
                gen double w_new_o  = perwt * newc * (ownershp == 1)
                gen double w_inmig  = perwt * inrange(migrate1d, 30, 49)
                gen byte one = 1
                collapse (sum) pop = perwt n_single = w_single n_one = w_one n_both = w_both ///
                    n_amb = w_amb n_new_r = w_new_r n_new_o = w_new_o n_inmig = w_inmig ///
                    (count) nobs = one, by(metro year age)
                if `k' > 1 append using `popc'
                save `popc', replace
            }
        restore
    }

    use `popc', clear
    label var pop      "Weighted people"
    label var n_single "Weighted singles (not married, no partner in the household)"
    label var n_one    "Weighted people in new couples where one partner moved in"
    label var n_both   "Weighted people in new couples where both moved, from different places"
    label var n_amb    "Weighted people in couples where both moved from the same MIGPUMA"
    label var n_new_r  "Weighted new cohabitants (one moved in or both moved) in a rented home"
    label var n_new_o  "Weighted new cohabitants (one moved in or both moved) in an owned home"
    label var n_inmig  "Weighted people who lived in another state or abroad a year ago"
    label var nobs     "Records"
    compress
    save "`outdir'/nc_popcells`tag'.dta", replace

    if `hasmov' > 0 {
        use `hhm', clear
        bysort year serial: keep if _n == 1
        label var movedin "Householder's MOVEDIN"
        save "`outdir'/nc_hhmovedin`tag'.dta", replace
    }
    else {
        capture erase "`outdir'/nc_hhmovedin`tag'.dta"
        di as txt "movedin is not in every person extract: no market-rent index (idx2)."
    }
    if `doemp' {
        use `empc', clear
        fillin metro year indg
        replace emp = 0 if _fillin
        drop _fillin
        merge m:1 metro year using `erat', nogen
        save "`outdir'/nc_employment`tag'.dta", replace
    }
    else {
        capture erase "`outdir'/nc_employment`tag'.dta"
        di as txt "ind1990 or incwage is not in every person extract: no Bartik shock or"
        di as txt "employment rate."
    }
}

*------------------------------------------------------------------------------
* 1b. Comparison move counts by unit x year x single year of age, people
*     aged `alo'-`ahi' (the comparison with other moves in new_cohab_desc.do;
*     same persons and filters as nc_popcells).
*       n_mar  married people living with their spouse, both of whom moved,
*              from the same place (MIGPLAC1 and MIGPUMA1): married couples
*              relocating together
*       n_sin  singles (not married, no partner in the household) who lived
*              in another state or abroad a year ago
*     n_amb (cohabiting couples who both moved from the same place) is in
*     nc_popcells already. Built once; set rebuild = 1 to rebuild.
*------------------------------------------------------------------------------
capture confirm file "`outdir'/nc_plcells`tag'.dta"
if _rc | `rebuild' == 1 {
    di as txt _n "1b. Comparison move counts"
    tempfile plc
    local k 0
    foreach f of local pextracts {
        local ++k
        di as txt "Reading `f' (" c(current_time) ")"
        use year serial perwt gq age marst sploc cpuma0010 migrate1d migrate1d_sp migplac1 ///
            migpuma1 migplac1_sp migpuma1_sp if inrange(year, `firstyear', `lastyear') ///
            & inlist(gq, 1, 2, 5) & inrange(age, `alo', `ahi') using "`f'", clear
        if `use2020' == 0 drop if year == 2020
        merge m:1 cpuma0010 using "`outdir'/nc_metros`tag'.dta", keepusing(metro) ///
            keep(match) nogen
        drop if metro == .
        quietly {
            gen byte cohab   = sploc > 0 & marst > 2
            gen byte single  = marst > 2 & !cohab
            gen byte samepl  = migplac1 == migplac1_sp & migpuma1 == migpuma1_sp
            gen byte mar_rel = marst == 1 & sploc > 0 & migrate1d != 10 & migrate1d_sp != 10 ///
                & samepl
            gen byte sin_in  = single & inrange(migrate1d, 30, 49)
            gen double w_mar = perwt * mar_rel
            gen double w_sin = perwt * sin_in
            collapse (sum) n_mar = w_mar n_sin = w_sin, by(metro year age)
        }
        if `k' > 1 append using `plc'
        save `plc', replace
    }
    label var n_mar "Weighted married people, both spouses moved from the same place"
    label var n_sin "Weighted singles who lived in another state or abroad a year ago"
    compress
    save "`outdir'/nc_plcells`tag'.dta", replace
}

*------------------------------------------------------------------------------
* 1c. Income by unit x year (new_cohab_desc.do's income rows). Medians among
*     people aged `alo'-`ahi' in the unit, whatever their partner status
*     (singles only would shift as higher earners move in with partners),
*     weighted by PERWT, in 1999 dollars (CPI99 by year, from the household
*     extract):
*       medwage  median INCWAGE among those with wage income (> 0)
*       medinc   median INCTOT, total personal income (all valid values)
*     with the records behind each (nwage, ninc). Personal, not household,
*     income: household income rises when two people move in together. Each
*     measure is built only if every person extract has its variable. Built
*     once; set rebuild = 1 to rebuild.
*------------------------------------------------------------------------------
capture confirm file "`outdir'/nc_income`tag'.dta"
if _rc | `rebuild' == 1 {
    di as txt _n "1c. Income by unit and year"
    local ivars incwage inctot
    foreach f of local pextracts {
        quietly describe using "`f'", varlist
        local vl `r(varlist)'
        local ivars : list ivars & vl
    }
    local hasw : list posof "incwage" in ivars
    local hast : list posof "inctot" in ivars
    if "`ivars'" == "" {
        di as txt "Neither incwage nor inctot is in every person extract: no income rows."
    }
    else {
        di as txt "Income variables in every person extract: `ivars'"
        * CPI99 by year, from the household extract
        use year cpi99 if inrange(year, `firstyear', `lastyear') using "`hextract'", clear
        collapse (mean) cpi99, by(year)
        tempfile cpiy incacc
        save `cpiy'
        local k 0
        foreach f of local pextracts {
            local ++k
            di as txt "Reading `f' (" c(current_time) ")"
            use year perwt gq age cpuma0010 `ivars' if inrange(year, `firstyear', `lastyear') ///
                & inlist(gq, 1, 2, 5) & inrange(age, `alo', `ahi') using "`f'", clear
            if `use2020' == 0 drop if year == 2020
            merge m:1 cpuma0010 using "`outdir'/nc_metros`tag'.dta", keepusing(metro) ///
                keep(match) nogen
            drop if metro == .
            merge m:1 year using `cpiy', keep(match) nogen
            gen byte one = 1
            tempfile wpart
            if `hasw' > 0 {
                preserve
                    quietly {
                        keep if incwage > 0 & incwage < 999998
                        gen double wreal = incwage * cpi99
                        collapse (median) medwage = wreal (rawsum) nwage = one [pw = perwt], ///
                            by(metro year)
                    }
                    save `wpart'
                restore
            }
            if `hast' > 0 {
                quietly {
                    keep if inctot < 9999998
                    gen double ireal = inctot * cpi99
                    collapse (median) medinc = ireal (rawsum) ninc = one [pw = perwt], ///
                        by(metro year)
                }
                if `hasw' > 0 merge 1:1 metro year using `wpart', nogen
            }
            else use `wpart', clear
            if `k' > 1 append using `incacc'
            save `incacc', replace
        }
        capture label var medwage "Median wage income, `alo'-`ahi' year olds with wages (1999 dollars)"
        capture label var nwage   "Records behind medwage"
        capture label var medinc  "Median total personal income, `alo'-`ahi' year olds (1999 dollars)"
        capture label var ninc    "Records behind medinc"
        compress
        save "`outdir'/nc_income`tag'.dta", replace
    }
}

*------------------------------------------------------------------------------
* 1d. Couples who both moved from different states or countries, by unit x
*     year x single year of age (the 2012 geography check in
*     new_cohab_desc_checks.do; not used here). State and country codes
*     (MIGPLAC1) didn't change in 2012, unlike MIGPUMAs, so this count
*     doesn't depend on the MIGPUMA vintage. Same persons and
*     filters as nc_popcells. Built once; set rebuild = 1 to rebuild.
*       n_bst  people living with an unmarried partner, both of whom moved,
*              from different states or countries (part of n_both)
*------------------------------------------------------------------------------
capture confirm file "`outdir'/nc_stcells`tag'.dta"
if _rc | `rebuild' == 1 {
    di as txt _n "1d. Couples who both moved from different states"
    tempfile stc
    local k 0
    foreach f of local pextracts {
        local ++k
        di as txt "Reading `f' (" c(current_time) ")"
        use year perwt gq age marst sploc cpuma0010 migrate1d migrate1d_sp migplac1 ///
            migplac1_sp if inrange(year, `firstyear', `lastyear') & inlist(gq, 1, 2, 5) ///
            & inrange(age, `alo', `ahi') using "`f'", clear
        if `use2020' == 0 drop if year == 2020
        merge m:1 cpuma0010 using "`outdir'/nc_metros`tag'.dta", keepusing(metro) ///
            keep(match) nogen
        drop if metro == .
        quietly {
            gen byte bst = sploc > 0 & marst > 2 & migrate1d != 10 & migrate1d_sp != 10 ///
                & migplac1 != migplac1_sp
            gen double w_bst = perwt * bst
            collapse (sum) n_bst = w_bst, by(metro year age)
        }
        if `k' > 1 append using `stc'
        save `stc', replace
    }
    label var n_bst "Weighted people in couples who both moved, from different states or countries"
    compress
    save "`outdir'/nc_stcells`tag'.dta", replace
}

*------------------------------------------------------------------------------
* 1e. Same-metro movers, by unit x year x single year of age
*     (new_cohab_desc.do's same-metro rows). Same persons (aged `alo'-`ahi'),
*     filters and definitions as nc_popcells, so n_one_sm, n_both_sm and
*     n_amb_sm are parts of n_one, n_both and n_amb. Each person counts once,
*     in their own age group, in every count here.
*       n_one_sm   people in new couples where one partner moved in, from
*                  within the unit
*       n_both_sm  people in new couples where both moved, from different
*                  places, both from within the unit
*       n_amb_sm   people living with an unmarried partner, both of whom moved
*                  from the same MIGPUMA, placed in the unit (h_amb): existing
*                  couples relocating together, or new couples who lived in
*                  the same MIGPUMA a year ago
*       n_mamb_sm  married people living with their spouse who didn't marry in
*                  the past 12 months (MARRINYR = 1), both of whom moved from
*                  the same MIGPUMA, placed in the unit: m_amb's numerator,
*                  married couples relocating together within the unit
*       n_marold   married people living with their spouse who didn't marry in
*                  the past 12 months: m_amb's denominator, the existing
*                  married couples (as wedold in new_cohab_marriage.do)
*       n_coh_old  people living with an unmarried partner who aren't in a new
*                  couple (neither n_one nor n_both): the existing cohabitors,
*                  whom m_amb's relocation rate is applied to
*       n_migpl    MIGPUMAs placed in the unit, in the year's MIGPUMA vintage
*                  (the same in every cell of a unit and vintage). n_both_sm
*                  needs two partners from different MIGPUMAs placed in the
*                  unit, so it is 0 by construction where n_migpl < 2
*     n_mamb_sm and n_marold need MARRINYR, asked from ACS 2008: missing before
*     2008, and in every year without MARRINYR (it comes from every person
*     extract or else from msupp, merged on year serial pernum).
*     A mover's origin is known only as a migration PUMA (MIGPLAC1 state +
*     MIGPUMA1; 2000-based MIGPUMAs before 2012, 2010-based from 2012),
*     which doesn't nest in the units. So each MIGPUMA is placed in a unit
*     from the extracts themselves: people who moved within their own MIGPUMA
*     (MIGRATE1D 23; check the codes with -label list-) live in it now, so the
*     weighted share of them in each unit, pooled over the years of a MIGPUMA
*     vintage, says where the MIGPUMA's residents live. A MIGPUMA goes to the
*     unit with the largest share if that share is at least migshare, and is
*     left unplaced otherwise. A mover is from within the unit if they lived
*     elsewhere in the US a year ago (MIGRATE1D 20-39, less 25: within the
*     state, place unknown) in a MIGPUMA placed in the unit they live in now.
*     Movers from unplaced MIGPUMAs, from abroad or from an unknown place
*     count as from outside. Moves across a state line count when the unit
*     spans states (New Jersey into the New York metro); with remainders = 1,
*     a move within a state remainder counts as within the unit. Built once
*     and rebuilt when migshare or the source of MARRINYR changes (both are
*     stored in the file), when the file lacks any of the counts above, or
*     with rebuild = 1.
*------------------------------------------------------------------------------
* Where MARRINYR comes from (smmsrc, stored in the file): every person
* extract ("extracts"), msupp (its name) or nowhere ("none")
local smmsrc extracts
local smhaspn 1
foreach f of local pextracts {
    quietly describe using "`f'", varlist
    local vl `r(varlist)'
    local okm : list posof "marrinyr" in vl
    if !`okm' local smmsrc none
    local okp : list posof "pernum" in vl
    if !`okp' local smhaspn 0
}
if "`smmsrc'" == "none" & "`msupp'" != "" {
    capture confirm file "`msupp'"
    if _rc {
        di as txt "1e. msupp (`msupp') not found in root: no m_amb."
    }
    else if !`smhaspn' {
        di as txt "1e. Merging msupp (`msupp') needs pernum in every person extract: no m_amb."
    }
    else {
        quietly describe using "`msupp'", varlist
        local vl `r(varlist)'
        local mv year serial pernum marrinyr
        local mv : list mv - vl
        if "`mv'" != "" di as txt "1e. `msupp' has no `mv': no m_amb."
        else local smmsrc `msupp'
    }
}
local need `rebuild'
capture confirm file "`outdir'/nc_smcells`tag'.dta"
if _rc local need 1
else {
    capture use in 1 using "`outdir'/nc_smcells`tag'.dta", clear
    if _rc local need 1
    else {
        local msold : char _dta[nc_migshare]
        local mrold : char _dta[nc_marsrc]
        if "`msold'" != "`migshare'" | "`mrold'" != "`smmsrc'" local need 1
        capture confirm variable n_one_sm n_both_sm n_amb_sm n_mamb_sm n_marold n_coh_old ///
            n_migpl
        if _rc local need 1
    }
}
if `need' {
    di as txt _n "1e. Same-metro movers (migshare = `migshare'; MARRINYR from: `smmsrc')"
    tempfile smw smr smstk smc smmap smmapsp smnmig msup
    * smmuse: 1 = MARRINYR in the person extracts, 2 = from msupp, 0 = none.
    * smxv: what to read for it from each person extract
    local smmuse 0
    local smxv
    if "`smmsrc'" == "extracts" {
        local smmuse 1
        local smxv marrinyr
    }
    else if "`smmsrc'" != "none" {
        use year serial pernum marrinyr if year >= 2008 using "`smmsrc'", clear
        capture isid year serial pernum
        if _rc {
            di as txt "1e. year, serial and pernum don't identify people in `smmsrc': no m_amb."
        }
        else {
            save `msup'
            local smmuse 2
            local smxv serial pernum
        }
    }
    local nw 0
    local k 0
    local mw0 0
    local mw1 0
    local mw2 0
    foreach f of local pextracts {
        local ++k
        di as txt "Reading `f' (" c(current_time) ")"
        use year perwt gq age relate marst sploc cpuma0010 migrate1d migrate1d_sp migplac1 ///
            migpuma1 migplac1_sp migpuma1_sp `smxv' if inrange(year, `firstyear', `lastyear') ///
            & inlist(gq, 1, 2, 5) & (inrange(age, `alo', `ahi') | relate == 1) using "`f'", clear
        if `use2020' == 0 drop if year == 2020
        if `smmuse' == 2 {
            quietly merge 1:1 year serial pernum using `msup', keep(master match) gen(_mm)
            quietly count if _mm == 1 & year >= 2008 & inrange(age, `alo', `ahi')
            if r(N) > 0 di as txt "  " r(N) " people aged `alo'-`ahi' from 2008 on are not in `smmsrc'"
            drop _mm serial pernum
        }
        merge m:1 cpuma0010 using "`outdir'/nc_metros`tag'.dta", keepusing(metro) ///
            keep(match) nogen
        drop if metro == .
        quietly {
            gen byte vint = year >= 2012                  // MIGPUMA vintage (2010-based from 2012)
            * Where each MIGPUMA's residents live: those who moved within it
            * (people aged `alo'-`ahi' and householders of any age, as read
            * in the person pass)
            count if migrate1d == 23
            if r(N) > 0 {
                preserve
                    keep if migrate1d == 23
                    collapse (sum) w = perwt, by(vint migplac1 migpuma1 metro)
                    if `nw' append using `smw'
                    save `smw', replace
                restore
                local nw 1
            }
            * Couples aged `alo'-`ahi', as in the person pass (section 1)
            keep if inrange(age, `alo', `ahi')
            gen byte cohab    = sploc > 0 & marst > 2
            gen byte moved    = migrate1d    != 10
            gen byte moved_sp = migrate1d_sp != 10
            gen byte dorig    = migplac1 != migplac1_sp | migpuma1 != migpuma1_sp
            gen byte one_in   = cohab & (moved + moved_sp == 1)
            gen byte both_in  = cohab & moved & moved_sp & dorig
            gen byte amb      = cohab & moved & moved_sp & !dorig       // both moved, same MIGPUMA
            * Married, spouse present, married more than 12 months ago (MARRINYR
            * 1 = no, 2 = yes, asked from 2008), and those of them who both
            * moved from the same MIGPUMA: married couples relocating together
            gen byte mar      = sploc > 0 & marst == 1
            if `smmuse' gen byte marold = mar & year >= 2008 & marrinyr == 1
            else        gen byte marold = 0
            gen byte mamb     = marold & moved & moved_sp & !dorig
            if `smmuse' {
                summarize perwt if mar & year >= 2008, meanonly
                local mw0 = `mw0' + r(sum)
                summarize perwt if marold, meanonly
                local mw1 = `mw1' + r(sum)
                summarize perwt if mar & year >= 2008 & marrinyr == 2, meanonly
                local mw2 = `mw2' + r(sum)
            }
            * The stocks, in every cell: existing cohabitors (not in a new
            * couple) and married people who didn't marry in the past 12 months
            preserve
                gen double w_cohold = perwt * (cohab & !one_in & !both_in)
                gen double w_marold = perwt * marold
                collapse (sum) n_coh_old = w_cohold n_marold = w_marold, by(metro year age)
                if `k' > 1 append using `smstk'
                save `smstk', replace
            restore
            * The movers whose origin is needed
            keep if one_in | both_in | amb | mamb
            keep year vint metro age perwt one_in both_in amb mamb moved moved_sp migrate1d ///
                migrate1d_sp migplac1 migpuma1 migplac1_sp migpuma1_sp
            if `k' > 1 append using `smr'
            save `smr', replace
        }
    }
    if `smmuse' {
        if `mw0' > 0 {
            di as txt "Married people living with their spouse, ages `alo'-`ahi', 2008 on (weighted):"
            di as txt "  married in the past 12 months (MARRINYR 2) " as res %5.1f 100 * `mw2' / `mw0' ///
                as txt "%, longer ago (1) " as res %5.1f 100 * `mw1' / `mw0' as txt "%"
        }
        if `mw1' == 0 {
            di as txt "No married people with MARRINYR = 1 (married longer ago), so m_amb is missing."
            di as txt "Check the codes with -label list-."
        }
    }
    if !`nw' {
        di as txt "No one has MIGRATE1D 23 (moved within their own migration PUMA), so MIGPUMAs"
        di as txt "can't be placed in units: no same-metro rows. Check the codes with -label list-."
        capture erase "`outdir'/nc_smcells`tag'.dta"
    }
    else {
        * Each MIGPUMA's unit: the one with the largest share of its
        * residents, if that share is at least migshare
        use `smw', clear
        collapse (sum) w, by(vint migplac1 migpuma1 metro)
        bysort vint migplac1 migpuma1: egen double wt = total(w)
        gen double msh = w / wt
        bysort vint migplac1 migpuma1 (msh): keep if _n == _N
        gen byte placed = msh >= `migshare'
        label var vint   "MIGPUMA vintage (1 = 2010-based, from 2012)"
        label var placed "Largest share in one unit >= `migshare'"
        di as txt "MIGPUMAs placed in a unit, by vintage:"
        tabulate vint placed
        keep if placed
        rename metro ounit
        keep vint migplac1 migpuma1 ounit
        save `smmap'
        rename (migplac1 migpuma1 ounit) (migplac1_sp migpuma1_sp ounit_sp)
        save `smmapsp'
        * How many MIGPUMAs each unit has placed in it, by vintage (n_migpl)
        use `smmap', clear
        contract vint ounit, freq(n_migpl)
        rename ounit metro
        save `smnmig'

        * Each mover's origin unit, and their partner's or spouse's
        use `smr', clear
        merge m:1 vint migplac1 migpuma1 using `smmap', keep(master match) nogen
        merge m:1 vint migplac1_sp migpuma1_sp using `smmapsp', keep(master match) nogen
        quietly {
            * Moved from elsewhere in the US, from a known MIGPUMA
            gen byte us     = inrange(migrate1d, 20, 39) & migrate1d != 25
            gen byte us_sp  = inrange(migrate1d_sp, 20, 39) & migrate1d_sp != 25
            * ... placed in the unit they live in now
            gen byte inu    = us    & ounit    == metro
            gen byte inu_sp = us_sp & ounit_sp == metro
            gen byte newc   = one_in | both_in
            gen double w_one_sm  = perwt * (one_in & ((moved & inu) | (moved_sp & inu_sp)))
            gen double w_both_sm = perwt * (both_in & inu & inu_sp)
            gen double w_amb_sm  = perwt * (amb  & inu & inu_sp)
            gen double w_mamb_sm = perwt * (mamb & inu & inu_sp)
            summarize perwt if newc & moved & us, meanonly
            local d0 = r(sum)
            summarize perwt if newc & moved & us & ounit < ., meanonly
            local d1 = r(sum)
            summarize perwt if newc & moved & inu, meanonly
            local d2 = r(sum)
            summarize perwt if amb & us & us_sp, meanonly
            local a0 = r(sum)
            summarize perwt if amb & inu & inu_sp, meanonly
            local a1 = r(sum)
            summarize perwt if mamb & us & us_sp, meanonly
            local b0 = r(sum)
            summarize perwt if mamb & inu & inu_sp, meanonly
            local b1 = r(sum)
        }
        if `d0' > 0 & `d0' < . {
            di as txt "New cohabitants who moved from elsewhere in the US (a known MIGPUMA), weighted:"
            di as txt "  from a placed MIGPUMA " as res %5.1f 100 * `d1' / `d0' as txt "%, from within"
            di as txt "  the unit they live in now " as res %5.1f 100 * `d2' / `d0' as txt "%"
        }
        if `a0' > 0 & `a0' < . {
            di as txt "Cohabitants who both moved from the same MIGPUMA in the US, weighted: from"
            di as txt "  within the unit they live in now (h_amb) " as res %5.1f 100 * `a1' / `a0' ///
                as txt "%"
        }
        if `b0' > 0 & `b0' < . {
            di as txt "Married people (not newlyweds) who both moved from the same MIGPUMA in the US,"
            di as txt "  weighted: from within the unit they live in now (m_amb) " ///
                as res %5.1f 100 * `b1' / `b0' as txt "%"
        }
        collapse (sum) n_one_sm = w_one_sm n_both_sm = w_both_sm n_amb_sm = w_amb_sm ///
            n_mamb_sm = w_mamb_sm, by(metro year age)
        save `smc'
        * Every cell with people in it (the stocks), with zero movers where
        * there are none
        use `smstk', clear
        collapse (sum) n_coh_old n_marold, by(metro year age)
        merge 1:1 metro year age using `smc', nogen
        foreach v in n_one_sm n_both_sm n_amb_sm n_mamb_sm n_coh_old n_marold {
            quietly replace `v' = 0 if `v' == .
        }
        * MARRINYR is asked from 2008: no married counts before 2008, or
        * without MARRINYR
        quietly replace n_marold  = . if year < 2008 | !`smmuse'
        quietly replace n_mamb_sm = . if year < 2008 | !`smmuse'
        * MIGPUMAs placed in the unit, in the year's vintage (0 if none)
        gen byte vint = year >= 2012
        merge m:1 metro vint using `smnmig', keep(master match) nogen
        quietly replace n_migpl = 0 if n_migpl == .
        drop vint
        label var n_migpl   "MIGPUMAs placed in the unit, in the year's MIGPUMA vintage"
        label var n_one_sm  "Weighted people in new couples where one partner moved in, from within the unit"
        label var n_both_sm "Weighted people in new couples where both moved from different places in the unit"
        label var n_amb_sm  "Weighted cohabitants, both moved from the same MIGPUMA, placed in the unit"
        label var n_mamb_sm "Weighted married (not in past year), both moved from one MIGPUMA in the unit"
        label var n_marold  "Weighted married people, spouse present, who didn't marry in the past year"
        label var n_coh_old "Weighted cohabitants not in a new couple (existing cohabitors)"
        char _dta[nc_migshare] `migshare'
        char _dta[nc_marsrc] `smmsrc'
        compress
        save "`outdir'/nc_smcells`tag'.dta", replace
    }
}

*------------------------------------------------------------------------------
* 1f. Householders (nc_hhinfo), one record per household: MOVEDIN, whether
*     the householder lives with an unmarried partner (hhcohab), and tenure
*     (OWNERSHP, from the household extract). Used by section 2a's
*     continuing-tenant index (idxstay) and market index without cohabiting
*     householders (idx2c), and by new_cohab_marriage.do's D rows (couples by
*     how long they have lived in their home, and tenure). Needs MOVEDIN in
*     every person extract. Built once; rebuild = 1 redoes it.
*------------------------------------------------------------------------------
di as txt _n "{hline 78}" _n "1f. Householders (nc_hhinfo)" _n "{hline 78}"
capture confirm file "`outdir'/nc_hhinfo`tag'.dta"
if _rc | `rebuild' == 1 {
    local hiok 1
    foreach f of local pextracts {
        quietly describe using "`f'", varlist
        local vl `r(varlist)'
        local okm : list posof "movedin" in vl
        if `okm' == 0 local hiok 0
    }
    if !`hiok' {
        capture erase "`outdir'/nc_hhinfo`tag'.dta"
        di as txt "movedin is not in every person extract: no nc_hhinfo, so no idxstay or idx2c,"
        di as txt "and no D rows in new_cohab_marriage.do."
    }
    else {
        tempfile hio hia
        use year serial ownershp if inrange(year, `hhfirst', `lastyear') using "`hextract'", clear
        bysort year serial: keep if _n == 1
        save `hio'
        local k 0
        foreach f of local pextracts {
            local ++k
            di as txt "Reading householders from `f' (" c(current_time) ")"
            use year serial gq relate marst sploc movedin if relate == 1 ///
                & inrange(year, `hhfirst', `lastyear') & inlist(gq, 1, 2, 5) using "`f'", clear
            if `use2020' == 0 quietly drop if year == 2020
            * SPLOC links the householder and an unmarried partner, as in section 1
            gen byte hhcohab = sploc > 0 & marst > 2
            keep year serial movedin hhcohab
            if `k' > 1 append using `hia'
            save `hia', replace
        }
        use `hia', clear
        bysort year serial: keep if _n == 1
        merge 1:1 year serial using `hio', keepusing(ownershp) keep(master match) nogen
        label var movedin  "Householder's MOVEDIN"
        label var hhcohab  "Householder lives with an unmarried partner"
        label var ownershp "Tenure (OWNERSHP: 1 owned, 2 rented)"
        compress
        save "`outdir'/nc_hhinfo`tag'.dta", replace
        quietly count
        di as txt "nc_hhinfo: " r(N) " households."
    }
}

*==============================================================================
* 2a. ACS rent indexes (1999 dollars) from cash renter households:
*        lnR_all  fixed-weight index of 1-3 bedroom medians, all cash renters
*        idx2     market rent: unit x year effects of one weighted regression
*                 of ln(gross rent) for renters whose householder moved in
*                 within 23 months (MOVEDIN 1-2), with unit x bedroom (0-4)
*                 effects and a division x year second-year discount, as in
*                 tenure_contrast.do; levels made comparable across units
*      With nc_hhinfo (section 1f), two more, built the same way:
*        idxstay  continuing tenants: householder moved in 2+ years ago
*                 (MOVEDIN 3-7), with division x year shifts for 5-9 and 10+
*                 years in the home (sitting tenants' rents fall further
*                 behind the market the longer they stay)
*        idx2c    idx2 without households whose householder lives with an
*                 unmarried partner, so new couples' own rents don't enter
*                 the market index
*      idx2c - idxstay is the new-lease premium: what signing a new lease
*      costs over staying put (new_cohab_marriage.do's D3 and P rows).
*    Built once; set rebuild = 1 to rebuild. Also rebuilt when nc_hhinfo
*    exists and nc_rents lacks idxstay or idx2c.
*==============================================================================
di as txt _n "{hline 78}" _n "2a. ACS rent indexes" _n "{hline 78}"
capture confirm file "`outdir'/nc_rents`tag'.dta"
local rneed = _rc != 0 | `rebuild' == 1
capture confirm file "`outdir'/nc_hhinfo`tag'.dta"
local hashi = _rc == 0
if !`rneed' & `hashi' {
    quietly describe using "`outdir'/nc_rents`tag'.dta", varlist
    local rvl0 `r(varlist)'
    foreach v in idxstay idx2c {
        local okv : list v in rvl0
        if !`okv' local rneed 1
    }
    if `rneed' di as txt "nc_rents`tag'.dta has no idxstay or idx2c: rebuilding the rent indexes."
}
if `rneed' {
    use year serial hhwt gq cpuma0010 ownershp rentgrs bedrooms cpi99 ///
        if inrange(year, `hhfirst', `lastyear') & inlist(gq, 1, 2, 5) & ownershp == 2 ///
        & rentgrs > 0 & rentgrs < . using "`hextract'", clear
    if `use2020' == 0 drop if year == 2020
    capture isid year serial
    if _rc {
        bysort year serial: keep if _n == 1
    }
    merge m:1 cpuma0010 using "`outdir'/nc_metros`tag'.dta", keepusing(metro) keep(match) nogen
    keep if metro < .
    merge m:1 metro using "`outdir'/nc_metro_division`tag'.dta", keepusing(division) ///
        keep(match) nogen
    gen byte br = bedrooms - 1                     // IPUMS code = bedrooms + 1
    gen double rent_real = rentgrs * cpi99
    gen double lnr = ln(rent_real)
    keep year serial metro division hhwt br rent_real lnr
    tempfile ren iall
    save `ren'

    * lnR_all
    keep if inrange(br, 1, 3)
    gen byte one = 1
    preserve
        collapse (sum) hh = hhwt, by(metro br)
        bysort metro: egen double tot = total(hh)
        gen double w_br = hh / tot
        keep metro br w_br
        tempfile wbr
        save `wbr'
    restore
    collapse (median) med = rent_real (rawsum) n = one [pw = hhwt], by(metro year br)
    merge m:1 metro br using `wbr', nogen keep(match)
    gen double lmed = ln(med) if n >= `mincell_all'
    bysort metro year: egen byte ncell = count(lmed)
    gen double wl = w_br * lmed
    collapse (sum) lnR_all = wl nR_all = n (max) ncell, by(metro year)
    replace lnR_all = . if ncell < 3
    drop ncell
    save `iall'

    * idxstay and idx2c (need nc_hhinfo): the same regression as idx2 below,
    * on continuing tenants (with shifts for longer stays) and on recent
    * movers without cohabiting householders
    if `hashi' {
        tempfile ist inew
        * idxstay
        use `ren', clear
        merge m:1 year serial using "`outdir'/nc_hhinfo`tag'.dta", keepusing(movedin) ///
            keep(match) nogen
        keep if inrange(br, 0, 4) & inrange(movedin, 3, 7)
        gen byte d4 = movedin == 4                       // 5-9 years in the home
        gen byte d5 = movedin >= 5                       // 10+ years
        egen long my = group(metro year)
        egen long mb = group(metro br)
        egen long dy = group(division year)
        reghdfe lnr [aw = hhwt], absorb(a = my bm = mb dy#c.d4 dy#c.d5) residuals(e)
        gen double _wb = hhwt * bm
        gen double _w  = hhwt * (bm < .)
        bysort metro: egen double _swb = total(_wb)
        bysort metro: egen double _sw  = total(_w)
        gen double lvl = a + _swb / _sw
        gen double w2e2 = (hhwt * e)^2
        gen byte one = 1
        collapse (mean) idxstay = lvl (sum) sw = hhwt sw2e2 = w2e2 (count) nst = one, ///
            by(metro year)
        gen double vst = sw2e2 / sw^2
        replace idxstay = . if nst < `mincell_mkt'
        replace vst     = . if idxstay == .
        keep metro year idxstay vst nst
        save `ist'
        * idx2c
        use `ren', clear
        merge m:1 year serial using "`outdir'/nc_hhinfo`tag'.dta", ///
            keepusing(movedin hhcohab) keep(match) nogen
        keep if inrange(br, 0, 4) & inlist(movedin, 1, 2) & hhcohab == 0
        gen byte m2 = movedin == 2
        egen long my = group(metro year)
        egen long mb = group(metro br)
        egen long dy = group(division year)
        reghdfe lnr [aw = hhwt], absorb(a = my bm = mb dy#c.m2) residuals(e)
        gen double _wb = hhwt * bm
        gen double _w  = hhwt * (bm < .)
        bysort metro: egen double _swb = total(_wb)
        bysort metro: egen double _sw  = total(_w)
        gen double lvl = a + _swb / _sw
        gen double w2e2 = (hhwt * e)^2
        gen byte one = 1
        collapse (mean) idx2c = lvl (sum) sw = hhwt sw2e2 = w2e2 (count) n2c = one, ///
            by(metro year)
        gen double v2c = sw2e2 / sw^2
        replace idx2c = . if n2c < `mincell_mkt'
        replace v2c   = . if idx2c == .
        keep metro year idx2c v2c n2c
        merge 1:1 metro year using `ist', nogen
        save `inew'
    }

    * idx2
    capture confirm file "`outdir'/nc_hhmovedin`tag'.dta"
    if !_rc {
        use `ren', clear
        merge m:1 year serial using "`outdir'/nc_hhmovedin`tag'.dta", keepusing(movedin) ///
            keep(match) nogen
        keep if inrange(br, 0, 4) & inlist(movedin, 1, 2)
        gen byte m2 = movedin == 2
        egen long my = group(metro year)
        egen long mb = group(metro br)
        egen long dy = group(division year)
        reghdfe lnr [aw = hhwt], absorb(a = my bm = mb dy#c.m2) residuals(e)
        * The unit x year effects a are identified only up to a constant per
        * unit, traded against the unit x bedroom effects bm. Adding each
        * unit's mean bm over all its movers gives the log rent of its
        * typical mover unit, so levels compare across units; changes within
        * a unit are a's.
        gen double _wb = hhwt * bm
        gen double _w  = hhwt * (bm < .)
        bysort metro: egen double _swb = total(_wb)
        bysort metro: egen double _sw  = total(_w)
        gen double lvl = a + _swb / _sw
        gen double w2e2 = (hhwt * e)^2
        gen byte one = 1
        collapse (mean) idx2 = lvl (sum) sw = hhwt sw2e2 = w2e2 (count) n2 = one, by(metro year)
        gen double v2 = sw2e2 / sw^2               // sampling variance of the unit-year effect
        replace idx2 = . if n2 < `mincell_mkt'
        replace v2   = . if idx2 == .
        keep metro year idx2 v2 n2
        merge 1:1 metro year using `iall', nogen
    }
    else {
        use `iall', clear
        gen double idx2 = .
        di as txt "No MOVEDIN file: idx2 is not built."
    }
    if `hashi' merge 1:1 metro year using `inew', nogen
    else di as txt "No nc_hhinfo: idxstay and idx2c are not built."
    label var lnR_all "Log rent index, all cash renters (1-3 BR medians, 1999 dollars)"
    label var nR_all  "Renter households in the lnR_all cells"
    label var idx2    "Log market rent index: movers within 23 months (typical unit, 1999 dollars)"
    capture label var v2 "Sampling variance of idx2"
    capture label var n2 "Households behind idx2"
    capture label var idxstay "Log continuing-tenant rent index: householder in the home 2+ years"
    capture label var vst     "Sampling variance of idxstay"
    capture label var nst     "Households behind idxstay"
    capture label var idx2c   "Log market rent index without cohabiting householders (idx2's method)"
    capture label var v2c     "Sampling variance of idx2c"
    capture label var n2c     "Households behind idx2c"
    capture confirm variable idxstay idx2c
    if !_rc {
        gen double _prem = idx2c - idxstay
        quietly summarize _prem
        di as txt "New-lease premium (idx2c - idxstay), unit-years with both: mean " ///
            as res %6.3f r(mean) as txt ", sd " as res %6.3f r(sd) as txt ", N " as res r(N)
        drop _prem
    }
    save "`outdir'/nc_rents`tag'.dta", replace
}
