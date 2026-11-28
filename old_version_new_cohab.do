*==============================================================================
* new_cohab.do
* Rents and new cohabitation among singles aged 18-44, ACS 2006-2021
*
* A. All new cohabitations (main analysis). People who began living with an
*    unmarried partner in the 12 months before the interview, per 1,000
*    people at risk (single at the interview, or just moved in with a
*    partner), by unit x year x age group. Each partner counts once, in their
*    own age group.
*      h_one    one partner moved in, the other stayed
*      h_both   both moved, from different places (state or MIGPUMA)
*      h_new    h_one + h_both: the main outcome
*      h_upper  h_new plus couples who both moved from the same MIGPUMA, who
*               can't be told apart from couples moving together (a bound)
*    Breakdown by the tenure of the home the couple lives in now: h_new_r +
*    h_new_o (= h_new up to missing tenure), and s_new_r, the percent of new
*    cohabitants renting. Couples who both moved chose that tenure when they
*    moved in together, so the breakdown is descriptive, not a renter-owner
*    contrast.
*
*      h[u,t,a] = b lnR[u,t] + g lnP[u,t] + FE(unit x age x MIGPUMA vintage)
*               + FE(division x year x age) + e
*
*    weighted by people at risk, SEs clustered by unit. lnR: log rent, mean
*    of years t-1 and t (idx2 by default); lnP: log FHFA price index, same
*    timing. MIGPUMA boundaries change in 2012, which changes how many
*    both-moved couples can be classified, so the unit x age effects differ
*    before and after (vintfe = 1). Checks: no prices, national time effects,
*    no vintage effects, unweighted, metros only, other rent measures, age
*    groups, labor-demand and in-migration controls, rent leads.
*
* B. Fixed-effects ladder for the renter-owner contrast in stayer take-ins:
*    single householders 18-44 who stayed in their home, cash renters vs
*    owners; hs = partners who moved in per 1,000 at risk (the outcome of
*    tenure_contrast.do; tenure was set before the partner arrived).
*      1  unit, year and tenure (Dettling-Kearney style)
*      2  + age group
*      3  + unit x tenure
*      4  + year x tenure
*      5  + unit x year
*      6  + unit x tenure x age
*      7  + year x tenure x age
*      8  + unit x year x age (the full design)
*      9  + division x year x tenure x age (tenure_contrast.do's C1)
*    b is the coefficient on lnR x Renter: renters' rent slope minus owners'.
*    Steps 1-4 have no unit x year effects, so they also give each tenure's
*    own slope. Steps 1-2 have no unit x tenure effects, so b there also
*    compares renter-owner gaps across units with different rent levels.
*    idx2 and lnR_all levels compare across units; FHFA levels don't (each
*    index has its own base), so read steps 1-2 in the ladder without
*    prices. Every step, with and without prices, uses the cells step 9
*    keeps (both tenures in the unit x year x age cell, rents and prices
*    present, no singletons), so the steps differ only in their fixed
*    effects.
*
* Units. Metros are fixed sets of CPUMA0010s (2013 MSAs, built as in
* tenure_contrast.do). With remainders = 1, each state's CPUMAs that no metro
* takes form one more unit, coded 90000 + STATEICP: rural areas plus CPUMAs
* that fell short of minshare in a metro. Units don't change over time. ACS
* rent indexes cover the remainders; ZORI doesn't; their prices come from
* FHFA's State Nonmetropolitan Areas index (hpi_rem), which fits the rural
* part. Without hpi_rem, remainders drop out of specifications with prices.
*
* Not included: 2022-24. CPUMA0010 ends in 2021; later years need CPUMA1020
* metros and new extracts.
*
* Raw inputs, in root
*   hextract   IPUMS USA household extract: year serial hhwt gq stateicp
*              met2013 cpuma0010 ownershp rentgrs bedrooms cpi99 (ownershpd
*              optional), as in tenure_contrast.do
*   pextracts  IPUMS USA person extracts: year serial perwt gq age marst
*              sploc relate cpuma0010 migrate1d migrate1d_sp migplac1
*              migpuma1 migplac1_sp migpuma1_sp; optional: incwage ind1990
*              (Bartik shock, employment rate), movedin (idx2)
*   hpi_file   FHFA annual CBSA index (sheet "cbsa", data from row 7)
* Optional
*   hpi_rem    FHFA State Nonmetropolitan Areas, all-transactions index, as
*              downloaded (.xls, .xlsx or .csv): the header row is found
*              automatically and quarters are averaged
*   xw_msa, xw_cpuma  Census 2013 MSA x PUMA crosswalk and IPUMS CPUMA0010
*              summary: the MSAs MET2013 doesn't identify, and the MSA names
*              for matching ZORI
*   zori_files Zillow monthly metro files (e.g. all homes and multifamily),
*              with one name each in zori_names
*   tcpersons, oldout, oldxw  earlier outputs, for the checks in section 2
*
* Sections
*   0. Inputs: crosswalk, units (metros, state remainders), divisions, FHFA
*      prices, ZORI
*   1. Person pass: new cohabitations by unit x year x single year of age;
*      single stayer householders; householders' MOVEDIN; workers by
*      industry
*   2. Checks against tenure_contrast.do's stayers and
*      rent_gamma_instrument_0010.do's outcomes
*   3. Exposures: ACS rent indexes, prices, ZORI, Bartik shock, employment
*      rate, in-migration
*   4. A: all new cohabitations
*   5. B: fixed-effects ladder
*   6. Summary
*
* Writes to outdir (file names end in 0010, or 0010r with remainders): the
* log; inputs, built once and then reused unless rebuild = 1 (nc_cpuma_msa,
* nc_msa_titles, nc_metros, nc_metro_division, nc_persons, nc_popcells,
* nc_hhmovedin, nc_employment, nc_rents); inputs rebuilt every run (nc_fhfa,
* nc_zori); analysis files (nc_exposures, nc_cellsA, nc_cellsB, nc_results
* .dta and .csv).
*
* Packages: reghdfe and ftools.
*==============================================================================
clear
set more off
set linesize 200

