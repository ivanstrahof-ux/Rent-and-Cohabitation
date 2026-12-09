*==============================================================================
* cps_motive_marriage.do
* Do new cohabiting couples who moved in for cheaper housing marry at the same
* rate as other new couples? CPS ASEC, baselines 2008-2018 (follow-ups
* 2009-2019), with a check on baselines 2022-2025 (follow-ups 2023-2026).
* Stand-alone: reads one IPUMS CPS extract. Section 7 optionally reads
* new_cohab_desc.do's rent file (ncd_exposures).
*
* Background. In new_cohab_desc.do more couples move in together in a unit's
* high-rent years. new_cohab_marriage.do asks what becomes of those extra
* couples, but the ACS can't settle it, for two reasons:
*   1. The ACS doesn't follow couples. A year later, new couples can't be told
*      from established couples who relocated together.
*   2. Rent reaches marriage through other channels. Same-year newlyweds rise
*      with rent, and the N4 placebo (newlyweds in c-1) moves as much as the
*      c+1 follow-up, so comparing high- and low-rent cells mixes the extra
*      couples' marriage rate with rent's direct effect on everyone.
* The CPS ASEC answers both at the couple level:
*   - It asks every mover the main reason for moving (WHYMOVE). One answer is
*     "wanted cheaper housing"; from 2020 another is "relationship with
*     unmarried partner".
*   - Households in months-in-sample (MISH) 1-4 in March are interviewed
*     again the next March, in MISH 5-8, and IPUMS's CPSIDV links the same
*     people.
* So each new cohabiting couple is classified at baseline (is it new, and why
* did its mover move?) and followed a year later: married, still cohabiting,
* split, or lost. Cost-motivated and other new couples are compared in the
* same state and year, so rent's direct effect is common to both groups.
* Every estimate is descriptive: beta is a gap between two kinds of couples,
* not an effect of rent.
*
* Definitions (sections 2-3; cps_motive_notes.md has the details)
*   couple      two people in one household who name each other as unmarried
*               partner (PECOHAB, reciprocal), neither married spouse
*               present; at least one aged ages (bothage = 1: both are; the
*               main sample needs both)
*   type        from MIGRATE1, MIGSTA1, MIGCOUNTY1 (a mover: not in the same
*               house a year ago):
*                 1 one_in     exactly one partner moved
*                 2 both_diff  both moved, from different places (different
*                              state, or both counties known and different,
*                              or MIGRATE1 categories that imply different
*                              counties)
*                 3 both_same  both moved, not shown to come from different
*                              places: existing couples relocating or new
*                              neighbor couples; counted, not in the sample
*                 0 neither moved: not new
*               New couples: types 1 and 2 (as p_new in the ACS files).
*   motive      the mover's WHYMOVE (one_in) or either mover's (both_diff),
*               grouped by value-label text, in this priority:
*                 1 cost       wanted cheaper housing
*                 2 evict      foreclosure or eviction (cost_broad = 1 or 2)
*                 3 partner    relationship with unmarried partner (2020+)
*                 4 family     change in marital status, to establish own
*                              household, other family reasons
*                 5 other      everything else
*               alloc = 1 if QWHYMOVE flags an allocated reason for a mover
*               used.
*   follow-up   eligible: both partners have CPSIDV > 0 and MISH 1-4 at
*               baseline and the next ASEC is in the extract. Each partner is
*               found by CPSIDV in ASEC t+1, MISH 5-8, same sex, age 0-2
*               years older. Outcomes (eligible couples, mutually exclusive):
*                 married  both found, married to each other (SPLOC, MARST 1)
*                 cohab    both found, still partners (PECOHAB, or a SPLOC
*                          link with neither married spouse present)
*                 split    at least one found, not living together as
*                          partners or spouses (includes a partner who left)
*                 lost     neither found
*               found = at least one partner found. Main outcome: married
*               among found couples.
*
* Rows (section 5 on; results in cps_motive_results)
*   F   feasibility counts and shares (section 4; no regressions)
*   M1-M7  married on cost (LPM, reghdfe, SEs clustered by state):
*            M1 state + year FE, no controls (+ rent in t with section 7)
*            M2 M1 + couple controls X
*            M3 state x year FE + X (nets rent's direct effect within
*               state-year)
*            M4 metro (METFIPS, else state remainder) + division x year FE + X
*            M5 M2 with cost_broad
*            M6 M2 without couples whose reason was allocated
*            M7 M2, one_in couples only
*   R1-R2  M2 unweighted; M2 with at least one partner in ages
*   O1-O3  M2's specification for cohab and split (found couples) and lost
*          (eligible couples): does attrition differ by motive?
*   E1     2020+ check: cost vs partner couples, baselines extbase
*   L1-L2  section 7: cost on rent, all new couples (unit or state FE +
*          division x year FE; L2 with X)
*   D1     section 7: M2 + cost x (rent - its mean)
*
* Inputs, in root
*   extract   IPUMS CPS extract, Stata format with value labels, ASEC
*             samples 2008-2026 (each baseline year needs the next ASEC):
*             YEAR SERIAL PERNUM LINENO CPSID CPSIDP CPSIDV MISH ASECOVERP
*             ASECWT HFLAG STATEFIP COUNTY METFIPS RELATE AGE SEX RACE HISPAN
*             MARST SPLOC PECOHAB NCHILD YNGCH ELDCH EDUC EMPSTAT INCWAGE
*             INCTOT OWNERSHP MIGRATE1 MIGSTA1 MIGCOUNTY1 WHYMOVE QWHYMOVE
*             (ASECFLAG too if the extract also holds basic monthly samples)
*   rentfile  optional: new_cohab_desc.do's ncd_exposures<tag>.dta (path
*             relative to root), for section 7
*
* Output, in outdir: cps_motive_marriage.log; cps_motive_couples.dta (one row
* per baseline couple, every variable used); cps_motive_feas.dta (section 4's
* feasibility table); cps_motive_results.dta and .csv (one row per reported
* coefficient); cps_motive_tables.tex (booktabs + threeparttable).
*
* Packages: reghdfe and ftools.
*==============================================================================
clear
set more off
set linesize 200

* Settings
local root       "C:\Users\ivang\Desktop\Paper III Rent and Cohabitation"
local outdir     "cps_motive_out"    // output folder (created if missing)
local extract    ""                  // IPUMS CPS extract, e.g. "cps_00123.dta"
local firstbase  2008                // main baseline years: follow-ups through
local lastbase   2018                //   lastbase + 1 = 2019, as in the ACS files
local extbase    2022 2023 2024 2025 // baselines for the 2020+ check (section 6)
local ages       18 44               // age range: the main sample needs both partners in it
local minlinked  250                 // linked cost couples the main test needs (section 4)
local hflag14    "both"              // 2014 ASEC: both = keep both subsamples, ASECWT halved;
                                     //   0 = the 5/8 file only; 1 = the 3/8 file only
local pcpoint    "auto"              // what PECOHAB holds: auto (the reading with more
                                     //   reciprocal links), lineno or pernum
local rentfile   ""                  // optional, section 7: e.g.
                                     //   "new_cohab_out/ncd_exposures0010r.dta"
local rentvar    "lnR_all_l0"        // log rent in year t in rentfile
local rentlevel  "unit"              // unit (new_cohab_desc.do's units, state x year where a
                                     //   couple's unit has none) or state (state x year)

if !inlist("`hflag14'", "both", "0", "1") {
    di as error "hflag14 must be both, 0 or 1"
    exit 198
}
if !inlist("`pcpoint'", "auto", "lineno", "pernum") {
    di as error "pcpoint must be auto, lineno or pernum"
    exit 198
}
if !inlist("`rentlevel'", "unit", "state") {
    di as error "rentlevel must be unit or state"
    exit 198
}
if "`extract'" == "" {
    di as error "Set extract: the IPUMS CPS ASEC extract (see the header)."
    exit 198
}
foreach p in reghdfe ftools {
    capture which `p'
    if _rc {
        di as error "`p' not found: ssc install `p'"
        exit 199
    }
}
local alo : word 1 of `ages'
local ahi : word 2 of `ages'
cd "`root'"
capture mkdir "`outdir'"
capture confirm file "`extract'"
if _rc {
    di as error "`extract' not found in `root'"
    exit 601
}
local hasrent 0
if "`rentfile'" != "" {
    capture confirm file "`rentfile'"
    if _rc {
        di as error "rentfile `rentfile' not found in `root'. Leave rentfile empty to skip"
        di as error "section 7."
        exit 601
    }
    quietly describe using "`rentfile'", varlist
    local rvl `r(varlist)'
    foreach v in metro year `rentvar' {
        local ok : list v in rvl
        if !`ok' {
            di as error "`rentfile' has no `v'. Point rentfile at new_cohab_desc.do's"
            di as error "ncd_exposures<tag>.dta, or set rentvar."
            exit 111
        }
    }
    local hasrent 1
}

