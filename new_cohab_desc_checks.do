*==============================================================================
* new_cohab_desc_checks.do
* Robustness checks for new_cohab_desc.do: every group of results except
* main, altrent, income and moves, which stay in new_cohab_desc.do.
*
* Run new_cohab_desc.do first. This file reads nothing from the raw extracts:
* it uses the files new_cohab_desc.do leaves in outdir, and takes the
* settings that run used (mainrent, the rent measures with data, mainonly,
* rtime, vintfe, fdmain, the main fixed effects, ctlout, agecuts) from
* ncd_cells, so both files always describe the same cells. To change any of
* those, change new_cohab_desc.do, rerun it, then rerun this file.
*   ncd_cells      unit x year x age group cells: outcomes, rents, prices,
*                  fdmain-year differences, fixed-effect groups
*   ncd_exposures  unit x year panel: rents in t-2 to t+2, the renter
*                  households behind them (large units) and idx2's sampling
*                  variance (noise rows)
*   nc_popcells    in-migration (demand rows)
*   nc_employment  Bartik shock and employment rate (demand rows; optional)
*   nc_stcells     couples who both moved from different states (vintage
*                  rows; optional)
* (the nc_ files are built by new_cohab_desc_build.do, which
* new_cohab_desc.do includes)
*
* Groups of results. Each group's name is the sec variable in ncd_checks, and
* its row ids start with the prefix shown:
*   base      Baseline: the single-rent regressions the checks vary (base)
*   coverage  Controlling for coverage in alternative rent measures: each pair
*             of measures on the cells both cover (cov)
*   growth    Rent growth: k-year differences, k in fdk (grow)
*   timing    Timing of rent: t, t-1 and leads (time)
*   spec      Specification checks of baseL1, and large units only (spec)
*   vintage   2012 geography check: outcomes with and without the 2012
*             MIGPUMA effects (vinL levels, vinF differences)
*   noise     Noise in idx2: reliability and corrected b (noise)
*   age       Results by age group (age)
*   demand    Local demand controls (dem)
* Each group's comment block in section 2 says what its id digits mean.
* The checks vary regressions on one rent regressor (rent in year t, or the
* mean of t-1 and t: rtime), counting every mover: the base rows, run here
* first (baseL1 = h_new in levels). new_cohab_desc.do's own results use rent
* in t, t-1 and t-2 along a fixed-effects ladder (main11-main35 and the
* rest of its ncd_results).
*
* Sections
*   0. Settings of the new_cohab_desc.do run; programs
*   1. Variables only the checks use: local demand controls (Bartik shock,
*      employment rate, in-migration), large units, and outcomes whose
*      definition doesn't depend on MIGPUMAs
*   2. Checks
*   3. Tables: every group's full table, with notes on reading them
*
* Writes to outdir: the log (new_cohab_desc_checks) and ncd_checks (.dta and
* .csv; every row). Names end in 0010, or 0010r with remainders.
*
* Packages: reghdfe and ftools.
*==============================================================================
clear
set more off
set linesize 200

* Where new_cohab_desc.do saved its files: keep these as they are there
local root       "C:\Users\ivang\Desktop\Paper III Rent and Cohabitation"
local outdir     "new_cohab_out"
local sfx        "0010"
local remainders 1

* Checks
local fdk        1 3                 // rent growth rows: lengths of the differences, in years
local bigmin_all 300                 // large units (spec6-spec9): renter households behind lnR_all
                                     //   (nR_all, 1-3 bedrooms) in every year; about 100 per bedroom group
local bigmin_mkt 100                 // the same for idx2 (households behind it, n2), when mainrent = idx2
local noisereps  20                  // noise rows: simulated draws of idx2's sampling noise
local display    brief               // brief: run and save every row, and show every group's
                                     //   table at the end. full: also show each regression as it runs

foreach k of local fdk {
    capture confirm integer number `k'
    if _rc {
        di as error "fdk must list positive whole numbers of years"
        exit 198
    }
    if `k' < 1 {
        di as error "fdk must list positive whole numbers of years"
        exit 198
    }
}
foreach v in noisereps bigmin_all bigmin_mkt {
    capture confirm integer number ``v''
    if _rc {
        di as error "`v' must be a positive whole number"
        exit 198
    }
    if ``v'' < 1 {
        di as error "`v' must be a positive whole number"
        exit 198
    }
}
if !inlist("`display'", "brief", "full") {
    di as error "display must be brief or full"
    exit 198
}
* sh (noisily with display = full) turns on each regression's output in
* section 2
local sh
if "`display'" == "full" local sh noisily
foreach p in reghdfe ftools {
    capture which `p'
    if _rc {
        di as error "`p' not found: ssc install `p'"
        exit 199
    }
}
cd "`root'"
local tag `sfx'
if `remainders' local tag `sfx'r
foreach f in ncd_cells ncd_exposures nc_popcells {
    capture confirm file "`outdir'/`f'`tag'.dta"
    if _rc {
        di as error "`outdir'/`f'`tag'.dta not found: run new_cohab_desc.do first"
        exit 601
    }
}

capture log close ncdc
log using "`outdir'/new_cohab_desc_checks`tag'.log", replace text name(ncdc)
di as txt "Started " c(current_date) " " c(current_time)

*------------------------------------------------------------------------------
* Settings of the new_cohab_desc.do run, stored in ncd_cells
*   mainrent  the main rent measure (lnR_all if the one set had no data)
*   rlist     rent measures with data, the main one first (the main one only
*             with mainonly = 1)
*   mainonly, rtime, vintfe, fdmain, ctlout, agecuts  as set there
*   rtlab     the rent timing in words
*   fe_main   the main fixed effects in levels
*   alo, ahi  the ages in the person pass (pages)
*------------------------------------------------------------------------------
use "`outdir'/ncd_cells`tag'.dta", clear
local mainrent : char _dta[ncd_mainrent]
if "`mainrent'" == "" {
    di as error "ncd_cells`tag'.dta doesn't hold the settings new_cohab_desc.do ran with:"
    di as error "rerun new_cohab_desc.do, then this file."
    exit 459
}
foreach s in rlist mainonly rtime rtlab vintfe fdmain fe_main ctlout agecuts alo ahi {
    local `s' : char _dta[ncd_`s']
}
local nac : word count `agecuts'
di as txt "new_cohab_desc.do ran with mainrent = `mainrent' (rent measures with data: `rlist'),"
di as txt "rtime = `rtime', vintfe = `vintfe', fdmain = `fdmain', agecuts = `agecuts', ctlout = `ctlout'."

*------------------------------------------------------------------------------
* Programs. _agegrp and _fp are the same as in new_cohab_desc.do; _post is an
* earlier version of its _post (xsd on the first regressor only); _lc is only
* here.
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