* Settings
local root       "C:\Users\ivang\Desktop\Paper III Rent and Cohabitation"
local outdir     "new_cohab_out"     // everything this file writes (created if missing)
local sfx        "0010"

* Raw inputs (paths relative to root)
local hextract   "usa_00598.dta"     // IPUMS USA household extract
local pextracts  usa_00593.dta usa_00594.dta usa_00595.dta usa_00596.dta usa_00597.dta
                                     // person extracts: 2006-08, 2009-11, 2012-14, 2015-17, 2018-21
local hpi_file   "hpi_at_cbsa.xlsx"  // FHFA annual CBSA index (required)
local hpi_rem    "HPI_AT_nonmetro.xls"   // FHFA State Nonmetropolitan Areas (optional; set to
                                         //   the downloaded file's name)
local xw_msa     "MSA2013_PUMA2010_crosswalk.xlsx"          // Census crosswalk (optional)
local xw_cpuma   "cpuma0010_summary_1.xlsx"                 // IPUMS CPUMA0010 summary (optional)
local zori_files "Metro_zori_uc_sfrcondomfr_sm_month.csv"   // Zillow monthly metro files (optional)
local zori_names lnZ                 // one name per file; e.g. add the multifamily file to
                                     //   zori_files and lnZmf here
* Earlier outputs, for the checks in section 2 (each skipped if not there)
local tcpersons  "tenure_out/tenure_persons0010.dta"
local oldout     "rent_gamma_out/cohab_outcomes_metro_year_age0010.dta"
local oldxw      "rent_gamma_out/cpuma0010_to_met2013.dta"

* Sample and design
local hhfirst    2005                // first year of household data (2005 rents enter 2006)
local firstyear  2006                // first outcome year
local lastyear   2021                // CPUMA0010 metros end in 2021
local use2020    0                   // 1 = keep 2020 (experimental weights)
local rebuild    0                   // 1 = rebuild every input file in outdir. Set to 1 after
                                     //   changing the extracts, crosswalks, minshare, addmsa or pages
local minshare   0.75                // min share of a CPUMA's households in its metro
local addmsa     1                   // 1 = add 2013 MSAs that MET2013 doesn't identify (needs xw files)
local remainders 1                   // 1 = each state's leftover CPUMAs form one more unit
local pages      18 44               // ages kept in the person pass
local agecuts    18 25 35 45         // age groups 18-24, 25-34, 35-44 (within pages; no rebuild needed)
local empages    18 44               // ages counted in the Bartik employment cells
local mainrent   idx2                // idx2 (ACS market rent) or lnR_all (ACS all renters)
local vintfe     1                   // A: 1 = unit x age x MIGPUMA-vintage FE
local ctlout     h_new h_both        // A: outcomes for the control and lead checks
local ladrents   idx2                // B: rent measures for the ladder (e.g. idx2 lnR_all)
local ladprices  1 0                 // B: ladder with prices (1) and without (0)
local mincell_all 20                 // min renter households per unit-year-bedroom cell (lnR_all)
local mincell_mkt 30                 // min renter households per unit-year (idx2)

if !inlist("`mainrent'", "idx2", "lnR_all") {
    di as error "mainrent must be idx2 or lnR_all (ZORI covers neither remainders nor years before 2016)"
    exit 198
}
foreach p in reghdfe ftools {
    capture which `p'
    if _rc {
        di as error "`p' not found: ssc install `p'"
        exit 199
    }
}
local alo : word 1 of `pages'
local ahi : word 2 of `pages'
local emplo : word 1 of `empages'
local emphi : word 2 of `empages'
local nac : word count `agecuts'
local amin : word 1 of `agecuts'
local amax : word `nac' of `agecuts'
if `emplo' < `alo' | `emphi' > `ahi' | `amin' < `alo' | `amax' - 1 > `ahi' | `ahi' < 44 {
    di as error "empages and agecuts must lie within pages, and pages must reach 44"
    exit 198
}
cd "`root'"
capture mkdir "`outdir'"
foreach f in `hextract' `pextracts' `hpi_file' {
    capture confirm file "`f'"
    if _rc {
        di as error "`f' not found in `root'"
        exit 601
    }
}
local tag `sfx'
if `remainders' local tag `sfx'r

capture log close nc
log using "`outdir'/new_cohab`tag'.log", replace text name(nc)
di as txt "Started " c(current_date) " " c(current_time)