* Years to load: every baseline year and the year after it
local byears
forvalues y = `firstbase'/`lastbase' {
    local byears `byears' `y'
}
local byears `byears' `extbase'
local byears : list uniq byears
local lyears `byears'
foreach y of local byears {
    local lyears `lyears' `=`y'+1'
}
local lyears : list uniq lyears
local lyears : list sort lyears

capture log close cpm
log using "`outdir'/cps_motive_marriage.log", replace text name(cpm)
di as txt "Started " c(current_date) " " c(current_time)
di as txt "Extract: `extract'. Main baselines `firstbase'-`lastbase'; 2020+ check: `extbase'."
di as txt "Ages `alo'-`ahi'. ASEC years loaded: `lyears'."

*------------------------------------------------------------------------------
* Programs
*------------------------------------------------------------------------------
* _ptr ptr key newvar backvar: follows the pointer ptr (holding the target's
* key, lineno or pernum) within year x serial. newvar = the target's PERNUM
* where the target exists (and isn't the person); backvar = 1 if the target's
* ptr points back at the person's key. Keys duplicated within a household are
* left out of the lookup (and counted).
capture program drop _ptr
program define _ptr
    args ptr key newvar backvar
    tempfile T
    preserve
        quietly keep if `key' < . & `key' > 0
        quietly gen double _tk = `key'
        quietly gen double _tpernum = pernum
        quietly gen double _tptr = `ptr'
        keep year serial _tk _tpernum _tptr
        quietly duplicates tag year serial _tk, gen(_dup)
        quietly count if _dup
        if r(N) di as txt "  `key' duplicated within a household for " as res r(N) ///
            as txt " records; left out of the `ptr' lookup."
        quietly drop if _dup
        drop _dup
        quietly save `T'
    restore
    quietly gen double _tk = `ptr' if `ptr' > 0 & `ptr' < .
    quietly merge m:1 year serial _tk using `T', keep(master match)
    quietly gen double `newvar' = _tpernum if _merge == 3 & _tpernum != pernum
    quietly gen byte `backvar' = (_tptr == `key') if `newvar' < .
    drop _tk _tpernum _tptr _merge
end

* _getvar pvar var newvar: newvar = var of the person whose PERNUM is in pvar,
* same year and household
capture program drop _getvar
program define _getvar
    args pvar var newvar
    tempfile T
    preserve
        keep year serial pernum `var'
        rename (pernum `var') (`pvar' `newvar')
        quietly save `T'
    restore
    quietly merge m:1 year serial `pvar' using `T', keep(master match) nogen
end

* _geo: division (census divisions, from STATEFIP) and stateicp (ICPSR state
* code, which new_cohab_desc.do's state remainders use: 90000 + STATEICP)
capture program drop _geo
program define _geo
    capture drop division
    capture drop stateicp
    quietly gen byte division = .
    quietly replace division = 1 if inlist(statefip, 9, 23, 25, 33, 44, 50)
    quietly replace division = 2 if inlist(statefip, 34, 36, 42)
    quietly replace division = 3 if inlist(statefip, 17, 18, 26, 39, 55)
    quietly replace division = 4 if inlist(statefip, 19, 20, 27, 29, 31, 38, 46)
    quietly replace division = 5 if inlist(statefip, 10, 11, 12, 13, 24, 37, 45, 51, 54)
    quietly replace division = 6 if inlist(statefip, 1, 21, 28, 47)
    quietly replace division = 7 if inlist(statefip, 5, 22, 40, 48)
    quietly replace division = 8 if inlist(statefip, 4, 8, 16, 30, 32, 35, 49, 56)
    quietly replace division = 9 if inlist(statefip, 2, 6, 15, 41, 53)
    quietly gen int stateicp = .
    * Pairs: STATEFIP STATEICP
    local pairs 1 41 2 81 4 61 5 42 6 71 8 62 9 1 10 11 11 98 12 43 13 44 15 82 ///
        16 63 17 21 18 22 19 31 20 32 21 51 22 45 23 2 24 52 25 3 26 23 27 33 ///
        28 46 29 34 30 64 31 35 32 65 33 4 34 12 35 66 36 13 37 47 38 36 39 24 ///
        40 53 41 72 42 14 44 5 45 48 46 37 47 54 48 49 49 67 50 6 51 40 53 73 ///
        54 56 55 25 56 68
    local n : word count `pairs'
    forvalues i = 1(2)`n' {
        local f : word `i' of `pairs'
        local c : word `=`i'+1' of `pairs'
        quietly replace stateicp = `c' if statefip == `f'
    }
end

