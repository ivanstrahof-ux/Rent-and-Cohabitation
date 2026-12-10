*==============================================================================
* new_cohab_marriage.do
* Do the extra move-ins of high-rent years turn into extra marriages?
* ACS 2006-2019 (marriage outcomes from 2008). Same units, cells, rent measure,
* rent regressors (log rent in t, t-1 and t-2) and fixed effects (rung 5 of the
* ladder) as new_cohab_desc.do's main results; run that file first.
*
* Background. In new_cohab_desc.do, more couples move in together in a unit's
* high-rent years, relative to the rest of its division, and the association
* sits in couples who both moved, from different places (elasticity about
* 0.75). This file asks what becomes of those extra couples. Every estimate is
* still a conditional association, not an effect of rent.
*
* The ACS doesn't re-interview anyone, so couples are followed as synthetic
* cohorts, through three questions: where each partner lived a year ago
* (MIGRATE1), when the householder moved into the home (MOVEDIN: 12 months or
* less, 13-23 months, 2-4 years, ...) and whether each person married in the
* past 12 months (MARRINYR, asked from 2008).
*
* Rows. All outcomes are per 1,000 people aged 18-44 in the unit x year x age
* group cell, weighted by those people; c is the year the couples moved in.
*
*   U  The same year. Couples who began living together in the past year are
*      either unmarried (new cohabitations) or married within the year
*      (newlyweds who weren't living together a year ago). If the extra
*      cohabiting couples of high-rent years would otherwise have married and
*      moved in together, the second flow falls by about as much as the first
*      rises: rent would change the order of moving in and marrying, not the
*      number of couples.
*
*   T  One year later, in the same homes. A couple who set up a home together
*      in year c (both moved in the 12 months before the interview) shows up in
*      year c+1 as a couple whose householder moved in 13-23 months earlier
*      (MOVEDIN = 2) and who both lived in the home a year earlier. In c+1
*      such a couple has married in the past 12 months, still cohabits, or was
*      already married when it moved in. If the extra couples of a high-rent
*      year c marry like the others, the cohort's c+1 marriages rise by the
*      extra couples times the cohort's marriage rate.
*      T1r and T3r: T1 and T3 in rented homes only. x: new couples who both
*      moved, from different places, into a rented home; y: the c+1 counts in
*      rented homes set up 13-23 months before. Rent adds new couples only in
*      rented homes (new_cohab_desc.do's alt1r and alt1o rows), so this drops
*      the owned homes, which add noise and rent's association with owners'
*      marriages but no extra couples. Benchmarks from renter counts (qbar_r,
*      rbar_r). The tenure is the move-in home's in both years, since the c+1
*      counts are of the same homes. The N rows stay all-tenure: whether
*      newlyweds rent or own after moving again depends on marrying.
*
*   M  Up to three years later. Newlyweds who both lived in their home a year
*      before marrying (they lived together before marrying, in the same home)
*      in c+1, c+2 and c+3, and summed; couples still cohabiting in a home they
*      both lived in a year before; and all newlyweds from c to c+3.
*
*   N  All newlyweds one year later, wherever they live. Newlyweds in c+1 per
*      new cohabitation in c, with no same-home condition, so an extra couple
*      who married after moving again (within the unit) still counts, and no
*      need to tell new couples from couples who relocated together. The cost:
*      y now holds every marriage in c+1, not just the cohort's, so it is
*      noisier, and rent in c must reach c+1 marriages only through the new
*      couples of c. Checks on that: rent in c+1 held fixed; the same people
*      one year older in c+1; a placebo with newlyweds in c-1, which the new
*      couples of c can't produce; and c+1 less c-1. Benchmarks: the slope of
*      c+1 newlyweds on new cohabitations that rent in c doesn't predict, by
*      OLS (biased toward 0 by sampling error in the cells' counts) and with
*      one half of the households' count instrumented by the other half's.
*
*   D  Couples by how long they have lived in their home (section 4b). In
*      c+1, among householder couples who both lived in the home a year
*      before and were unmarried then: new renters (home set up 13-23 months
*      before) and established renters and owners (home set up 2+ years
*      before). y is each group's marriage rate in c+1. Rent in c can't change
*      who entered the established groups, so their slopes measure rent's
*      association with marriage apart from the extra couples; new renters'
*      slope adds the extra couples. new - established = s x (q1 - q0) + the
*      difference in rent's direct effects, s being the share of the new
*      cohort rent adds per log point. D1: each group's slope on market rent
*      and the differences. D1s: D1 as a subtraction. If rent's direct effect
*      is the same for new and established couples, subtracting the
*      established group's slope from new renters' leaves s x (q1 - q0), so
*          q1 = q0 + (new - established) / s,
*      the extra couples' marriage rate in c+1, with a Fieller 95% set that
*      counts the error in s, and the p-value of q1 = 0 (they never marry).
*      s is from renters, as q0 is: the slope of new couples who both moved
*      into a rented home over every cohabiting couple who both moved into
*      one.
*
* Rent, as in new_cohab_desc.do's main results: log rent in c, c-1 and c-2
* (rent_t, rent_t1, rent_t2), with unit x age and division x year x age fixed
* effects (its rung 5, no MIGPUMA vintage effects). Every slope here is the
* one on rent in c, with rent in c-1 and c-2 held fixed: the coefficient the
* main results' key rows (main15-main35, rent_t) report.
*
* Translation ratio (theta). Each row regresses a follow-up outcome y on rent
* in c, c-1 and c-2 and, on the same cells, the extra couples x (the first
* stage, e.g. new couples who both moved in c) on the same rents. theta =
* slope of y on rent in c / slope of x on rent in c: extra marriages (or
* couples still together) per extra new couple. It is the IV estimate with
* rent in c as the one excluded instrument and rent in c-1 and c-2 as
* controls in both regressions. Its 95% set is Fieller's, which with one
* instrument is the Anderson-Rubin set: valid however weak the first stage,
* and unbounded when the first stage isn't significant. The p-value of theta
* = 0 is the p-value of y's slope.
*
* Benchmarks (bench). T and M rows compare theta with the average couple. From
* pooled counts on T1's cells, among cohabiting couples who set up a home
* together in c (any origin): qbar = married in c+1, cbar = still cohabiting
* there in c+1, rbar = qbar + cbar (still together in that home). M2-M4 and M8
* use qbar per year as a rough reference. N1-N3 and N5 use qbar too, as a
* lower bound: qbar counts only marriages in the same home, N's y every
* marriage. U rows: theta = -1 (U1, U2) or 0 (U3, U4) is full substitution;
* 0 (U1, U2) or 1 (U3, U4) is none. For each row,
* expect = bench x slope of x is the y slope the benchmark implies, and
* texp = expect / SE says how many standard errors that would be. A texp well
* below 2 means the row can't tell the benchmark from zero.
*
* Inputs, in outdir, from new_cohab_desc.do (same sfx and remainders):
* nc_metros, nc_metro_division, nc_hhmovedin, nc_hhinfo (householders' tenure,
* for the D rows), nc_popcells, ncd_exposures, and ncd_cells (only for the
* rent measure that run used, with mainrent = "").
* The person pass needs MARRINYR. If the person extracts don't have it, revise
* them on IPUMS USA to add it, or make one small extract instead: the ACS
* 2008-2019 1-year samples, variable MARRINYR (IPUMS adds YEAR, SERIAL and
* PERNUM itself), optionally only cases aged 18-44, in Stata format. Put it in
* root and name it in msupp.
*
* Output, in outdir: new_cohab_marriage<tag>.log; ncm_pcells (person pass, by
* unit x year x single year of age); ncm_cells (unit x year x age group, with
* every variable used, so any row can be rerun by hand); ncm_results (.dta and
* .csv): for each row id, its first stage (coef fs), the follow-up slope (rf)
* and theta (N0, an OLS benchmark: coef ols); ncm_dresults (.dta and .csv):
* the D rows, one row per slope, difference or implied rate (lo and hi: the
* Fieller 95% set of D1s's implied rates; settype as in ncm_results).
*
* ncm_pcells built before the N or D rows lacks counts this version needs
* (the half-sample counts, the established and leakage counts); the file then
* redoes the person pass by itself.
*
* Packages: reghdfe and ftools.
*==============================================================================
clear
set more off
set linesize 200

* Settings
local root       "C:\Users\ivang\Desktop\Paper III Rent and Cohabitation"
local outdir     "new_cohab_out"     // new_cohab_desc.do's folder: its nc_* and ncd_* files are
                                     //   read here; this file's own outputs start with ncm_
local sfx        "0010"
local remainders 1                   // as in new_cohab_desc.do (sets the input file names)
local pextracts  usa_00593.dta usa_00594.dta usa_00595.dta usa_00596.dta usa_00597.dta
                                     // person extracts: 2006-08, 2009-11, 2012-14, 2015-17, 2018-21
local msupp      ""                  // only if the person extracts lack MARRINYR: a separate
                                     //   extract with it (see the header), e.g. "usa_00599.dta"
local firstyear  2006                // first year of the person pass
local lastout    2019                // last outcome year. 2020 is out (experimental ACS weights),
                                     //   and 2021 too, since many weddings moved in 2020-21
local pages      18 44               // ages in the person pass
local agecuts    18 25 35 45         // age groups 18-24, 25-34, 35-44
local mainrent   ""                  // rent measure, from ncd_exposures: "" = the one
                                     //   new_cohab_desc.do used (read from ncd_cells); or idx2
                                     //   or lnR_all
local vintfe     0                   // 0 = unit x age and division x year x age effects, as in
                                     //   new_cohab_desc.do's main results (rung 5); 1 = unit x age
                                     //   x MIGPUMA-vintage effects in place of unit x age
local rebuild    0                   // 1 = redo the person pass (after changing extracts or ages)

if !inlist("`mainrent'", "", "idx2", "lnR_all") {
    di as error `"mainrent must be "" (new_cohab_desc.do's measure), idx2 or lnR_all"'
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
local tag `sfx'
if `remainders' local tag `sfx'r
cd "`root'"
local ncin nc_metros nc_metro_division nc_hhmovedin nc_hhinfo nc_popcells ncd_exposures
if "`mainrent'" == "" local ncin `ncin' ncd_cells
foreach f of local ncin {
    capture confirm file "`outdir'/`f'`tag'.dta"
    if _rc {
        di as error "`outdir'/`f'`tag'.dta not found. Run new_cohab_desc.do first, with the"
        di as error "same sfx and remainders."
        exit 601
    }
}
* mainrent = "": the main rent measure new_cohab_desc.do used, which it stores
* with its cells (as new_cohab_desc_checks.do reads it)
if "`mainrent'" == "" {
    quietly use in 1 using "`outdir'/ncd_cells`tag'.dta", clear
    local mainrent : char _dta[ncd_mainrent]
    clear
    if "`mainrent'" == "" {
        di as error "ncd_cells`tag'.dta doesn't say which rent measure new_cohab_desc.do used."
        di as error "Rerun new_cohab_desc.do, or set mainrent to idx2 or lnR_all."
        exit 198
    }
}
foreach f of local pextracts {
    capture confirm file "`f'"
    if _rc {
        di as error "`f' not found in `root'"
        exit 601
    }
}
quietly describe using "`outdir'/ncd_exposures`tag'.dta", varlist
local evl `r(varlist)'
* Log rent in c, c-1, c-2 and c+1 (_l0, _l1, _l2, _f1)
foreach s in l0 l1 l2 f1 {
    local okr : list posof "`mainrent'_`s'" in evl
    if `okr' == 0 {
        di as error "ncd_exposures`tag'.dta has no `mainrent'_`s'. Rerun new_cohab_desc.do."
        exit 111
    }
}
capture log close ncm
log using "`outdir'/new_cohab_marriage`tag'.log", replace text name(ncm)
di as txt "Started " c(current_date) " " c(current_time)
di as txt "Rent: `mainrent' in c, c-1 and c-2. Outcome years through `lastout'. Ages `alo'-`ahi'."

*------------------------------------------------------------------------------
* Programs
*------------------------------------------------------------------------------
* agegrp = lower bound of each age group in cuts (missing outside them), as in
* new_cohab_desc.do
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

* _ratio: one row of section 4.
*     _ratio y x z [controls] [if], h(handle) id(T1) sec(T) spec("...") ///
*         absorb(<FE>) w(pop) [bench(#)]
* Section 4 passes z = rent_t (rent in c) and controls rent_t1 rent_t2 (rent
* in c-1 and c-2; T7-T8 add rent_f1), so each slope below is the one on rent
* in c with the other years' rent held fixed, in y's and x's regressions alike.
* On one sample (cells with y, x, z, the controls and the weight) it runs
*     reghdfe y z controls, reghdfe x z controls, reghdfe (y - x) z controls
* all [aw = w], absorb(<FE>), vce(cluster metro). These give the slopes of y
* and x on z (rent) and their covariance: the clustered variance of (y - x)'s
* slope is V(y) + V(x) - 2 Cov. theta = slope of y / slope of x: the IV
* estimate of y on x with z the one excluded instrument. Its 95% set
* is Fieller's: the values t0 for which (slope y - t0 slope x) isn't
* significantly different from zero at 5%,
*     (sy - t0 sx)^2 <= k (Vy - 2 t0 Cov + t0^2 Vx),   k = t(0.975, G-1)^2,
* a quadratic inequality in t0. settype 1: the interval [lo, hi]; 2: every
* value outside (lo, hi) (the first stage isn't significant); 3: every value.
* Posts three rows to the results file:
*   fs     slope of x (the first stage), with its F
*   rf     slope of y; expect = bench x slope of x; texp = expect / SE of y's
*          slope; mde = 2.8 x SE (80% power at 5%, two-sided)
*   theta  theta, delta-method SE, Fieller set, p-value of theta = bench
capture program drop _ratio
program define _ratio
    syntax varlist(min=3 numeric) [if], H(name) ID(string) SEC(string) SPEC(string) ///
        ABSorb(string) W(varname) [BENCH(string)]
    gettoken y rest : varlist
    gettoken x rest : rest
    gettoken z ctl : rest
    if "`bench'" != "" {
        capture confirm number `bench'
        if _rc local bench
    }
    marksample touse
    markout `touse' `w'
    tempvar d s
    tempname sy vy sx vx vd cv kk th sth qa qb qc qd lo hi st fs prf pfs pb ex tx r1 r2
    quietly gen double `d' = `y' - `x' if `touse'
    local opts absorb(`absorb') vce(cluster metro)
    capture quietly reghdfe `y' `z' `ctl' if `touse' [aw = `w'], `opts'
    if _rc {
        noisily di as error "  `id': reghdfe of `y' failed (rc = " _rc ")"
        exit
    }
    scalar `sy' = _b[`z']
    scalar `vy' = _se[`z']^2
    local df = e(df_r)
    local N  = e(N)
    local G  = e(N_clust)
    quietly gen byte `s' = e(sample)
    quietly summarize `y' if `s' [aw = `w']
    local ym = r(mean)
    quietly summarize `x' if `s' [aw = `w']
    local xm = r(mean)
    quietly summarize year if `s', meanonly
    local ylo = r(min)
    local yhi = r(max)
    capture quietly reghdfe `x' `z' `ctl' if `s' [aw = `w'], `opts'
    if _rc {
        noisily di as error "  `id': reghdfe of `x' failed (rc = " _rc ")"
        exit
    }
    scalar `sx' = _b[`z']
    scalar `vx' = _se[`z']^2
    capture quietly reghdfe `d' `z' `ctl' if `s' [aw = `w'], `opts'
    if _rc {
        noisily di as error "  `id': reghdfe of `y' - `x' failed (rc = " _rc ")"
        exit
    }
    scalar `vd'  = _se[`z']^2
    scalar `cv'  = (`vy' + `vx' - `vd') / 2
    scalar `kk'  = invttail(`df', 0.025)^2
    scalar `fs'  = `sx'^2 / `vx'
    scalar `prf' = 2 * ttail(`df', abs(`sy') / sqrt(`vy'))
    scalar `pfs' = 2 * ttail(`df', abs(`sx') / sqrt(`vx'))
    scalar `th'  = cond(`sx' != 0, `sy' / `sx', .)
    scalar `sth' = sqrt(max(0, `vy' - 2 * `th' * `cv' + `th'^2 * `vx')) / abs(`sx')
    * Fieller set: qa t0^2 + qb t0 + qc <= 0
    scalar `qa' = `sx'^2 - `kk' * `vx'
    scalar `qb' = -2 * (`sx' * `sy' - `kk' * `cv')
    scalar `qc' = `sy'^2 - `kk' * `vy'
    scalar `qd' = `qb'^2 - 4 * `qa' * `qc'
    scalar `lo' = .
    scalar `hi' = .
    scalar `st' = 3
    if scalar(`qa') > 0 & scalar(`qd') >= 0 {
        scalar `lo' = (-`qb' - sqrt(`qd')) / (2 * `qa')
        scalar `hi' = (-`qb' + sqrt(`qd')) / (2 * `qa')
        scalar `st' = 1
    }
    else if scalar(`qa') < 0 & scalar(`qd') > 0 {
        scalar `r1' = (-`qb' - sqrt(`qd')) / (2 * `qa')
        scalar `r2' = (-`qb' + sqrt(`qd')) / (2 * `qa')
        scalar `lo' = min(`r1', `r2')
        scalar `hi' = max(`r1', `r2')
        scalar `st' = 2
    }
    local bn .
    scalar `ex' = .
    scalar `tx' = .
    scalar `pb' = .
    if "`bench'" != "" {
        local bn `bench'
        scalar `ex' = (`bench') * `sx'
        scalar `tx' = `ex' / sqrt(`vy')
        scalar `pb' = 2 * ttail(`df', abs(`sy' - (`bench') * `sx') / ///
            sqrt(max(1e-300, `vy' - 2 * (`bench') * `cv' + (`bench')^2 * `vx')))
    }
    local sset "every value"
    if scalar(`st') < 3 {
        local sa : display %7.2f scalar(`lo')
        local sb : display %7.2f scalar(`hi')
        local sa = strtrim("`sa'")
        local sb = strtrim("`sb'")
        if scalar(`st') == 1 local sset "[`sa', `sb']"
        else local sset "outside (`sa', `sb')"
    }
    di as txt "  " %-3s "`id'" " `spec'"
    di as txt "      y slope " as res %7.3f scalar(`sy') as txt " (" as res %6.3f ///
        sqrt(scalar(`vy')) as txt "), p " as res %5.3f scalar(`prf') as txt ";  x slope " ///
        as res %6.3f scalar(`sx') as txt " (F " as res %5.1f scalar(`fs') as txt ");  theta " ///
        as res %6.3f scalar(`th') as txt ", 95% set `sset'"
    if "`bench'" != "" {
        di as txt "      benchmark " as res %6.3f `bench' as txt ": p " as res %5.3f ///
            scalar(`pb') as txt "; implied y slope " as res %6.3f scalar(`ex') as txt ///
            " = " as res %4.1f scalar(`tx') as txt " SE"
    }
    * Columns: id sec dep xvar spec coef b se p N G ymean xmean bench expect texp
    *          mde lo hi settype fsF pbench ylo yhi
    post `h' ("`id'") ("`sec'") ("`x'") ("`z'") ("`spec'") ("fs") (scalar(`sx')) ///
        (sqrt(scalar(`vx'))) (scalar(`pfs')) (`N') (`G') (`xm') (.) (.) (.) (.) ///
        (2.8 * sqrt(scalar(`vx'))) (.) (.) (.) (scalar(`fs')) (.) (`ylo') (`yhi')
    post `h' ("`id'") ("`sec'") ("`y'") ("`x'") ("`spec'") ("rf") (scalar(`sy')) ///
        (sqrt(scalar(`vy'))) (scalar(`prf')) (`N') (`G') (`ym') (`xm') (`bn') ///
        (scalar(`ex')) (scalar(`tx')) (2.8 * sqrt(scalar(`vy'))) (.) (.) (.) ///
        (scalar(`fs')) (.) (`ylo') (`yhi')
    post `h' ("`id'") ("`sec'") ("`y'") ("`x'") ("`spec'") ("theta") (scalar(`th')) ///
        (scalar(`sth')) (scalar(`prf')) (`N') (`G') (`ym') (`xm') (`bn') (.) (.) (.) ///
        (scalar(`lo')) (scalar(`hi')) (scalar(`st')) (scalar(`fs')) (scalar(`pb')) ///
        (`ylo') (`yhi')
end

* _dlin: one slope or difference of the D rows, after their reghdfe.
*     _dlin handle id "spec" "term" "expression"
* The expression is lincom's (a coefficient, or a difference of two); p uses
* the regression's residual degrees of freedom. Displays the row and posts
* id spec term b se p N G (lo hi settype missing) to the D results file.
capture program drop _dlin
program define _dlin
    args h id spec term expr
    quietly lincom `expr'
    local b  = r(estimate)
    local se = r(se)
    local p  = 2 * ttail(e(df_r), abs(`b' / `se'))
    di as txt "    " %-40s "`term'" as res %9.4f `b' as txt " (" as res %7.4f `se' ///
        as txt "), p " as res %5.3f `p'
    post `h' ("`id'") ("`spec'") ("`term'") (`b') (`se') (`p') (e(N)) (e(N_clust)) ///
        (.) (.) (.)
end

* _d1post: D1's six rows (each group's slope on rent in c and the three
* differences) after a stacked regression with rent_t_g1-rent_t_g3.
*     _d1post handle id "spec"
capture program drop _d1post
program define _d1post
    args h id spec
    _dlin `h' `id' "`spec'" "new renters" "rent_t_g1"
    _dlin `h' `id' "`spec'" "established renters" "rent_t_g2"
    _dlin `h' `id' "`spec'" "established owners" "rent_t_g3"
    _dlin `h' `id' "`spec'" "new - established renters" "rent_t_g1 - rent_t_g2"
    _dlin `h' `id' "`spec'" "new - established owners" "rent_t_g1 - rent_t_g3"
    _dlin `h' `id' "`spec'" "established renters - owners" "rent_t_g2 - rent_t_g3"
end

* _dsub: D1 as a subtraction, after the stacked regression with a fourth
* group, the extra couples' first stage (p_both_r on the same rents and cells).
*     _dsub handle "label" established-coefficient M q0
* a = rent_t_g1 - the established group's coefficient: rent's association
* with new renters' marriage rate in c+1, less its direct effect measured on
* the established group. b = rent_t_g4, the extra couples per 1,000 people
* per log point; M = the pool they join per 1,000 people (mean p_bany_r), so
* s = b / M. With equal direct effects, a = s x (q1 - q0), so
*     q1 - q0 = M a / b,   q1 = q0 + M a / b,
* q0 being new renters' mean rate. The 95% set is Fieller's for a / b (it
* counts b's error and Cov(a, b), as _ratio does), scaled by M and, for q1,
* shifted by q0; settype as _ratio's. p of q1 - q0 = 0 is a's p. p of q1 = 0
* (the extra couples never marry) tests a + (q0 / M) b = 0. Both p-values
* hold however weak b is; the SE (delta method) doesn't.
capture program drop _dsub
program define _dsub
    args h lab cg M q0
    tempname a b va vb cv kk th sth qa qb qc qd lo hi st r1 r2 pa pq c
    quietly lincom rent_t_g1 - `cg'
    scalar `a'  = r(estimate)
    scalar `va' = r(se)^2
    scalar `b'  = _b[rent_t_g4]
    scalar `vb' = _se[rent_t_g4]^2
    quietly lincom rent_t_g1 - `cg' - rent_t_g4
    scalar `cv' = (`va' + `vb' - r(se)^2) / 2
    local df = e(df_r)
    local N  = e(N)
    local G  = e(N_clust)
    scalar `kk' = invttail(`df', 0.025)^2
    scalar `pa' = 2 * ttail(`df', abs(`a') / sqrt(`va'))
    scalar `c'  = `q0' / `M'
    scalar `pq' = 2 * ttail(`df', abs(`a' + `c' * `b') / ///
        sqrt(max(1e-300, `va' + `c'^2 * `vb' + 2 * `c' * `cv')))
    scalar `th'  = cond(`b' != 0, `a' / `b', .)
    scalar `sth' = sqrt(max(0, `va' - 2 * `th' * `cv' + `th'^2 * `vb')) / abs(`b')
    * Fieller set for a / b: qa t0^2 + qb t0 + qc <= 0
    scalar `qa' = `b'^2 - `kk' * `vb'
    scalar `qb' = -2 * (`a' * `b' - `kk' * `cv')
    scalar `qc' = `a'^2 - `kk' * `va'
    scalar `qd' = `qb'^2 - 4 * `qa' * `qc'
    scalar `lo' = .
    scalar `hi' = .
    scalar `st' = 3
    if scalar(`qa') > 0 & scalar(`qd') >= 0 {
        scalar `lo' = (-`qb' - sqrt(`qd')) / (2 * `qa')
        scalar `hi' = (-`qb' + sqrt(`qd')) / (2 * `qa')
        scalar `st' = 1
    }
    else if scalar(`qa') < 0 & scalar(`qd') > 0 {
        scalar `r1' = (-`qb' - sqrt(`qd')) / (2 * `qa')
        scalar `r2' = (-`qb' + sqrt(`qd')) / (2 * `qa')
        scalar `lo' = min(`r1', `r2')
        scalar `hi' = max(`r1', `r2')
        scalar `st' = 2
    }
    * Sets for q1 - q0 (x M) and q1 (x M, + q0), as text
    foreach k in d q {
        local sh = cond("`k'" == "q", `q0', 0)
        local set`k' "every value"
        if scalar(`st') < 3 {
            local sa : display %6.3f `M' * scalar(`lo') + `sh'
            local sb : display %6.3f `M' * scalar(`hi') + `sh'
            local sa = strtrim("`sa'")
            local sb = strtrim("`sb'")
            if scalar(`st') == 1 local set`k' "[`sa', `sb']"
            else local set`k' "outside (`sa', `sb')"
        }
    }
    di as txt "    less `lab': new - established " as res %7.4f scalar(`a') as txt " (" ///
        as res %6.4f sqrt(scalar(`va')) as txt "), p " as res %5.3f scalar(`pa')
    di as txt "        q1 - q0 " as res %7.3f `M' * scalar(`th') as txt ", 95% set `setd'"
    di as txt "        q1      " as res %7.3f `q0' + `M' * scalar(`th') as txt ///
        ", 95% set `setq';  p of q1 = 0 (never marry): " as res %5.3f scalar(`pq')
    local spec "Subtraction: q1 = q0 + (new - established) / s"
    post `h' ("D1s") ("`spec'") ("new - `lab'") (scalar(`a')) (sqrt(scalar(`va'))) ///
        (scalar(`pa')) (`N') (`G') (.) (.) (.)
    post `h' ("D1s") ("`spec'") ("q1 - q0, less `lab'") (`M' * scalar(`th')) ///
        (`M' * scalar(`sth')) (scalar(`pa')) (`N') (`G') (`M' * scalar(`lo')) ///
        (`M' * scalar(`hi')) (scalar(`st'))
    post `h' ("D1s") ("`spec'") ("q1, less `lab'") (`q0' + `M' * scalar(`th')) ///
        (`M' * scalar(`sth')) (scalar(`pq')) (`N') (`G') (`q0' + `M' * scalar(`lo')) ///
        (`q0' + `M' * scalar(`hi')) (scalar(`st'))
end

*==============================================================================
* 1. Person pass: people aged 18-44 by unit x year x single year of age
*    Definitions follow new_cohab_desc.do's section 1: SPLOC links a person and
*    their spouse or unmarried partner; a mover is anyone not in the same house
*    a year ago (MIGRATE1D != 10); both partners "from different places" means
*    a different state or MIGPUMA a year ago. New here:
*      newlyweds     married, spouse present, married in the past 12 months
*                    (MARRINYR = 2), by where the two lived a year before:
*                    both in this home (mstay), both moved from the same place
*                    (mreloc), one moved in (mone), both moved from different
*                    places (mboth)
*      d1 couples    the householder and spouse or partner, in a home the
*                    householder moved into 13-23 months ago (MOVEDIN = 2), both
*                    in it a year ago: cohabiting (d1c), married in the past 12
*                    months (d1m), married longer (d1o)
*      halves        households split in two by SERIAL (even, odd), with people
*                    (pop_h0, pop_h1) and new cohabitants (n_new_h0, n_new_h1)
*                    in each: two independent estimates of the same rate, for
*                    N6. Partners share a household, so a couple is never split.
*      D groups      by tenure of the home (OWNERSHP, from nc_hhinfo; _r rented,
*                    _o owned): new couples as d1 in rented homes (d1c_r,
*                    d1m_r); established couples, the householder and spouse
*                    or partner in a home the householder moved into 2+ years
*                    ago (MOVEDIN 3-7), both in it a year ago: cohabiting
*                    (e2c_r, e2c_o) or married in the past 12 months (e2m_r,
*                    e2m_o)
*      leakage       couples in which one partner moved in during the past
*                    year, into a home the householder had lived in for 13+
*                    months (MOVEDIN 2-7): new couples that count as
*                    established a year later (lk_r, lk_o)
*      renters       in a rented home: new cohabitants who both moved, from
*                    different places (both_r), cohabitants who both moved
*                    from the same place (amb_r), and all new cohabitants
*                    (new_r, one moved in or both from different places;
*                    checked against nc_popcells), for T1r, T3r and D1s
*    Built once (ncm_pcells); rebuild = 1 redoes it, and so does an ncm_pcells
*    without the halves, the D counts or the renter counts.
*==============================================================================
di as txt _n "{hline 78}" _n "1. Person pass" _n "{hline 78}"
local pcore year serial perwt gq age marst sploc relate cpuma0010 migrate1d migrate1d_sp ///
    migplac1 migpuma1 migplac1_sp migpuma1_sp
local need `rebuild'
capture confirm file "`outdir'/ncm_pcells`tag'.dta"
local nofile = _rc
if `nofile' local need 1
if !`nofile' {
    * An ncm_pcells from before the N, D or renter rows lacks their counts
    quietly describe using "`outdir'/ncm_pcells`tag'.dta", varlist
    local pvl `r(varlist)'
    foreach v in pop_h0 pop_h1 n_new_h0 n_new_h1 n_d1c_r n_e2c_r n_e2c_o n_lk_r ///
        n_both_r n_amb_r n_new_r {
        local okv : list v in pvl
        if !`okv' local need 1
    }
    if `need' & !`rebuild' {
        di as txt "ncm_pcells`tag'.dta lacks counts this version needs: redoing the person pass."
    }
}
if `need' {
    * MARRINYR: in every person extract, or from msupp
    local inall 1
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
        local okm : list posof "marrinyr" in vl
        if `okm' == 0 local inall 0
        local okp : list posof "pernum" in vl
        if `okp' == 0 & "`msupp'" != "" {
            di as error "`f' has no pernum, which merging `msupp' needs"
            exit 111
        }
    }
    if !`inall' & "`msupp'" == "" {
        di as error "MARRINYR (married in the past 12 months) isn't in every person extract."
        di as error "Revise the extracts on IPUMS USA to add it, or make one small extract with"
        di as error "MARRINYR for the ACS 2008-2019 samples (IPUMS adds YEAR, SERIAL and PERNUM),"
        di as error "save it in root as .dta and name it in msupp (see the header)."
        exit 111
    }
    tempfile msup acc
    if !`inall' {
        capture confirm file "`msupp'"
        if _rc {
            di as error "`msupp' not found in `root'"
            exit 601
        }
        quietly describe using "`msupp'", varlist
        local vl `r(varlist)'
        foreach v in year serial pernum marrinyr {
            local ok : list v in vl
            if !`ok' {
                di as error "`msupp' has no `v'"
                exit 111
            }
        }
        use year serial pernum marrinyr if year >= 2008 using "`msupp'", clear
        capture isid year serial pernum
        if _rc {
            di as error "year, serial and pernum don't identify people in `msupp'"
            exit 459
        }
        save `msup'
        di as txt "MARRINYR comes from `msupp'."
    }
    else di as txt "MARRINYR comes from the person extracts."

    local have 0
    foreach f of local pextracts {
        di as txt "Reading `f' (" c(current_time) ")"
        local extra marrinyr
        if !`inall' local extra pernum
        use `pcore' `extra' if inrange(year, `firstyear', `lastout') & inlist(gq, 1, 2, 5) ///
            & inrange(age, `alo', `ahi') using "`f'", clear
        quietly drop if year == 2020                      // experimental ACS weights
        if _N == 0 continue
        if !`inall' {
            quietly merge 1:1 year serial pernum using `msup', keep(master match) gen(_mm)
            quietly count if _mm == 1 & year >= 2008
            if r(N) > 0 di as txt "  " r(N) " people from 2008 on are not in `msupp'"
            drop _mm pernum
        }
        quietly merge m:1 cpuma0010 using "`outdir'/nc_metros`tag'.dta", keepusing(metro) ///
            keep(match) nogen
        quietly drop if metro == .
        quietly merge m:1 year serial using "`outdir'/nc_hhmovedin`tag'.dta", ///
            keepusing(movedin) keep(master match) nogen
        * Tenure of the home (D rows), from new_cohab_desc_build.do's nc_hhinfo
        quietly merge m:1 year serial using "`outdir'/nc_hhinfo`tag'.dta", ///
            keepusing(ownershp) keep(master match) nogen
        quietly {
            gen byte stay    = migrate1d == 10
            gen byte stay_sp = migrate1d_sp == 10
            gen byte cohab   = sploc > 0 & marst > 2
            gen byte mar     = sploc > 0 & marst == 1
            gen byte bothmv  = !stay & !stay_sp
            gen byte dorig   = migplac1 != migplac1_sp | migpuma1 != migpuma1_sp
            gen byte wed     = mar & marrinyr == 2           // married in the past 12 months
            gen byte wedold  = mar & marrinyr == 1           // married longer ago
            * Householder couples: the householder and spouse, or the householder
            * and unmarried partner (the only cohabiting couples the ACS identifies)
            gen byte hhc     = sploc > 0 & (inlist(relate, 1, 2) | (cohab & relate == 11))
            gen byte d1      = hhc & movedin == 2 & stay & stay_sp
            gen double w_one    = perwt * (cohab & (stay + stay_sp == 1))
            gen double w_both   = perwt * (cohab & bothmv & dorig)
            gen double w_amb    = perwt * (cohab & bothmv & !dorig)
            gen double w_cstay  = perwt * (cohab & stay & stay_sp)
            gen double w_bmv1   = perwt * (cohab & bothmv & movedin == 1)
            gen double w_mstay  = perwt * (wed & stay & stay_sp)
            gen double w_mone   = perwt * (wed & (stay + stay_sp == 1))
            gen double w_mboth  = perwt * (wed & bothmv & dorig)
            gen double w_mreloc = perwt * (wed & bothmv & !dorig)
            gen double w_many   = perwt * (marrinyr == 2)
            gen double w_d1c    = perwt * (d1 & cohab)
            gen double w_d1m    = perwt * (d1 & wed)
            gen double w_d1o    = perwt * (d1 & wedold)
            gen double w_cohab  = perwt * cohab
            gen double w_mar    = perwt * mar
            * Halves of the households (N6): new cohabitants are p_new's people,
            * one partner moved in or both moved from different places
            gen byte   half     = mod(serial, 2)
            gen byte   newc     = cohab & ((stay + stay_sp == 1) | (bothmv & dorig))
            gen double w_pop_h0 = perwt * (half == 0)
            gen double w_pop_h1 = perwt * (half == 1)
            gen double w_new_h0 = perwt * (half == 0) * newc
            gen double w_new_h1 = perwt * (half == 1) * newc
            * D groups. Established: householder couples in a home the
            * householder moved into 2+ years ago (MOVEDIN 3-7), both in it a
            * year ago. Leakage: one partner moved in during the past year, into
            * a home the householder had lived in for 13+ months (MOVEDIN 2-7);
            * these new couples count as established a year later.
            gen byte   rent_h   = ownershp == 2
            gen byte   own_h    = ownershp == 1
            gen byte   est      = hhc & inrange(movedin, 3, 7) & stay & stay_sp
            gen byte   lk       = hhc & cohab & (stay + stay_sp == 1) & inrange(movedin, 2, 7)
            gen double w_d1c_r  = perwt * (d1 & cohab & rent_h)
            gen double w_d1m_r  = perwt * (d1 & wed & rent_h)
            gen double w_e2c_r  = perwt * (est & cohab & rent_h)
            gen double w_e2m_r  = perwt * (est & wed & rent_h)
            gen double w_e2c_o  = perwt * (est & cohab & own_h)
            gen double w_e2m_o  = perwt * (est & wed & own_h)
            gen double w_lk_r   = perwt * (lk & rent_h)
            gen double w_lk_o   = perwt * (lk & own_h)
            * Renters (T1r, T3r, D1s): the move-in home is rented
            gen double w_both_r = perwt * (cohab & bothmv & dorig & rent_h)
            gen double w_amb_r  = perwt * (cohab & bothmv & !dorig & rent_h)
            gen double w_new_r  = perwt * (newc & rent_h)
            gen byte one = 1
            collapse (sum) pop = perwt n_one = w_one n_both = w_both n_amb = w_amb ///
                n_cstay = w_cstay n_bmv1 = w_bmv1 n_mstay = w_mstay n_mone = w_mone ///
                n_mboth = w_mboth n_mreloc = w_mreloc n_many = w_many n_d1c = w_d1c ///
                n_d1m = w_d1m n_d1o = w_d1o n_cohab = w_cohab n_mar = w_mar ///
                pop_h0 = w_pop_h0 pop_h1 = w_pop_h1 n_new_h0 = w_new_h0 ///
                n_new_h1 = w_new_h1 n_d1c_r = w_d1c_r n_d1m_r = w_d1m_r ///
                n_e2c_r = w_e2c_r n_e2m_r = w_e2m_r n_e2c_o = w_e2c_o n_e2m_o = w_e2m_o ///
                n_lk_r = w_lk_r n_lk_o = w_lk_o n_both_r = w_both_r n_amb_r = w_amb_r ///
                n_new_r = w_new_r (count) nobs = one, by(metro year age)
        }
        if `have' append using `acc'
        save `acc', replace
        local have 1
    }
    use `acc', clear
    label var pop      "Weighted people"
    label var n_one    "New cohabitants, one partner moved in (as nc_popcells)"
    label var n_both   "New cohabitants, both moved, from different places (as nc_popcells)"
    label var n_amb    "Cohabitants, both moved from the same place (as nc_popcells)"
    label var n_cstay  "Cohabitants, both lived in this home a year ago"
    label var n_bmv1   "Cohabitants who both moved, householder moved in within 12 months"
    label var n_mstay  "Newlyweds (spouse present), both lived in this home a year ago"
    label var n_mone   "Newlyweds (spouse present), one moved in"
    label var n_mboth  "Newlyweds (spouse present), both moved, from different places"
    label var n_mreloc "Newlyweds (spouse present), both moved from the same place"
    label var n_many   "Married in the past 12 months, any current marital status"
    label var n_d1c    "Home set up 13-23 months ago, both there a year ago: cohabiting"
    label var n_d1m    "Home set up 13-23 months ago, both there a year ago: married in past year"
    label var n_d1o    "Home set up 13-23 months ago, both there a year ago: married longer"
    label var n_cohab  "Living with an unmarried partner"
    label var n_mar    "Married, spouse present"
    label var pop_h0   "Weighted people, households with even SERIAL"
    label var pop_h1   "Weighted people, households with odd SERIAL"
    label var n_new_h0 "New cohabitants (n_one + n_both), households with even SERIAL"
    label var n_new_h1 "New cohabitants (n_one + n_both), households with odd SERIAL"
    label var n_d1c_r  "As n_d1c, rented home"
    label var n_d1m_r  "As n_d1m, rented home"
    label var n_e2c_r  "Home set up 2+ years ago, both there a year ago: cohabiting, rented"
    label var n_e2m_r  "Home set up 2+ years ago, both there a year ago: married in past year, rented"
    label var n_e2c_o  "Home set up 2+ years ago, both there a year ago: cohabiting, owned"
    label var n_e2m_o  "Home set up 2+ years ago, both there a year ago: married in past year, owned"
    label var n_lk_r   "One partner moved in, householder there 13+ months: rented (leakage)"
    label var n_lk_o   "One partner moved in, householder there 13+ months: owned (leakage)"
    label var n_both_r "As n_both, rented home"
    label var n_amb_r  "As n_amb, rented home"
    label var n_new_r  "New cohabitants (n_one + n_both), rented home (as nc_popcells)"
    label var nobs     "Records"
    compress
    save "`outdir'/ncm_pcells`tag'.dta", replace
}

* Check: the cohabitation counts should match new_cohab_desc.do's person pass
* exactly (differences of 0)
* (new_r: the renter counts, whose tenure comes from nc_hhinfo here and from
* the household extract there; skipped if nc_popcells has no n_new_r)
preserve
    quietly describe using "`outdir'/nc_popcells`tag'.dta", varlist
    local cvl `r(varlist)'
    local chk pop one both amb
    local okr : list posof "n_new_r" in cvl
    if `okr' local chk `chk' new_r
    local cvars
    foreach v of local chk {
        if "`v'" == "pop" local cvars `cvars' pop
        else local cvars `cvars' n_`v'
    }
    use metro year age `cvars' using "`outdir'/nc_popcells`tag'.dta", clear
    foreach v of local chk {
        if "`v'" == "pop" rename pop v_pop
        else rename n_`v' v_`v'
    }
    tempfile vpc
    save `vpc'
    use "`outdir'/ncm_pcells`tag'.dta", clear
    merge 1:1 metro year age using `vpc', keep(match) nogen
    di as txt _n "Check against nc_popcells (" _N " cells in both): largest absolute difference"
    foreach v of local chk {
        local a n_`v'
        if "`v'" == "pop" local a pop
        quietly gen double _d = abs(`a' - v_`v')
        quietly summarize _d
        di as txt "  " %-5s "`v'" as res %14.3f r(max)
        drop _d
    }
restore

* Check: the halves add up to the whole (differences of 0), and each holds about
* half the people
preserve
    use pop pop_h0 pop_h1 n_one n_both n_new_h0 n_new_h1 using ///
        "`outdir'/ncm_pcells`tag'.dta", clear
    quietly gen double _dp = abs(pop - pop_h0 - pop_h1)
    quietly gen double _dn = abs(n_one + n_both - n_new_h0 - n_new_h1)
    quietly summarize _dp
    local dpop = r(max)
    quietly summarize _dn
    local dnew = r(max)
    quietly summarize pop_h0, meanonly
    local sh0 = r(sum)
    quietly summarize pop, meanonly
    di as txt _n "Check, halves of the households (even and odd SERIAL): largest absolute difference"
    di as txt "  pop  " as res %14.3f `dpop'
    di as txt "  new  " as res %14.3f `dnew'
    di as txt "  Share of people in the even half: " as res %5.1f 100 * `sh0' / r(sum) as txt "%"
restore

* Check: MARRINYR by year
preserve
    use year n_mstay n_mone n_mboth n_mreloc n_mar using "`outdir'/ncm_pcells`tag'.dta", clear
    collapse (sum) n_mstay n_mone n_mboth n_mreloc n_mar, by(year)
    gen double pct_new = 100 * (n_mstay + n_mone + n_mboth + n_mreloc) / n_mar
    format pct_new %6.2f
    di as txt _n "Newlyweds as % of married people living with their spouse, ages `alo'-`ahi',"
    di as txt "by year (0 before 2008, when MARRINYR starts):"
    list year pct_new, noobs abbreviate(8) separator(0)
restore

*==============================================================================
* 2. Cells: unit x year x age group, per 1,000 people aged 18-44
*==============================================================================
di as txt _n "{hline 78}" _n "2. Cells" _n "{hline 78}"
use "`outdir'/ncm_pcells`tag'.dta", clear
_agegrp "`agecuts'"
keep if agegrp < .
collapse (sum) pop pop_h0 pop_h1 n_* nobs, by(metro year agegrp)
foreach v in one both amb cstay mstay mone mboth mreloc many d1c d1m d1o cohab mar ///
    d1c_r d1m_r e2c_r e2m_r e2c_o e2m_o lk_r lk_o both_r amb_r new_r {
    gen double p_`v' = 1000 * n_`v' / pop
}
* p_new from each half of the households (N6)
gen double p_new_h0 = 1000 * n_new_h0 / pop_h0
gen double p_new_h1 = 1000 * n_new_h1 / pop_h1
label var p_new_h0 "New cohabitations, even-SERIAL households (per 1,000 of them)"
label var p_new_h1 "New cohabitations, odd-SERIAL households (per 1,000 of them)"
gen double p_new    = p_one + p_both
gen double p_bany   = p_both + p_amb
gen double p_mall   = p_mstay + p_mone + p_mboth + p_mreloc
gen double p_mnew   = p_mone + p_mboth
gen double p_mprior = p_mstay + p_mreloc
gen double p_unew   = p_new + p_mnew
gen double p_jboth  = p_both + p_mboth
gen double p_d1t    = p_d1c + p_d1m
gen double p_bany_r = p_both_r + p_amb_r
gen double p_d1t_r  = p_d1c_r + p_d1m_r
* MARRINYR starts in 2008
foreach v in mstay mone mboth mreloc many d1m d1o mall mnew mprior unew jboth d1t ///
    d1m_r e2m_r e2m_o d1t_r {
    quietly replace p_`v' = . if year < 2008
}
label var p_one    "New cohabitants: one partner moved in (per 1,000)"
label var p_both   "New cohabitants: both moved, from different places (per 1,000)"
label var p_amb    "Cohabitants: both moved from the same place (per 1,000)"
label var p_new    "New cohabitations, p_one + p_both (per 1,000)"
label var p_bany   "Cohabitants who both moved, any origin, p_both + p_amb (per 1,000)"
label var p_cstay  "Cohabitants: both lived in this home a year ago (per 1,000)"
label var p_cohab  "Living with an unmarried partner (per 1,000)"
label var p_mar    "Married, spouse present (per 1,000)"
label var p_mstay  "Newlyweds: both lived in this home a year ago (per 1,000)"
label var p_mreloc "Newlyweds: both moved from the same place (per 1,000)"
label var p_mone   "Newlyweds: one moved in (per 1,000)"
label var p_mboth  "Newlyweds: both moved, from different places (per 1,000)"
label var p_mall   "Newlyweds living with their spouse (per 1,000)"
label var p_many   "Married in the past 12 months, any current status (per 1,000)"
label var p_mnew   "Newlyweds not living together a year ago, p_mone + p_mboth (per 1,000)"
label var p_mprior "Newlyweds who lived together, or moved from one place (per 1,000)"
label var p_unew   "Began living with a partner, married or not, p_new + p_mnew (per 1,000)"
label var p_jboth  "Set up a home together from different places, p_both + p_mboth"
label var p_d1c    "Home set up 13-23 months ago, both there a year ago: cohabiting"
label var p_d1m    "Home set up 13-23 months ago, both there a year ago: married in past year"
label var p_d1o    "Home set up 13-23 months ago, both there a year ago: married longer"
label var p_d1t    "p_d1c + p_d1m: together in that home, unmarried a year ago"
label var p_both_r "New cohabitants: both moved, from different places, rented home (per 1,000)"
label var p_amb_r  "Cohabitants: both moved from the same place, rented home (per 1,000)"
label var p_new_r  "New cohabitations, rented home (per 1,000)"
label var p_bany_r "Cohabitants who both moved, any origin, rented home, p_both_r + p_amb_r"
label var p_d1c_r  "As p_d1c, rented home"
label var p_d1m_r  "As p_d1m, rented home"
label var p_d1t_r  "p_d1c_r + p_d1m_r: together in that rented home, unmarried a year ago"

merge m:1 metro using "`outdir'/nc_metro_division`tag'.dta", keepusing(division) keep(match) nogen
merge m:1 metro year using "`outdir'/ncd_exposures`tag'.dta", ///
    keepusing(`mainrent'_l0 `mainrent'_l1 `mainrent'_l2 `mainrent'_f1) ///
    keep(master match) nogen
* Rent as in new_cohab_desc.do's main results: log rent in c, c-1 and c-2. Its
* rows' slopes are on rent_t, with rent_t1 and rent_t2 held fixed. rent_f1:
* rent in c+1, held fixed too in T7-T8
gen double rent_t  = `mainrent'_l0
gen double rent_t1 = `mainrent'_l1
gen double rent_t2 = `mainrent'_l2
gen double rent_f1 = `mainrent'_f1
drop `mainrent'_l0 `mainrent'_l1 `mainrent'_l2 `mainrent'_f1
label var rent_t  "Log rent (`mainrent'), year c"
label var rent_t1 "Log rent (`mainrent'), year c-1"
label var rent_t2 "Log rent (`mainrent'), year c-2"
label var rent_f1 "Log rent (`mainrent'), year c+1"
gen byte rsample = rent_t < . & rent_t1 < . & rent_t2 < .
label var rsample "Rent in c, c-1 and c-2 (as the main results' cells)"
local rents rent_t rent_t1 rent_t2
* N3: newlyweds in c+1 among the same people one year older. For each age a of
* the cell's age group in c, people aged a+1 in c+1 (a1_mall, per 1,000 of
* them; p_mall's measure). The person pass stops at 44, so for the oldest group
* it covers ages 36-44 in c+1, without those turning 45.
preserve
    use metro year age pop n_mstay n_mone n_mboth n_mreloc ///
        using "`outdir'/ncm_pcells`tag'.dta", clear
    gen double n_mall1 = n_mstay + n_mone + n_mboth + n_mreloc
    quietly replace year = year - 1                   // indexed by the cohort year c
    quietly replace age  = age - 1                    //   and the age in c
    _agegrp "`agecuts'"
    quietly keep if agegrp < .
    collapse (sum) pop n_mall1, by(metro year agegrp)
    gen double a1_mall = 1000 * n_mall1 / pop if year + 1 >= 2008
    keep metro year agegrp a1_mall
    label var a1_mall "In c+1: newlyweds among the same people one year older (per 1,000)"
    tempfile aged
    save `aged'
restore
merge 1:1 metro year agegrp using `aged', keep(master match) nogen
gen byte vint = year >= 2012                      // MIGPUMA vintage, as in new_cohab_desc.do
egen long g_ma = group(metro agegrp)
xtset g_ma year
* Follow-up outcomes, on the row of the cohort year c
foreach v in d1m d1c d1t d1o mstay cstay d1m_r d1c_r d1t_r {
    gen double f1_`v' = F1.p_`v'
    label var f1_`v' "In c+1: p_`v'"
}
foreach h in 2 3 {
    gen double f`h'_mstay = F`h'.p_mstay
    gen double f`h'_cstay = F`h'.p_cstay
    label var f`h'_mstay "In c+`h': p_mstay"
    label var f`h'_cstay "In c+`h': p_cstay"
}
gen double cum_mstay = F1.p_mstay + F2.p_mstay + F3.p_mstay
gen double cum_both  = p_both + F1.p_both + F2.p_both
gen double cum_mall  = p_mall + F1.p_mall + F2.p_mall + F3.p_mall
label var cum_mstay "p_mstay summed over c+1 to c+3"
label var cum_both  "p_both summed over c to c+2"
label var cum_mall  "p_mall summed over c to c+3"
* N rows: all newlyweds in c+1 wherever they live and, as a placebo, in c-1
gen double f1_mall  = F1.p_mall
gen double l1_mall  = L1.p_mall
gen double dfl_mall = f1_mall - l1_mall
label var f1_mall  "In c+1: p_mall, all newlyweds living with their spouse"
label var l1_mall  "In c-1: p_mall (placebo)"
label var dfl_mall "f1_mall - l1_mall"
* D rows: marriage rates in c+1, married in the past year / (that + still
* cohabiting), for new renters (home set up 13-23 months before), established
* renters and established owners (home set up 2+ years before), all both in
* the home a year before; and the weighted couples (people) behind each, the
* D rows' weights. MARRINYR starts in 2008, so the rates start with c = 2007.
gen double f1_wnr = F1.n_d1m_r + F1.n_d1c_r
gen double f1_wer = F1.n_e2m_r + F1.n_e2c_r
gen double f1_weo = F1.n_e2m_o + F1.n_e2c_o
gen double f1_rnr = F1.n_d1m_r / f1_wnr if year + 1 >= 2008
gen double f1_rer = F1.n_e2m_r / f1_wer if year + 1 >= 2008
gen double f1_reo = F1.n_e2m_o / f1_weo if year + 1 >= 2008
label var f1_rnr "In c+1: marriage rate, new renters (home set up 13-23 months before)"
label var f1_rer "In c+1: marriage rate, established renters (home 2+ years)"
label var f1_reo "In c+1: marriage rate, established owners (home 2+ years)"
label var f1_wnr "In c+1: weighted people behind f1_rnr"
label var f1_wer "In c+1: weighted people behind f1_rer"
label var f1_weo "In c+1: weighted people behind f1_reo"
* Fixed effects of new_cohab_desc.do's main results, rung 5 (lad5): unit x age
* and division x year x age, no MIGPUMA vintage effects. vintfe = 1 makes the
* unit x age effects unit x age x vintage instead
local fe metro#agegrp division#year#agegrp
if `vintfe' local fe metro#agegrp#vint division#year#agegrp
compress
save "`outdir'/ncm_cells`tag'.dta", replace

*==============================================================================
* 3. Descriptives and benchmarks
*==============================================================================
di as txt _n "{hline 78}" _n "3. Descriptives and benchmarks" _n "{hline 78}"
di as txt "Means per 1,000 people aged `alo'-`ahi', outcome years 2008-`lastout', cells with rent"
di as txt "in c, c-1 and c-2:"
tabstat p_new p_one p_both p_amb p_bany p_cstay p_cohab p_mall p_mstay p_mreloc p_mone ///
    p_mboth p_many p_unew p_jboth p_d1c p_d1m p_d1o p_d1t if year >= 2008 & rsample ///
    [aw = pop], statistics(mean) columns(statistics) format(%8.2f) varwidth(9)

quietly summarize p_mall if year >= 2008 & rsample [aw = pop]
local mall = r(mean)
di as txt _n "Newlyweds living with their spouse, by where the two lived a year before:"
local i 0
foreach v in mstay mreloc mone mboth {
    local ++i
    local lab : word `i' of "both in this home (lived together before marrying)" ///
        "both moved, from the same place" "one partner moved in" ///
        "both moved, from different places"
    quietly summarize p_`v' if year >= 2008 & rsample [aw = pop]
    di as txt "  " %-52s "`lab'" as res %5.1f 100 * r(mean) / `mall' as txt "%"
}
quietly summarize p_mboth if year >= 2008 & rsample [aw = pop]
local a = r(mean)
quietly summarize p_jboth if year >= 2008 & rsample [aw = pop]
di as txt _n "Couples who set up a home together from different places in the past year:"
di as txt "  " as res %4.1f 100 * `a' / r(mean) as txt "% were married at the interview."
quietly summarize n_bmv1, meanonly
local a = r(sum)
quietly summarize n_both, meanonly
local b = r(sum)
quietly summarize n_amb, meanonly
local b = `b' + r(sum)
di as txt "Cohabiting couples who both moved whose householder moved in within 12 months"
di as txt "  (MOVEDIN = 1; should be close to 100%): " as res %5.1f 100 * `a' / `b' as txt "%"

* Benchmarks from the cohort, on T1's cells
local tb rsample & p_bany < . & f1_d1m < . & f1_d1c < .
quietly count if `tb'
if r(N) == 0 {
    di as error "No cells for the one-year follow-up: check MARRINYR and the years."
    exit 2000
}
foreach v in f1_d1m f1_d1c f1_d1t p_bany {
    quietly summarize `v' if `tb' [aw = pop]
    local m_`v' = r(mean)
}
local qbar  : display %9.6f `m_f1_d1m' / `m_p_bany'
local cbar  : display %9.6f `m_f1_d1c' / `m_p_bany'
local rbar  : display %9.6f `m_f1_d1t' / `m_p_bany'
local qbar3 : display %9.6f 3 * `m_f1_d1m' / `m_p_bany'
foreach s in qbar cbar rbar qbar3 {
    local `s' = strtrim("``s''")
}
quietly summarize p_mstay if year >= 2008 & rsample & p_new < . [aw = pop]
local a = r(mean)
quietly summarize p_new if year >= 2008 & rsample & p_mstay < . [aw = pop]
local lam = `a' / r(mean)
di as txt _n "Benchmarks: the average couple. Of cohabiting couples who set up a home together"
di as txt "in c (both moved, any origin), the share seen in that home in c+1:"
di as txt "  married in the past 12 months (qbar)             " as res %6.3f `qbar'
di as txt "  still cohabiting (cbar)                          " as res %6.3f `cbar'
di as txt "  together in that home, married or not (rbar)     " as res %6.3f `rbar'
di as txt "  The rest split up, moved again (together or apart) or left the unit."
di as txt "Newlyweds who lived together in their home a year before, per new cohabitation,"
di as txt "  same years (a steady-state ratio, all durations): " as res %6.3f `lam'
di as txt "For comparison, 40% of first premarital cohabitations in the 2006-10 NSFG had"
di as txt "  turned into marriages within 3 years (Copen, Daniels and Mosher 2013)."
* The same for renters (T1r, T3r), on T1r's cells
local tbr rsample & p_bany_r < . & p_both_r < . & f1_d1m_r < . & f1_d1c_r < .
foreach v in f1_d1m_r f1_d1c_r f1_d1t_r p_bany_r {
    quietly summarize `v' if `tbr' [aw = pop]
    local m_`v' = r(mean)
}
local qbar_r : display %9.6f `m_f1_d1m_r' / `m_p_bany_r'
local rbar_r : display %9.6f `m_f1_d1t_r' / `m_p_bany_r'
foreach s in qbar_r rbar_r {
    local `s' = strtrim("``s''")
}
quietly summarize p_bany_r if `tbr' [aw = pop]
local a = r(mean)
quietly summarize p_bany if `tbr' [aw = pop]
di as txt "Renters only (rented homes), T1r's cells:"
di as txt "  married in the past 12 months (qbar_r)           " as res %6.3f `qbar_r'
di as txt "  together in that home, married or not (rbar_r)   " as res %6.3f `rbar_r'
di as txt "  Rented homes' share of couples who both moved:   " as res %5.1f 100 * `a' / r(mean) ///
    as txt "%"

*==============================================================================
* 4. Rows
*    U  same year:   y and x in c
*    T  one year:    y in c+1 (the cohort that set up a home in c), x in c
*    M  three years: y in c+1, c+2, c+3 or summed, x in c (M4: summed c to c+2)
*    N  one year:    all newlyweds in c+1 (placebo: c-1), x = new cohabitations
*                    in c; every N row on the same cells (s_n)
*    Rent as in new_cohab_desc.do's main results: log rent in c, c-1 and c-2
*    (rents: rent_t rent_t1 rent_t2) in every regression, y's and x's alike,
*    and every slope is the one on rent_t, rent in c with rent in c-1 and c-2
*    held fixed (T7-T8 hold rent in c+1 fixed too). Fixed effects as in its
*    main results' rung 5: unit x age and division x year (of c) x age, no
*    MIGPUMA vintage effects (vintfe = 0). The division x year effects equal
*    division x year x age effects of the outcome year, since the follow-up
*    gap is fixed in a row.
*==============================================================================
di as txt _n "{hline 78}" _n "4. Rows" _n "{hline 78}"
di as txt "Rent: `mainrent' in c, c-1 and c-2; slopes on rent in c, with c-1 and c-2 held fixed."
di as txt "Fixed effects: `fe'."
di as txt "Weights: people aged `alo'-`ahi' in the cell in c. SEs clustered by unit."
di as txt "Slopes are per 1,000 people per log point of rent in c (b/10: about 10% higher rent)."

* The key regressions written out (the coefficient on rent_t is each row's
* slope); the rows below rerun them with their ratios
gen byte s_u2 = rsample & p_both < . & p_mboth < .
gen byte s_t1 = rsample & p_both < . & f1_d1m < .
di as txt _n "First stage: new couples who both moved, from different places (U2's cells)"
reghdfe p_both `rents' if s_u2 [aw = pop], absorb(`fe') vce(cluster metro)
di as txt _n "U2: newlyweds who both moved, from different places, same year and cells"
reghdfe p_mboth `rents' if s_u2 [aw = pop], absorb(`fe') vce(cluster metro)
di as txt _n "First stage on T1's cells (cohort years with a follow-up year)"
reghdfe p_both `rents' if s_t1 [aw = pop], absorb(`fe') vce(cluster metro)
di as txt _n "T1: the cohort's marriages one year later (married in c+1, home set up in c)"
reghdfe f1_d1m `rents' if s_t1 [aw = pop], absorb(`fe') vce(cluster metro)

tempname H
postfile `H' str4 id str2 sec str10 dep str10 xvar str80 spec str5 coef double(b se p) ///
    long(N G) double(ymean xmean bench expect texp mde lo hi) byte settype ///
    double(fsF pbench) int(ylo yhi) using "`outdir'/ncm_results`tag'.dta", replace

di as txt _n "U. The same year: does marrying at move-in fall as cohabiting rises?"
_ratio p_mnew p_new `rents', h(`H') id(U1) sec(U) absorb(`fe') w(pop) bench(-1) ///
    spec("Newlyweds who began living together in the year / new cohabitations")
_ratio p_mboth p_both `rents', h(`H') id(U2) sec(U) absorb(`fe') w(pop) bench(-1) ///
    spec("Newlyweds who both moved, different places / new couples who both moved")
_ratio p_unew p_new `rents', h(`H') id(U3) sec(U) absorb(`fe') w(pop) bench(1) ///
    spec("All who began living with a partner / new cohabitations")
_ratio p_jboth p_both `rents', h(`H') id(U4) sec(U) absorb(`fe') w(pop) bench(1) ///
    spec("All who set up a home together, different places / new couples")
_ratio p_mprior p_new `rents', h(`H') id(U5) sec(U) absorb(`fe') w(pop) ///
    spec("Newlyweds who lived together a year before / new cohabitations")
_ratio p_mall p_new `rents', h(`H') id(U6) sec(U) absorb(`fe') w(pop) ///
    spec("All newlyweds living with their spouse / new cohabitations")

di as txt _n "T. One year later: couples who set up a home together in c, seen in c+1"
_ratio f1_d1m p_both `rents', h(`H') id(T1) sec(T) absorb(`fe') w(pop) bench(`qbar') ///
    spec("c+1: married in the past year / new couples who both moved in c")
_ratio f1_d1c p_both `rents', h(`H') id(T2) sec(T) absorb(`fe') w(pop) bench(`cbar') ///
    spec("c+1: still cohabiting / new couples who both moved in c")
_ratio f1_d1t p_both `rents', h(`H') id(T3) sec(T) absorb(`fe') w(pop) bench(`rbar') ///
    spec("c+1: together in that home, T1 + T2 / new couples who both moved in c")
_ratio f1_d1o p_both `rents', h(`H') id(T4) sec(T) absorb(`fe') w(pop) ///
    spec("c+1: married when they moved in (check on U2) / new couples in c")
_ratio f1_d1m p_bany `rents', h(`H') id(T5) sec(T) absorb(`fe') w(pop) bench(`qbar') ///
    spec("T1 / cohabiting couples who both moved in c, any origin")
_ratio f1_d1t p_bany `rents', h(`H') id(T6) sec(T) absorb(`fe') w(pop) bench(`rbar') ///
    spec("T3 / cohabiting couples who both moved in c, any origin")
_ratio f1_d1m p_both `rents' rent_f1, h(`H') id(T7) sec(T) absorb(`fe') w(pop) bench(`qbar') ///
    spec("T1, holding rent in c+1 fixed")
_ratio f1_d1t p_both `rents' rent_f1, h(`H') id(T8) sec(T) absorb(`fe') w(pop) bench(`rbar') ///
    spec("T3, holding rent in c+1 fixed")
_ratio f1_d1m_r p_both_r `rents', h(`H') id(T1r) sec(T) absorb(`fe') w(pop) ///
    bench(`qbar_r') spec("T1, rented homes: c+1 married / new couples who both moved in c")
_ratio f1_d1t_r p_both_r `rents', h(`H') id(T3r) sec(T) absorb(`fe') w(pop) ///
    bench(`rbar_r') spec("T3, rented homes: c+1 together in that home / new couples in c")

di as txt _n "M. Up to three years later"
_ratio f1_mstay p_both `rents', h(`H') id(M1) sec(M) absorb(`fe') w(pop) bench(`qbar') ///
    spec("c+1: married after living in the home together / new couples in c")
_ratio f2_mstay p_both `rents', h(`H') id(M2) sec(M) absorb(`fe') w(pop) bench(`qbar') ///
    spec("c+2: the same")
_ratio f3_mstay p_both `rents', h(`H') id(M3) sec(M) absorb(`fe') w(pop) bench(`qbar') ///
    spec("c+3: the same")
_ratio cum_mstay cum_both `rents', h(`H') id(M4) sec(M) absorb(`fe') w(pop) bench(`qbar3') ///
    spec("c+1 to c+3 summed / new couples in c to c+2 summed")
_ratio f1_cstay p_both `rents', h(`H') id(M5) sec(M) absorb(`fe') w(pop) bench(`cbar') ///
    spec("c+1: cohabiting, both in the home a year before / new couples in c")
_ratio f2_cstay p_both `rents', h(`H') id(M6) sec(M) absorb(`fe') w(pop) ///
    spec("c+2: the same")
_ratio f3_cstay p_both `rents', h(`H') id(M7) sec(M) absorb(`fe') w(pop) ///
    spec("c+3: the same")
_ratio cum_mall p_both `rents', h(`H') id(M8) sec(M) absorb(`fe') w(pop) bench(`qbar3') ///
    spec("All newlyweds, c to c+3 summed / new couples in c")

di as txt _n "N. All newlyweds one year later, wherever they live"
* One set of cells for every N row, so they compare directly: cohort years with
* newlyweds in c-1 and c+1 (c = 2009 on), the aged outcome, rent in c+1 and both
* halves' counts. x = p_new, per 1,000 people like y (not h_new, per 1,000 at
* risk), so theta is newlyweds per new cohabitant. Each partner counts once in
* y and in x, so an extra couple adds at most 1 per cohabitant: theta above 1
* can't come from the extra couples marrying.
gen byte s_n = rsample & p_new < . & f1_mall < . & l1_mall < . & a1_mall < . ///
    & rent_f1 < . & p_new_h0 < . & p_new_h1 < .
_ratio f1_mall p_new `rents' if s_n, h(`H') id(N1) sec(N) absorb(`fe') w(pop) bench(`qbar') ///
    spec("c+1: all newlyweds living with their spouse / new cohabitations in c")
_ratio f1_mall p_new `rents' rent_f1 if s_n, h(`H') id(N2) sec(N) absorb(`fe') w(pop) ///
    bench(`qbar') spec("N1, holding rent in c+1 fixed")
_ratio a1_mall p_new `rents' if s_n, h(`H') id(N3) sec(N) absorb(`fe') w(pop) bench(`qbar') ///
    spec("N1, among the same people one year older in c+1")
_ratio l1_mall p_new `rents' if s_n, h(`H') id(N4) sec(N) absorb(`fe') w(pop) ///
    spec("Placebo: c-1 newlyweds / new cohabitations in c (should be about 0)")
_ratio dfl_mall p_new `rents' if s_n, h(`H') id(N5) sec(N) absorb(`fe') w(pop) bench(`qbar') ///
    spec("N1 - N4: c+1 less c-1 newlyweds / new cohabitations in c")

* Benchmarks: the slope of c+1 newlyweds on new cohabitations that rent in c
* doesn't predict (rent in c, c-1 and c-2 held fixed), the "other couples".
* N0, OLS: sampling error in the cells' p_new biases it toward 0 (y comes from
* another year's sample, so the error is classical), and it mixes every other
* source of variation in p_new (in-migration, demographic shifts), each with its
* own tie to marriages. So N1 against N0 is a Hausman-type contrast: a gap can
* come from measurement error or from rent reaching marriages another way, not
* only from different marriage rates.
* N6: the odd-SERIAL half's p_new instrumented by the even half's. The halves'
* sampling errors are independent, so this removes the bias toward 0. Its x
* slope is the reliability of a half-sample p_new within cells; a weak first
* stage means little of p_new's within-cell variation is more than noise.
di as txt _n "N0: OLS benchmark, c+1 newlyweds on new cohabitations in c, rent held fixed"
reghdfe f1_mall p_new `rents' if s_n [aw = pop], absorb(`fe') vce(cluster metro)
tempvar so
gen byte `so' = e(sample)
local ob  = _b[p_new]
local ose = _se[p_new]
local op  = 2 * ttail(e(df_r), abs(`ob' / `ose'))
local oN  = e(N)
local oG  = e(N_clust)
quietly summarize f1_mall if `so' [aw = pop]
local oym = r(mean)
quietly summarize p_new if `so' [aw = pop]
local oxm = r(mean)
quietly summarize year if `so', meanonly
post `H' ("N0") ("N") ("f1_mall") ("p_new") ///
    ("Benchmark: OLS of N1's y on new cohabitations in c, rent held fixed") ("ols") ///
    (`ob') (`ose') (`op') (`oN') (`oG') (`oym') (`oxm') (.) (.) (.) (2.8 * `ose') ///
    (.) (.) (.) (.) (.) (r(min)) (r(max))
drop `so'
_ratio f1_mall p_new_h1 p_new_h0 `rents' if s_n, h(`H') id(N6) sec(N) absorb(`fe') w(pop) ///
    spec("Benchmark: N0 with odd-half p_new instrumented by even-half p_new")
postclose `H'

*==============================================================================
* 4b. D rows: couples by how long they have lived in their home
*    Groups, in c+1, among householder couples who both lived in the home a
*    year before and were unmarried then (cohabiting, or married in the past
*    12 months): 1 new renters (home set up 13-23 months before), 2
*    established renters and 3 established owners (home set up 2+ years
*    before). y: each group's marriage rate in c+1 (f1_rnr, f1_rer, f1_reo).
*    Rent in c can't change who entered the established groups (they lived
*    together before c), so their slopes measure rent's association with
*    marriage apart from the extra couples: its direct effect, and whatever
*    rent stands in for. New renters' slope adds the extra couples:
*        new - established = s x (q1 - q0) + (difference in direct effects)
*    with s the share of the new cohort that rent adds per log point. Owners
*    pay no rent, so their slope is the boom channel (plus housing wealth);
*    established renters' adds the cost of continuing-tenant rents.
*    Stacked: one row per cell x group, each group with its own unit x age and
*    division x year x age effects and its own slopes (so the slopes equal
*    separate regressions), clustered by unit, so the differences have SEs.
*    Weights: the weighted couples (people) behind each rate. Every row is on
*    cells with all three rates (s_d).
*      D1   market rent (`mainrent') in c, c-1 and c-2: each group's slope on
*           rent in c and the three differences
*      D1s  D1 as a subtraction: the established group's slope is taken as
*           rent's direct effect on new couples too, so
*               q1 = q0 + (new - established) / s,
*           the extra couples' marriage rate in c+1 (q0: new renters' mean
*           rate). s = slope of p_both_r (the extra couples) / mean p_bany_r
*           (the pool they join), both in rented homes and per 1,000 people,
*           on the same cells: renters, as q0 is. The stack gets p_both_r as
*           a fourth group (weighted by people), so Cov(new - established,
*           slope of p_both_r) is estimated and the Fieller set for q1 counts
*           s's error. Done twice: less established renters (same tenure;
*           their slope also carries continuing-tenant rents, which new
*           renters don't pay: they sign at market rent), and less
*           established owners (the boom channel alone).
*    Results: ncm_dresults (one row per slope, difference or implied rate).
*==============================================================================
di as txt _n "{hline 78}" _n "4b. D rows: couples by time in their home" _n "{hline 78}"
capture erase "`outdir'/ncm_dresults`tag'.dta"
gen byte s_d = rsample & f1_rnr < . & f1_rer < . & f1_reo < .
quietly count if s_d
local nd = r(N)
if `nd' == 0 di as txt "No cells with all three D rates: no D rows."
else {
    tempname D
    postfile `D' str4 id str60 spec str40 term double(b se p) long(N G) ///
        double(lo hi) byte settype using "`outdir'/ncm_dresults`tag'.dta", replace

    * Descriptives on D1's cells
    di as txt "D1 cells: " `nd' ". Marriage rates in c+1 (weighted by the couples behind them):"
    foreach g in nr er eo {
        quietly summarize f1_r`g' if s_d [aw = f1_w`g']
        local m_`g' = r(mean)
        quietly summarize f1_w`g' if s_d, meanonly
        local n_`g' = r(sum)
    }
    di as txt "  new renters          " as res %6.3f `m_nr' as txt "   (weighted people " ///
        as res %12.0fc `n_nr' as txt ")"
    di as txt "  established renters  " as res %6.3f `m_er' as txt "   (weighted people " ///
        as res %12.0fc `n_er' as txt ")"
    di as txt "  established owners   " as res %6.3f `m_eo' as txt "   (weighted people " ///
        as res %12.0fc `n_eo' as txt ")"
    * Leakage: new couples of c (one partner moved into a home the householder
    * had lived in for 13+ months) against the established groups in c+1. An
    * upper bound on their share, since some split or move by c+1.
    quietly xtset g_ma year
    gen double _f1er = F1.n_e2c_r + F1.n_e2m_r
    gen double _f1eo = F1.n_e2c_o + F1.n_e2m_o
    foreach t in r o {
        quietly summarize n_lk_`t' if s_d, meanonly
        local a = r(sum)
        quietly summarize _f1e`t' if s_d, meanonly
        local lk_`t' = `a' / r(sum)
    }
    drop _f1er _f1eo
    di as txt "Leakage, at most: new couples of c as a share of the established groups in c+1:"
    di as txt "  renters " as res %5.1f 100 * `lk_r' as txt "%, owners " ///
        as res %5.1f 100 * `lk_o' as txt "%"
    * The pool the extra couples join: every cohabiting couple who both moved
    * into a rented home (p_bany_r), per 1,000 people, on D1's cells
    quietly summarize p_bany_r if s_d & p_both_r < . [aw = pop]
    local pool = r(mean)

    preserve
        keep metro agegrp year division s_d `rents' f1_rnr f1_rer f1_reo ///
            f1_wnr f1_wer f1_weo p_both_r pop
        rename (f1_rnr f1_rer f1_reo p_both_r f1_wnr f1_wer f1_weo pop) ///
            (rate1 rate2 rate3 rate4 wt1 wt2 wt3 wt4)
        quietly reshape long rate wt, i(metro agegrp year) j(grp)
        local dabs metro#agegrp#grp division#year#agegrp#grp
        * Group-specific regressors: x_g1-x_g4 (group 4, p_both_r, is for D1s)
        local d1x
        local d4x
        foreach v of local rents {
            forvalues g = 1/4 {
                quietly gen double `v'_g`g' = `v' * (grp == `g')
                if `g' <= 3 local d1x `d1x' `v'_g`g'
                local d4x `d4x' `v'_g`g'
            }
        }

        * D1: the three groups
        di as txt _n "D1: marriage rates in c+1 on market rent (`mainrent') in c, c-1 and c-2"
        quietly reghdfe rate `d1x' if s_d & grp <= 3 [aw = wt], absorb(`dabs') ///
            vce(cluster metro)
        _d1post `D' D1 "Market rent (`mainrent') in c"

        * D1s: the subtraction, with p_both_r as the fourth group
        quietly reghdfe rate `d4x' if s_d [aw = wt], absorb(`dabs') vce(cluster metro)
        local sb  = _b[rent_t_g4]
        local ssb = _se[rent_t_g4]
        local sh  = `sb' / `pool'
        local psb = 2 * ttail(e(df_r), abs(`sb' / `ssb'))
        di as txt _n "D1s: D1 as a subtraction. Rent's direct effect, measured on couples together"
        di as txt "before c, is taken out of new renters' slope; what is left is s x (q1 - q0)."
        di as txt "    s, share of the new renter cohort rent adds per log point: " as res %6.3f ///
            `sh' as txt " (" as res %5.3f `ssb' / `pool' as txt "), p " as res %5.3f `psb'
        di as txt "        (p_both_r slope " as res %6.3f `sb' as txt " over mean p_bany_r " ///
            as res %6.2f `pool' as txt ", per 1,000 people)"
        di as txt "    q0, new renters' mean marriage rate in c+1:          " as res %6.3f `m_nr'
        quietly lincom rent_t_g1 - rent_t_g2
        local imp = -`m_nr' * `sh'
        local tsd = `imp' / r(se)
        di as txt "    If the extra couples never married (q1 = 0), new - established would be"
        di as txt "    about " as res %6.3f `imp' as txt " (= -q0 x s): " as res %4.1f `tsd' ///
            as txt " SE of new - established renters."
        post `D' ("D1s") ("Subtraction: q1 = q0 + (new - established) / s") ///
            ("s (share added per log point)") (`sh') (`ssb' / `pool') (`psb') ///
            (e(N)) (e(N_clust)) (.) (.) (.)
        post `D' ("D1s") ("Subtraction: q1 = q0 + (new - established) / s") ///
            ("q0 (new renters' mean rate)") (`m_nr') (.) (.) (e(N)) (e(N_clust)) ///
            (.) (.) (.)
        _dsub `D' "established renters" rent_t_g2 `pool' `m_nr'
        _dsub `D' "established owners" rent_t_g3 `pool' `m_nr'
    restore
    postclose `D'
}
drop s_d

*==============================================================================
* 5. Summary
*==============================================================================
di as txt _n "{hline 78}" _n "5. Summary" _n "{hline 78}"
use "`outdir'/ncm_results`tag'.dta", clear
label var coef    "fs: slope of x; rf: slope of y; theta: y slope / x slope"
label var dep     "y (rf, theta) or x (fs)"
label var xvar    "x (rf, theta) or the regressor (fs)"
label var bench   "Benchmark theta"
label var expect  "y slope the benchmark implies (bench x slope of x)"
label var texp    "expect / SE of y's slope"
label var mde     "2.8 x SE: minimum detectable slope (80% power, 5%)"
label var lo      "Fieller 95% set: lower bound (or end of the excluded interval)"
label var hi      "Fieller 95% set: upper bound (or start of the excluded interval)"
label var settype "1 [lo, hi]; 2 outside (lo, hi); 3 every value"
label var fsF     "First-stage F (slope of x / its SE, squared)"
label var pbench  "p-value of theta = bench"
label var ylo     "First cohort year c in the sample"
label var yhi     "Last cohort year c in the sample"
save "`outdir'/ncm_results`tag'.dta", replace
export delimited using "`outdir'/ncm_results`tag'.csv", replace
preserve
    keep if coef == "fs"
    keep id b se
    rename (b se) (bx sex)
    tempfile fsr
    save `fsr'
restore
preserve
    keep if coef == "theta"
    keep id b lo hi settype pbench
    rename b theta
    tempfile thr
    save `thr'
restore
preserve
    keep if coef == "ols"
    keep id spec b se p N G ymean xmean
    tempfile olr
    save `olr'
restore
keep if coef == "rf"
drop lo hi settype pbench                         // empty in the rf rows; theta's come next
merge 1:1 id using `fsr', nogen
merge 1:1 id using `thr', nogen
gen str26 set95 = ""
replace set95 = "every value" if settype == 3
replace set95 = "[" + strtrim(string(lo, "%7.2f")) + ", " + strtrim(string(hi, "%7.2f")) ///
    + "]" if settype == 1
replace set95 = "outside (" + strtrim(string(lo, "%7.2f")) + ", " ///
    + strtrim(string(hi, "%7.2f")) + ")" if settype == 2
* Order: by section, then row number; renter rows (T1r, T3r) after T8
gen byte _rr = substr(id, -1, 1) == "r"
gen int ord = real(substr(id, 2, length(id) - 1 - _rr)) + 10 * _rr + 100 * (sec == "T") ///
    + 200 * (sec == "M") + 300 * (sec == "N")
drop _rr
sort ord
gen str44 row = substr(spec, 1, 44)
format b se expect mde bx sex theta bench %7.3f
format p texp pbench %5.2f
format fsF %5.1f
format ymean %7.2f
di as txt _n "A. Follow-up slopes: y on rent in c (rent in c-1 and c-2 held fixed), per 1,000"
di as txt "people per log point."
di as txt "ymean: mean of y. expect: the y slope the benchmark implies; texp = expect / se;"
di as txt "mde = 2.8 x se, the smallest slope the row would detect 80% of the time."
list id row b se p ymean bench expect texp mde, noobs abbreviate(8) sepby(sec)
di as txt _n "B. Translation ratios: theta = y slope / x slope, extra y per extra new couple."
di as txt "bx, sex: the first stage (slope of x and SE); fsF: its F; set95: Fieller 95% set;"
di as txt "pbench: p-value of theta = bench."
list id row bx sex fsF theta set95 bench pbench, noobs abbreviate(8) sepby(sec)
preserve
    use `olr', clear
    if _N > 0 {
        format b se %7.3f
        format p %5.2f
        format ymean xmean %7.2f
        di as txt _n "C. OLS benchmark for the N rows: slope of c+1 newlyweds on new cohabitations"
        di as txt "in c (rent in c, c-1 and c-2 held fixed). Compare with N6 (the same slope, rid"
        di as txt "of sampling error) and with N1's theta."
        list id b se p N G ymean xmean, noobs abbreviate(8)
    }
restore
capture confirm file "`outdir'/ncm_dresults`tag'.dta"
if !_rc {
    preserve
        use "`outdir'/ncm_dresults`tag'.dta", clear
        if _N > 0 {
            export delimited using "`outdir'/ncm_dresults`tag'.csv", replace
            format b se lo hi %8.4f
            format p %5.2f
            di as txt _n "D. Couples by time in their home. D1: marriage rates in c+1 on rent in c,"
            di as txt "per log point. D1s: the subtraction, q1 = q0 + (new - established) / s, the"
            di as txt "extra couples' marriage rate in c+1; lo, hi: its Fieller 95% set (settype 2:"
            di as txt "every value outside (lo, hi); 3: every value); p of q1: q1 = 0."
            list id term b se p lo hi settype N G, noobs abbreviate(8) sepby(id)
        }
    restore
}

di as txt _n "Reading the summary"
di as txt "  Associations, not effects of rent. c: the year the couples moved in. Slopes are"
di as txt "    on log rent in c, with rent in c-1 and c-2 held fixed, as in new_cohab_desc.do's"
di as txt "    main results (rung 5). Each partner aged `alo'-`ahi' counts once, in their own"
di as txt "    age group."
di as txt "  U, same year. theta = -1 (U1, U2): each extra cohabiting couple replaces a"
di as txt "    couple who would have married and moved in together; 0: none does."
di as txt "    U3, U4: 1 = each extra cohabiting couple is an extra couple; 0 = none is."
di as txt "  T, one year later, same homes. theta near its benchmark: the extra couples"
di as txt "    marry (T1) or stay together (T3) like the average couple who set up a home"
di as txt "    together; near 0: they don't. T5-T6 use every cohabiting couple who both"
di as txt "    moved as x, matching the cohort exactly; T7-T8 hold rent in c+1 fixed."
di as txt "    T1r, T3r: T1 and T3 in rented homes only, where rent adds new couples;"
di as txt "    benchmarks qbar_r, rbar_r from renters. Compare their theta and texp"
di as txt "    with T1's and T3's: dropping owned homes should sharpen the row, not"
di as txt "    change what it estimates."
di as txt "  M: qbar per year is a rough reference beyond c+1 (couples who move again drop"
di as txt "    out of the same-home measures)."
di as txt "  N, all newlyweds in c+1 wherever they live, per new cohabitation in c, on one"
di as txt "    set of cells. qbar is a lower bound here (it counts only same-home"
di as txt "    marriages). theta above 1 can't be the extra couples marrying."
di as txt "    N4 is a placebo: the new couples of c can't marry in c-1, so its theta"
di as txt "    should be about 0. If it is close to N1's, N1 reflects high-rent years"
di as txt "    being high-marriage years, not conversion; N5 (N1 - N4) nets that out."
di as txt "    N0 (OLS, part C) and N6 (split-half IV) are the slope on new cohabitations"
di as txt "    that rent in c doesn't predict. N0 is biased toward 0 by sampling error,"
di as txt "    N6 isn't; N6's x slope is the reliability of a half-sample p_new. N1 vs"
di as txt "    N6 differing can mean different marriage rates or rent reaching marriages"
di as txt "    another way; N4 tells which is likelier."
di as txt "  D, marriage rates in c+1 by group (part D). Established groups formed"
di as txt "    before c, so their slopes are rent's association with marriage apart"
di as txt "    from the extra couples. new - established = s x (q1 - q0) + the"
di as txt "    difference in direct effects. Established renters - owners: the cost of"
di as txt "    continuing-tenant rents over the boom channel (owners pay no rent)."
di as txt "  D1s, the subtraction. Assume rent's direct effect is the same for new"
di as txt "    couples as for the established group; then q1 = q0 + (new - established)"
di as txt "    / s is the extra couples' marriage rate in c+1, s and q0 both from"
di as txt "    renters. q1 near q0: they marry like other new couples; near 0: they"
di as txt "    don't marry. The log prints what new - established would be at q1 = 0"
di as txt "    and how many SEs that is: well below 2 and the subtraction can't tell"
di as txt "    the two apart. Less renters and less owners bracket the direct effect:"
di as txt "    renters share the tenure but pay continuing-tenant rents, which lag the"
di as txt "    market rents new renters sign at; owners pay none. The assumption fails"
di as txt "    if rent's direct effect differs for couples who just set up a home."
di as txt "  texp well below 2: the row can't tell its benchmark from zero, whatever its p."
di as txt "  A set 'outside (lo, hi)' or 'every value': the first stage isn't significant"
di as txt "    on that row's cells, so the data don't bound theta."
di as txt "  ncm_cells`tag'.dta has every variable, so any row can be rerun by hand:"
di as txt "    reghdfe y `rents' [controls] [aw = pop], absorb(`fe') vce(cluster metro)"
di as txt "    (the slope is the coefficient on rent_t)"
di as txt _n "Finished " c(current_date) " " c(current_time)
log close ncm