*------------------------------------------------------------------------------
* Programs
*------------------------------------------------------------------------------
* agegrp = lower bound of each age group in cuts (missing outside them)
capture program drop _agegrp
program define _agegrp
    args cuts
    capture drop agegrp
    quietly gen byte agegrp = .
    local n : word count `cuts'
    forvalues i = 1/`=`n'-1' {
        local lo : word `i' of `cuts'
        local hi : word `=`i'+1' of `cuts'
        quietly replace agegrp = `lo' if age >= `lo' & age < `hi'
    }
end

* Fit y on x with reghdfe (aweights w), clustered by unit, and post every x
* coefficient.
*   ymean: mean of y in the estimation sample (among rmean() if given)
*   ptest: p-value of the joint test of test(), if given
*   xsd:   SD of the first regressor left after the fixed effects and the
*          other regressors, i.e. the variation its coefficient uses
* Sets fp_ok and fp_ym in the caller and leaves the estimates in e().
capture program drop _fp
program define _fp
    syntax varlist(min=2 numeric) [if], H(name) ID(string) SEC(string) SPEC(string) ///
        ABSorb(string) [W(varname) TEST(varlist) RMEAN(string) RENT(string) XSD]
    gettoken y x : varlist
    local wexp
    if "`w'" != "" local wexp [aw = `w']
    capture quietly reghdfe `y' `x' `if' `wexp', absorb(`absorb') vce(cluster metro)
    if _rc {
        di as error "  `id': reghdfe failed (rc = " _rc "): `spec'"
        c_local fp_ok 0
        exit
    }
    local N  = e(N)
    local G  = e(N_clust)
    local df = e(df_r)
    tempvar s
    quietly gen byte `s' = e(sample)
    local sub
    if `"`rmean'"' != "" local sub & (`rmean')
    quietly summarize `y' if `s' `sub' `wexp'
    local ym = r(mean)
    local pt = .
    if "`test'" != "" {
        capture quietly test `test'
        if !_rc local pt = r(p)
    }
    local xs = .
    if "`xsd'" != "" {
        tempname est
        tempvar xr
        estimates store `est'
        gettoken x1 xo : x
        capture quietly reghdfe `x1' `xo' if `s' `wexp', absorb(`absorb') residuals(`xr')
        if !_rc {
            quietly summarize `xr' if `s' `wexp'
            local xs = r(sd)
        }
        quietly estimates restore `est'
    }
    local first 1
    foreach v of local x {
        local b  = .
        local se = .
        capture local b  = _b[`v']
        capture local se = _se[`v']
        if `se' == 0 {
            local b  = .
            local se = .
        }
        local p = .
        if `se' < . local p = 2 * ttail(`df', abs(`b' / `se'))
        post `h' ("`id'") ("`sec'") ("`y'") ("`rent'") ("`spec'") ("`v'") (`first') (`b') ///
            (`se') (`p') (`N') (`G') (`ym') (`pt') (`xs')
        if `first' {
            di as txt "  " %-5s "`id'" " " %-58s substr("`spec'", 1, 58) " b = " ///
                as res %9.3f `b' as txt " (" as res %8.3f `se' as txt ")  N = " ///
                as res %8.0fc `N' as txt "  G = " as res `G' _c
            if `xs' < . di as txt "  sd(x) = " as res %6.3f `xs' _c
            di ""
            local first 0
        }
    }
    c_local fp_ok 1
    c_local fp_ym `ym'
end

* lincom of the estimates in e(), posted like _fp's rows
capture program drop _lc
program define _lc
    syntax anything, H(name) ID(string) SEC(string) SPEC(string) COEF(string) YM(real) ///
        [DEP(string) RENT(string)]
    local b  = .
    local se = .
    local p  = .
    capture quietly lincom `anything'
    if !_rc {
        local b  = r(estimate)
        local se = r(se)
        if `se' < . & `se' > 0 local p = 2 * ttail(e(df_r), abs(`b' / `se'))
    }
    post `h' ("`id'") ("`sec'") ("`dep'") ("`rent'") ("`spec'") ("`coef'") (0) (`b') (`se') ///
        (`p') (e(N)) (e(N_clust)) (`ym') (.) (.)
    di as txt "        " %-50s "`spec'" " " as res %9.3f `b' as txt " (" as res %8.3f `se' as txt ")"
end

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

* Persons file -> unit x year x age group (18, 25, 35) x OWNERSHP cells of
* single stayer householders: weighted at-risk count w`sx' and hazard hs`sx'
capture program drop _stcells
program define _stcells
    args f sx
    use metro year perwt age took ownershp using "`f'", clear
    keep if inlist(ownershp, 1, 2) & inrange(age, 18, 44)
    gen byte agegrp = cond(age < 25, 18, cond(age < 35, 25, 35))
    gen double y = 1000 * took
    collapse (mean) hs`sx' = y (rawsum) w`sx' = perwt [aw = perwt], by(metro year agegrp ownershp)
end

* Compare a new and an old variable cell by cell
capture program drop _cmp
program define _cmp
    args a b lab tol
    quietly count if `a' < . & `b' < .
    local n = r(N)
    if `n' == 0 {
        di as txt "  " %-36s "`lab'" "  no cells with both"
        exit
    }
    tempvar d
    quietly gen double `d' = abs(`a' - `b') if `a' < . & `b' < .
    quietly summarize `d'
    local mad = r(mean)
    local mx  = r(max)
    quietly count if `d' <= `tol'
    local sh = r(N) / `n'
    local rho = .
    capture quietly correlate `a' `b'
    if !_rc local rho = r(rho)
    di as txt "  " %-36s "`lab'" "  cells " as res %7.0fc `n' as txt "  corr " as res %7.4f `rho' ///
        as txt "  mean |d| " as res %10.3f `mad' as txt "  max |d| " as res %10.3f `mx' ///
        as txt "  share |d| <= `tol': " as res %5.3f `sh'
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
local hasownd : list posof "ownershpd" in hvl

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
*     2013 codes), and the State Nonmetropolitan Areas index for remainders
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
        capture confirm file "`hpi_rem'"
        if _rc {
            di as txt "`hpi_rem' not found: state remainders have no prices, so specifications"
            di as txt "with prices drop them."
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
    if `nzf' != `nzn' {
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
}