* _lpm: one regression, posted to the results file.
*     _lpm y x [controls] [if], h(handle) id(M1) sec(M) spec("...") ///
*         absorb(<FE>) [w(cw)] [extra(varlist)]
* reghdfe y x controls [pw = w], absorb(<FE>) vce(cluster statefip). Posts
* the coefficient on x and on each variable in extra, with its SE, p, N, the
* number of clusters, the x = 1 couples in the sample, the mean of y where
* x = 0 (weighted as the regression) and mde = 2.8 x SE (80% power, 5%).
capture program drop _lpm
program define _lpm
    syntax varlist(min=2 numeric fv) [if], H(name) ID(string) SEC(string) SPEC(string) ///
        ABSorb(string) [W(string) EXTRA(string)]
    gettoken y rest : varlist
    gettoken x ctl : rest
    marksample touse
    local wt
    if "`w'" != "" {
        markout `touse' `w'
        local wt [pw = `w']
    }
    capture quietly reghdfe `y' `x' `ctl' if `touse' `wt', absorb(`absorb') ///
        vce(cluster statefip)
    if _rc {
        noisily di as error "  `id': reghdfe of `y' failed (rc = " _rc ")"
        exit
    }
    tempvar s
    quietly gen byte `s' = e(sample)
    local N = e(N)
    local G = e(N_clust)
    local df = e(df_r)
    quietly count if `s' & `x' == 1
    local nx = r(N)
    local sw
    if "`w'" != "" local sw [aw = `w']
    quietly summarize `y' if `s' & `x' == 0 `sw'
    local y0 = r(mean)
    quietly summarize year if `s', meanonly
    local ylo = r(min)
    local yhi = r(max)
    foreach c in `x' `extra' {
        capture local b = _b[`c']
        if _rc continue
        local se = _se[`c']
        if `se' == 0 | `se' >= . continue
        local p = 2 * ttail(`df', abs(`b' / `se'))
        * Columns: id sec dep coef spec b se p N G nx ymean0 mde ylo yhi
        post `h' ("`id'") ("`sec'") ("`y'") ("`c'") ("`spec'") (`b') (`se') (`p') ///
            (`N') (`G') (`nx') (`y0') (2.8 * `se') (`ylo') (`yhi')
        di as txt "  " %-3s "`id'" " " %-11s "`c'" " b " as res %7.4f `b' as txt " (" ///
            as res %6.4f `se' as txt "), p " as res %5.3f `p' as txt "; N " as res `N' ///
            as txt ", `x' = 1: " as res `nx' as txt ", mean `y' (`x' = 0) " as res %5.3f ///
            `y0' as txt ", mde " as res %6.4f 2.8 * `se'
    }
    di as txt "      `spec'"
end

*==============================================================================
* 1. Load and checks
*    ASEC records for the baseline years and the year after each. 2014: the
*    ASEC was fielded in two subsamples (HFLAG = 1, the 3/8 file with the
*    redesigned income questions; HFLAG = 0, the 5/8 file), each weighted to
*    the whole population, so together they count it twice (IPUMS's 2014 3/8
*    file notes). hflag14 = both keeps both and halves ASECWT. Partner
*    pointers: PECOHAB names the cohabiting partner (IPUMS describes it as the
*    partner's line number; pcpoint = auto checks both readings), SPLOC the
*    spouse's PERNUM. Both should point back above 99% of the time.
*==============================================================================
di as txt _n "{hline 78}" _n "1. Load and checks" _n "{hline 78}"
local need year serial pernum lineno cpsid cpsidp cpsidv mish asecoverp asecwt hflag ///
    statefip county metfips relate age sex race hispan marst sploc pecohab nchild yngch ///
    eldch educ empstat incwage inctot ownershp migrate1 migsta1 migcounty1 whymove qwhymove
quietly describe using "`extract'", varlist
local xvl `r(varlist)'
local miss
foreach v of local need {
    local ok : list v in xvl
    if !`ok' local miss `miss' `v'
}
if "`miss'" != "" {
    di as error "`extract' lacks: `miss'"
    di as error "Revise the extract on IPUMS CPS to add them (variable names in lower case)."
    exit 111
}
local hasaf : list posof "asecflag" in xvl
local load `need'
if `hasaf' local load `load' asecflag
use `load' using "`extract'", clear
gen byte _keep = 0
foreach y of local lyears {
    quietly replace _keep = 1 if year == `y'
}
quietly keep if _keep
drop _keep
if `hasaf' {
    quietly count if asecflag != 1
    di as txt "Basic monthly records dropped (ASECFLAG != 1): " as res r(N)
    quietly keep if asecflag == 1
    drop asecflag
}
else di as txt "No ASECFLAG: every record is taken to be ASEC."
quietly levelsof year, local(have)
local nohave : list lyears - have
if "`nohave'" != "" di as txt "ASEC years not in the extract: `nohave'. Baselines before them have no follow-up."
di as txt _n "Records by year (ASECOVERP = 1: ASEC oversample)"
tab year asecoverp, missing

* 2014
quietly count if year == 2014
if r(N) {
    di as txt _n "2014 ASEC subsamples (HFLAG: 1 = 3/8 file, 0 = 5/8 file)"
    tab hflag if year == 2014, missing
    if "`hflag14'" == "both" {
        quietly replace asecwt = asecwt / 2 if year == 2014
        di as txt "hflag14 = both: both subsamples kept, ASECWT halved in 2014 so the year"
        di as txt "  isn't counted twice."
    }
    else {
        quietly drop if year == 2014 & hflag != `hflag14'
        di as txt "hflag14 = `hflag14': only HFLAG = `hflag14' kept in 2014; its weights are"
        di as txt "  already the whole population's."
    }
    * The two subsamples are separate IPUMS samples whose SERIALs can repeat:
    * offset the 3/8 file's so year x serial identifies a household
    capture isid year serial pernum
    if _rc {
        quietly recast long serial
        quietly replace serial = serial + 9000000 if year == 2014 & hflag == 1
        di as txt "2014: SERIAL + 9,000,000 for the 3/8 file, so households don't collide."
    }
    quietly summarize asecwt if year == 2014 & inrange(age, `alo', `ahi')
    local p14 = r(sum)
    quietly summarize asecwt if year == 2013 & inrange(age, `alo', `ahi')
    if r(sum) > 0 di as txt "Check: weighted people aged `alo'-`ahi', 2014 / 2013 = " as res ///
        %5.3f `p14' / r(sum) as txt " (should be close to 1)"
}

capture isid year serial pernum
if _rc {
    di as error "year x serial x pernum doesn't identify records. Check the extract (one"
    di as error "ASEC sample per year, plus the 2014 3/8 file)."
    exit 459
}

* Partner pointers
di as txt _n "PECOHAB read as a LINENO"
_ptr pecohab lineno pc_l pcb_l
di as txt "PECOHAB read as a PERNUM"
_ptr pecohab pernum pc_p pcb_p
di as txt "SPLOC (a PERNUM)"
_ptr sploc pernum sp_t spb
gen byte pc_has = pecohab > 0 & pecohab < .
gen byte sp_has = sploc > 0 & sploc < .
quietly count if pc_has
local npc = r(N)
quietly count if pcb_l == 1
local bl = r(N)
quietly count if pcb_p == 1
local bp = r(N)
di as txt _n "Records with a PECOHAB pointer: " as res `npc'
di as txt "  pointing back, read as LINENO: " as res `bl' as txt "; read as PERNUM: " as res `bp'
local pcmode `pcpoint'
if "`pcmode'" == "auto" local pcmode = cond(`bl' >= `bp', "lineno", "pernum")
di as txt "PECOHAB is read as: " as res "`pcmode'"
local pcs = cond("`pcmode'" == "lineno", "l", "p")
gen double pc_pernum = pc_`pcs' if pcb_`pcs' == 1
gen double sp_pernum = sp_t if spb == 1
gen byte pc_back = pcb_`pcs' == 1 if pc_has
gen byte pc_found = pc_`pcs' < . if pc_has
gen byte sp_back = spb == 1 if sp_has
gen byte sp_found = sp_t < . if sp_has
di as txt _n "Pointer reciprocity by year (share of pointers; pc_back and sp_back should"
di as txt "be above 0.99)"
tabstat pc_found pc_back sp_found sp_back, by(year) statistics(mean) format(%6.4f) nototal
quietly summarize pc_back
local rpc = r(mean)
quietly summarize sp_back
local rsp = r(mean)
di as txt "All years: PECOHAB " as res %6.4f `rpc' as txt ", SPLOC " as res %6.4f `rsp'
if `rpc' < 0.99 | `rsp' < 0.99 di as txt "WARNING: reciprocity below 0.99. Check pcpoint and the extract."
drop pc_l pcb_l pc_p pcb_p sp_t spb pc_has sp_has

* Link keys
gen byte haskey = cpsidv > 0 & cpsidv < .
di as txt _n "Share of records with a nonzero CPSIDV, by MISH (rows) and ASECOVERP (columns)."
di as txt "Oversample records (ASECOVERP = 1) are expected to have none: they count at"
di as txt "baseline only."
tabulate mish asecoverp, summarize(haskey) means missing
format cpsidv cpsidp cpsid %20.0f
tempfile persons
quietly save `persons'

*==============================================================================
* 2. New cohabiting couples at baseline (March of year t)
*    One row per couple: two people in a household naming each other as
*    unmarried partner (reciprocal PECOHAB), neither married spouse present.
*    Suffix 1 and 2: the partner with the lower and the higher PERNUM.
*==============================================================================
di as txt _n "{hline 78}" _n "2. New cohabiting couples at baseline" _n "{hline 78}"
gen byte _b = 0
foreach y of local byears {
    quietly replace _b = 1 if year == `y'
}
quietly keep if _b & pc_pernum < .
drop _b
quietly count if marst == 1
di as txt "Partner records married, spouse present (left out): " as res r(N)
quietly drop if marst == 1
local pv pernum lineno cpsidv mish asecoverp asecwt relate age sex race hispan marst ///
    nchild yngch eldch educ empstat incwage inctot ownershp migrate1 migsta1 migcounty1 ///
    whymove qwhymove
tempfile p2
preserve
    keep year serial `pv'
    foreach v of local pv {
        rename `v' `v'2
    }
    quietly save `p2'
restore
quietly keep if pc_pernum > pernum
gen double pernum2 = pc_pernum
keep year serial statefip county metfips `pv' pernum2
foreach v of local pv {
    rename `v' `v'1
}
quietly merge 1:1 year serial pernum2 using `p2', keep(match) nogen
di as txt "Cohabiting couples, both records kept: " as res _N

* Ages: at least one partner in ages; bothage = both are
gen byte in1 = inrange(age1, `alo', `ahi')
gen byte in2 = inrange(age2, `alo', `ahi')
quietly keep if in1 | in2
gen byte bothage = in1 & in2
label var bothage "Both partners aged `alo'-`ahi'"

* Type. A mover: MIGRATE1 2-6 (different house, place not reported; within
* the county; another county in the state; another state; abroad). A stayer:
* MIGRATE1 1 (same house). Checked against the value labels.
local mlab : value label migrate1
if "`mlab'" != "" {
    local l1 : label `mlab' 1
    local l3 : label `mlab' 3
    local l5 : label `mlab' 5
    local l6 : label `mlab' 6
    di as txt "MIGRATE1 labels: 1 `l1'; 3 `l3'; 5 `l5'; 6 `l6'"
    if strpos(lower("`l1'"), "same house") == 0 | strpos(lower("`l6'"), "abroad") == 0 {
        di as error "MIGRATE1's codes aren't the ones this file expects (1 same house ... 6 abroad)."
        exit 459
    }
}
else di as txt "MIGRATE1 has no value labels: codes taken as 1 same house ... 6 abroad."
forvalues k = 1/2 {
    gen byte mv`k' = inrange(migrate1`k', 2, 6)
    gen byte st`k' = migrate1`k' == 1
}
* Different places: different states a year ago (both known), or the same
* state and both counties known and different, or MIGRATE1 categories that
* can't share a county (3 within county, 4 another county in the state, 5
* another state, 6 abroad: any two different ones)
gen byte dst = inrange(migsta11, 1, 56) & inrange(migsta12, 1, 56) & migsta11 != migsta12
gen byte dco = migsta11 == migsta12 & inrange(migsta11, 1, 56) & migcounty11 > 0 ///
    & migcounty12 > 0 & migcounty11 < . & migcounty12 < . & migcounty11 != migcounty12
gen byte dcat = inrange(migrate11, 3, 6) & inrange(migrate12, 3, 6) & migrate11 != migrate12
gen byte type = .
replace type = 0 if st1 & st2
replace type = 1 if (mv1 & st2) | (mv2 & st1)
replace type = 2 if mv1 & mv2 & (dst | dco | dcat)
replace type = 3 if mv1 & mv2 & !(dst | dco | dcat)
label define type 0 "neither moved" 1 "one_in" 2 "both_diff" 3 "both_same", replace
label values type type
di as txt _n "Couples by type (missing: a partner's MIGRATE1 unknown or NIU)"
tab type, missing
di as txt "both_diff, by what shows the places differ (one couple can have several)"
tabstat dst dco dcat if type == 2, statistics(sum mean)

* Motive. WHYMOVE grouped by its value-label text, not codes (Census added
* and recoded categories over time). The label-to-group mapping is printed.
local wlab : value label whymove
if "`wlab'" == "" {
    di as error "WHYMOVE has no value labels. Make the extract in Stata format with labels."
    exit 459
}
quietly levelsof whymove1 if mv1, local(w1)
quietly levelsof whymove2 if mv2, local(w2)
local wv : list w1 | w2
gen byte rg1 = .
gen byte rg2 = .
local hascheap 0
di as txt _n "WHYMOVE label -> group (1 cost, 2 evict, 3 partner, 4 family, 5 other, . none)"
foreach v of local wv {
    local t : label `wlab' `v'
    local tl = lower("`t'")
    local g 5
    if strpos("`tl'", "niu") | strpos("`tl'", "not in universe") | `v' == 0 local g .
    else if strpos("`tl'", "cheaper") local g 1
    else if strpos("`tl'", "foreclos") | strpos("`tl'", "evict") local g 2
    else if strpos("`tl'", "unmarried partner") local g 3
    else if strpos("`tl'", "marital status") | strpos("`tl'", "own household") ///
        | strpos("`tl'", "family") local g 4
    if "`g'" == "1" local hascheap 1
    di as txt "  " %3.0f `v' "  " %-50s "`t'" " -> " as res "`g'"
    forvalues k = 1/2 {
        quietly replace rg`k' = `g' if whymove`k' == `v' & mv`k'
    }
}
if !`hascheap' {
    di as error "No WHYMOVE label mentions cheaper housing; check the extract's labels."
    exit 459
}
* Couple's motive: the mover's group (one_in), or the highest-priority group
* of either mover (both moved). A mover with no reason is skipped if the other
* has one.
gen byte motive = .
replace motive = rg1 if type == 1 & mv1
replace motive = rg2 if type == 1 & mv2
replace motive = min(rg1, rg2) if inlist(type, 2, 3)
label define motive 1 "cost" 2 "evict" 3 "partner" 4 "family" 5 "other", replace
label values motive motive
gen byte cost       = motive == 1 if motive < .
gen byte cost_broad = inlist(motive, 1, 2) if motive < .
gen byte partner    = motive == 3 if motive < .
gen byte family     = motive == 4 if motive < .
* alloc: a reason used was allocated (QWHYMOVE nonzero)
di as txt _n "QWHYMOVE among movers in new couples (0 = not allocated)"
tab qwhymove1 if mv1 & inlist(type, 1, 2), missing
gen byte alloc = 0 if motive < .
replace alloc = 1 if motive < . & mv1 & qwhymove1 > 0 & qwhymove1 < . ///
    & (type == 1 | rg1 == motive)
replace alloc = 1 if motive < . & mv2 & qwhymove2 > 0 & qwhymove2 < . ///
    & (type == 1 | rg2 == motive)
label var cost       "Moved in for cheaper housing"
label var cost_broad "Cheaper housing or foreclosure/eviction"
label var partner    "Relationship with unmarried partner (2020+)"
label var family     "Marital status, own household or other family"
label var alloc      "A reason used was allocated (QWHYMOVE)"

* Couple covariates
gen double agem   = (age1 + age2) / 2
gen double agem2  = agem^2
gen double agegap = abs(age1 - age2)
forvalues k = 1/2 {
    gen byte ed`k' = .
    replace ed`k' = 1 if inrange(educ`k', 2, 72)
    replace ed`k' = 2 if educ`k' == 73
    replace ed`k' = 3 if inrange(educ`k', 74, 110)
    replace ed`k' = 4 if inrange(educ`k', 111, 125)
    gen double earn`k' = cond(incwage`k' >= 99999998 | incwage`k' < 0, 0, incwage`k')
    gen byte emp`k'  = inlist(empstat`k', 10, 12)
    gen byte hisp`k' = hispan`k' > 0 & hispan`k' < 900
    gen byte blk`k'  = race`k' == 200 & !hisp`k'
    gen byte asn`k'  = inrange(race`k', 650, 652) & !hisp`k'
    gen byte oth`k'  = race`k' != 100 & !blk`k' & !asn`k' & !hisp`k'
    gen byte evm`k'  = inlist(marst`k', 2, 3, 4, 5, 7)
}
egen byte edhi = rowmax(ed1 ed2)
egen byte edlo = rowmin(ed1 ed2)
replace edhi = 9 if edhi == .
replace edlo = 9 if edlo == .
gen double learn = asinh(earn1 + earn2)
gen byte nemp = emp1 + emp2
gen byte nevm = evm1 + evm2
foreach r in hisp blk asn oth {
    gen byte `r'_any = `r'1 | `r'2
}
gen byte anykid = (nchild1 > 0 & nchild1 < .) | (nchild2 > 0 & nchild2 < .)
gen byte yng = 0
replace yng = min(cond(nchild1 > 0 & yngch1 < 99, yngch1, .), ///
    cond(nchild2 > 0 & yngch2 < 99, yngch2, .)) if anykid
replace yng = 0 if yng == .
gen byte eld = 0
replace eld = max(cond(nchild1 > 0 & eldch1 < 99, eldch1, .), ///
    cond(nchild2 > 0 & eldch2 < 99, eldch2, .)) if anykid
replace eld = 0 if eld == .
gen byte own = ownershp1 == 10
gen byte samesex = sex1 == sex2
gen byte bdiff = type == 2
local X c.agem c.agem2 c.agegap i.edhi i.edlo c.learn i.nemp i.nevm i.hisp_any ///
    i.blk_any i.asn_any i.oth_any i.anykid c.yng c.eld i.own i.samesex i.bdiff

* Areas and weight
replace metfips = 0 if metfips >= 99998 | metfips == .
_geo
gen long metro_fe = cond(metfips > 0, metfips, 90000 + statefip)
label var metro_fe "METFIPS where identified, else 90000 + STATEFIP (state remainder)"
gen double cw = (asecwt1 + asecwt2) / 2
label var cw "Couple weight: mean of the partners' ASECWT"
quietly count if cw <= 0 | cw == .
if r(N) di as txt "Couples with no positive weight (left out of weighted counts): " as res r(N)

* 2c. Rent in t (only with rentfile; used in section 5's columns 1-2 and 4-7
* and in section 7). Units as in new_cohab_desc.do: a 2013 MSA (MET2013 code)
* or a state remainder (90000 + STATEICP). A couple's unit is its METFIPS if
* that code is one of rentfile's units, else its state's remainder. METFIPS
* follows the delineation of its year (2003 before the CPS adopted the 2013
* one), so a few metros whose codes changed fall to the remainder; the match
* rate is printed by year. Where a couple's unit has no rent (or rentlevel =
* state), the state x year rent: the mean of the units' rent over people aged
* ages in the state that year, weighted by ASECWT.
if `hasrent' {
    di as txt _n "2c. Rent: `rentvar' from `rentfile' (rentlevel = `rentlevel')"
    tempfile rset rdat cpl srent
    preserve
        use metro year `rentvar' using "`rentfile'", clear
        quietly keep if `rentvar' < .
        rename (metro `rentvar') (unit rent_u)
        quietly save `rdat'
        keep unit
        quietly bysort unit: keep if _n == 1
        gen byte inset = 1
        quietly save `rset'
    restore
    quietly save `cpl'
    * State x year rent, from people at baseline
    use year statefip metfips asecwt age using `persons', clear
    quietly keep if inrange(age, `alo', `ahi')
    replace metfips = 0 if metfips >= 99998 | metfips == .
    _geo
    gen long unit = metfips if metfips > 0
    quietly merge m:1 unit using `rset', keep(master match) nogen
    replace unit = 90000 + stateicp if inset != 1
    quietly merge m:1 unit year using `rdat', keep(master match) nogen
    collapse (mean) rent_s = rent_u [aw = asecwt], by(statefip year)
    quietly save `srent'
    use `cpl', clear
    gen long unit = metfips if metfips > 0
    quietly merge m:1 unit using `rset', keep(master match) nogen
    gen byte unit_met = inset == 1
    replace unit = 90000 + stateicp if inset != 1
    drop inset
    quietly merge m:1 unit year using `rdat', keep(master match) nogen
    quietly merge m:1 statefip year using `srent', keep(master match) nogen
    di as txt "New couples by year: share in a metro unit, share with unit rent"
    tabstat unit_met if inlist(type, 1, 2), by(year) statistics(mean) format(%5.3f) nototal
    gen byte has_u = rent_u < .
    tabstat has_u if inlist(type, 1, 2), by(year) statistics(mean) format(%5.3f) nototal
    quietly summarize has_u if inlist(type, 1, 2) & inrange(year, `firstbase', `lastbase')
    if r(mean) < 0.5 & "`rentlevel'" == "unit" {
        di as txt "Fewer than half the main years' new couples match a unit with rent: falling"
        di as txt "  back to state x year rent."
        local rentlevel state
    }
    gen double rent = cond("`rentlevel'" == "unit" & rent_u < ., rent_u, rent_s)
    gen byte rentsrc = cond(rent == ., ., cond("`rentlevel'" == "unit" & rent_u < ., 1, 2))
    label define rentsrc 1 "unit" 2 "state x year", replace
    label values rentsrc rentsrc
    label var rent "Log rent in t (`rentvar'; rentsrc says where it comes from)"
    tab rentsrc if inlist(type, 1, 2), missing
    gen long unitfe = cond("`rentlevel'" == "unit", unit, statefip)
    quietly count if rent < . & inlist(type, 1, 2)
    if r(N) == 0 {
        di as txt "No new couple has rent: section 7 is skipped and columns run without it."
        local hasrent 0
    }
}
else di as txt _n "No rentfile: columns run without rent, and section 7 is skipped."
local rentx
if `hasrent' local rentx rent

*==============================================================================
* 3. Follow-up (March of year t+1)
*    Eligible: both partners have CPSIDV > 0 and MISH 1-4 at baseline, and
*    ASEC t+1 is in the extract. Each partner is looked up by CPSIDV in ASEC
*    t+1 among MISH 5-8, and kept as found only with the same sex and an age
*    0-2 years higher. Their spouse and partner in t+1 are identified by
*    CPSIDV too.
*==============================================================================
di as txt _n "{hline 78}" _n "3. Follow-up" _n "{hline 78}"
tempfile cpl fu
quietly save `cpl'
use year serial pernum cpsidv mish sex age marst sp_pernum pc_pernum using `persons', clear
_getvar sp_pernum cpsidv sp_cpsidv
_getvar pc_pernum cpsidv pc_cpsidv
quietly keep if inrange(mish, 5, 8) & cpsidv > 0 & cpsidv < .
quietly duplicates tag year cpsidv, gen(_dup)
quietly count if _dup
di as txt "Follow-up records with a CPSIDV duplicated within the year (left out): " as res r(N)
quietly drop if _dup
gen int byear = year - 1
keep byear cpsidv sex age marst sp_cpsidv pc_cpsidv serial
rename (cpsidv sex age marst sp_cpsidv pc_cpsidv serial) ///
    (fk f_sex f_age f_marst f_sp f_pc f_serial)
quietly save `fu'
use `cpl', clear
gen byte fuyear = 0
foreach y of local have {
    quietly replace fuyear = 1 if year + 1 == `y'
}
gen byte elig = cpsidv1 > 0 & cpsidv1 < . & cpsidv2 > 0 & cpsidv2 < . ///
    & inrange(mish1, 1, 4) & fuyear