* _fp ("fit and post"): run one regression quietly, then save it with _post
* (one line printed, one row per regressor in the results file).
* Used for every row here but the noise rows (_noise).
*
*     _fp y x1 [x2 ...] [if], h(handle) id(spec0) sec(spec) absorb(<FE>) ///
*         spec("description") [w(wt) rent(lnR_all) dep(h_new) ymvar(h_new) ///
*         xsd test(vars) vce(cluster metro year)]
*
* runs, quietly,
*
*     reghdfe y x1 x2 ... [if] [aw = wt], absorb(<FE>) vce(cluster metro)
*
* (or with the vce() given). w() is the aweight (none: unweighted); the
* other options are _post's. Sets fp_ok and fp_ym in the caller and leaves
* the estimates in e().
capture program drop _fp
program define _fp
    syntax varlist(min=2 numeric) [if], H(name) ID(string) SEC(string) SPEC(string) ///
        ABSorb(string) [W(varname) TEST(varlist) RENT(string) DEP(string) YMVar(varname) ///
        VCE(string) XSD]
    gettoken y x : varlist
    local wexp
    if "`w'" != "" local wexp [aw = `w']
    if "`vce'" == "" local vce cluster metro
    capture quietly reghdfe `y' `x' `if' `wexp', absorb(`absorb') vce(`vce')
    if _rc {
        noisily di as error "  `id': reghdfe failed (rc = " _rc "): `spec'"
        c_local fp_ok 0
        exit
    }
    local opts
    foreach o in test rent dep ymvar {
        if `"``o''"' != "" local opts `opts' `o'(``o'')
    }
    _post, h(`h') id(`id') sec(`sec') spec(`"`spec'"') absorb(`absorb') `opts' `xsd'
    c_local fp_ok 1
    c_local fp_ym `fp_ym'
end

* _post: save the regression in e() to the results file, without running it
* again: print one line (b and SE on the first regressor, N, clusters) and
* save one row per regressor. The main table writes each regression out as a
* plain reghdfe command and saves it this way; _fp uses it for every other
* row. The outcome, regressors, weights and sample come from e().
*
*     reghdfe y x1 [x2 ...] [aw = wt], absorb(<FE>) vce(cluster metro)
*     _post, h(handle) id(spec0) sec(spec) spec("description") ///
*         [rent(lnR_all) dep(h_new) ymvar(h_new) xsd test(vars) absorb(<FE>)]
*
* The options:
*   h()      the results file (the postfile opened in section 2)
*   id()     row name;  sec()  which section 3 table it goes in
*   spec()   description;  rent()  rent measure (label only)
*   dep()    outcome label (default: the outcome)
*   ymvar()  variable whose mean in the sample is the outcome mean for the
*            elasticity (default: the outcome): the level, for outcomes in
*            differences
*   xsd      also save the SD of x1 left after the fixed effects and the
*            other regressors, i.e. the variation its coefficient uses
*   test()   also save the p-value of a joint test of these regressors
*   absorb() the fixed effects, for xsd (default: e(absvars), those of the
*            regression in e())
* Also saves the first and last outcome year in the sample. Sets fp_ym in
* the caller and leaves the estimates in e().
capture program drop _post
program define _post
    syntax, H(name) ID(string) SEC(string) SPEC(string) [ABSorb(string) TEST(varlist) ///
        RENT(string) DEP(string) YMVar(varname) XSD]
    local y `e(depvar)'
    local x : colnames e(b)
    local cons _cons
    local x : list x - cons
    if "`absorb'" == "" local absorb `e(absvars)'
    local wexp
    if "`e(wtype)'" != "" local wexp [`e(wtype)' `e(wexp)']
    local N  = e(N)
    local G  = e(N_clust)
    local df = e(df_r)
    tempvar s
    quietly gen byte `s' = e(sample)
    local yv `y'
    if "`ymvar'" != "" local yv `ymvar'
    quietly summarize `yv' if `s' `wexp'
    local ym = r(mean)
    quietly summarize year if `s', meanonly
    local ylo = r(min)
    local yhi = r(max)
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
    if "`dep'" == "" local dep `y'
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
        post `h' ("`id'") ("`sec'") ("`dep'") ("`rent'") ("`spec'") ("`v'") (`first') (`b') ///
            (`se') (`p') (`N') (`G') (`ym') (`pt') (`xs') (`ylo') (`yhi')
        if `first' {
            di as txt "  " %-9s "`id'" " " %-50s substr("`spec'", 1, 50) " b = " ///
                as res %9.3f `b' as txt " (" as res %8.3f `se' as txt ")  N = " ///
                as res %8.0fc `N' as txt "  G = " as res `G' _c
            if `xs' < . di as txt "  sd(x) = " as res %6.3f `xs' _c
            di ""
            local first 0
        }
    }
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
        (`p') (e(N)) (e(N_clust)) (`ym') (.) (.) (.) (.)
    di as txt "         " %-52s "`spec'" " " as res %9.3f `b' as txt " (" as res %8.3f `se' ///
        as txt ")"
end

* _noise: reliability of a rent regressor and attenuation-corrected b
* (section 2's noise rows).
*     _noise y x [if], nvar(prefix) reps(#) absorb(<FE>) w(wt) h(handle) ///
*         id(noiseL1) spec("description") [dep(h_new) ymvar(h_new)]
* x is the rent regressor; prefix1-prefix<reps> are simulated sampling noise
* in x, built the same way as x. Runs reghdfe y x (clustered by unit),
* residualizes x and each noise draw on the same fixed effects, weights and
* sample, and posts three rows: b; reliab = 1 - mean residual noise
* variance / residual variance of x; and b_corr = b / reliab, with its SE
* scaled the same way.
capture program drop _noise
program define _noise
    syntax varlist(min=2 max=2 numeric) [if], NVar(string) ABSorb(string) W(varname) ///
        H(name) ID(string) SPEC(string) [REPS(integer 20) DEP(string) YMVar(varname)]
    gettoken y x : varlist
    local x = strtrim("`x'")
    capture quietly reghdfe `y' `x' `if' [aw = `w'], absorb(`absorb') vce(cluster metro)
    if _rc {
        noisily di as error "  `id': reghdfe failed (rc = " _rc "): `spec'"
        exit
    }
    local b  = _b[`x']
    local se = _se[`x']
    local df = e(df_r)
    local N  = e(N)
    local G  = e(N_clust)
    local p  = 2 * ttail(`df', abs(`b' / `se'))
    tempvar s xr nr
    quietly gen byte `s' = e(sample)
    local yv `y'
    if "`ymvar'" != "" local yv `ymvar'
    if "`dep'" == "" local dep `y'
    quietly summarize `yv' if `s' [aw = `w']
    local ym = r(mean)
    quietly summarize year if `s', meanonly
    local ylo = r(min)
    local yhi = r(max)
    local vx = .
    capture quietly reghdfe `x' if `s' [aw = `w'], absorb(`absorb') residuals(`xr')
    if !_rc {
        quietly summarize `xr' if `s' [aw = `w']
        local vx = r(Var)
    }
    local vn  = 0
    local nok = 0
    forvalues r = 1/`reps' {
        capture drop `nr'
        capture quietly reghdfe `nvar'`r' if `s' [aw = `w'], absorb(`absorb') residuals(`nr')
        if !_rc {
            quietly summarize `nr' if `s' [aw = `w']
            local vn = `vn' + r(Var)
            local ++nok
        }
    }
    local rel = .
    if `nok' > 0 & `vx' < . local rel = 1 - (`vn' / `nok') / `vx'
    local bc = .
    local sc = .
    if `rel' < . & `rel' > 0 {
        local bc = `b' / `rel'
        local sc = `se' / `rel'
    }
    local xs = sqrt(`vx')
    post `h' ("`id'") ("noise") ("`dep'") ("idx2") ("`spec'") ("b") (1) (`b') (`se') (`p') ///
        (`N') (`G') (`ym') (.) (`xs') (`ylo') (`yhi')
    post `h' ("`id'") ("noise") ("`dep'") ("idx2") ("`spec'") ("reliab") (0) (`rel') (.) (.) ///
        (`N') (`G') (.) (.) (`xs') (`ylo') (`yhi')
    post `h' ("`id'") ("noise") ("`dep'") ("idx2") ("`spec'") ("b_corr") (0) (`bc') (`sc') ///
        (`p') (`N') (`G') (`ym') (.) (`xs') (`ylo') (`yhi')
    di as txt "  " %-9s "`id'" " " %-44s substr("`spec'", 1, 44) " b = " as res %8.3f `b' ///
        as txt "  reliability = " as res %5.3f `rel' as txt "  corrected b = " as res %8.3f ///
        `bc' as txt " (" as res %7.3f `sc' as txt ")"
end

*==============================================================================
* 1. Variables only the checks use
*    1a. Bartik shock and employment rate (year t), from nc_employment (built
*        in new_cohab_desc_build.do's person pass when every extract has
*        ind1990 and incwage)
*    1b. In-migration: share of people `alo'-`ahi' who lived in another state
*        or abroad a year ago (year t). A rough proxy for arrivals: moves
*        between states inside a metro count too.
*    1c. Large units (spec6-spec9)
*    1d. Couples who both moved from different states (nc_stcells), by age
*        group
*    Then all of them are added to the cells, with the outcomes whose
*    definition doesn't depend on MIGPUMAs (vintage rows).
*==============================================================================
di as txt _n "{hline 78}" _n "1. Variables for the checks" _n "{hline 78}"
* 1a. Bartik shock and employment rate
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

* 1b. In-migration
use "`outdir'/nc_popcells`tag'.dta", clear
collapse (sum) pop n_inmig, by(metro year)
gen double inmig = n_inmig / pop
keep metro year inmig
label var inmig "Share of `alo'-`ahi' year olds who lived in another state or abroad a year ago"
tempfile im
save `im'

* 1c. Large units (spec6-spec9): units that have the main rent measure, with
* at least bigmin renter households behind it, in every year the measure
* covers. A fixed set, so each unit is in or out for all years. With ZORI as
* the main measure, the ACS count behind lnR_all stands in for size.
local cntvar nR_all
local bigmin `bigmin_all'
if "`mainrent'" == "idx2" {
    local cntvar n2
    local bigmin `bigmin_mkt'
}
use metro year `mainrent'_l0 `cntvar' using "`outdir'/ncd_exposures`tag'.dta", clear
quietly {
    bysort year: egen byte _yr = max(`mainrent'_l0 < .)
    gen byte _ok = `mainrent'_l0 < . & `cntvar' >= `bigmin' & `cntvar' < . if _yr
    bysort metro: egen byte bigunit = min(_ok)
    replace bigunit = 0 if bigunit == .
    bysort metro: keep if _n == 1
    keep metro bigunit
}
label var bigunit "Large unit: `mainrent' present, with `cntvar' >= `bigmin', in every year"
tempfile big
save `big'

* 1d. Couples who both moved from different states or countries
capture confirm file "`outdir'/nc_stcells`tag'.dta"
local hasstc = _rc == 0
if `hasstc' {
    use "`outdir'/nc_stcells`tag'.dta", clear
    _agegrp "`agecuts'"
    keep if agegrp < .
    collapse (sum) n_bst, by(metro year agegrp)
    tempfile stc
    save `stc'
}
else di as txt "No nc_stcells (new_cohab_desc_build.do, section 1d): no hu_bst in the vintage rows."

* The cells, with all of the above
use "`outdir'/ncd_cells`tag'.dta", clear
merge m:1 metro using `big', keep(master match) nogen
if `hasemp' merge m:1 metro year using `bk', keep(master match) nogen
merge m:1 metro year using `im', keep(master match) nogen
if `hasstc' {
    merge 1:1 metro year agegrp using `stc', keep(master match) nogen
    replace n_bst = 0 if n_bst == .
}
else gen double n_bst = .
local ctlvars inmig
if `hasemp' local ctlvars bartik emprate inmig
di as txt "Local demand controls: `ctlvars'."
quietly {
    * Outcomes whose definition doesn't depend on MIGPUMAs (2012 geography
    * check), against a denominator that doesn't either: singles, people in
    * couples where one partner moved in, and people in couples who both moved,
    * from anywhere
    gen double atr_u   = n_single + n_one + n_both + n_amb
    gen double hu_all  = 1000 * (n_one + n_both + n_amb) / atr_u
    gen double hu_one  = 1000 * n_one / atr_u
    gen double hu_bany = 1000 * (n_both + n_amb) / atr_u
    gen double hu_bst  = 1000 * n_bst / atr_u
    label var atr_u   "Weighted singles, plus people in couples where one or both moved (any origin)"
    label var hu_all  "Per 1,000 (atr_u): one partner moved in, or both moved from anywhere"
    label var hu_one  "Per 1,000 (atr_u): one partner moved in"
    label var hu_bany "Per 1,000 (atr_u): both moved, from anywhere"
    label var hu_bst  "Per 1,000 (atr_u): both moved, from different states or countries"
}

* Fixed effects in levels besides fe_main, written the way reghdfe's absorb()
* reads them:
*   fe_natl  national year x age effects instead of division x year x age (spec2)
*   fe_alt   the other choice of MIGPUMA-vintage effects (spec3)
if `vintfe' {
    local fe_natl metro#agegrp#vint year#agegrp
    local fe_alt  metro#agegrp division#year#agegrp
    local alt_lab "Without"
}
else {
    local fe_natl metro#agegrp year#agegrp
    local fe_alt  metro#agegrp#vint division#year#agegrp
    local alt_lab "With"
}
* Samples of the fdmain-year differences (baseF1, baseF3 and their checks)
local dsf dh_new < . & drent < . & wd_m < .
local dsb dh_both < . & drent < . & wd_m < .
quietly xtset g_ma year

*==============================================================================
* 2. Checks: unit x year x age group cells
*==============================================================================
noisily di as txt _n "{hline 78}" _n "2. Checks" _n "{hline 78}"
if "`display'" == "brief" {
    di as txt "display = brief: every row is run and saved, but only the tables at the end"
    di as txt "are shown. display = full shows each regression as it runs."
}
* Section 2 runs inside one quietly block, so with display = brief neither
* the commands nor their output appear. Lines starting with the local sh
* (noisily with display = full) show again with display = full. Errors,
* skipped groups and the sample sizes always show.
local bigsh = .
quietly {
    * Large units (spec6-spec9)
    quietly summarize atrisk if rent < .
    local atot = r(sum)
    quietly summarize atrisk if rent < . & bigunit
    local abig = r(sum)
    tempvar tgb
    quietly egen byte `tgb' = tag(metro) if bigunit & rent < .
    quietly count if `tgb' == 1
    local nbig = r(N)
    drop `tgb'
    local bigsh = 100 * `abig' / `atot'
    noisily di as txt _n "Large units (spec6-spec9): " as res `nbig' as txt " units with `cntvar' >= `bigmin' in"
    noisily di as txt "every year of `mainrent', holding " as res %4.1f 100 * `abig' / `atot' as txt ///
        "% of the people at risk in the cells with `mainrent'"

    tempname H
    postfile `H' str12 id str12 sec str10 dep str10 rent str60 spec str14 coef byte key ///
        double(b se p) long(N G) double(ymean ptest xsd) int(ylo yhi) ///
        using "`outdir'/ncd_checks`tag'.dta", replace

    *------------------------------------------------------------------------------
    * BASELINE: base rows (sec base)
    * The regressions on one rent regressor (rent: year t or the mean of t-1
    * and t, by rtime) that the checks below vary, counting every mover.
    * (new_cohab_desc.do's own results add rent in t-1 and t-2; these are the
    * single-rent versions the checks are built around.)
    *   baseL<i>  levels, outcome i (1 h_new, 2 h_one, 3 h_both): fe_main,
    *             weights people at risk, every cell with rent
    *   baseF<i>  fdmain-year differences (i = 1, 3): division x year x age
    *             effects and the 2012 effects (gj_m), weights wd_m
    * SEs clustered by unit.
    *------------------------------------------------------------------------------
    `sh' di as txt _n "Baseline: one rent regressor (`rtlab'), every mover"
    local i 0
    foreach y in h_new h_one h_both {
        local ++i
        `sh' _fp `y' rent if rent < ., h(`H') id(baseL`i') sec(base) absorb(`fe_main') ///
            w(atrisk) rent(`mainrent') xsd spec("`y', levels")
    }
    `sh' _fp dh_new drent if `dsf', h(`H') id(baseF1) sec(base) dep(h_new) ymvar(h_new) ///
        absorb(g_dya gj_m) w(wd_m) rent(`mainrent') xsd spec("h_new, `fdmain'-year differences")
    `sh' _fp dh_both drent if `dsb', h(`H') id(baseF3) sec(base) dep(h_both) ymvar(h_both) ///
        absorb(g_dya gj_m) w(wd_m) rent(`mainrent') xsd spec("h_both, `fdmain'-year differences")

    *------------------------------------------------------------------------------
    * CONTROLLING FOR COVERAGE IN ALTERNATIVE RENT MEASURES: cov rows (sec
    * coverage)
    * The measures cover different years and units, so results with different
    * measures can differ just because their samples do. These rows run each pair of measures on the
    * cells both cover, so what is left is the difference between the measures
    * themselves. cov<a><b><m><i>: the pair of measures a < b (positions in
    * rlist), the measure used, m (a or b), and outcome i in dout. Pairs with
    * lnZ are metros in lnZ's outcome years; lnR_all with idx2 is every unit in
    * idx2's outcome years.
    *------------------------------------------------------------------------------
    local dout h_new h_one h_both
    local nr : word count `rlist'
    if `nr' < 2 noisily di as txt _n "Coverage rows skipped: they need two rent measures (mainonly = `mainonly')."
    else {
        `sh' di as txt _n "Controlling for coverage: pairs of rent measures on the cells both cover"
        forvalues a = 1/`=`nr'-1' {
            forvalues b = `=`a'+1'/`nr' {
                local ra : word `a' of `rlist'
                local rb : word `b' of `rlist'
                capture drop csample
                quietly gen byte csample = `ra'_x < . & `rb'_x < .
                quietly count if csample
                if r(N) == 0 {
                    `sh' di as txt "  `ra' and `rb': no common cells"
                    continue
                }
                `sh' di as txt _n "  `ra' and `rb' (" as res r(N) as txt " cells)"
                foreach m in `a' `b' {
                    local rm : word `m' of `rlist'
                    local i 0
                    foreach y of local dout {
                        local ++i
                        `sh' _fp `y' `rm'_x if csample, h(`H') id(cov`a'`b'`m'`i') sec(coverage) ///
                            absorb(`fe_main') w(atrisk) rent(`rm') xsd ///
                            spec("Cells with `ra' and `rb', levels: `y'")
                    }
                }
            }
        }
        capture drop csample
    }

    *------------------------------------------------------------------------------
    * RENT GROWTH: grow rows (sec growth)
    * k-year differences for every rent measure and every k in fdk, as in
    * baseF1 and baseF3: does faster rent growth go with faster growth
    * in move-ins, or do the levels only reflect slow trends? grow<j><k><i>: measure j,
    * length k, outcome i in dout; a t at the end adds unit x age effects
    * (trends). The elasticity divides b by the mean level of the outcome.
    *------------------------------------------------------------------------------
    `sh' di as txt _n "Rent growth: k-year differences (outcomes: `dout'; lengths: `fdk')"
    foreach k of local fdk {
        foreach v in span_k gj_k wd_k {
            capture drop `v'
        }
        quietly gen byte span_k = `vintfe' & year >= 2012 & year - `k' < 2012
        quietly egen long gj_k = group(g_ma) if span_k
        quietly replace gj_k = 0 if gj_k == .
        quietly gen double wd_k = 1 / (1 / atrisk + 1 / L`k'.atrisk)
        foreach y of local dout {
            capture drop d_`y'
            quietly gen double d_`y' = `y' - L`k'.`y'
        }
        local j 0
        foreach r of local rlist {
            local ++j
            capture drop dR
            quietly gen double dR = `r'_x - L`k'.`r'_x
            `sh' di as txt _n "  `r', `k'-year differences"
            local i 0
            foreach y of local dout {
                local ++i
                local sf d_`y' < . & dR < . & wd_k < .
                `sh' _fp d_`y' dR if `sf', h(`H') id(grow`j'`k'`i') sec(growth) dep(`y') ymvar(`y') ///
                    absorb(g_dya gj_k) w(wd_k) rent(`r') xsd spec("`k'-year differences: `y'")
                `sh' _fp d_`y' dR if `sf', h(`H') id(grow`j'`k'`i't) sec(growth) dep(`y') ymvar(`y') ///
                    absorb(g_dya gj_k g_ma) w(wd_k) rent(`r') xsd ///
                    spec("`k'-year differences: `y', + unit x age trends")
            }
        }
    }
    foreach v in span_k gj_k wd_k dR {
        capture drop `v'
    }
    foreach y of local dout {
        capture drop d_`y'
    }

    *------------------------------------------------------------------------------
    * TIMING OF RENT: time rows (sec timing; main rent measure, levels,
    * fe_main). Move-ins are measured over the past 12 months, so which year's
    * rent lines up with them? One sample: cells with rent in t-1, t, t+1 and
    * t+2.
    *   time0  the main timing (rtime), as baseL1, on this sample
    *   time1  rent in t only;  time2  rent in t-1 only
    *   time3  t and t-1 together, and the sum of their coefficients
    *   time4  + rent in t+1 and t+2 (ptest: joint p-value of the two leads).
    *          Future rents shouldn't predict this year's move-ins; if they do,
    *          the pattern looks more like a lasting local boom.
    *------------------------------------------------------------------------------
    local r `mainrent'
    gen byte tsample = `r'_l0 < . & `r'_l1 < . & `r'_f1 < . & `r'_f2 < .
    `sh' di as txt _n "Timing of rent (`r')"
    foreach y of local ctlout {
        `sh' _fp `y' `r'_x if tsample, h(`H') id(time0) sec(timing) absorb(`fe_main') w(atrisk) ///
            rent(`r') spec("`y': timing sample, `rtlab'")
        `sh' _fp `y' `r'_l0 if tsample, h(`H') id(time1) sec(timing) absorb(`fe_main') w(atrisk) ///
            rent(`r') spec("`y': rent in t only")
        `sh' _fp `y' `r'_l1 if tsample, h(`H') id(time2) sec(timing) absorb(`fe_main') w(atrisk) ///
            rent(`r') spec("`y': rent in t-1 only")
        `sh' _fp `y' `r'_l0 `r'_l1 if tsample, h(`H') id(time3) sec(timing) absorb(`fe_main') ///
            w(atrisk) rent(`r') spec("`y': rent in t and t-1 together")
        if "`fp_ok'" == "1" {
            `sh' _lc `r'_l0 + `r'_l1, h(`H') id(time3) sec(timing) dep(`y') rent(`r') coef(sum) ///
                ym(`fp_ym') spec("`y': sum of the t and t-1 coefficients")
        }
        `sh' _fp `y' `r'_l0 `r'_l1 `r'_f1 `r'_f2 if tsample, h(`H') id(time4) sec(timing) ///
            absorb(`fe_main') w(atrisk) rent(`r') test(`r'_f1 `r'_f2) ///
            spec("`y': + rent in t+1 and t+2")
    }

    *------------------------------------------------------------------------------
    * SPECIFICATION CHECKS: spec rows (sec spec)
    * baseL1 (h_new, main rent measure, levels) with one modelling choice changed
    * at a time, to show how much the estimate depends on each:
    *   spec0  cells with prices, no price control (spec1's cells)
    *   spec1  + price control (new_cohab.do's A1 specification)
    *   spec2  national year x age effects instead of division x year x age
    *   spec3  the other choice of MIGPUMA-vintage effects
    *   spec4  unweighted
    *   spec5  metros only
    * Large units only (bigunit, built in section 1c): a fixed set of units that
    * have the main rent measure, with at least bigmin renter households behind
    * it, in every year, so each unit is in or out for all years. Their rent
    * measure is less noisy, so if b is much larger here, noise is pulling the
    * main estimates toward zero, or large metros respond more (the noise rows
    * below separate the two for idx2). Compare with baseL1, baseL3, baseF1, baseF3:
    *   spec6  h_new, levels             spec7  h_both, levels
    *   spec8  h_new, fdmain-year diffs  spec9  h_both, fdmain-year diffs
    *------------------------------------------------------------------------------
    gen byte psample = rent < . & price < .
    `sh' di as txt _n "Specification checks of baseL1"
    `sh' _fp h_new rent if psample, h(`H') id(spec0) sec(spec) absorb(`fe_main') w(atrisk) ///
        rent(`mainrent') xsd spec("Cells with prices, no price control (spec1's cells)")
    `sh' _fp h_new rent price if psample, h(`H') id(spec1) sec(spec) absorb(`fe_main') w(atrisk) ///
        rent(`mainrent') xsd spec("+ price control (A1's specification)")
    `sh' _fp h_new rent if rent < ., h(`H') id(spec2) sec(spec) absorb(`fe_natl') w(atrisk) ///
        rent(`mainrent') xsd spec("National year x age FE instead of division")
    `sh' _fp h_new rent if rent < ., h(`H') id(spec3) sec(spec) absorb(`fe_alt') w(atrisk) ///
        rent(`mainrent') xsd spec("`alt_lab' MIGPUMA-vintage FE")
    `sh' _fp h_new rent if rent < ., h(`H') id(spec4) sec(spec) absorb(`fe_main') ///
        rent(`mainrent') xsd spec("Unweighted")
    `sh' _fp h_new rent if rent < . & !rem, h(`H') id(spec5) sec(spec) absorb(`fe_main') w(atrisk) ///
        rent(`mainrent') xsd spec("Metros only (no state remainders)")
    `sh' di as txt _n "Large units only (`cntvar' >= `bigmin' in every year)"
    `sh' _fp h_new rent if rent < . & bigunit, h(`H') id(spec6) sec(spec) absorb(`fe_main') ///
        w(atrisk) rent(`mainrent') xsd spec("Large units: h_new, levels (baseL1)")
    `sh' _fp h_both rent if rent < . & bigunit, h(`H') id(spec7) sec(spec) absorb(`fe_main') ///
        w(atrisk) rent(`mainrent') xsd spec("Large units: h_both, levels (baseL3)")
    `sh' _fp dh_new drent if `dsf' & bigunit, h(`H') id(spec8) sec(spec) dep(h_new) ymvar(h_new) ///
        absorb(g_dya gj_m) w(wd_m) rent(`mainrent') xsd ///
        spec("Large units: h_new, `fdmain'-year differences (baseF1)")
    `sh' _fp dh_both drent if `dsb' & bigunit, h(`H') id(spec9) sec(spec) dep(h_both) ///
        ymvar(h_both) absorb(g_dya gj_m) w(wd_m) rent(`mainrent') xsd ///
        spec("Large units: h_both, `fdmain'-year differences (baseF3)")

    *------------------------------------------------------------------------------
    * 2012 GEOGRAPHY CHECK: vin rows (sec vintage)
    * In 2012 the ACS moved to 2010-based MIGPUMAs. Couples who both moved
    * count as new (h_both) only if they came from different places; from the
    * same MIGPUMA they are left out as an existing couple relocating. Redrawing
    * the MIGPUMAs moves couples across that line, so h_both and h_new can jump
    * in 2012, by different amounts in different units. The vintage effects
    * absorb those jumps, but also each unit's change in rent from before 2012
    * to after. These rows run each outcome with and without them: outcomes
    * whose definition depends on MIGPUMAs (1-2) and outcomes whose definition
    * doesn't (3-6, per 1,000 of atr_u, a denominator that doesn't either).
    *   1 h_new    all new cohabitations
    *   2 h_both   both moved, from different places
    *   3 hu_all   one partner moved in, or both moved from anywhere (the
    *              counterpart of h_new; includes existing couples relocating)
    *   4 hu_one   one partner moved in
    *   5 hu_bany  both moved, from anywhere (the counterpart of h_both;
    *              includes existing couples relocating)
    *   6 hu_bst   both moved, from different states or countries (nc_stcells,
    *              new_cohab_desc_build.do's section 1d)
    * vinL<i>w, vinL<i>o: levels with and without unit x age x vintage effects
    * vinF<i>w, vinF<i>o: fdmain-year differences with and without unit x age
    *                     effects for differences spanning 2012
    * Weights: atrisk for 1-2, atr_u for 3-6 (and their difference weights).
    * If 3-6 barely move without the 2012 effects while 1-2 jump, the jump is
    * the 2012 reclassification, and the effects should stay. If 3-6 jump too,
    * the effects remove real variation.
    *------------------------------------------------------------------------------
    local fe_w metro#agegrp#vint division#year#agegrp
    local fe_o metro#agegrp division#year#agegrp
    foreach v in span_w gj_w wd_u dv {
        capture drop `v'
    }
    gen byte span_w = year >= 2012 & year - `fdmain' < 2012
    egen long gj_w = group(g_ma) if span_w
    replace gj_w = 0 if gj_w == .
    gen double wd_u = 1 / (1 / atr_u + 1 / L`fdmain'.atr_u)
    local vouts h_new h_both hu_all hu_one hu_bany hu_bst
    `sh' di as txt _n "2012 geography check: each outcome with (w) and without (o) the 2012 effects"
    local i 0
    foreach y of local vouts {
        local ++i
        count if `y' < . & rent < .
        if r(N) == 0 {
            noisily di as txt "  `y' has no data: vin rows `i' skipped (hu_bst needs nc_stcells)."
            continue
        }
        local wt  atrisk
        local wdv wd_m
        if substr("`y'", 1, 3) == "hu_" {
            local wt  atr_u
            local wdv wd_u
        }
        capture drop dv
        gen double dv = `y' - L`fdmain'.`y'
        local sl `y' < . & rent < .
        local sf dv < . & drent < . & `wdv' < .
        `sh' _fp `y' rent if `sl', h(`H') id(vinL`i'w) sec(vintage) absorb(`fe_w') w(`wt') ///
            rent(`mainrent') xsd spec("`y', levels, with 2012 effects")
        `sh' _fp `y' rent if `sl', h(`H') id(vinL`i'o) sec(vintage) absorb(`fe_o') w(`wt') ///
            rent(`mainrent') xsd spec("`y', levels, without 2012 effects")
        `sh' _fp dv drent if `sf', h(`H') id(vinF`i'w) sec(vintage) dep(`y') ymvar(`y') ///
            absorb(g_dya gj_w) w(`wdv') rent(`mainrent') xsd ///
            spec("`y', `fdmain'-year differences, with 2012 effects")
        `sh' _fp dv drent if `sf', h(`H') id(vinF`i'o) sec(vintage) dep(`y') ymvar(`y') ///
            absorb(g_dya) w(`wdv') rent(`mainrent') xsd ///
            spec("`y', `fdmain'-year differences, without 2012 effects")
    }
    drop span_w gj_w wd_u dv

    *------------------------------------------------------------------------------
    * NOISE IN idx2: noise rows (sec noise)
    * How much of the rent variation each regression uses is ACS sampling noise,
    * and how much that pulls b toward zero. idx2 is the only measure with a
    * stored sampling variance (v2, the variance of each unit-year's index), so
    * these rows use idx2, on all the cells it covers (as the grow rows).
    * The noise is simulated: noisereps draws of independent normal errors with
    * variance v2 for every unit-year, timed like idx2_x (year t, or averaged
    * over t-1 and t with rtime = avg),
    * differenced like the grow rows, and residualized on the same fixed
    * effects, weights and sample as the regression. Then
    *   reliability = 1 - (residual noise variance) / (residual variance of idx2)
    * is the share of the rent variation the regression uses that is signal,
    * and b / reliability is b corrected for the attenuation (its SE scaled the
    * same way, ignoring uncertainty in the reliability). Only sampling noise is
    * counted, so if there is other measurement error, the corrected b still
    * understates.
    * Rows (outcome i: 1 h_new, 3 h_both, numbered as in the grow rows):
    *   noiseL<i>   levels on idx2 alone, fe_main (as baseL<i> with
    *               mainrent = idx2)
    *   noiseF<i>   fdmain-year differences (as grow<j><fdmain><i>)
    *   noiseF<i>t  fdmain-year differences, + unit x age trends
    * Each id has three rows: coef b (as estimated), reliab, and b_corr.
    *------------------------------------------------------------------------------
    local pidx : list posof "idx2" in rlist
    if `pidx' == 0 noisily di as txt _n "Noise rows skipped: they need idx2."
    else {
        `sh' di as txt _n "Noise in idx2: reliability and attenuation-corrected b (`noisereps' draws)"
        * Simulated noise in idx2_x for every unit-year
        preserve
            use metro year v2 using "`outdir'/ncd_exposures`tag'.dta", clear
            quietly xtset metro year
            set seed 20261125
            forvalues r = 1/`noisereps' {
                quietly gen double _e = rnormal() * sqrt(v2) if v2 < .
                if "`rtime'" == "avg" quietly gen double ns`r' = (_e + L._e) / 2
                else quietly gen double ns`r' = _e
                drop _e
            }
            keep metro year ns*
            tempfile nsim
            quietly save `nsim'
        restore
        quietly merge m:1 metro year using `nsim', keep(master match) nogen
        quietly xtset g_ma year

        * Levels
        `sh' _noise h_new idx2_x if idx2_x < ., nvar(ns) reps(`noisereps') absorb(`fe_main') ///
            w(atrisk) h(`H') id(noiseL1) spec("Levels: h_new on idx2 alone")
        `sh' _noise h_both idx2_x if idx2_x < ., nvar(ns) reps(`noisereps') absorb(`fe_main') ///
            w(atrisk) h(`H') id(noiseL3) spec("Levels: h_both on idx2 alone")

        * fdmain-year differences
        foreach v in span_k gj_k wd_k dR d_h_new d_h_both {
            capture drop `v'
        }
        quietly gen byte span_k = `vintfe' & year >= 2012 & year - `fdmain' < 2012
        quietly egen long gj_k = group(g_ma) if span_k
        quietly replace gj_k = 0 if gj_k == .
        quietly gen double wd_k = 1 / (1 / atrisk + 1 / L`fdmain'.atrisk)
        quietly gen double dR = idx2_x - L`fdmain'.idx2_x
        forvalues r = 1/`noisereps' {
            quietly gen double dns`r' = ns`r' - L`fdmain'.ns`r'
        }
        foreach y in h_new h_both {
            quietly gen double d_`y' = `y' - L`fdmain'.`y'
            local i = cond("`y'" == "h_new", 1, 3)
            local sf d_`y' < . & dR < . & wd_k < .
            `sh' _noise d_`y' dR if `sf', nvar(dns) reps(`noisereps') absorb(g_dya gj_k) w(wd_k) ///
                h(`H') id(noiseF`i') dep(`y') ymvar(`y') ///
                spec("`fdmain'-year differences: `y' (grow`pidx'`fdmain'`i')")
            `sh' _noise d_`y' dR if `sf', nvar(dns) reps(`noisereps') absorb(g_dya gj_k g_ma) ///
                w(wd_k) h(`H') id(noiseF`i't) dep(`y') ymvar(`y') ///
                spec("`fdmain'-year differences: `y', + trends (grow`pidx'`fdmain'`i't)")
        }
        drop ns* dns* span_k gj_k wd_k dR d_h_new d_h_both
    }

    *------------------------------------------------------------------------------
    * RESULTS BY AGE GROUP: age rows (sec age)
    * baseL1 within each age group: the association could differ by life stage.
    *------------------------------------------------------------------------------
    `sh' di as txt _n "Results by age group (baseL1 within each age group)"
    local nag = `nac' - 1
    forvalues i = 1/`nag' {
        local lo : word `i' of `agecuts'
        local hi : word `=`i'+1' of `agecuts'
        local hi = `hi' - 1
        `sh' _fp h_new rent if rent < . & agegrp == `lo', h(`H') id(age`lo') sec(age) absorb(`fe_main') ///
            w(atrisk) rent(`mainrent') xsd spec("Ages `lo'-`hi'")
    }

    *------------------------------------------------------------------------------
    * LOCAL DEMAND CONTROLS: dem rows (sec demand)
    * Labor demand and in-migration (year t) added to baseL1 and baseL3, one at a
    * time and together. Robustness only: a smaller b with the controls means
    * part of the rent association moves with booming local economies or
    * inflows of people, which describes high-rent years rather than biasing
    * anything here. All dem rows use one sample (ctlsample).
    *   dem0  control sample, no controls; dem1, dem2, ... one control each;
    *   the last row all of them
    *------------------------------------------------------------------------------
    gen byte ctlsample = rent < .
    foreach c of local ctlvars {
        quietly replace ctlsample = 0 if `c' == .
    }
    `sh' di as txt _n "Local demand controls (`ctlvars')"
    foreach y of local ctlout {
        `sh' _fp `y' rent if ctlsample, h(`H') id(dem0) sec(demand) absorb(`fe_main') w(atrisk) ///
            rent(`mainrent') spec("`y': control sample, no controls")
        local kk 1
        foreach c of local ctlvars {
            `sh' _fp `y' rent `c' if ctlsample, h(`H') id(dem`kk') sec(demand) absorb(`fe_main') ///
                w(atrisk) rent(`mainrent') spec("`y': + `c'")
            local ++kk
        }
        `sh' _fp `y' rent `ctlvars' if ctlsample, h(`H') id(dem`kk') sec(demand) absorb(`fe_main') ///
            w(atrisk) rent(`mainrent') spec("`y': + `ctlvars'")
    }
    postclose `H'
}   // end of section 2's quietly block

*==============================================================================
* 3. Tables
*    Every group's full table, the baseline first, and notes on reading
*    them. Every row is in ncd_checks. Runs inside one quietly block: noi
*    marks what is shown.
*==============================================================================
noisily di as txt _n "{hline 78}" _n "3. Tables" _n "{hline 78}"
local others : list rlist - mainrent
if "`others'" == "" local others "none"
if `mainonly' local others "none (mainonly = 1)"
quietly {
    use "`outdir'/ncd_checks`tag'.dta", clear
    gen double el     = b / ymean
    gen double mde_el = 2.8 * se / ymean
    label var el     "b / mean of the outcome level (an elasticity)"
    label var mde_el "Minimum detectable elasticity: 2.8 x SE / mean (80% power, 5% two-sided)"
    label var xsd    "SD of the rent regressor left after the fixed effects and other regressors"
    label var ylo    "First outcome year in the sample"
    label var yhi    "Last outcome year in the sample"
    label var sec    "Group: base coverage growth timing spec vintage noise age demand"
    format b se ymean %9.3f
    format p ptest el mde_el xsd %6.3f
    save "`outdir'/ncd_checks`tag'.dta", replace
    export delimited using "`outdir'/ncd_checks`tag'.csv", replace
    local nrows = _N

    noi di as txt _n "new_cohab_desc_checks.do, " c(current_date) " " c(current_time)
    noi di as txt "Main rent measure: `mainrent', `rtlab' (rtime = `rtime'). Other rent measures:"
    noi di as txt "`others'. All " as res `nrows' as txt " rows are in `outdir'/ncd_checks`tag'.csv (and .dta)."
    noi di as txt _n "Full tables. el = b / mean of the outcome level; mde_el = 2.8 x SE / mean;"
    noi di as txt "xsd = rent variation the regression uses; ylo-yhi = outcome years."

    noi di as txt _n "Baseline: the regressions on one rent regressor (`rtlab') that the checks vary,"
    noi di as txt "counting every mover. baseL<i>: levels; baseF<i>: `fdmain'-year differences (i: 1 h_new,"
    noi di as txt "2 h_one, 3 h_both)"
    noi list id spec b se p el mde_el xsd N G ylo yhi if sec == "base" & key, noobs ///
        abbreviate(8) separator(0)

    count if sec == "coverage"
    if r(N) > 0 {
        noi di as txt _n "Controlling for coverage in alternative rent measures: each pair of measures"
        noi di as txt "on the cells both cover (cov<pair><measure used><outcome>)"
        gen str5 pr = substr(id, 1, 5)
        noi list id rent spec b se p el mde_el xsd N G ylo yhi if sec == "coverage" & key, noobs ///
            abbreviate(8) sepby(pr)
        drop pr
    }
    else noi di as txt _n "Controlling for coverage: no rows (they need two rent measures)."

    noi di as txt _n "Rent growth: grow<measure><years><outcome>; t = + unit x age trends"
    noi list id rent spec b se p el mde_el xsd N G ylo yhi if sec == "growth" & key, noobs ///
        abbreviate(8) sepby(rent)

    noi di as txt _n "Timing of rent (`mainrent'; ptest in time4: joint p-value of the leads)"
    noi list id dep spec coef b se p ptest N if sec == "timing", noobs abbreviate(8) ///
        sepby(dep id)

    noi di as txt _n "Specification checks of baseL1 (spec1 also shows the price coefficient)."
    noi di as txt "spec6-spec9: large units only, to compare with baseL1, baseL3, baseF1, baseF3"
    noi di as txt "(" as res `nbig' as txt " units with `cntvar' >= `bigmin' in every year, holding " ///
        as res %4.1f `bigsh' as txt "% of the people at risk)"
    noi list id spec coef b se p el mde_el xsd N G if sec == "spec", noobs abbreviate(8) ///
        sepby(id)

    count if sec == "vintage"
    if r(N) > 0 {
        noi di as txt _n "2012 geography check: b with (w) and without (o) the 2012 MIGPUMA effects"
        noi di as txt "(main rent measure: `mainrent'). Rows 1-2 depend on MIGPUMAs; rows 3-6 don't."
        noi di as txt "diff = b without minus b with. vinL: levels; vinF: `fdmain'-year changes."
        preserve
            keep if sec == "vintage" & key
            gen str1 form = substr(id, 4, 1)
            gen str1 fe   = substr(id, -1, 1)
            gen byte row  = real(substr(id, 5, 1))
            keep row form fe dep b se
            reshape wide b se, i(row form) j(fe) string
            gen double diff = bo - bw
            gen str44 outcome = ""
            replace outcome = "1 All new cohabitations"                 if row == 1
            replace outcome = "2 Both moved, from different places"      if row == 2
            replace outcome = "3 One moved in, or both moved (any)"      if row == 3
            replace outcome = "4 One partner moved in"                   if row == 4
            replace outcome = "5 Both moved, from anywhere"              if row == 5
            replace outcome = "6 Both moved, from different states"      if row == 6
            gen str14 change = cond(form == "L", "levels", "`fdmain'-yr changes")
            rename (bw sew bo seo) (b_with se_with b_without se_without)
            gsort -form row
            format b_with se_with b_without se_without diff %8.2f
            noi list change outcome b_with se_with b_without se_without diff, noobs ///
                abbreviate(10) sepby(change)
        restore
    }

    count if sec == "noise"
    if r(N) > 0 {
        noi di as txt _n "Noise in idx2: b as estimated, the reliability of the rent variation it uses"
        noi di as txt "(1 - the share that is sampling noise), and b / reliability. xsd: SD of the"
        noi di as txt "rent variation used. Only sampling noise is counted, so b_corr may still understate."
        noi list id dep spec coef b se p xsd N if sec == "noise", noobs abbreviate(8) sepby(id)
    }

    noi di as txt _n "Results by age group (baseL1 within each age group)"
    noi list id spec b se p el mde_el xsd N G if sec == "age" & key, noobs abbreviate(8) ///
        separator(0)

    noi di as txt _n "Local demand controls (robustness only)"
    noi list id dep spec coef b se p N if sec == "demand", noobs abbreviate(8) sepby(dep id)

    *--------------------------------------------------------------------------
    * How to read the tables
    *--------------------------------------------------------------------------
    noi di as txt _n "How to read the tables"
    noi di as txt "  Nothing here is an effect of rent: rent and move-ins can both follow local"
    noi di as txt "    booms. Compare each row with the baseline row it varies (baseL1 unless"
    noi di as txt "    stated; the base rows are listed first)."
    local nrs : word count `rlist'
    if `nrs' > 1 {
        noi di as txt "  Controlling for coverage: the same comparison on the cells both measures"
        noi di as txt "    cover. An idx2 slope well above lnR_all's or lnZ's there would suggest"
        noi di as txt "    that idx2's recent-mover sample, not rents, drives part of its slope."
        noi di as txt "    lnR_all lags market rents, so a smaller lnR_all slope says less."
    }
    noi di as txt "  Rent growth: close to the levels means the association isn't just slow"
    noi di as txt "    co-trends. 1-year differences of the ACS indexes are attenuated by"
    noi di as txt "    sampling noise; read the longer differences (and lnZ, if run)."
    noi di as txt "  Timing of rent: time1 vs time2 shows whether move-ins line up with this"
    noi di as txt "    year's or last year's rent. Leads that predict move-ins (time4, small"
    noi di as txt "    ptest) point to lasting local booms more than a response to rent."
    noi di as txt "  Specification checks: spec1 vs spec0 is what the price control does on the"
    noi di as txt "    same cells; a large swing in any row needs that choice defended."
    noi di as txt "  Large units (spec6-spec9): if b is much larger than in the base rows, noise in"
    noi di as txt "    the rent measure is pulling the main estimates toward zero, or large metros"
    noi di as txt "    respond more."
    noi di as txt "  2012 geography check: if rows 3-6 barely move without the 2012 effects while"
    noi di as txt "    rows 1-2 jump, the jump is the 2012 MIGPUMA reclassification and the effects"
    noi di as txt "    should stay. If rows 3-6 jump too, the effects remove real variation in rent"
    noi di as txt "    from before 2012 to after. Rows 3 and 5 include existing couples who"
    noi di as txt "    relocated together, so their elasticities are diluted; compare b with b"
    noi di as txt "    within a row, not across rows."
    noi di as txt "  Noise in idx2: a reliability near 1 means little attenuation, and b_corr is"
    noi di as txt "    b without it."
    noi di as txt "  Results by age group: whether the association differs by life stage."
    noi di as txt "  Local demand controls: if b falls, part of the rent association moves with"
    noi di as txt "    observed demand. For this question that describes what high-rent years"
    noi di as txt "    are like."
    noi di as txt "  Any row can be rerun by hand with its reghdfe line (see _fp in the Programs"
    noi di as txt "    section) on ncd_cells`tag'.dta, after section 1 of this file."
    noi di as txt _n "Finished " c(current_date) " " c(current_time)
}
log close ncdc