*==============================================================================
* 1. Person pass
*    Everyone aged `pages': new cohabitations by unit x year x single year of
*    age (definitions of rent_gamma_instrument_0010.do, step 8), with the
*    tenure of the home each person lives in now; single householders who
*    stayed in their home and were at risk; householders' MOVEDIN; workers by
*    industry.
*==============================================================================
di as txt _n "{hline 78}" _n "1. Person pass" _n "{hline 78}"
local pcore year serial perwt gq age marst sploc relate cpuma0010 migrate1d migrate1d_sp ///
    migplac1 migpuma1 migplac1_sp migpuma1_sp
local popt  incwage ind1990 movedin
local hhv   rentgrs
if `hasownd' local hhv ownershpd rentgrs
local need `rebuild'
foreach f in nc_persons nc_popcells {
    capture confirm file "`outdir'/`f'`tag'.dta"
    if _rc local need 1
}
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

    * Tenure and gross rent, one record per household
    use year serial ownershp `hhv' if inrange(year, `firstyear', `lastyear') using "`hextract'", clear
    bysort year serial: keep if _n == 1
    tempfile hh
    save `hh'

    tempfile pers popc empc erat hhm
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
        merge m:1 year serial using `hh', keepusing(ownershp `hhv') keep(master match)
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

        * Single householders who were in the same home a year ago, and those
        * whose unmarried partner moved in
        keep if relate == 1 & migrate1d == 10
        gen byte took = cohab & migrate1d_sp != 10
        keep if single | took
        keep metro year perwt age took ownershp `hhv'
        if `k' > 1 append using `pers'
        save `pers', replace
    }

    * Stayers. Cash renters: OWNERSHPD 22 if the household extract has it,
    * otherwise gross rent > 0 (RENTGRS is 0, i.e. N/A, without cash rent)
    use `pers', clear
    gen byte cash = .
    local csrc rentgrs
    if `hasownd' {
        replace cash = ownershpd == 22 if ownershp == 2
        local csrc ownershpd
    }
    else replace cash = rentgrs > 0 & rentgrs < . if ownershp == 2
    capture drop ownershpd
    capture drop rentgrs
    char cash[source] `csrc'
    label var cash "Renter paying cash rent (source: `csrc')"
    label var took "A partner moved in during the 12 months before the interview"
    compress
    save "`outdir'/nc_persons`tag'.dta", replace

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

use "`outdir'/nc_persons`tag'.dta", clear
gen byte rem = metro >= 90000
di as txt _n "Single stayer householders at risk (records) by year and tenure"
di as txt "(OWNERSHP 1 owned, 2 rented):"
tab year ownershp, missing
di as txt "By unit type (rem 1 = state remainder):"
tab rem ownershp, missing