gen int byear = year
forvalues k = 1/2 {
    gen double fk = cpsidv`k' if elig
    quietly merge m:1 byear fk using `fu', keep(master match)
    gen byte idm`k' = _merge == 3
    drop _merge fk
    gen byte val`k' = idm`k' & f_sex == sex`k' & inrange(f_age - age`k', 0, 2)
    foreach v in sex age marst sp pc serial {
        rename f_`v' f_`v'`k'
    }
}
drop byear
di as txt _n "Eligible couples' partners matched by CPSIDV, and validated (same sex, age"
di as txt "+0 to +2): match and validation rates among eligible couples"
tabstat idm1 val1 idm2 val2 if elig, by(year) statistics(mean) format(%5.3f)
gen byte found1 = val1 & elig
gen byte found2 = val2 & elig
gen byte found = (found1 | found2) if elig
gen byte married = found1 & found2 & f_sp1 == cpsidv2 & f_sp2 == cpsidv1 ///
    & f_marst1 == 1 & f_marst2 == 1 if elig
gen byte cohab = found1 & found2 & !married & f_serial1 == f_serial2 ///
    & ((f_pc1 == cpsidv2 & f_pc2 == cpsidv1) ///
    | (f_sp1 == cpsidv2 & f_sp2 == cpsidv1 & f_marst1 != 1 & f_marst2 != 1)) if elig