*==============================================================================
* 2. Checks against earlier files (each skipped if its file isn't there)
*    a. tenure_contrast.do's stayers (tcpersons): same raw files and metro
*       rules, so in metros the weighted at-risk counts and hazards should
*       match exactly. If they don't, tcpersons was built from other inputs
*       (rerun tenure_contrast.do with rebuild = 1).
*    b. rent_gamma_instrument_0010.do's outcomes (oldout): same definitions
*       (all renters vs owners for the stayers). In all matched cells and in
*       metros whose CPUMAs are the same in both crosswalks (oldxw):
*       matching at-risk counts with different hazards point to the
*       outcome; different counts in metros with the same CPUMAs point to
*       tenure (the household extract); differences only elsewhere point to
*       the metro assignment.
*==============================================================================
di as txt _n "{hline 78}" _n "2. Checks against earlier files" _n "{hline 78}"
_stcells "`outdir'/nc_persons`tag'.dta" _n
keep if metro < 90000
tempfile stn
save `stn'

capture confirm file "`tcpersons'"
if _rc di as txt "a. `tcpersons' not found: skipped."
else {
    di as txt "a. Stayers vs `tcpersons' (metros, ages 18-44; should match exactly)"
    _stcells "`tcpersons'" _t
    merge 1:1 metro year agegrp ownershp using `stn'
    _cmp w_n  w_t  "Stayers at risk (weighted)" 0.5
    _cmp hs_n hs_t "Stayer hazard per 1,000" 0.01
}

capture confirm file "`oldout'"
if _rc di as txt _n "b. `oldout' not found: skipped."
else {
    di as txt _n "b. Outcomes vs `oldout' (metros; ages 18-24, 25-34, 35-44)"
    use "`outdir'/nc_popcells`tag'.dta", clear
    keep if metro < 90000
    gen byte agegrp = cond(age < 25, 18, cond(age < 35, 25, 35))
    collapse (sum) n_single n_one n_both, by(metro year agegrp)
    gen double atrisk_n = n_single + n_one + n_both
    gen double h_one_n  = 1000 * n_one / atrisk_n
    gen double h_new_n  = 1000 * (n_one + n_both) / atrisk_n
    keep metro year agegrp atrisk_n h_one_n h_new_n
    tempfile pc3
    save `pc3'
    use `stn', clear
    reshape wide hs_n w_n, i(metro year agegrp) j(ownershp)
    rename (hs_n1 hs_n2 w_n1 w_n2) (hs_own_n hs_rent_n atrisk_so_n atrisk_sr_n)
    merge 1:1 metro year agegrp using `pc3', nogen
    merge 1:1 metro year agegrp using "`oldout'", keepusing(atrisk h_one h_new atrisk_sr ///
        atrisk_so hs_rent hs_own)
    keep if _merge == 3
    drop _merge

    * Metros whose CPUMAs are the same in both crosswalks
    gen byte samexw = 0
    capture confirm file "`oldxw'"
    if !_rc {
        preserve
            use cpuma0010 metro using "`outdir'/nc_metros`tag'.dta", clear
            rename metro m_new
            replace m_new = . if m_new >= 90000
            merge 1:1 cpuma0010 using "`oldxw'", keepusing(metro) nogen
            rename metro m_old
            gen byte same = m_new == m_old
            bysort m_new: egen byte s_new = min(same)
            bysort m_old: egen byte s_old = min(same)
            tempfile xwc sx1 sxw
            save `xwc'
            keep if m_new < . & s_new == 1
            keep m_new
            duplicates drop
            rename m_new metro
            save `sx1'
            use `xwc', clear
            keep if m_old < . & s_old == 1
            keep m_old
            duplicates drop
            rename m_old metro
            merge 1:1 metro using `sx1', keep(match) nogen
            gen byte sx = 1
            save `sxw'
        restore
        merge m:1 metro using `sxw', keep(master match) nogen
        replace samexw = sx == 1
        drop sx
    }
    foreach smp in all same {
        if "`smp'" == "same" {
            quietly count if samexw == 1
            if r(N) == 0 continue
            di as txt _n "  Metros whose CPUMAs are the same in both crosswalks:"
            local cnd samexw == 1
        }
        else {
            di as txt "  All matched cells:"
            local cnd 1
        }
        preserve
            keep if `cnd'
            _cmp atrisk_n    atrisk    "All singles at risk (weighted)" 0.5
            _cmp h_one_n     h_one     "h_one per 1,000" 0.01
            _cmp h_new_n     h_new     "h_new per 1,000" 0.01
            _cmp atrisk_sr_n atrisk_sr "Renter stayers at risk (weighted)" 0.5
            _cmp atrisk_so_n atrisk_so "Owner stayers at risk (weighted)" 0.5
            _cmp hs_rent_n   hs_rent   "Renter stayer hazard per 1,000" 0.01
            _cmp hs_own_n    hs_own    "Owner stayer hazard per 1,000" 0.01
        restore
    }
}

*==============================================================================
* 3. Exposures by unit and year
*    3a. ACS rent indexes (1999 dollars) from cash renter households:
*        lnR_all  fixed-weight index of 1-3 bedroom medians, all cash renters
*        idx2     market rent: unit x year effects of one weighted regression
*                 of ln(gross rent) for renters whose householder moved in
*                 within 23 months (MOVEDIN 1-2), with unit x bedroom (0-4)
*                 effects and a division x year second-year discount, as in
*                 tenure_contrast.do; levels made comparable across units
*    3b. Bartik shock and employment rate (year t)
*    3c. In-migration: share of people `alo'-`ahi' who lived in another state
*        or abroad a year ago (year t). A rough proxy for arrivals: moves
*        between states inside a metro count too.
*    3d. Panel: rents and prices as the mean of years t-1 and t (_x), and
*        levels in t-1, t+1 and t+2 (_l1, _f1, _f2)
*==============================================================================
di as txt _n "{hline 78}" _n "3. Exposures" _n "{hline 78}"
capture confirm file "`outdir'/nc_rents`tag'.dta"
if _rc | `rebuild' == 1 {
    di as txt "3a. ACS rent indexes"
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
        * typical mover unit, so levels compare across units (steps 1-2 of
        * the ladder use them); changes within a unit are a's.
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
    label var lnR_all "Log rent index, all cash renters (1-3 BR medians, 1999 dollars)"
    label var nR_all  "Renter households in the lnR_all cells"
    label var idx2    "Log market rent index: movers within 23 months (typical unit, 1999 dollars)"
    capture label var v2 "Sampling variance of idx2"
    capture label var n2 "Households behind idx2"
    save "`outdir'/nc_rents`tag'.dta", replace
}

* 3b. Bartik shock and employment rate
capture confirm file "`outdir'/nc_employment`tag'.dta"
local hasemp = _rc == 0
if `hasemp' {
    use "`outdir'/nc_employment`tag'.dta", clear
    * Each unit's 2006-08 industry mix
    preserve
        keep if inrange(year, 2006, 2008)
        collapse (sum) emp, by(metro indg)
        bysort metro: egen double tot = total(emp)
        gen double sh = emp / tot
        keep metro indg sh
        tempfile shares
        save `shares'
    restore
    * Leave-one-out national employment by industry, log change since 2006-08
    bysort year indg: egen double natE = total(emp)
    gen double lnL = ln(natE - emp)
    bysort metro indg: egen double lnL0 = mean(cond(inrange(year, 2006, 2008), lnL, .))
    merge m:1 metro indg using `shares', keep(master match) nogen
    replace sh = 0 if sh == .
    gen double part = sh * (lnL - lnL0)
    collapse (sum) bartik = part (mean) emprate, by(metro year)
    label var bartik  "Bartik: predicted log employment change since 2006-08 (leave-one-out)"
    label var emprate "Share of 25-44 year olds with wage income in the past 12 months"
    tempfile bk
    save `bk'
}

* 3c. In-migration
use "`outdir'/nc_popcells`tag'.dta", clear
collapse (sum) pop n_inmig, by(metro year)
gen double inmig = n_inmig / pop
keep metro year inmig
label var inmig "Share of `alo'-`ahi' year olds who lived in another state or abroad a year ago"
tempfile im
save `im'

* 3d. Unit x year panel, 2003-2025, so leads and lags line up across gaps
use `mlist', clear
expand 23
bysort metro: gen int year = 2002 + _n
merge 1:1 metro year using "`outdir'/nc_fhfa`tag'.dta", keepusing(lnp) keep(master match) nogen
merge 1:1 metro year using "`outdir'/nc_rents`tag'.dta", keepusing(idx2 lnR_all) ///
    keep(master match) nogen
capture confirm file "`outdir'/nc_zori`tag'.dta"
if !_rc merge 1:1 metro year using "`outdir'/nc_zori`tag'.dta", keep(master match) nogen
if `hasemp' merge 1:1 metro year using `bk', keep(master match) nogen
merge 1:1 metro year using `im', keep(master match) nogen
local zvars
foreach zn of local zori_names {
    capture confirm variable `zn'
    if !_rc local zvars `zvars' `zn'
}
xtset metro year
foreach v in idx2 lnR_all `zvars' lnp {
    gen double `v'_x  = (`v' + L.`v') / 2
    gen double `v'_l1 = L.`v'
    gen double `v'_f1 = F.`v'
    gen double `v'_f2 = F2.`v'
}
label var idx2_x    "Log ACS market rent (idx2), mean of t-1 and t"
label var lnR_all_x "Log ACS all-renter rent index, mean of t-1 and t"
label var lnp_x     "Log FHFA price index, mean of t-1 and t"
local rlist
foreach r in idx2 lnR_all `zvars' {
    quietly count if `r'_x < .
    if r(N) > 0 local rlist `rlist' `r'
}
local ok : list mainrent in rlist
if !`ok' {
    di as txt "mainrent = `mainrent' has no data; using lnR_all instead."
    local mainrent lnR_all
}
local ctlvars inmig
if `hasemp' local ctlvars bartik emprate inmig
di as txt "Rent measures with data: `rlist'. Main: `mainrent'. Controls: `ctlvars'."
keep metro year *_x *_l1 *_f1 *_f2 `ctlvars'
summarize *_x `ctlvars'
save "`outdir'/nc_exposures`tag'.dta", replace