gen byte lost = !found1 & !found2 if elig
gen byte split = found & !married & !cohab if elig
gen byte marother = (found1 & f_marst1 == 1 & f_sp1 != cpsidv2 & f_sp1 < .) ///
    | (found2 & f_marst2 == 1 & f_sp2 != cpsidv1 & f_sp2 < .) if elig
gen byte outcome = 1 * married + 2 * cohab + 3 * split + 4 * lost if elig
label define outcome 1 "married" 2 "cohab" 3 "split" 4 "lost", replace
label values outcome outcome
label var found    "At least one partner found in ASEC t+1"
label var married  "Married to each other in t+1"
label var cohab    "Still unmarried partners in t+1"
label var split    "Found, not living together as partners or spouses"
label var lost     "Neither partner found in t+1"
label var marother "A partner married to someone else in t+1"
quietly count if elig & outcome == 0
if r(N) di as error "Check: " r(N) " eligible couples with no outcome (should be 0)"
di as txt "Partners married to someone else in t+1 (eligible couples): "
tab marother if elig

* Samples
gen byte s_new   = inlist(type, 1, 2) & motive < .
gen byte s_main  = s_new & inrange(year, `firstbase', `lastbase') & bothage
gen byte s_elig  = s_main & elig
gen byte s_found = s_elig & found == 1
gen byte s_ext   = 0
foreach y of local extbase {
    quietly replace s_ext = 1 if year == `y'
}
replace s_ext = s_ext & s_new & bothage & elig & found == 1 & (cost == 1 | partner == 1)
label var s_main  "Main sample: new couples, baselines `firstbase'-`lastbase', both aged `alo'-`ahi'"
label var s_elig  "s_main, eligible for the follow-up"
label var s_found "s_elig, at least one partner found"
label var s_ext   "2020+ check: found cost or partner couples, baselines `extbase'"
quietly save "`outdir'/cps_motive_couples.dta", replace

*==============================================================================
* 4. Feasibility (before any regression)
*==============================================================================
di as txt _n "{hline 78}" _n "4. Feasibility" _n "{hline 78}"
di as txt "New couples (one_in, both_diff), both aged `alo'-`ahi', by baseline year and"
di as txt "motive: all, eligible, found (unweighted counts)"
foreach t in 1 2 {
    local tl : label type `t'
    di as txt _n "Type `tl': all new couples"
    tab year motive if inlist(type, `t') & bothage & motive < ., missing
    di as txt "Type `tl': eligible"
    tab year motive if inlist(type, `t') & bothage & motive < . & elig, missing
    di as txt "Type `tl': found"
    tab year motive if inlist(type, `t') & bothage & motive < . & found == 1, missing
}
di as txt _n "Weighted motive shares by year, new couples (row %)"
tab year motive if s_new & bothage [aw = cw], row nofreq
di as txt _n "both_same couples (not in the sample), by year"
tab year if type == 3 & bothage
quietly count if inlist(type, 1, 2) & bothage & motive == .
di as txt "New couples with no usable reason (left out): " as res r(N)

* Go / no-go
quietly count if s_found & cost == 1
local nlink = r(N)
di as txt _n "Linked (found) cost couples in the main sample: " as res `nlink' ///
    as txt " (minlinked = `minlinked')"
if `nlink' < `minlinked' {
    di as txt "{hline 78}"
    di as txt "WARNING: fewer linked cost-motivated couples than minlinked. The main test"
    di as txt "is underpowered: read section 5's mde before its betas. Continuing."
    di as txt "{hline 78}"
}

* WHYMOVE by year among new-couple movers (shows the 2016-2019 write-in
* recoding and the 2020 partner category)
preserve
    keep if s_new & bothage
    keep year cw whymove1 whymove2 mv1 mv2 type
    gen long cid = _n
    quietly reshape long whymove mv, i(cid) j(k)
    quietly keep if mv
    label values whymove `wlab'
    di as txt _n "WHYMOVE by baseline year, movers in new couples (column %, weighted)"
    tab whymove year [aw = cw], col nofreq
restore

di as txt _n "Outcomes by motive, eligible couples in the main sample (row %, weighted)"
tab motive outcome if s_elig [aw = cw], row nofreq
di as txt "Unweighted counts"
tab motive outcome if s_elig

* Feasibility table (section 8's table 1): main sample, by motive group
preserve
    keep if s_main
    gen byte one = 1
    gen double f_e = found if elig
    gen double m_f = married if found == 1
    gen double c_f = cohab if found == 1
    gen double s_f = split if found == 1
    gen double l_e = lost if elig
    gen byte grp = motive
    * Rows: each motive, cost broad (1 + 2) and all new couples
    tempfile fb0 fb8 fst f1
    quietly save `fb0'
    quietly keep if inlist(motive, 1, 2)
    quietly replace grp = 8
    quietly save `fb8'
    use `fb0', clear
    quietly replace grp = 9
    quietly append using `fb0'
    quietly append using `fb8'
    quietly save `fst'
    collapse (sum) n_new = one n_elig = elig n_found = found, by(grp)
    quietly save `f1'
    use `fst', clear
    collapse (mean) linkrate = f_e sh_married = m_f sh_cohab = c_f sh_split = s_f ///
        sh_lost = l_e [aw = cw], by(grp)
    quietly merge 1:1 grp using `f1', nogen
    label define grp 1 "Cheaper housing (cost)" 2 "Foreclosure/eviction" 3 "Unmarried partner" ///
        4 "Family" 5 "Other" 8 "Cost, broad (1 + 2)" 9 "All new couples", replace
    label values grp grp
    format linkrate sh_* %5.3f
    di as txt _n "Feasibility, main sample (counts unweighted; shares weighted: linkrate ="
    di as txt "found / eligible, married-split among found, lost among eligible)"
    list grp n_new n_elig n_found linkrate sh_married sh_cohab sh_split sh_lost, noobs ///
        abbreviate(10)
    quietly save "`outdir'/cps_motive_feas.dta", replace
restore

* Sanity check: weighted new cohabitants per 1,000 people aged ages, by year
* (each partner in the age range counts once), against the ACS's p_new
* (about 12.6 for 2008-2019). Both moved from different places uses counties
* here and MIGPUMAs in the ACS, so somewhat more couples count as new here.
preserve
    keep if inlist(type, 1, 2)
    gen double nn = in1 * asecwt1 + in2 * asecwt2
    collapse (sum) nn, by(year)
    tempfile nn
    quietly save `nn'
    use year age asecwt using `persons', clear
    quietly keep if inrange(age, `alo', `ahi')
    collapse (sum) pop = asecwt, by(year)
    quietly merge 1:1 year using `nn', keep(match) nogen
    gen double p_new = 1000 * nn / pop
    format p_new %6.2f
    di as txt _n "New cohabitants per 1,000 people aged `alo'-`ahi' (ACS p_new: about 12.6)"
    list year p_new, noobs
    quietly summarize p_new if inrange(year, `firstbase', `lastbase')
    di as txt "Mean, baselines `firstbase'-`lastbase': " as res %6.2f r(mean)
restore

*==============================================================================
* 5. Main regressions
*    married on cost, found new couples (one_in + both_diff), baselines
*    firstbase-lastbase, both partners aged ages. LPM, reghdfe, weights cw
*    (pweights), SEs clustered by state. X: mean age and its square, age gap,
*    highest and lowest education, asinh of the couple's earnings, number
*    employed, number ever married, race/ethnicity (any partner Hispanic,
*    Black, Asian, other), children (any, youngest and eldest age), owns the
*    home, same-sex couple, both_diff.
*==============================================================================
di as txt _n "{hline 78}" _n "5. Main regressions" _n "{hline 78}"
if `hasrent' di as txt "Rent in t (`rentvar') in columns 1-2 and 4-7."
tempname H
postfile `H' str4 id str2 sec str10 dep str12 coef str90 spec double(b se p) ///
    long(N G nx) double(ymean0 mde) int(ylo yhi) using "`outdir'/cps_motive_results.dta", replace

_lpm married cost `rentx' if s_found, h(`H') id(M1) sec(M) w(cw) absorb(statefip year) ///
    extra(`rentx') spec("State + year FE, no controls")
_lpm married cost `rentx' `X' if s_found, h(`H') id(M2) sec(M) w(cw) ///
    absorb(statefip year) extra(`rentx') spec("State + year FE, controls")
_lpm married cost `X' if s_found, h(`H') id(M3) sec(M) w(cw) absorb(statefip#year) ///
    spec("State x year FE, controls")
quietly reghdfe married cost `X' if s_found [pw = cw], absorb(statefip#year) ///
    vce(cluster statefip)
preserve
    quietly keep if e(sample)
    collapse (min) mn = cost (max) mx = cost, by(statefip year)
    quietly count if mn != mx
    local sy2 = r(N)
    di as txt "  M3: state-years with both cost and other couples: " as res `sy2' ///
        as txt " of " as res _N
restore
_lpm married cost `rentx' `X' if s_found, h(`H') id(M4) sec(M) w(cw) ///
    absorb(metro_fe division#year) extra(`rentx') spec("Metro + division x year FE, controls")
_lpm married cost_broad `rentx' `X' if s_found, h(`H') id(M5) sec(M) w(cw) ///
    absorb(statefip year) extra(`rentx') spec("M2 with cost_broad (cheaper housing or foreclosure/eviction)")
_lpm married cost `rentx' `X' if s_found & alloc == 0, h(`H') id(M6) sec(M) w(cw) ///
    absorb(statefip year) extra(`rentx') spec("M2 without allocated reasons")
_lpm married cost `rentx' `X' if s_found & type == 1, h(`H') id(M7) sec(M) w(cw) ///
    absorb(statefip year) extra(`rentx') spec("M2, one_in couples only")

di as txt _n "Robustness"
_lpm married cost `rentx' `X' if s_found, h(`H') id(R1) sec(R) ///
    absorb(statefip year) spec("M2 unweighted")
gen byte s_found1 = s_new & inrange(year, `firstbase', `lastbase') & elig & found == 1
_lpm married cost `rentx' `X' if s_found1, h(`H') id(R2) sec(R) w(cw) ///
    absorb(statefip year) spec("M2 with at least one partner aged `alo'-`ahi'")

di as txt _n "Other outcomes (M2's specification)"
_lpm cohab cost `rentx' `X' if s_found, h(`H') id(O1) sec(O) w(cw) ///
    absorb(statefip year) spec("Still cohabiting, found couples")
_lpm split cost `rentx' `X' if s_found, h(`H') id(O2) sec(O) w(cw) ///
    absorb(statefip year) spec("Split, found couples")
_lpm lost cost `rentx' `X' if s_elig, h(`H') id(O3) sec(O) w(cw) ///
    absorb(statefip year) spec("Lost (neither found), eligible couples: attrition by motive")

*==============================================================================
* 6. 2020+ check: cost vs partner couples, baselines extbase
*==============================================================================
di as txt _n "{hline 78}" _n "6. 2020+ check" _n "{hline 78}"
quietly count if s_ext
local next = r(N)
quietly count if s_ext & cost == 1
di as txt "Found couples, cost or partner, baselines `extbase': " as res `next' ///
    as txt " (cost: " as res r(N) as txt "). Expect few."
if `next' > 0 {
    tab year partner if s_ext
    _lpm married cost `X' if s_ext, h(`H') id(E1) sec(E) w(cw) absorb(statefip year) ///
        spec("Cost vs partner couples, state + year FE, controls")
}
else di as txt "No found cost or partner couples in extbase: the check is skipped."

*==============================================================================
* 7. Link to rent and direct-effect check (needs rentfile)
*    L: cost = pi rent + X + unit (or state) FE + division x year FE, on all
*       new couples of the main years (not only eligible ones). pi > 0: cost-
*       motivated couples are a larger share of new couples in high-rent
*       years, which ties this test to the ACS first stage.
*    D: M2 plus cost x (rent - its mean on M2's sample). An interaction small
*       relative to beta: rent's direct effect probably doesn't differ much
*       between the two groups.
*==============================================================================
di as txt _n "{hline 78}" _n "7. Rent link and direct-effect check" _n "{hline 78}"
if `hasrent' {
    di as txt "Rent: `rentvar', rentlevel = `rentlevel' (FE: " ///
        cond("`rentlevel'" == "unit", "unit", "state") " + division x year)."
    _lpm cost rent if s_main, h(`H') id(L1) sec(L) w(cw) absorb(unitfe division#year) ///
        extra(rent) spec("Cost share of new couples on rent, no controls")
    _lpm cost rent `X' if s_main, h(`H') id(L2) sec(L) w(cw) absorb(unitfe division#year) ///
        extra(rent) spec("Cost share of new couples on rent, controls")
    quietly summarize rent if s_found & rent < . [aw = cw]
    gen double rentc = rent - r(mean)
    gen double cost_rentc = cost * rentc
    label var cost_rentc "cost x (rent - mean)"
    _lpm married cost cost_rentc rent `X' if s_found, h(`H') id(D1) sec(D) w(cw) ///
        absorb(statefip year) extra(cost_rentc rent) spec("M2 + cost x (rent - mean)")
}
else di as txt "No rentfile (or no couple with rent): section 7 is skipped."
postclose `H'

*==============================================================================
* 8. Outputs
*==============================================================================
di as txt _n "{hline 78}" _n "8. Outputs" _n "{hline 78}"
use "`outdir'/cps_motive_results.dta", clear
label var coef   "Regressor whose coefficient this row holds"
label var G      "Clusters (states)"
label var nx     "Couples with the key regressor = 1 in the sample"
label var ymean0 "Mean of dep where the key regressor = 0"
label var mde    "2.8 x SE: minimum detectable gap (80% power, 5%)"
label var ylo    "First baseline year in the sample"
label var yhi    "Last baseline year in the sample"
quietly save "`outdir'/cps_motive_results.dta", replace
export delimited using "`outdir'/cps_motive_results.csv", replace
format b se mde %7.4f
format p ymean0 %5.3f
di as txt "Results (coef: the regressor; nx: couples with the key regressor = 1)"
list id coef b se p N G nx ymean0 mde, noobs abbreviate(8) sepby(sec)

* LaTeX tables. _cell id coef: b with stars and (SE) in locals cb, cs, plus
* N, nx, ymean0 and mde; empty if the row isn't there.
capture program drop _cell
program define _cell
    args id coef
    foreach l in cb cs cN cn cy cm {
        c_local `l' ""
    }
    quietly count if id == "`id'" & coef == "`coef'"
    if r(N) == 0 exit
    quietly summarize b if id == "`id'" & coef == "`coef'", meanonly
    local b = r(mean)
    quietly summarize se if id == "`id'" & coef == "`coef'", meanonly
    local se = r(mean)
    quietly summarize p if id == "`id'" & coef == "`coef'", meanonly
    local p = r(mean)
    local st = cond(`p' < 0.01, "***", cond(`p' < 0.05, "**", cond(`p' < 0.10, "*", "")))
    c_local cb = strtrim(string(`b', "%7.3f")) + "`st'"
    c_local cs = "(" + strtrim(string(`se', "%7.3f")) + ")"
    foreach v in N nx ymean0 mde {
        quietly summarize `v' if id == "`id'" & coef == "`coef'", meanonly
        local `v' = r(mean)
    }
    c_local cN = strtrim(string(`N', "%12.0fc"))
    c_local cn = strtrim(string(`nx', "%12.0fc"))
    c_local cy = strtrim(string(`ymean0', "%5.3f"))
    c_local cm = strtrim(string(`mde', "%5.3f"))
end

local foot "Associations, not effects: each coefficient is a gap between two kinds of couples. Linear probability models; weights: the mean of the partners' ASECWT; standard errors clustered by state. * p<0.10, ** p<0.05, *** p<0.01."
tempname T
file open `T' using "`outdir'/cps_motive_tables.tex", write replace text
file write `T' "% cps_motive_tables.tex, written by cps_motive_marriage.do" _n
file write `T' "% Needs \usepackage{booktabs,threeparttable}" _n _n

* (1) Feasibility
preserve
    use "`outdir'/cps_motive_feas.dta", clear
    file write `T' "\begin{table}[htbp]\centering" _n "\begin{threeparttable}" _n
    file write `T' "\caption{New cohabiting couples by reason for moving: links and outcomes}" _n
    file write `T' "\begin{tabular}{lrrrrrrrr}" _n "\toprule" _n
    file write `T' " & New & Eligible & Found & Link rate & Married & Cohab & Split & Lost \\" _n
    file write `T' "\midrule" _n
    forvalues i = 1/`=_N' {
        local g = grp[`i']
        local gl : label grp `g'
        if `g' == 9 file write `T' "\midrule" _n
        file write `T' "`gl' & " %9.0fc (n_new[`i']) " & " %9.0fc (n_elig[`i']) " & " ///
            %9.0fc (n_found[`i']) " & " %5.3f (linkrate[`i']) " & " %5.3f (sh_married[`i']) ///
            " & " %5.3f (sh_cohab[`i']) " & " %5.3f (sh_split[`i']) " & " ///
            %5.3f (sh_lost[`i']) " \\" _n
    }
    file write `T' "\bottomrule" _n "\end{tabular}" _n "\begin{tablenotes}\footnotesize" _n
    file write `T' "\item CPS ASEC, baselines `firstbase'--`lastbase'. New cohabiting couples: one partner moved in the past year, or both moved from different places; both aged `alo'--`ahi'. Motive: the mover's main reason for moving (either mover's if both moved). Eligible: both partners in months-in-sample 1--4 with a linking key; found: at least one partner matched in ASEC t+1 (CPSIDV, same sex, age +0--2). Link rate: found among eligible; married, cohab and split among found; lost among eligible. Counts unweighted, shares weighted. Associations, not effects." _n
    file write `T' "\end{tablenotes}" _n "\end{threeparttable}" _n "\end{table}" _n _n
restore

* (2) Main beta table
file write `T' "\begin{table}[htbp]\centering" _n "\begin{threeparttable}" _n
file write `T' "\caption{Married a year later: cost-motivated vs other new couples}" _n
file write `T' "\begin{tabular}{lccccccc}" _n "\toprule" _n
file write `T' " & (1) & (2) & (3) & (4) & (5) & (6) & (7) \\" _n "\midrule" _n
foreach r in b s N n y m {
    local lab = cond("`r'" == "b", "Cost-motivated", cond("`r'" == "N", "Couples", ///
        cond("`r'" == "n", "Cost couples", cond("`r'" == "y", "Mean married, other couples", ///
        cond("`r'" == "m", "MDE (2.8 \(\times\) SE)", "")))))
    if "`r'" == "N" file write `T' "\midrule" _n
    file write `T' "`lab'"
    forvalues c = 1/7 {
        local k = cond(`c' == 5, "cost_broad", "cost")
        _cell M`c' `k'
        file write `T' " & `c`r''"
    }
    file write `T' " \\" _n
}
file write `T' "Controls & No & Yes & Yes & Yes & Yes & Yes & Yes \\" _n
file write `T' "Fixed effects & S, Y & S, Y & S\(\times\)Y & M, D\(\times\)Y & S, Y & S, Y & S, Y \\" _n
file write `T' "\bottomrule" _n "\end{tabular}" _n "\begin{tablenotes}\footnotesize" _n
local rnote ""
if `hasrent' local rnote " Columns 1--2 and 4--7 also hold log rent in t fixed (`rentvar')."
file write `T' "\item Found new cohabiting couples, baselines `firstbase'--`lastbase'. Outcome: married to each other in ASEC t+1. S: state, Y: year, M: metro (METFIPS, else state remainder), D: census division. (5) counts foreclosure/eviction as cost-motivated; (6) leaves out allocated reasons; (7) only couples where one partner moved in.`rnote' `foot'" _n
file write `T' "\end{tablenotes}" _n "\end{threeparttable}" _n "\end{table}" _n _n

* (3) Other outcomes
file write `T' "\begin{table}[htbp]\centering" _n "\begin{threeparttable}" _n
file write `T' "\caption{Other outcomes a year later, and the 2020+ check}" _n
file write `T' "\begin{tabular}{lccccc}" _n "\toprule" _n
file write `T' " & Married & Cohabiting & Split & Lost & Married, 2020+ \\" _n "\midrule" _n
foreach r in b s N n y m {
    local lab = cond("`r'" == "b", "Cost-motivated", cond("`r'" == "N", "Couples", ///
        cond("`r'" == "n", "Cost couples", cond("`r'" == "y", "Mean, other couples", ///
        cond("`r'" == "m", "MDE (2.8 \(\times\) SE)", "")))))
    if "`r'" == "N" file write `T' "\midrule" _n
    file write `T' "`lab'"
    foreach i in M2 O1 O2 O3 E1 {
        _cell `i' cost
        file write `T' " & `c`r''"
    }
    file write `T' " \\" _n
}
file write `T' "\bottomrule" _n "\end{tabular}" _n "\begin{tablenotes}\footnotesize" _n
file write `T' "\item Columns 1--4: column (2) of the main table's specification (state and year fixed effects, controls), baselines `firstbase'--`lastbase'; married, cohabiting and split among found couples, lost (neither partner found) among eligible couples. Column 5: baselines `extbase', cost-motivated vs couples who moved for their relationship with an unmarried partner (a category from 2020). `foot'" _n
file write `T' "\end{tablenotes}" _n "\end{threeparttable}" _n "\end{table}" _n _n

* (4) Rent link and direct-effect check
if `hasrent' {
    file write `T' "\begin{table}[htbp]\centering" _n "\begin{threeparttable}" _n
    file write `T' "\caption{Cost-motivated couples and rent}" _n
    file write `T' "\begin{tabular}{lccc}" _n "\toprule" _n
    file write `T' " & \multicolumn{2}{c}{Cost-motivated} & Married \\" _n
    file write `T' " & (1) & (2) & (3) \\" _n "\midrule" _n
    foreach v in rent cost cost_rentc {
        local lab = cond("`v'" == "rent", "Log rent in t", cond("`v'" == "cost", ///
            "Cost-motivated", "Cost \(\times\) (rent \(-\) mean)"))
        foreach r in b s {
            if "`r'" == "b" file write `T' "`lab'"
            foreach i in L1 L2 D1 {
                _cell `i' `v'
                file write `T' " & `c`r''"
            }
            file write `T' " \\" _n
        }
    }
    file write `T' "\midrule" _n "Couples"
    foreach i in L1 L2 D1 {
        _cell `i' `=cond("`i'" == "D1", "cost", "rent")'
        file write `T' " & `cN'"
    }
    file write `T' " \\" _n "Controls & No & Yes & Yes \\" _n
    local ufe = cond("`rentlevel'" == "unit", "U", "S")
    file write `T' "Fixed effects & `ufe', D\(\times\)Y & `ufe', D\(\times\)Y & S, Y \\" _n
    file write `T' "\bottomrule" _n "\end{tabular}" _n "\begin{tablenotes}\footnotesize" _n
    file write `T' "\item Columns 1--2: all new cohabiting couples, baselines `firstbase'--`lastbase' (not only those followed up); outcome: moved in for cheaper housing. Column 3: column (2) of the main table plus cost-motivated \(\times\) log rent (demeaned). Rent: `rentvar' from new\_cohab\_desc.do, by unit (U: 2013 MSA or state remainder; state \(\times\) year where the unit has none) or state (S). D\(\times\)Y: division \(\times\) year. `foot'" _n
    file write `T' "\end{tablenotes}" _n "\end{threeparttable}" _n "\end{table}" _n
}
file close `T'
di as txt "Tables written to `outdir'/cps_motive_tables.tex"

di as txt _n "Reading the results"
di as txt "  Associations, not effects of rent. beta compares cost-motivated new couples"
di as txt "    (a mover wanted cheaper housing) with other new couples, both followed"
di as txt "    from March t to March t+1 in the CPS ASEC."
di as txt "  M1-M7: beta near 0, with an mde small relative to the other couples' mean"
di as txt "    married, says the cost-motivated couples marry about as often as other new"
di as txt "    couples: the extra couples of high-rent years in the ACS needn't marry less."
di as txt "    beta < 0: they marry less often, so rent-driven couples add fewer marriages"
di as txt "    than the average new couple. An mde near the mean: the data can't tell."
di as txt "  M3 nets rent's direct effect (and anything else common to a state-year);"
di as txt "    beta moving from M2 to M3 means cost couples sit in state-years with"
di as txt "    different marriage rates. M4 does the same within metros and divisions."
di as txt "  M5-M7: a broader cost definition, no allocated reasons, one partner moving"
di as txt "    in. The movers who came with the householder were assigned the"
di as txt "    householder's reason, so M7 is the cleanest mover-level reason."
di as txt "  O3 (lost on cost): if attrition differs by motive, the married gap among found"
di as txt "    couples can reflect who is lost; O1-O2 show where the others went."
di as txt "  E1 (2020+): cost vs couples who moved for their partner, the closest"
di as txt "    comparison group; expect a small N."
di as txt "  L1-L2: pi > 0 says cost couples are a larger share of new couples in high-"
di as txt "    rent years, linking this test to the ACS association. D1: an interaction"
di as txt "    small relative to beta says rent's direct effect is about the same for both"
di as txt "    groups, so comparing them within state-years nets it out."
di as txt "  cps_motive_couples.dta has every variable, so any row can be rerun by hand:"
di as txt "    reghdfe married cost [controls] if s_found [pw = cw], absorb(statefip year)"
di as txt "    vce(cluster statefip)"
di as txt _n "Finished " c(current_date) " " c(current_time)
log close cpm