tempname H
postfile `H' str6 id str8 sec str8 dep str8 rent str60 spec str12 coef byte key ///
    double(b se p) long(N G) double(ymean ptest xsd) using "`outdir'/nc_results`tag'.dta", replace

*==============================================================================
* 4. A: all new cohabitations, unit x year x age group
*==============================================================================
di as txt _n "{hline 78}" _n "4. All new cohabitations" _n "{hline 78}"
use "`outdir'/nc_popcells`tag'.dta", clear
_agegrp "`agecuts'"
keep if agegrp < .
collapse (sum) pop n_single n_one n_both n_amb n_new_r n_new_o nobs, by(metro year agegrp)
gen double n_new   = n_one + n_both
gen double atrisk  = n_single + n_new
gen double h_one   = 1000 * n_one  / atrisk
gen double h_both  = 1000 * n_both / atrisk
gen double h_new   = 1000 * n_new  / atrisk
gen double h_upper = 1000 * (n_new + n_amb) / (atrisk + n_amb)
gen double h_new_r = 1000 * n_new_r / atrisk
gen double h_new_o = 1000 * n_new_o / atrisk
gen double s_new_r = 100  * n_new_r / n_new if n_new > 0
label var atrisk  "Weighted people at risk: singles plus new cohabitants (weight)"
label var h_one   "Per 1,000 at risk: one partner moved in"
label var h_both  "Per 1,000 at risk: both moved, from different places"
label var h_new   "Per 1,000 at risk: h_one + h_both"
label var h_upper "Per 1,000 at risk: h_new + both moved from the same MIGPUMA"
label var h_new_r "Per 1,000 at risk: new cohabitants in a rented home"
label var h_new_o "Per 1,000 at risk: new cohabitants in an owned home"
label var s_new_r "Percent of new cohabitants in a rented home"
merge m:1 metro using "`outdir'/nc_metro_division`tag'.dta", keepusing(division) ///
    keep(match) nogen
merge m:1 metro year using "`outdir'/nc_exposures`tag'.dta", keep(master match) nogen
gen byte rem  = metro >= 90000
gen byte vint = year >= 2012                  // MIGPUMA vintage (2010-based from 2012)
egen long g_ma  = group(metro agegrp)
egen long g_mav = group(metro agegrp vint)
egen long g_dya = group(division year agegrp)
egen long g_ya  = group(year agegrp)
local FEA  g_ma g_dya
local FEAn g_ma g_ya
local FEAo g_mav g_dya
local olab "With"
if `vintfe' {
    local FEA  g_mav g_dya
    local FEAn g_mav g_ya
    local FEAo g_ma g_dya
    local olab "Without"
}
save "`outdir'/nc_cellsA`tag'.dta", replace

preserve
    collapse (sum) atrisk n_one n_both n_new n_new_r (count) cells = nobs (p50) med_n = nobs, ///
        by(agegrp rem)
    gen double h_one   = 1000 * n_one  / atrisk
    gen double h_both  = 1000 * n_both / atrisk
    gen double h_new   = 1000 * n_new  / atrisk
    gen double s_new_r = 100  * n_new_r / n_new
    format h_one h_both h_new %7.1f
    format s_new_r %5.1f
    format atrisk %14.0fc
    di as txt "People at risk (weighted, all years), cells, median records per cell, and pooled"
    di as txt "rates per 1,000, by age group and unit type (rem 1 = state remainder):"
    list agegrp rem cells med_n atrisk h_one h_both h_new s_new_r, noobs abbreviate(8)
restore

local R `mainrent'_x
local sA `R' < . & lnp_x < .
quietly count if rem & `R' < .
local n1 = r(N)
quietly count if rem & `sA'
di as txt "Remainder cells with rents: " as res `n1' as txt "; with rents and prices: " as res r(N)
local fevl "unit x age x MIGPUMA vintage"
if !`vintfe' local fevl "unit x age"
di as txt "Main fixed effects: `fevl' and division x year x age. Weights: people at risk."

* Outcomes, main fixed effects
local olab_h_new   "All new cohabitations (main)"
local olab_h_one   "One partner moved in"
local olab_h_both  "Both moved, from different places"
local olab_h_upper "Bound: + both moved from the same MIGPUMA"
local olab_h_new_r "Descriptive: new cohabitants in rented homes"
local olab_h_new_o "Descriptive: new cohabitants in owned homes"
local k 1
foreach y in h_new h_one h_both h_upper h_new_r h_new_o {
    _fp `y' `R' lnp_x if `sA', h(`H') id(A`k') sec(outcome) absorb(`FEA') w(atrisk) ///
        rent(`mainrent') xsd spec("`olab_`y''")
    local ++k
}
_fp s_new_r `R' lnp_x if `sA' & n_new > 0, h(`H') id(A`k') sec(outcome) absorb(`FEA') ///
    w(n_new) rent(`mainrent') spec("Descriptive: percent of new cohabitants renting")

* h_new: variants
_fp h_new `R' if `sA', h(`H') id(V1) sec(spec) absorb(`FEA') w(atrisk) rent(`mainrent') xsd ///
    spec("No price control")
_fp h_new `R' lnp_x if `sA', h(`H') id(V2) sec(spec) absorb(`FEAn') w(atrisk) rent(`mainrent') ///
    xsd spec("National year x age FE instead of division")
_fp h_new `R' lnp_x if `sA', h(`H') id(V3) sec(spec) absorb(`FEAo') w(atrisk) rent(`mainrent') ///
    xsd spec("`olab' MIGPUMA-vintage FE")
_fp h_new `R' lnp_x if `sA', h(`H') id(V4) sec(spec) absorb(`FEA') rent(`mainrent') xsd ///
    spec("Unweighted")
_fp h_new `R' lnp_x if `sA' & !rem, h(`H') id(V5) sec(spec) absorb(`FEA') w(atrisk) ///
    rent(`mainrent') xsd spec("Metros only (no state remainders)")
_fp h_new `R' if `R' < ., h(`H') id(V6) sec(spec) absorb(`FEA') w(atrisk) rent(`mainrent') xsd ///
    spec("No price control, every unit with rents")
local k 7
foreach r of local rlist {
    if "`r'" == "`mainrent'" continue
    _fp h_new `r'_x lnp_x if `r'_x < . & lnp_x < ., h(`H') id(V`k') sec(spec) absorb(`FEA') ///
        w(atrisk) rent(`r') xsd spec("Rent measure: `r'")
    local ++k
}

* h_new by age group
quietly levelsof agegrp, local(ags)
foreach g of local ags {
    local kk : list posof "`g'" in agecuts
    local hi : word `=`kk'+1' of `agecuts'
    _fp h_new `R' lnp_x if `sA' & agegrp == `g', h(`H') id(G`g') sec(age) absorb(`FEA') ///
        w(atrisk) rent(`mainrent') xsd spec("Ages `g'-`=`hi'-1'")
}

* Labor demand and in-migration: the rent coefficient should hold, in the
* same sample, when these enter (each in year t)
local sK `sA'
foreach c of local ctlvars {
    local sK `sK' & `c' < .
}
foreach y of local ctlout {
    _fp `y' `R' lnp_x if `sK', h(`H') id(K0) sec(controls) absorb(`FEA') w(atrisk) ///
        rent(`mainrent') spec("`y': control sample, no controls")
    local k 1
    foreach c of local ctlvars {
        _fp `y' `R' lnp_x `c' if `sK', h(`H') id(K`k') sec(controls) absorb(`FEA') w(atrisk) ///
            rent(`mainrent') spec("`y': + `c'")
        local ++k
    }
    _fp `y' `R' lnp_x `ctlvars' if `sK', h(`H') id(K`k') sec(controls) absorb(`FEA') ///
        w(atrisk) rent(`mainrent') spec("`y': + `ctlvars'")
}

* Leads: rent in t+1 and t+2 should not predict this year's move-ins
local sD `sA' & `mainrent'_f1 < . & `mainrent'_f2 < .
foreach y of local ctlout {
    _fp `y' `R' lnp_x if `sD', h(`H') id(D0) sec(leads) absorb(`FEA') w(atrisk) ///
        rent(`mainrent') spec("`y': lead sample, no leads")
    _fp `y' `R' lnp_x `mainrent'_f1 `mainrent'_f2 if `sD', h(`H') id(D1) sec(leads) ///
        absorb(`FEA') w(atrisk) rent(`mainrent') test(`mainrent'_f1 `mainrent'_f2) ///
        spec("`y': + rent in t+1 and t+2")
}

*==============================================================================
* 5. B: fixed-effects ladder for the renter-owner contrast in stayer take-ins
*    Cells: unit x year x age group x tenure (cash renters vs owners),
*    weighted by people at risk, clustered by unit.
*==============================================================================
di as txt _n "{hline 78}" _n "5. Fixed-effects ladder (stayers, cash renters vs owners)" ///
    _n "{hline 78}"
use "`outdir'/nc_persons`tag'.dta", clear
_agegrp "`agecuts'"
keep if agegrp < .
keep if ownershp == 1 | (ownershp == 2 & cash == 1)
gen byte tenure = cond(ownershp == 2, 1, 2)          // 1 renter, 2 owner
gen double y = 1000 * took
gen byte one = 1
collapse (mean) hs = y (rawsum) w = perwt nobs = one [aw = perwt], by(metro year agegrp tenure)
label define tenure 1 "renter" 2 "owner", replace
label values tenure tenure
label var hs   "Partners moved in per 1,000 single stayer householders"
label var w    "Single stayer householders at risk (weighted)"
label var nobs "Single stayer householders at risk (records)"
merge m:1 metro using "`outdir'/nc_metro_division`tag'.dta", keepusing(division) ///
    keep(match) nogen
merge m:1 metro year using "`outdir'/nc_exposures`tag'.dta", keep(master match) nogen
gen byte renter = tenure == 1
gen byte owner  = tenure == 2
gen byte rem    = metro >= 90000
save "`outdir'/nc_cellsB`tag'.dta", replace

preserve
    collapse (mean) hs [aw = w], by(agegrp tenure)
    tempfile hmB
    save `hmB'
restore
preserve
    gen byte small = nobs < 20
    collapse (count) cells = nobs (p50) med_n = nobs (mean) small, by(agegrp tenure)
    merge 1:1 agegrp tenure using `hmB', nogen
    format hs %7.1f
    format small %5.2f
    di as txt "Cells by age group and tenure. med_n: median records at risk; small: share of"
    di as txt "cells with fewer than 20; hs: weighted mean per 1,000."
    list agegrp tenure cells med_n small hs, noobs abbreviate(8)
restore

local lfe1 metro year tenure
local lfe2 `lfe1' agegrp
local lfe3 `lfe2' metro#tenure
local lfe4 `lfe3' year#tenure
local lfe5 `lfe4' metro#year
local lfe6 `lfe5' metro#tenure#agegrp
local lfe7 `lfe6' year#tenure#agegrp
local lfe8 `lfe7' metro#year#agegrp
local lfe9 `lfe8' division#year#tenure#agegrp
local llab1 "1. Unit, year and tenure (Dettling-Kearney style)"
local llab2 "2. + age"
local llab3 "3. + unit x tenure"
local llab4 "4. + year x tenure"
local llab5 "5. + unit x year"
local llab6 "6. + unit x tenure x age"
local llab7 "7. + year x tenure x age"
local llab8 "8. + unit x year x age (full design)"
local llab9 "9. + division x year x tenure x age (C1)"

foreach r of local ladrents {
    capture confirm variable `r'_x
    if _rc {
        di as txt "Ladder: `r'_x not in the exposures; skipped."
        continue
    }
    foreach v in xR rR xP pO lsamp {
        capture drop `v'
    }
    gen double xR = `r'_x
    gen double rR = xR * renter
    gen double xP = lnp_x
    gen double pO = xP * owner
    * One sample for every step: the cells step 9 keeps
    capture quietly reghdfe hs rR pO if xR < . & xP < . [aw = w], absorb(`lfe9') vce(cluster metro)
    if _rc {
        di as error "Ladder (`r'): step 9 failed (rc = " _rc "); ladder skipped."
        continue
    }
    gen byte lsamp = e(sample)
    quietly count if lsamp
    di as txt _n "Ladder sample (`r'): " as res r(N) as txt " cells"
    foreach pp of local ladprices {
        local sc = cond(`pp', "ladder", "ladnp")
        local plab = cond(`pp', "with prices", "without prices")
        di as txt _n "Ladder, `r', `plab' (b: lnR x Renter; sd(x): rent x renter variation used)"
        forvalues s = 1/9 {
            local xs rR
            if `pp' local xs rR pO
            if `s' <= 4 {
                local xs rR xR
                if `pp' local xs rR xR pO xP
            }
            _fp hs `xs' if lsamp, h(`H') id(S`s') sec(`sc') absorb(`lfe`s'') w(w) ///
                rmean(renter == 1) rent(`r') xsd spec("`llab`s''")
            if `s' <= 4 & "`fp_ok'" == "1" {
                local ym `fp_ym'
                _lc xR, h(`H') id(S`s') sec(`sc') dep(hs) rent(`r') coef(owner) ym(`ym') ///
                    spec("owners' rent slope")
                _lc xR + rR, h(`H') id(S`s') sec(`sc') dep(hs) rent(`r') coef(renter) ym(`ym') ///
                    spec("renters' rent slope")
            }
        }
    }
}
postclose `H'

*==============================================================================
* 6. Summary
*==============================================================================
di as txt _n "{hline 78}" _n "6. Summary" _n "{hline 78}"
use "`outdir'/nc_results`tag'.dta", clear
gen double el     = b / ymean
gen double mde_el = 2.8 * se / ymean
label var el     "b / mean of the outcome (renters' mean in the ladder)"
label var mde_el "Minimum detectable elasticity: 2.8 x SE / mean (80% power, 5% two-sided)"
label var xsd    "SD of the rent regressor left after the fixed effects and other regressors"
format b se ymean %9.3f
format p ptest el mde_el xsd %6.3f
save "`outdir'/nc_results`tag'.dta", replace
export delimited using "`outdir'/nc_results`tag'.csv", replace

di as txt "Rent measure: `mainrent', mean of t-1 and t. b: per 1,000 per log point of rent."
di as txt "el = b / mean; mde_el = 2.8 x SE / mean; xsd = rent variation the regression uses."

di as txt _n "A. All new cohabitations, main fixed effects (`fevl'; division x year x age)"
list id spec b se p el mde_el xsd N G if sec == "outcome" & key, noobs abbreviate(8) separator(0)
di as txt _n "A. h_new: variants"
list id spec b se p el mde_el xsd N G if sec == "spec" & key, noobs abbreviate(8) separator(0)
di as txt _n "A. h_new by age group"
list id spec b se p el mde_el xsd N G if sec == "age" & key, noobs abbreviate(8) separator(0)
di as txt _n "A. Labor-demand and in-migration controls (rent row first)"
list id dep spec coef b se p if sec == "controls" & coef != "lnp_x", noobs abbreviate(8) ///
    sepby(dep id)
di as txt _n "A. Leads (ptest: joint p-value of rent in t+1 and t+2)"
list id dep spec coef b se p ptest if sec == "leads" & coef != "lnp_x", noobs abbreviate(8) ///
    sepby(dep id)

foreach r of local ladrents {
    foreach sc in ladder ladnp {
        quietly count if sec == "`sc'" & rent == "`r'"
        if r(N) == 0 continue
        local plab = cond("`sc'" == "ladder", "with prices", "without prices")
        di as txt _n "B. Ladder, `r', `plab'. b: renters' rent slope minus owners'; el: b / renters' mean"
        list id spec b se p el mde_el xsd N G if sec == "`sc'" & rent == "`r'" & coef == "rR", ///
            noobs abbreviate(8) separator(0)
        di as txt "   Steps 1-4, each tenure's own rent slope:"
        list id coef b se p if sec == "`sc'" & rent == "`r'" & inlist(coef, "owner", "renter"), ///
            noobs abbreviate(8) sepby(id)
    }
}

di as txt _n "How to read this"
di as txt "  A1 is the main estimate; mde_el is the smallest elasticity the design could"
di as txt "    reliably detect. A2 + A3 = A1 (same denominator and weights)."
di as txt "  A5-A7 are descriptive: couples who both moved chose rent or own at the move."
di as txt "  V3 shows what the MIGPUMA-vintage effects cost (xsd) and change; V5 what the"
di as txt "    remainders add; V6 keeps remainders without prices."
di as txt "  Controls: the rent coefficient should barely move. Leads: a small ptest"
di as txt "    means future rents predict today's move-ins (pre-trends or demand)."
di as txt "  Ladder: steps 1-2 compare renter-owner gaps across units (cross-sectional);"
di as txt "    from step 3 on, only changes within a unit count. A large move between"
di as txt "    steps 2 and 3 means permanent unit differences drive the cross-sectional"
di as txt "    estimate; step 8 is the full design, step 9 tenure_contrast.do's C1."
di as txt "  Section 2: see its notes for what each kind of mismatch means."

di as txt _n "Finished " c(current_date) " " c(current_time)
log close nc
