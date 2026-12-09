*==============================================================================
* new_cohab_desc.do
* Rents and new cohabitation among singles aged 18-44, ACS 2006-2021: the
* descriptive version of new_cohab.do
*
* Question. Within a unit (metro or state remainder), are new cohabitations
* more common in years when rent is higher, and do they rise more over
* periods when rent rises more, than in the rest of the census division in
* the same years? Rent may move for any reason here, local booms included, so
* every estimate is a conditional association (a rent slope), not an effect
* of rent: it says how move-ins move with local rent, not what a rent
* increase would do to them.
*
* Outcomes (as in new_cohab.do): people who began living with an unmarried
* partner in the 12 months before the interview, per 1,000 people at risk
* (single at the interview, or just moved in with a partner), by unit x year
* x age group. Each partner counts once, in their own age group.
*   h_new    h_one + h_both: the main outcome
*   h_one    one partner moved in, the other stayed
*   h_both   both moved, from different places (state or MIGPUMA)
*   h_new_r, h_new_o  new cohabitants in rented and in owned homes
*   hm_new, hm_one, hm_both  h_new, h_one and h_both counting only new couples
*            whose movers all moved within the unit: the same metro, or for a
*            state remainder the same remainder (the same-metro rows)
*   h_amb    ambiguous movers (same-metro rows): unmarried couples who both
*            moved, from the same MIGPUMA within the unit, per 1,000 at risk:
*            existing couples relocating together, or new couples who were
*            neighbors a year ago
*   m_amb    married people (spouse present) who didn't marry in the past 12
*            months and both moved, from the same MIGPUMA within the unit, per
*            1,000 such married people: the relocation rate of existing
*            married couples (MARRINYR, ACS 2008 on). Each spouse counts once,
*            in their own age group, as in every outcome here.
*   h_amb_rel  expected relocations inside h_amb: m_amb x existing cohabitors
*            (not in a new couple) / people at risk
*   h_amb_nb   h_amb - h_amb_rel: the new neighbor couples inside h_amb
*   hb_nb    hm_both + h_amb_nb: new couples who both moved from within the
*            unit, from different MIGPUMAs or (estimated) the same one
*   hb_amb   hm_both + h_amb: its upper bound, every same-MIGPUMA couple new
*
* Specification. One observation is a unit (metro or state remainder) x year
* x age group cell. Weighted by people at risk and clustered by unit unless
* stated; no house-price control (spec1 in new_cohab_desc_checks.do adds one).
*   Main results  h[u,t,a] = b0 lnR[u,t] + b1 lnR[u,t-1] + b2 lnR[u,t-2] + FE + e
*                rent in the interview year and the two years before it,
*                along a ladder of fixed effects (no MIGPUMA vintage effects):
*                  1 age group
*                  2 + year
*                  3 + unit
*                  4 division x year in place of year
*                  5 unit x age + division x year x age
*                Rung 5 compares a unit's high-rent years with its own low-rent
*                years, relative to the rest of its division in the same year.
*                Each b holds the other two years' rent fixed. The alt
*                (tenure), income and moves rows use the same rents and
*                ladder; the same-metro rows use the same rents at rung 5,
*                and the smg rows also by PPML (ppmlhdfe), with log placed
*                MIGPUMA count and log placed share by vintage as controls
*                for the 2012 MIGPUMA redraw (section 3, SAME-METRO block).
*                rentform = diff swaps the three levels for the two changes
*                in log rent, in every one of these rows (the full tables):
*                  h[u,t,a] = c1 (lnR[u,t] - lnR[u,t-1])
*                           + c2 (lnR[u,t-1] - lnR[u,t-2]) + FE + e
*                on the same cells. This is the levels regression with its
*                three rent coefficients forced to sum to zero (b0 = c1,
*                b1 = c2 - c1, b2 = -c2): rent that is equally high in all
*                three years adds nothing, only its changes count.
*                rentform = t or t1 keeps one of the three levels instead:
*                  h[u,t,a] = b lnR[u,t] + FE + e     (t)
*                  h[u,t,a] = b lnR[u,t-1] + FE + e   (t1)
*                again on the same cells, so b also carries rent in the
*                years left out, as far as it moves with the year kept.
*   Controls     The income, movi and smi rows add log income in year t;
*                with ctlset = inc bartik, also the Bartik shock in t and t-1
*                (predicted log employment change since 2006-08 from the
*                unit's 2006-08 industry mix and national growth by
*                industry, the unit left out; section 2b). Those rows run on
*                the same cells under either setting.
*   Checks       new_cohab_desc_checks.do: one rent regressor (year t or the
*                mean of t-1 and t: rtime), in levels
*                h[u,t,a] = b lnR[u,t] + FE(unit x age [x MIGPUMA vintage])
*                         + FE(division x year x age) + e
*                or k-year differences (k = fdmain: rent growth against growth
*                in move-ins)
*                h[u,t,a] - h[u,t-k,a] = b (lnR[u,t] - lnR[u,t-k])
*                         + FE(division x year x age) [+ FE(unit x age)] + e
* Section 3's MAIN RESULTS block describes the ladder (main11-main35).
*
* Rent measures (mainrent). lnR_all: all cash renters, a fixed-weight index
* of 1-3 bedroom medians, every unit (the default). idx2: new_cohab.do's
* market-rent index, from renters who moved in within 23 months (rents on
* newly signed leases). lnZ: Zillow's ZORI, metros only, outcome years from
* 2016 (needs zori_files).
*
* Rent timing (rtime). Every result in this file uses rent in t, t-1 and t-2
* (or the part of them rentform picks; income in t) whatever rtime is. new_cohab_desc_checks.do uses _x,
* which holds rents, prices and
* income in year t (rtime = t or tall) or the mean of years t-1 and t
* (rtime = avg, as in new_cohab.do). The move-in happened in the 12 months
* before the interview, and year t's idx2 already covers leases signed in the
* 23 months before year t's interviews, so year t lines up with the moves;
* the mean reaches about a year further back. rtime = t keeps the cells the
* mean uses (it needs rent in t-1 too), so the two compare like for like;
* rtime = tall uses every cell with rent in year t, which adds outcome years
* 2006 and 2021.
*
* Units. Metros are fixed sets of CPUMA0010s (2013 MSAs, built as in
* tenure_contrast.do). With remainders = 1, each state's CPUMAs that no metro
* takes form one more unit, coded 90000 + STATEICP: rural areas plus CPUMAs
* that fell short of minshare in a metro. Units don't change over time. ACS
* rent indexes cover the remainders; ZORI doesn't. Prices (spec1) come from
* FHFA's CBSA index and, for remainders, its State Nonmetropolitan Areas
* index (hpi_rem).
*
* Not included: 2022-24. CPUMA0010 ends in 2021; later years need CPUMA1020
* metros and new extracts.
*
* Files
*   new_cohab_desc_build.do   builds the input files (nc_*) from the raw
*                             extracts: sections 0-2a, included here so it
*                             uses these settings. Its header lists the raw
*                             inputs and the files it writes.
*   new_cohab_desc_checks.do  the robustness checks (coverage, growth,
*                             timing, spec, vintage, noise, age, demand): run
*                             it after this file
*   new_cohab_desc_notes.md   how this file differs from new_cohab.do
*
* Sections
*   0-2a. Input files (new_cohab_desc_build.do)
*   2b. Exposures: a unit x year panel of rents, prices, ZORI, income, the
*       Bartik shock and the employment rate
*   3. Analysis, in five groups of results. Each group's name is the sec
*      variable in ncd_results, and its row ids start with the prefix shown:
*        main      Main results: rent in t, t-1 and t-2 along a fixed-effects
*                  ladder, for h_new, h_one and h_both (main11-main35),
*                  written out as plain reghdfe commands
*        altrent   New couples by tenure (h_new_r, h_new_o): the main results'
*                  specification and ladder, for every rent measure (alt)
*        income    Rent relative to income: the main results' specification
*                  and ladder with log income in year t added (inc), and the
*                  Bartik shock with ctlset = inc bartik
*        moves     Comparison with other moves: the main results' specification
*                  and ladder for pb_new, pb_mar and pb_sin (mov), and with log
*                  income (and the Bartik shock, by ctlset) added (movi)
*        samemetro Same-metro movers: h_new, h_one and h_both counting only
*                  movers from within the unit, at rung 5 (sm), and with log
*                  income (and the Bartik shock, by ctlset) added (smi); and
*                  the ambiguous movers (h_amb, with
*                  m_amb alongside it and h_amb split into expected
*                  relocations and new neighbor couples) the same way; and
*                  every couple who both moved from within the unit (bw:
*                  hb_nb, hb_amb, and hm_both in units with two or more
*                  placed MIGPUMAs), with the sum of the rent coefficients;
*                  and the 2012 MIGPUMA redraw (smg: hm_new, hm_one, hm_both
*                  and hb_amb in unit-vintages with two or more placed
*                  MIGPUMAs, linear and PPML, without and with log placed
*                  count and log placed share by vintage, lncnt and lnpsh,
*                  and PPML with unit x age x vintage effects; smgr: PPML
*                  for h_new, h_one and h_both on the same cells, to compare)
*      Each group's comment block in section 3 says what its id digits
*      mean. main's regressions are saved with the helper _post, the others
*      run with _fp (the smg rows' PPML columns with _fpp).
*   4. Summary: a headline table of key rows from across the groups, then
*      each group's full table. Also written to its own short log.
*
* Writes to outdir: the log (new_cohab_desc), the summary log
* (new_cohab_desc_summary: section 4 only), ncd_exposures, ncd_cells and
* ncd_results (.dta and .csv). Names end in 0010, or 0010r with remainders.
* new_cohab_desc_checks.do reads ncd_cells and ncd_exposures, and the
* settings this run used, which are stored in ncd_cells.
*
* Packages: reghdfe and ftools; ppmlhdfe for the smg rows' PPML columns
* (optional: without it they are skipped, and the linear smg rows still run).
*==============================================================================
clear
set more off
set linesize 200

* Settings
local root       "C:\Users\ivang\Desktop\Paper III Rent and Cohabitation"
local outdir     "new_cohab_out"     // shared with new_cohab.do: its input files (nc_*) are
                                     //   reused; this file's own outputs start with ncd_
local sfx        "0010"

* Raw inputs (paths relative to root)
local hextract   "usa_00598.dta"     // IPUMS USA household extract
local pextracts  usa_00593.dta usa_00594.dta usa_00595.dta usa_00596.dta usa_00597.dta
                                     // person extracts: 2006-08, 2009-11, 2012-14, 2015-17, 2018-21
local msupp      ""                  // only if the person extracts lack MARRINYR (m_amb, ACS 2008
                                     //   on): a separate extract with it, as in
                                     //   new_cohab_marriage.do (needs pernum in the person extracts)
local hpi_file   "hpi_at_cbsa.xlsx"  // FHFA annual CBSA index (required; prices enter spec1)
local hpi_rem    "hpi_at_nonmetro.xls"   // FHFA State Nonmetropolitan Areas (optional)
local xw_msa     "MSA2013_PUMA2010_crosswalk.xlsx"          // Census crosswalk (optional; ZORI needs it)
local xw_cpuma   "cpuma0010_summary_1.xlsx"                 // IPUMS CPUMA0010 summary (optional; ZORI needs it)
local zori_files ""                  // Zillow monthly metro files for lnZ; empty = no ZORI. To use it:
                                     //   "Metro_zori_uc_sfrcondomfr_sm_month.csv"
local zori_names lnZ                 // one name per file; e.g. add the multifamily file to
                                     //   zori_files and lnZmf here

* Sample and design
local hhfirst    2005                // first year of household data (2005 rents enter 2006)
local firstyear  2006                // first outcome year
local lastyear   2021                // CPUMA0010 metros end in 2021
local use2020    0                   // 1 = keep 2020 (experimental weights)
local rebuild    0                   // 1 = rebuild every input file in outdir. Set to 1 after
                                     //   changing the extracts, crosswalks, minshare, addmsa or pages
local minshare   0.75                // min share of a CPUMA's households in its metro
local migshare   0.75                // same-metro rows: min share of a migration PUMA's residents in
                                     //   one unit for moves from it to count as within that unit
                                     //   (new_cohab_desc_build.do, section 1e; its file is rebuilt
                                     //   when this changes)
local addmsa     1                   // 1 = add 2013 MSAs that MET2013 doesn't identify (needs xw files)
local remainders 1                   // 1 = each state's leftover CPUMAs form one more unit
local pages      18 44               // ages kept in the person pass
local agecuts    18 25 35 45         // age groups 18-24, 25-34, 35-44 (within pages; no rebuild needed)
local empages    18 44               // ages counted in the Bartik employment cells
local mainrent   lnR_all                // main rent measure: idx2 (ACS recent movers, as in
                                     //   new_cohab.do), lnR_all (ACS, all cash renters) or a name
                                     //   in zori_names (ZORI: metros, outcome years 2016 on)
local mainonly   1                   // 1 = the main rent measure only: no other measure's rows
                                     //   anywhere (with mainrent = idx2, no lnR_all or ZORI results)
local rtime      t                   // rent timing (prices and income follow it): t = year t, on
                                     //   the cells the mean of t-1 and t uses; tall = year t, every
                                     //   cell with rent in t (adds 2006 and 2021); avg = mean of
                                     //   t-1 and t (as before). Applies to new_cohab_desc_checks.do
                                     //   only: every result in this file uses rent in t, t-1, t-2
local rentform   levels              // the rent regressors of every row in this file (main, alt,
                                     //   income, moves, same-metro: the full tables): levels = log
                                     //   rent in t, t-1 and t-2; diff = the changes in log rent from
                                     //   t-1 to t and from t-2 to t-1, with no level; t = log rent
                                     //   in t only; t1 = log rent in t-1 only. Same cells (rent in
                                     //   t, t-1 and t-2) whichever it is. new_cohab_desc_checks.do
                                     //   doesn't use it
local incmeas    lnW                 // income, movi and smi rows (year t): lnW (median INCWAGE of 18-44 year olds with
                                     //   wages) or lnI (median INCTOT, total personal income)
local ctlset     inc                 // what the income, movi and smi rows hold fixed: inc = log
                                     //   income in year t; inc bartik = log income and the Bartik
                                     //   shock in t and t-1 (predicted employment growth from each
                                     //   unit's industry mix, section 2b). Those rows run on the same
                                     //   cells either way (cells with the Bartik shock, when it is
                                     //   built), so a run with each setting compares like for like
local vintfe     0                   // 1 = unit x age x MIGPUMA-vintage FE (and their counterpart
                                     //   in differences) in new_cohab_desc_checks.do; the ladder
                                     //   here never has vintage effects
local fdmain     3                   // the differences in new_cohab_desc_checks.do
local ctlout     h_new h_one h_both  // outcomes for new_cohab_desc_checks.do's timing and local
                                     //   demand rows (the income rows here always use h_new h_one h_both)
local cmprents   lnR_all lnZ         // comparison with other moves: measures besides the main one
                                     //   (those without data, or all with mainonly = 1, are skipped)
local mincell_all 20                 // min renter households per unit-year-bedroom cell (lnR_all)
local mincell_mkt 30                 // min renter households per unit-year (idx2)
local display    brief               // brief: run and save every row, but show only the summary
                                     //   (the headline table, then each group's table). full:
                                     //   also show each regression as it runs

local okz : list mainrent in zori_names
if !inlist("`mainrent'", "idx2", "lnR_all") & !`okz' {
    di as error "mainrent must be lnR_all, idx2 or a name in zori_names (`zori_names')"
    exit 198
}
capture confirm integer number `fdmain'
if _rc {
    di as error "fdmain must be a positive whole number of years"
    exit 198
}
if `fdmain' < 1 {
    di as error "fdmain must be a positive whole number of years"
    exit 198
}
capture confirm number `migshare'
if _rc {
    di as error "migshare must be a number above 0 and at most 1"
    exit 198
}
if `migshare' <= 0 | `migshare' > 1 {
    di as error "migshare must be a number above 0 and at most 1"
    exit 198
}
if !inlist(`mainonly', 0, 1) {
    di as error "mainonly must be 0 or 1"
    exit 198
}
if !inlist("`rtime'", "t", "tall", "avg") {
    di as error "rtime must be t, tall or avg"
    exit 198
}
local rtlab "year t"
if "`rtime'" == "avg" local rtlab "mean of t-1 and t"
if !inlist("`rentform'", "levels", "diff", "t", "t1") {
    di as error "rentform must be levels, diff, t or t1"
    exit 198
}
* rentform: rsfx holds the suffixes of the rent regressors (rent_t, alt_t,
* mv_t, ...; rent_d1 = log rent in t less t-1, rent_d2 = t-1 less t-2), rflab
* says what they are, and hl_<suffix> labels each in the headline table. ryr
* is the one rent year with rentform = t or t1
local ryr
if "`rentform'" == "levels" {
    local rsfx  t t1 t2
    local rflab "rent in t, t-1 and t-2"
}
else if "`rentform'" == "diff" {
    local rsfx  d1 d2
    local rflab "changes in rent, t-1 to t and t-2 to t-1"
}
else {
    local rsfx  `rentform'
    local ryr   t
    if "`rentform'" == "t1" local ryr t-1
    local rflab "rent in `ryr' only"
}
local hl_t  "rent in t"
local hl_t1 "rent in t-1"
local hl_t2 "rent in t-2"
local hl_d1 "rent change, t-1 to t"
local hl_d2 "rent change, t-2 to t-1"
if !inlist("`incmeas'", "lnW", "lnI") {
    di as error "incmeas must be lnW (wage income) or lnI (total personal income)"
    exit 198
}
local ctlset : list retokenize ctlset
if !inlist("`ctlset'", "inc", "inc bartik") {
    di as error "ctlset must be inc or inc bartik"
    exit 198
}
* usebk: the income, movi and smi rows also hold the Bartik shock fixed (set
* to 0 in section 3 if it has no data). Their labels (ctlsp in specs and
* titles, hflab in the headline, ctlnote in the notes) are set there too.
local usebk = "`ctlset'" == "inc bartik"
if !inlist("`display'", "brief", "full") {
    di as error "display must be brief or full"
    exit 198
}
* sh (noisily with display = full) turns on each regression's output in
* section 3
local sh
if "`display'" == "full" local sh noisily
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
* new_cohab_desc_build.do (sections 0-2a): in the folder Stata is in when
* this file starts, or else in root
local build "`c(pwd)'/new_cohab_desc_build.do"
capture confirm file "`build'"
if _rc local build "`root'/new_cohab_desc_build.do"
cd "`root'"
capture mkdir "`outdir'"
foreach f in `hextract' `pextracts' `hpi_file' {
    capture confirm file "`f'"
    if _rc {
        di as error "`f' not found in `root'"
        exit 601
    }
}
capture confirm file "`build'"
if _rc {
    di as error "new_cohab_desc_build.do not found in root or in the folder Stata started in"
    exit 601
}
local tag `sfx'
if `remainders' local tag `sfx'r

capture log close ncd
log using "`outdir'/new_cohab_desc`tag'.log", replace text name(ncd)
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

* _lsamp: the sample of the fixed-effects ladder (main results, alt rows) for
* one rent measure: cells with its log rent in t, t-1 and t-2 (stub_l0,
* stub_l1, stub_l2) and every ladder outcome, less the cells that rung 5
* (unit x age and division x year x age effects) would drop as singletons,
* repeated until none are left. Every rung then runs on the same cells, so
* the coefficients change along the ladder only because the fixed effects
* do. need() lists other regressors that must be there too (log income and,
* when it is built, the Bartik shock in the income, movi and smi rows).
* Keeps the sort order (and so the xtset panel).
*     _lsamp newvar, rent(lnR_all) [need(linc bartik_t bartik_t1)]
capture program drop _lsamp
program define _lsamp, sortpreserve
    syntax newvarname, RENT(string) [NEED(varlist numeric)]
    tempvar n1 n2
    quietly {
        gen byte `varlist' = `rent'_l0 < . & `rent'_l1 < . & `rent'_l2 < . & h_new < . ///
            & h_one < . & h_both < . & h_new_r < . & h_new_o < . & atrisk > 0 & atrisk < .
        foreach v of local need {
            replace `varlist' = 0 if `v' >= .
        }
        local nsing 1
        while `nsing' > 0 {
            bysort metro agegrp: egen long `n1' = total(`varlist')
            bysort division year agegrp: egen long `n2' = total(`varlist')
            count if `varlist' & (`n1' < 2 | `n2' < 2)
            local nsing = r(N)
            replace `varlist' = 0 if `n1' < 2 | `n2' < 2
            drop `n1' `n2'
        }
    }
end

* _fp ("fit and post"): run one regression quietly, then save it with _post
* (one line printed, one row per regressor in the results file).
* Used for every row but the main table, which saves its regressions with
* _post directly.
*
*     _fp y x1 [x2 ...] [if], h(handle) id(alt1r5) sec(altrent) absorb(<FE>) ///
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
* again: print one line (b and SE on the first regressor, N, clusters), then
* b and SE on each other regressor, and save one row per regressor. The main
* table writes each regression out as a plain reghdfe command and saves it
* this way; _fp uses it for every other row. The outcome, regressors, weights and sample come from e().
*
*     reghdfe y x1 [x2 ...] [aw = wt], absorb(<FE>) vce(cluster metro)
*     _post, h(handle) id(main15) sec(main) spec("description") ///
*         [rent(lnR_all) dep(h_new) ymvar(h_new) xsd test(vars) absorb(<FE>)]
*
* The options:
*   h()      the results file (the postfile opened in section 3)
*   id()     row name;  sec()  which section 4 table it goes in
*   spec()   description;  rent()  rent measure (label only)
*   dep()    outcome label (default: the outcome)
*   ymvar()  variable whose mean in the sample is the outcome mean for the
*            elasticity (default: the outcome): the level, for outcomes in
*            differences
*   xsd      also save, on each regressor's row, the SD of that regressor
*            left after the fixed effects and the other regressors, i.e. the
*            variation its coefficient uses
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
    * xsd: each regressor's SD after the fixed effects and the other regressors
    * (xs<i> for the i-th regressor)
    local nx : word count `x'
    forvalues i = 1/`nx' {
        local xs`i' = .
    }
    if "`xsd'" != "" {
        tempname est
        estimates store `est'
        forvalues i = 1/`nx' {
            local xi : word `i' of `x'
            local xo : list x - xi
            tempvar xr
            capture quietly reghdfe `xi' `xo' if `s' `wexp', absorb(`absorb') residuals(`xr')
            if !_rc {
                quietly summarize `xr' if `s' `wexp'
                local xs`i' = r(sd)
            }
            capture drop `xr'
        }
        quietly estimates restore `est'
    }
    if "`dep'" == "" local dep `y'
    local first 1
    local i 0
    foreach v of local x {
        local ++i
        local xs `xs`i''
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
        else {
            di as txt "            " %-50s "`v'" " b = " as res %9.3f `b' as txt " (" ///
                as res %8.3f `se' as txt ")"
        }
    }
    c_local fp_ym `ym'
end

* _lcsum: after _fp, _fpp or _post, save the sum of coefficients of the
* regression in e() (lincom) as one more row of the same id: coef rent_sum,
* key 0. With the rent regressors rent_t rent_t1 rent_t2 (rentform = levels),
* the slope on rent 1 log point higher in all three years, t, t-1 and t-2.
* Same N, clusters, outcome mean (so el = sum / mean) and years as the
* regression; p from the t distribution with e(df_r) degrees of freedom, as
* in _post, or from the normal where e(df_r) isn't set (ppmlhdfe). After
* _fpp give dep(), the outcome's name (e(depvar) is the count cnt), and
* ym(1), the mean _fpp saves, so that el is the sum itself.
*     _lcsum, h(handle) id(bw25) sec(samemetro) spec("description") ///
*         coefs(rent_t rent_t1 rent_t2) [rent(lnR_all) dep(hm_new) ym(1)]
capture program drop _lcsum
program define _lcsum
    syntax, H(name) ID(string) SEC(string) SPEC(string) COEFs(string) [RENT(string) ///
        DEP(string) YM(string)]
    local y `e(depvar)'
    local wexp
    if "`e(wtype)'" != "" local wexp [`e(wtype)' `e(wexp)']
    tempvar s
    quietly gen byte `s' = e(sample)
    if "`ym'" == "" {
        quietly summarize `y' if `s' `wexp'
        local ym = r(mean)
    }
    quietly summarize year if `s', meanonly
    local ylo = r(min)
    local yhi = r(max)
    local N  = e(N)
    local G  = e(N_clust)
    if `G' >= . local G = e(N_clust1)
    local df = e(df_r)
    local coefs : list retokenize coefs
    local expr : subinstr local coefs " " " + ", all
    quietly lincom `expr'
    local b  = r(estimate)
    local se = r(se)
    local p  = .
    if `se' < . & `se' > 0 {
        if `df' < . local p = 2 * ttail(`df', abs(`b' / `se'))
        else        local p = 2 * normal(-abs(`b' / `se'))
    }
    if "`dep'" == "" local dep `y'
    post `h' ("`id'") ("`sec'") ("`dep'") ("`rent'") ("`spec'") ("rent_sum") (0) (`b') ///
        (`se') (`p') (`N') (`G') (`ym') (.) (.) (`ylo') (`yhi')
    di as txt "            " %-50s "sum: `expr'" " b = " as res %9.3f `b' as txt " (" ///
        as res %8.3f `se' as txt ")"
end

* _fpp ("fit and post", PPML): the smg rows' PPML columns. Runs ppmlhdfe
* quietly on the outcome as a count and saves it as _post saves a regression:
* one line printed, one row per regressor in the results file.
*
*     _fpp y x1 [x2 ...] [if], h(handle) id(smg1p1) sec(samemetro) ///
*         absorb(<FE>) w(atrisk) spec("description") [rent(lnR_all) dep(hm_new) ///
*         vce(cluster metro)]
*
* y is a rate per 1,000 of w (w: the weight of y's linear row). _fpp makes it
* a count, cnt = y x w / 1,000 (left in memory), and runs, quietly,
*
*     ppmlhdfe cnt x1 x2 ... [if], exposure(w) absorb(<FE>) vce(cluster metro)
*
* which gives the same estimates as PPML on y weighted by w (the 1/1,000 only
* moves the constant, which the fixed effects absorb). Each b is an
* elasticity: the proportional change in y per log point of the regressor.
* Saved with ymean = 1, so section 4's el (b / ymean) is b itself and mde_el
* is 2.8 x SE, as the mov rows' elasticities once were; xsd is left missing.
* N is e(N), the cells ppmlhdfe used after dropping singletons, separated
* cells and groups whose outcome is 0 throughout. p from the t distribution
* with e(df_r) degrees of freedom if ppmlhdfe sets it, from the normal if
* not. Sets fp_ok and fp_ym in the caller (fp_ym: y's own mean, weighted by
* w, on the cells used, for section 4's footer) and leaves the estimates in
* e(), for _lcsum (with dep() and ym(1)).
capture program drop _fpp
program define _fpp
    syntax varlist(min=2 numeric) [if], H(name) ID(string) SEC(string) SPEC(string) ///
        ABSorb(string) W(varname) [RENT(string) DEP(string) VCE(string)]
    gettoken y x : varlist
    if "`vce'" == "" local vce cluster metro
    capture drop cnt
    quietly gen double cnt = `y' * `w' / 1000
    label var cnt "`y' x `w' / 1,000: the outcome of the PPML rows, as a count"
    capture quietly ppmlhdfe cnt `x' `if', exposure(`w') absorb(`absorb') vce(`vce')
    if _rc {
        noisily di as error "  `id': ppmlhdfe failed (rc = " _rc "): `spec'"
        c_local fp_ok 0
        exit
    }
    if e(converged) == 0 noisily di as error "  `id': ppmlhdfe did not converge: `spec'"
    local N  = e(N)
    local G  = e(N_clust)
    if `G' >= . local G = e(N_clust1)
    local df = e(df_r)
    tempvar s
    quietly gen byte `s' = e(sample)
    quietly count if `s'
    if r(N) != `N' noisily di as txt "  `id': e(sample) holds " r(N) " cells, e(N) = `N'"
    quietly summarize `y' if `s' [aw = `w']
    local ym = r(mean)
    quietly summarize year if `s', meanonly
    local ylo = r(min)
    local yhi = r(max)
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
        if `se' < . {
            if `df' < . local p = 2 * ttail(`df', abs(`b' / `se'))
            else        local p = 2 * normal(-abs(`b' / `se'))
        }
        post `h' ("`id'") ("`sec'") ("`dep'") ("`rent'") ("`spec'") ("`v'") (`first') (`b') ///
            (`se') (`p') (`N') (`G') (1) (.) (.) (`ylo') (`yhi')
        if `first' {
            di as txt "  " %-9s "`id'" " " %-50s substr("`spec'", 1, 50) " b = " ///
                as res %9.3f `b' as txt " (" as res %8.3f `se' as txt ")  N = " ///
                as res %8.0fc `N' as txt "  G = " as res `G'
            local first 0
        }
        else {
            di as txt "            " %-50s "`v'" " b = " as res %9.3f `b' as txt " (" ///
                as res %8.3f `se' as txt ")"
        }
    }
    c_local fp_ok 1
    c_local fp_ym `ym'
end

* _hl: mark one results row for section 4's headline table
*     _hl k id, grp(Main) lab("description") [dep(h_both) coef(diff)]
* k is the row's place in the table. Without coef(), the row is the id's key
* row (its first regressor). Needs row, group and result in the data.
capture program drop _hl
program define _hl
    syntax anything, GRP(string) LAB(string) [DEP(string) COEF(string)]
    gettoken k id : anything
    local id = strtrim("`id'")
    tempvar m
    if "`coef'" != "" quietly gen byte `m' = id == "`id'" & coef == "`coef'"
    else quietly gen byte `m' = id == "`id'" & key == 1
    if "`dep'" != "" quietly replace `m' = 0 if dep != "`dep'"
    quietly replace row    = `k'     if `m'
    quietly replace group  = "`grp'" if `m'
    quietly replace result = "`lab'" if `m'
end

* _rtab: print one regression table in section 4 from the results file in
* memory. One column per regression (id), in the order given; ids that
* weren't run are left out. For each coefficient in coefs() three lines:
*   b with stars (* p < .10, ** p < .05, *** p < .01)
*   (se), clustered by unit
*   [el], b / the outcome's mean on the regression's sample
* Then a Yes/No row for each fixed effect, read from the rows' spec (the part
* after ": ", effects joined by " + "), N, clusters, the outcome mean and the
* outcome years. Rent coefficients (names ending in _t, _t1, _t2) are
* labelled "Log rent, year t" etc., changes in rent (_d1, _d2, with rentform
* = diff) "Log rent, t minus t-1" and "Log rent, t-1 minus t-2"; linc "Log
* income, year t"; bartik_t and bartik_t1 "Bartik shock, year t" and "year
* t-1" (ctlset = inc bartik); rent_sum (_lcsum) "Sum: rent t + t-1 + t-2";
* lncnt and lnpsh (the smg rows' controls) by name.
* Options for the smg tables, which mix linear and PPML columns:
*   elast()  ids whose b is already an elasticity (PPML): no [el] line
*   means()  one value per id in ids(), shown as the outcome mean in place of
*            ymean ("." keeps ymean): the PPML rows save ymean = 1
*   ctl()    controls: one more footer row, Yes where the column has a row
*            for the first of them
* Inside a
* quietly block, call it with noi: a noisily inside a program can't undo a
* quietly from outside it, so without noi nothing is shown.
*     noi _rtab, ids(main11 main12 main13 main14 main15) coefs(rent_t rent_t1 rent_t2) ///
*         title("Main results: h_new") [heads(h_new h_one ...) elast(ids) ///
*         means(. . 1.234 ...) ctl(lncnt lnpsh)]
capture program drop _rtab
program define _rtab
    syntax, IDs(string) COEFs(string) TItle(string) [HEADs(string) ELAST(string) ///
        MEANs(string) CTL(string)]
    * The columns that were run
    local keep
    local hk
    local mk
    local j 0
    foreach id of local ids {
        local ++j
        quietly count if id == "`id'"
        if r(N) > 0 {
            local keep `keep' `id'
            local h : word `j' of `heads'
            local hk `hk' `h'
            local m : word `j' of `means'
            local mk `mk' `m'
        }
    }
    local ids `keep'
    local heads `hk'
    local means `mk'
    local nc : word count `ids'
    if `nc' == 0 exit
    local lw 26                                         // label column width
    local cw 13                                         // column width
    local tw = `lw' + `cw' * `nc' + 2
    forvalues j = 1/`nc' {
        local pos`j' = `lw' + (`j' - 1) * `cw' + 3      // numbers in pos..pos+8
    }
    * Each column's fixed effects, from its spec: "age + division x year +
    * unit" becomes the words age division_x_year unit
    local fall
    forvalues j = 1/`nc' {
        local id : word `j' of `ids'
        local sp
        forvalues i = 1/`=_N' {
            if id[`i'] == "`id'" {
                local sp = spec[`i']
                continue, break
            }
        }
        local fe = substr("`sp'", strpos("`sp'", ": ") + 2, .)
        local fe = subinstr("`fe'", " x ", "_x_", .)
        local fe = subinstr("`fe'", " + ", " ", .)
        local fe`j' `fe'
        local fall : list fall | fe
    }
    noisily {
        di as txt _n "`title'"
        di as txt "{hline `tw'}"
        forvalues j = 1/`nc' {
            di as txt _col(`=`pos`j'' - 2') %12s "(`j')" _c
        }
        di ""
        if "`heads'" != "" {
            forvalues j = 1/`nc' {
                local h : word `j' of `heads'
                di as txt _col(`=`pos`j'' - 2') %12s "`h'" _c
            }
            di ""
        }
        di as txt "{hline `tw'}"
        foreach c of local coefs {
            local lab "Log rent, year t"
            if regexm("`c'", "_t1$") local lab "Log rent, year t-1"
            if regexm("`c'", "_t2$") local lab "Log rent, year t-2"
            if regexm("`c'", "_d1$") local lab "Log rent, t minus t-1"
            if regexm("`c'", "_d2$") local lab "Log rent, t-1 minus t-2"
            if "`c'" == "linc" local lab "Log income, year t"
            if "`c'" == "bartik_t"  local lab "Bartik shock, year t"
            if "`c'" == "bartik_t1" local lab "Bartik shock, year t-1"
            if "`c'" == "rent_sum"  local lab "Sum: rent t + t-1 + t-2"
            if "`c'" == "lncnt"     local lab "lncnt: log placed MIGPUMAs"
            if "`c'" == "lnpsh"     local lab "lnpsh: log placed share"
            forvalues j = 1/`nc' {
                local id : word `j' of `ids'
                foreach v in b se p el {
                    quietly summarize `v' if id == "`id'" & coef == "`c'", meanonly
                    local `v'`j' = r(mean)
                }
            }
            di as txt "`lab'" _c
            forvalues j = 1/`nc' {
                local st
                if `p`j'' < .10 local st "*"
                if `p`j'' < .05 local st "**"
                if `p`j'' < .01 local st "***"
                if `b`j'' < . di _col(`pos`j'') as res %9.3f `b`j'' as txt "`st'" _c
            }
            di ""
            forvalues j = 1/`nc' {
                if `se`j'' < . {
                    local t = "(" + strtrim(string(`se`j'', "%9.3f")) + ")"
                    di _col(`pos`j'') as txt %10s "`t'" _c
                }
            }
            di ""
            forvalues j = 1/`nc' {
                local id : word `j' of `ids'
                local ise : list id in elast
                if `el`j'' < . & !`ise' {
                    local t = "[" + strtrim(string(`el`j'', "%9.3f")) + "]"
                    di _col(`pos`j'') as txt %10s "`t'" _c
                }
            }
            di ""
        }
        di as txt "{hline `tw'}"
        foreach f of local fall {
            local fl = subinstr("`f'", "_x_", " x ", .)
            local fl = strupper(substr("`fl'", 1, 1)) + substr("`fl'", 2, .) + " FE"
            di as txt "`fl'" _c
            forvalues j = 1/`nc' {
                local isin : list f in fe`j'
                di _col(`pos`j'') as txt %10s cond(`isin', "Yes", "No") _c
            }
            di ""
        }
        if "`ctl'" != "" {
            local c1 : word 1 of `ctl'
            di as txt "Controls: `ctl'" _c
            forvalues j = 1/`nc' {
                local id : word `j' of `ids'
                quietly count if id == "`id'" & coef == "`c1'"
                local isin = r(N) > 0
                di _col(`pos`j'') as txt %10s cond(`isin', "Yes", "No") _c
            }
            di ""
        }
        foreach v in N G ymean ylo yhi {
            forvalues j = 1/`nc' {
                local id : word `j' of `ids'
                quietly summarize `v' if id == "`id'", meanonly
                local `v'`j' = r(mean)
            }
        }
        * means(): the outcome mean to show in place of ymean ("." keeps it)
        forvalues j = 1/`nc' {
            local m : word `j' of `means'
            if !inlist("`m'", "", ".") local ymean`j' = `m'
        }
        di as txt "N (cells)" _c
        forvalues j = 1/`nc' {
            di _col(`pos`j'') as res %10.0fc `N`j'' _c
        }
        di ""
        di as txt "Clusters (units)" _c
        forvalues j = 1/`nc' {
            di _col(`pos`j'') as res %10.0fc `G`j'' _c
        }
        di ""
        di as txt "Mean of outcome" _c
        forvalues j = 1/`nc' {
            di _col(`pos`j'') as res %10.3f `ymean`j'' _c
        }
        di ""
        di as txt "Outcome years" _c
        forvalues j = 1/`nc' {
            di _col(`pos`j'') as res %10s "`ylo`j''-`yhi`j''" _c
        }
        di ""
        di as txt "{hline `tw'}"
    }
end

*==============================================================================
* 0-2a. Input files: new_cohab_desc_build.do
*    The crosswalk, units, divisions, prices and ZORI (section 0), the person
*    pass and its cells (1-1e) and the ACS rent indexes (2a), built from the
*    raw extracts and saved in outdir. Each is built once and reused (prices
*    and ZORI every run); rebuild = 1 rebuilds them. Included, not run, so it
*    uses the settings above.
*==============================================================================
include "`build'"

*==============================================================================
* 2b. Exposures: unit x year panel
*    Rents, prices and income as used in the analysis (_x: year t or the mean
*    of years t-1 and t, by rtime), and levels in t, t-1, t-2, t+1 and t+2
*    (_l0, _l1, _l2, _f1, _f2; the main results use _l0-_l2, the timing rows
*    in new_cohab_desc_checks.do _l0, _l1, _f1 and _f2). Also the
*    renter households behind the ACS indexes (nR_all, n2) and idx2's
*    sampling variance (v2), which that file's large-unit and noise rows use.
*    And the Bartik shock in t and t-1 (bartik_l0, bartik_l1) and the
*    employment rate (emprate, year t), built below from nc_employment: the
*    income, movi and smi rows use the Bartik shock with ctlset = inc bartik,
*    and new_cohab_desc_checks.do's local demand rows use both.
*==============================================================================
di as txt _n "{hline 78}" _n "2b. Exposures" _n "{hline 78}"
* Bartik shock and employment rate by unit and year, from nc_employment
* (new_cohab_desc_build.do's person pass; built only when every person
* extract has ind1990 and incwage):
*   bartik   predicted log employment change since 2006-08: each unit's
*            2006-08 industry mix (the eight groups of step13_gonogo.do;
*            workers aged `emplo'-`emphi' with wage income) applied to
*            national employment growth by industry, with the unit itself left
*            out of the national totals. About 0 in 2006-08 in every unit.
*   emprate  share of 25-44 year olds with wage income in the past 12 months
capture confirm file "`outdir'/nc_employment`tag'.dta"
local hasemp = _rc == 0
if !`hasemp' {
    di as txt "No nc_employment (it needs ind1990 and incwage in every person extract): no"
    di as txt "Bartik shock or employment rate."
}
else {
    use "`outdir'/nc_employment`tag'.dta", clear
    quietly count if inrange(year, 2006, 2008)
    if r(N) == 0 {
        local hasemp 0
        di as txt "nc_employment has no 2006-08 data (the base years of the industry mix): no"
        di as txt "Bartik shock or employment rate."
    }
}
if `hasemp' {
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

* Every unit x year, 2003-2025, so leads and lags line up across gaps
use metro if metro < . using "`outdir'/nc_metros`tag'.dta", clear
bysort metro: keep if _n == 1
expand 23
bysort metro: gen int year = 2002 + _n
merge 1:1 metro year using "`outdir'/nc_fhfa`tag'.dta", keepusing(lnp) keep(master match) nogen
quietly describe using "`outdir'/nc_rents`tag'.dta", varlist
local rvl `r(varlist)'
local rkeep idx2 lnR_all
foreach v in nR_all n2 v2 {
    local okv : list v in rvl
    if `okv' local rkeep `rkeep' `v'
}
merge 1:1 metro year using "`outdir'/nc_rents`tag'.dta", keepusing(`rkeep') ///
    keep(master match) nogen
foreach v in nR_all n2 v2 {
    capture confirm variable `v'
    if _rc gen double `v' = .
}
* Income (nc_income: new_cohab_desc_build.do, section 1c), in logs: lnW (wage
* income), lnI (total personal income)
local ivl
capture confirm file "`outdir'/nc_income`tag'.dta"
if !_rc {
    merge 1:1 metro year using "`outdir'/nc_income`tag'.dta", keep(master match) nogen
    capture confirm variable medwage
    if !_rc {
        gen double lnW = ln(medwage)
        label var lnW "Log median wage income, `alo'-`ahi' year olds with wages"
        local ivl `ivl' lnW
    }
    capture confirm variable medinc
    if !_rc {
        gen double lnI = ln(medinc) if medinc > 0
        label var lnI "Log median total personal income, `alo'-`ahi' year olds"
        local ivl `ivl' lnI
    }
}
local okinc : list incmeas in ivl
if !`okinc' & "`ivl'" != "" {
    local inc0 `incmeas'
    local incmeas : word 1 of `ivl'
    di as txt "incmeas = `inc0' has no data; using `incmeas' instead."
}
local inclab "median wage income of `alo'-`ahi' year olds with wages"
if "`incmeas'" == "lnI" local inclab "median total personal income of `alo'-`ahi' year olds"
capture confirm file "`outdir'/nc_zori`tag'.dta"
if !_rc merge 1:1 metro year using "`outdir'/nc_zori`tag'.dta", keep(master match) nogen
if `hasemp' merge 1:1 metro year using `bk', keep(master match) nogen
local zvars
foreach zn of local zori_names {
    capture confirm variable `zn'
    if !_rc local zvars `zvars' `zn'
}
xtset metro year
foreach v in idx2 lnR_all `zvars' lnp `ivl' {
    gen double `v'_x  = (`v' + L.`v') / 2
    gen double `v'_l0 = `v'
    gen double `v'_l1 = L.`v'
    gen double `v'_l2 = L2.`v'
    gen double `v'_f1 = F.`v'
    gen double `v'_f2 = F2.`v'
    * rtime: _x becomes year t, on the mean's cells (t) or on every cell (tall)
    if "`rtime'" == "t"    quietly replace `v'_x = `v'_l0 if `v'_x < .
    if "`rtime'" == "tall" quietly replace `v'_x = `v'_l0
}
* The Bartik shock in t and t-1, whatever rtime is (the employment rate stays
* in year t, as emprate)
local bkvars
if `hasemp' {
    gen double bartik_l0 = bartik
    gen double bartik_l1 = L.bartik
    label var bartik_l0 "Bartik shock (predicted log employment change since 2006-08), year t"
    label var bartik_l1 "Bartik shock (predicted log employment change since 2006-08), year t-1"
    local bkvars bartik_l0 emprate
}
di as txt "Rent timing (rtime = `rtime'): rents, prices and income in _x are the `rtlab'."
label var idx2_x    "Log ACS market rent (idx2, recent movers), `rtlab'"
label var lnR_all_x "Log ACS all-renter rent index, `rtlab'"
label var lnp_x     "Log FHFA price index, `rtlab'"
foreach zn of local zvars {
    label var `zn'_x "Log ZORI (`zn'), `rtlab'"
}

* Rent measures with data, the main one first; lnR_all if the main one has
* none
local rcand `mainrent' lnR_all `zvars' idx2
local rcand : list uniq rcand
local rlist
foreach r of local rcand {
    capture confirm variable `r'_x
    if _rc continue
    quietly count if `r'_x < .
    if r(N) > 0 local rlist `rlist' `r'
}
local ok : list mainrent in rlist
if !`ok' {
    di as txt "mainrent = `mainrent' has no data; using lnR_all instead."
    local mainrent lnR_all
}
local rrest : list rlist - mainrent
local rlist `mainrent' `rrest'
if `mainonly' local rlist `mainrent'

label var v2 "Sampling variance of idx2 (year t)"
di as txt "Rent measures with data: `rlist'. Main: `mainrent'."
local ekeep
if `hasemp' local ekeep emprate
keep metro year *_x *_l0 *_l1 *_l2 *_f1 *_f2 nR_all n2 v2 `ekeep'
local svars
foreach v in `rlist' lnp `ivl' {
    local svars `svars' `v'_x
}
summarize `svars' `bkvars'
save "`outdir'/ncd_exposures`tag'.dta", replace

*==============================================================================
* 3. Analysis: unit x year x age group cells
*==============================================================================
noisily di as txt _n "{hline 78}" _n "3. Analysis" _n "{hline 78}"
if "`display'" == "brief" {
    di as txt "display = brief: every row is run and saved, but only the summary at the"
    di as txt "end is shown (also in new_cohab_desc_summary`tag'.log). display = full shows"
    di as txt "each regression as it runs."
}
* Section 3 runs inside one quietly block, so with display = brief neither
* the commands nor their output appear. Lines starting with the local sh
* (noisily with display = full) show again with display = full. Errors,
* skipped groups and the sample sizes always show.
local m_nc 0
local m_nu 0
local m_y0 .
local m_y1 .
quietly {
    use "`outdir'/nc_popcells`tag'.dta", clear
    capture confirm file "`outdir'/nc_plcells`tag'.dta"
    local hasplc = _rc == 0
    if `hasplc' {
        merge 1:1 metro year age using "`outdir'/nc_plcells`tag'.dta", keepusing(n_mar n_sin) ///
            keep(master match) nogen
    }
    else {
        gen double n_mar = .
        gen double n_sin = .
    }
    capture confirm file "`outdir'/nc_smcells`tag'.dta"
    local hassmc = _rc == 0
    local hasmar 0
    if `hassmc' {
        merge 1:1 metro year age using "`outdir'/nc_smcells`tag'.dta", ///
            keepusing(n_one_sm n_both_sm n_amb_sm n_mamb_sm n_marold n_coh_old n_migpl ///
            migpl_sh) keep(master match) nogen
        * nc_smcells holds every cell with people in it; zero in any other
        foreach v in n_one_sm n_both_sm n_amb_sm n_coh_old {
            replace `v' = 0 if `v' == .
        }
        * m_amb's counts need MARRINYR (ACS 2008 on): missing without it
        count if n_marold > 0 & n_marold < .
        local hasmar = r(N) > 0
    }
    else {
        foreach v in n_one_sm n_both_sm n_amb_sm n_mamb_sm n_marold n_coh_old n_migpl migpl_sh {
            gen double `v' = .
        }
    }
    _agegrp "`agecuts'"
    keep if agegrp < .
    collapse (sum) pop n_single n_one n_both n_amb n_new_r n_new_o n_mar n_sin n_one_sm ///
        n_both_sm n_amb_sm n_mamb_sm n_marold n_coh_old nobs (max) n_migpl migpl_sh, ///
        by(metro year agegrp)
    * collapse turns missing into 0: MARRINYR starts in 2008
    replace n_marold  = . if year < 2008 | !`hasmar'
    replace n_mamb_sm = . if year < 2008 | !`hasmar'
    gen double n_new   = n_one + n_both
    gen double atrisk  = n_single + n_new
    gen double h_one   = 1000 * n_one   / atrisk
    gen double h_both  = 1000 * n_both  / atrisk
    gen double h_new   = 1000 * n_new   / atrisk
    gen double h_new_r = 1000 * n_new_r / atrisk
    gen double h_new_o = 1000 * n_new_o / atrisk
    * Comparison with other moves, per 1,000 people aged `alo'-`ahi' (the moves
    * rows use pb_new, pb_mar and pb_sin)
    gen double pb_new  = 1000 * n_new  / pop      // all new cohabitants (h_new's numerator)
    gen double pb_both = 1000 * n_both / pop      // new couples who both moved, from different places
    gen double pb_amb  = 1000 * n_amb  / pop      // cohabiting couples relocating together
    gen double pb_mar  = 1000 * n_mar  / pop if `hasplc'   // married couples relocating together
    gen double pb_sin  = 1000 * n_sin  / pop if `hasplc'   // singles from another state or abroad
    label var atrisk  "Weighted people at risk: singles plus new cohabitants (weight)"
    label var h_one   "Per 1,000 at risk: one partner moved in"
    label var h_both  "Per 1,000 at risk: both moved, from different places"
    label var h_new   "Per 1,000 at risk: h_one + h_both"
    label var h_new_r "Per 1,000 at risk: new cohabitants in a rented home"
    label var h_new_o "Per 1,000 at risk: new cohabitants in an owned home"
    label var pb_new  "Per 1,000 people: new cohabitants (one moved in or both moved)"
    label var pb_both "Per 1,000 people: new couples who both moved, from different places"
    label var pb_amb  "Per 1,000 people: cohabiting couples who both moved from the same place"
    label var pb_mar  "Per 1,000 people: married couples who both moved from the same place"
    label var pb_sin  "Per 1,000 people: singles from another state or abroad"
    * Same-metro movers only (the same-metro rows): new couples whose movers
    * all moved within the unit (new_cohab_desc_build.do, section 1e), per
    * 1,000 at risk, so each is part of h_one, h_both or h_new
    gen double n_new_sm = n_one_sm + n_both_sm
    gen double hm_one   = 1000 * n_one_sm  / atrisk if `hassmc'
    gen double hm_both  = 1000 * n_both_sm / atrisk if `hassmc'
    gen double hm_new   = 1000 * n_new_sm  / atrisk if `hassmc'
    label var hm_one  "Per 1,000 at risk: one partner moved in, from within the unit"
    label var hm_both "Per 1,000 at risk: both moved, from different places within the unit"
    label var hm_new  "Per 1,000 at risk: hm_one + hm_both (only same-metro movers)"
    * Ambiguous movers (the same-metro rows; new_cohab_desc_build.do, section
    * 1e). Each person counts once, in their own age group, aged `alo'-`ahi',
    * in every count:
    *   h_amb      unmarried couples who both moved from the same MIGPUMA,
    *              placed in the unit, per 1,000 at risk (the denominator of
    *              hm_new, so the two add up): existing couples relocating
    *              together, or new couples who were neighbors a year ago
    *   m_amb      married people (spouse present) who didn't marry in the
    *              past 12 months and both moved from the same MIGPUMA in the
    *              unit, per 1,000 married people (spouse present) who didn't
    *              marry in the past 12 months: the relocation rate of
    *              existing married couples (ACS 2008 on)
    *   h_amb_rel  the relocations m_amb's rate implies for the existing
    *              cohabitors (not in a new couple), per 1,000 at risk:
    *              (m_amb / 1,000) x n_coh_old, per 1,000 at risk
    *   h_amb_nb   h_amb - h_amb_rel: the new neighbor couples inside h_amb.
    *              Not bounded at 0: a cell with fewer same-MIGPUMA cohabitors
    *              than m_amb implies has a negative value
    gen double h_amb     = 1000 * n_amb_sm  / atrisk   if `hassmc'
    gen double m_amb     = 1000 * n_mamb_sm / n_marold if `hassmc' & n_marold > 0 & n_marold < .
    gen double h_amb_rel = m_amb * n_coh_old / atrisk
    gen double h_amb_nb  = h_amb - h_amb_rel
    label var h_amb     "Per 1,000 at risk: cohabitants, both moved from the same MIGPUMA in the unit"
    label var m_amb     "Per 1,000 married (not in past year): both moved from one MIGPUMA in the unit"
    label var h_amb_rel "Per 1,000 at risk: expected relocations, m_amb x existing cohabitors"
    label var h_amb_nb  "Per 1,000 at risk: h_amb - h_amb_rel (new neighbor couples)"
    * Both moved from within the unit, every origin (the bw rows): hm_both
    * counts only couples from different MIGPUMAs, and the new couples from the
    * same MIGPUMA are inside h_amb, so
    *   hb_nb   hm_both + h_amb_nb: new couples who both moved from within the
    *           unit, from different MIGPUMAs or (estimated) from the same one
    *   hb_amb  hm_both + h_amb: the upper bound on that count, every
    *           same-MIGPUMA cohabiting couple counted as new
    *           (hb_amb = hb_nb + h_amb_rel, and h_amb_rel >= 0)
    gen double hb_nb  = hm_both + h_amb_nb
    gen double hb_amb = hm_both + h_amb
    label var hb_nb  "Per 1,000 at risk: hm_both + h_amb_nb (new couples, both moved within the unit)"
    label var hb_amb "Per 1,000 at risk: hm_both + h_amb (upper bound: every same-MIGPUMA couple new)"
    label var n_marold  "Weighted married people, spouse present, who didn't marry in the past year"
    label var n_coh_old "Weighted cohabitants not in a new couple (existing cohabitors)"
    merge m:1 metro using "`outdir'/nc_metro_division`tag'.dta", keepusing(division) ///
        keep(match) nogen
    merge m:1 metro year using "`outdir'/ncd_exposures`tag'.dta", keep(master match) nogen
    gen byte rem  = metro >= 90000
    gen byte vint = year >= 2012                  // MIGPUMA vintage (2010-based from 2012)
    * MIGPUMAs placed in the unit (n_migpl, in the cell's vintage;
    * new_cohab_desc_build.do, section 1e). hm_both needs two partners from
    * different MIGPUMAs placed in the unit, so it is 0 by construction in a
    * unit and vintage with fewer than two. nmig_v: the unit's count in the
    * cell's vintage, in every cell of the unit and vintage (also the smg
    * rows' lncnt, below); nmig_lo: the unit's count in the vintage with
    * fewer; mig2 = 1 for units with two or more in each vintage, the only
    * units where hm_both can be nonzero in every year (missing otherwise, so
    * that _lsamp's need() can use it: bw45)
    bysort metro vint: egen nmig_v = max(n_migpl)
    bysort metro: egen nmig_lo = min(nmig_v)
    gen byte mig2 = 1 if nmig_lo >= 2 & nmig_lo < .
    label var n_migpl "MIGPUMAs placed in the unit, in the cell's MIGPUMA vintage"
    label var nmig_v  "MIGPUMAs placed in the unit, by unit x vintage"
    label var nmig_lo "MIGPUMAs placed in the unit, in the vintage with fewer"
    label var mig2    "1 = unit has 2+ MIGPUMAs placed in it in each vintage (missing otherwise)"

    * The 2012 MIGPUMA redraw by unit and vintage: the smg rows' controls
    * (section 3, SAME-METRO block). vint = 1 from 2012.
    *   nmig_v     MIGPUMAs placed in the unit (above): hm_both needs partners
    *              from two different ones
    *   plshare_v  the share of the unit's residents who live in a MIGPUMA
    *              placed in it (migpl_sh; new_cohab_desc_build.do, section
    *              1e): a mover counts as local only if their origin is placed.
    *              From the people the placement itself uses: of those who
    *              moved within their own MIGPUMA (MIGRATE1D 23) and live in
    *              the unit, pooled over the vintage's years, the weighted
    *              share whose MIGPUMA is placed in the unit. They are the only
    *              people whose current MIGPUMA the extracts give (they hold
    *              CPUMA0010, not the PUMA), and they are movers, like the
    *              origins being placed. migshare is one threshold for every
    *              MIGPUMA, not a value by unit and vintage, so it can't stand in
    *   lncnt      ln(nmig_v), missing where no MIGPUMA is placed
    *   lnpsh      ln(plshare_v)
    *   s2         1 in unit-vintages with nmig_v >= 2, where both logs exist and
    *              hm_both isn't 0 by construction (missing otherwise, for
    *              _lsamp's need())
    * Each holds one value per unit and vintage: assert that the cells' counts
    * and shares agree with it, and that it doesn't vary within unit x vintage
    bysort metro vint: egen double plshare_v = max(migpl_sh)
    gen double lncnt = ln(nmig_v)
    gen double lnpsh = ln(plshare_v)
    gen byte s2 = 1 if nmig_v >= 2 & nmig_v < .
    label var migpl_sh  "Share of the unit's residents in MIGPUMAs placed in it, cell's vintage"
    label var plshare_v "Share of the unit's residents in MIGPUMAs placed in it, by unit x vintage"
    label var lncnt     "Log MIGPUMAs placed in the unit, ln(nmig_v)"
    label var lnpsh     "Log share of the unit's residents in its placed MIGPUMAs, ln(plshare_v)"
    label var s2        "1 = unit-vintage with 2+ placed MIGPUMAs (missing otherwise): the smg rows"
    assert n_migpl  == nmig_v    if n_migpl  < .
    assert migpl_sh == plshare_v if migpl_sh < .
    foreach v in nmig_v plshare_v lncnt lnpsh {
        bysort metro vint (`v'): assert `v'[1] == `v'[_N]
    }

    * The main rent measure and prices, under short names
    gen double rent  = `mainrent'_x               // log rent, year t or mean of t-1 and t (rtime)
    gen double price = lnp_x                      // log FHFA price index, same timing (spec1 in
                                                  //   new_cohab_desc_checks.do)
    label var rent  "Log rent (`mainrent'), `rtlab'"
    label var price "Log FHFA house price index, `rtlab'"

    * The main results' rents: the main rent measure in t, t-1 and t-2,
    * whatever rtime is, and their sample, lsample (program _lsamp): the same
    * cells in every rung of the ladder
    gen double rent_t  = `mainrent'_l0
    gen double rent_t1 = `mainrent'_l1
    gen double rent_t2 = `mainrent'_l2
    label var rent_t  "Log rent (`mainrent'), year t"
    label var rent_t1 "Log rent (`mainrent'), year t-1"
    label var rent_t2 "Log rent (`mainrent'), year t-2"
    * rentform = diff: the changes in log rent from t-1 to t and from t-2 to t-1
    * in their place. They need rent in all three years, so lsample fits them too
    gen double rent_d1 = rent_t  - rent_t1
    gen double rent_d2 = rent_t1 - rent_t2
    label var rent_d1 "Change in log rent (`mainrent'), t-1 to t"
    label var rent_d2 "Change in log rent (`mainrent'), t-2 to t-1"

    * The Bartik shock in t and t-1 (section 2b), under short names. With
    * ctlset = inc bartik, the income, movi and smi rows hold it fixed with log
    * income (ictl); whatever ctlset is, their samples need it whenever it is
    * built (ineed), so a run with each setting uses the same cells. Without
    * it (no nc_employment), those rows hold income alone, as before.
    local hasbk 0
    capture confirm variable bartik_l0 bartik_l1
    if !_rc {
        count if bartik_l0 < . & bartik_l1 < .
        if r(N) > 0 local hasbk 1
    }
    if `hasbk' {
        gen double bartik_t  = bartik_l0
        gen double bartik_t1 = bartik_l1
        label var bartik_t  "Bartik shock, year t"
        label var bartik_t1 "Bartik shock, year t-1"
    }
    if `usebk' & !`hasbk' {
        noisily di as txt _n "ctlset = inc bartik, but there is no Bartik shock (it needs nc_employment:"
        noisily di as txt "ind1990 and incwage in every person extract). The income, movi and smi rows"
        noisily di as txt "hold log income alone (ctlset = inc)."
        local usebk 0
        local ctlset inc
    }
    local ineed linc
    if `hasbk' local ineed linc bartik_t bartik_t1
    local ictl linc
    local ctlsp   "log income"
    local hflab   "income held fixed"
    local ctlnote "log income in year t"
    if `usebk' {
        local ictl    linc bartik_t bartik_t1
        local ctlsp   "log income + Bartik"
        local hflab   "income and Bartik held fixed"
        local ctlnote "log income in year t and the Bartik shock in t and t-1"
    }
    _lsamp lsample, rent(`mainrent')
    label var lsample "Main results' cells: rent in t, t-1 and t-2, no rung-5 singletons"

    * The fixed-effects ladder of the main results and the alt, income and
    * moves rows, written the way reghdfe's absorb() reads them: lad<r> is rung
    * r's fixed effects, ladlab<r> its label. No MIGPUMA vintage effects in any
    * rung, whatever vintfe is.
    local lad1    agegrp
    local lad2    agegrp year
    local lad3    agegrp year metro
    local lad4    agegrp division#year metro
    local lad5    metro#agegrp division#year#agegrp
    local ladlab1 "age"
    local ladlab2 "age + year"
    local ladlab3 "age + year + unit"
    local ladlab4 "age + division x year + unit"
    local ladlab5 "unit x age + division x year x age"

    * fe_main: the fixed effects of new_cohab_desc_checks.do's levels
    * regressions on one rent regressor (stored with the cells for it; nothing
    * here uses it), written the way reghdfe's absorb() reads them:
    * metro#agegrp#vint is one effect for each unit x age group x MIGPUMA
    * vintage, division#year#agegrp one for each division x year x age group.
    if `vintfe' local fe_main metro#agegrp#vint division#year#agegrp
    else        local fe_main metro#agegrp division#year#agegrp

    * For the differences: the panel is unit x age group (g_ma); division x year
    * x age (g_dya) are the time effects
    egen long g_ma  = group(metro agegrp)
    egen long g_dya = group(division year agegrp)
    quietly xtset g_ma year

    * fdmain-year differences (new_cohab_desc_checks.do's rows in
    * differences): changes in rent (timed by rtime) and the outcomes, their
    * weights, and the unit x age effects for differences that span 2012 (with
    * vintfe = 1)
    quietly {
        gen byte   span_m  = `vintfe' & year >= 2012 & year - `fdmain' < 2012
        egen long  gj_m    = group(g_ma) if span_m
        replace    gj_m    = 0 if gj_m == .
        gen double wd_m    = 1 / (1 / atrisk + 1 / L`fdmain'.atrisk)
        gen double drent   = rent   - L`fdmain'.rent
        gen double dh_new  = h_new  - L`fdmain'.h_new
        gen double dh_both = h_both - L`fdmain'.h_both
    }
    label var gj_m    "Unit x age effect for `fdmain'-year differences spanning 2012 (0 = none)"
    label var wd_m    "Weight for `fdmain'-year differences: 1 / (1/atrisk[t] + 1/atrisk[t-`fdmain'])"
    label var drent   "`fdmain'-year change in log rent (`mainrent')"
    label var dh_new  "`fdmain'-year change in h_new"
    label var dh_both "`fdmain'-year change in h_both"

    * The settings this run used, stored with the cells:
    * new_cohab_desc_checks.do reads them from here, so it always uses the
    * same rent measures, timing and fixed effects as these cells
    foreach s in mainrent rlist mainonly rtime rtlab vintfe fdmain fe_main ctlout agecuts alo ahi {
        char _dta[ncd_`s'] ``s''
    }
    save "`outdir'/ncd_cells`tag'.dta", replace

    preserve
        collapse (sum) atrisk n_one n_both n_new (count) cells = nobs (p50) med_n = nobs, ///
            by(agegrp rem)
        gen double h_one  = 1000 * n_one  / atrisk
        gen double h_both = 1000 * n_both / atrisk
        gen double h_new  = 1000 * n_new  / atrisk
        format h_one h_both h_new %7.1f
        format atrisk %14.0fc
        `sh' di as txt "People at risk (weighted, all years), cells, median records per cell, and pooled"
        `sh' di as txt "rates per 1,000, by age group and unit type (rem 1 = state remainder):"
        `sh' list agegrp rem cells med_n atrisk h_one h_both h_new, noobs abbreviate(8)
    restore

    noisily di as txt _n "Cells, outcome years and units with each rent measure:"
    foreach r of local rlist {
        quietly count if `r'_x < .
        local nc = r(N)
        quietly summarize year if `r'_x < ., meanonly
        local y0 = r(min)
        local y1 = r(max)
        tempvar tg
        quietly egen byte `tg' = tag(metro) if `r'_x < .
        quietly count if `tg' == 1
        local nu = r(N)
        drop `tg'
        if "`r'" == "`mainrent'" {
            local m_nc `nc'
            local m_y0 `y0'
            local m_y1 `y1'
            local m_nu `nu'
        }
        noisily di as txt "  " %-8s "`r'" "  cells " as res %6.0fc `nc' as txt "  years " as res "`y0'-`y1'" ///
            as txt "  units " as res `nu'
    }
    * The main results' cells (lsample: rent in t, t-1 and t-2)
    quietly count if lsample
    local l_nc = r(N)
    quietly summarize year if lsample, meanonly
    local l_y0 = r(min)
    local l_y1 = r(max)
    tempvar tg
    quietly egen byte `tg' = tag(metro) if lsample
    quietly count if `tg' == 1
    local l_nu = r(N)
    drop `tg'
    noisily di as txt "  Main results (`mainrent' in t, t-1 and t-2):  cells " as res %6.0fc `l_nc' ///
        as txt "  years " as res "`l_y0'-`l_y1'" as txt "  units " as res `l_nu'

    tempname H
    postfile `H' str12 id str12 sec str10 dep str10 rent str80 spec str14 coef byte key ///
        double(b se p) long(N G) double(ymean ptest xsd) int(ylo yhi) ///
        using "`outdir'/ncd_results`tag'.dta", replace

    *------------------------------------------------------------------------------
    * MAIN RESULTS: a fixed-effects ladder, main11-main35 (sec main; the main
    * rent measure)
    *
    * One observation = unit (metro or state remainder) x year x age group.
    *   outcome = b0 * rent_t + b1 * rent_t1 + b2 * rent_t2 + FE + error
    *   rent_t, rent_t1, rent_t2  log rent (mainrent) in years t, t-1 and t-2,
    *          whatever rtime is; each b holds the other two years' rent fixed.
    *          No price control.
    *   outcomes  h_new (o = 1), h_one (o = 2), h_both (o = 3)
    *   FE, rung r = 1-5 (lad<r>, defined above; no MIGPUMA vintage effects in
    *   any rung, whatever vintfe is; the alt, income and moves rows use the
    *   same ladder):
    *     1  age group                               agegrp
    *     2  + year                                  agegrp year
    *     3  + unit                                  agegrp year metro
    *     4  division x year in place of year        agegrp division#year metro
    *     5  unit x age + division x year x age      metro#agegrp division#year#agegrp
    *        (the additive age effects replaced by age interacted with the unit
    *        and with the division x year effects: fe_main without vintage)
    *   Rungs 1-2 compare units with each other; from rung 3 on, a unit's
    *   high-rent years with its own low-rent years: relative to the year's
    *   national level (3), to the rest of its division in the same year (4),
    *   and in rung 5 both separately for each age group.
    *   sample   lsample in every rung (_lsamp, built above, before the cells
    *            are saved): the same cells throughout
    *   weights  people at risk;  SEs clustered by unit
    * Row id main<o><r>, e.g. main15 = h_new, rung 5. Each id saves three rows,
    * one per rent coefficient (coef rent_t, rent_t1, rent_t2; rent_t is the key
    * row).
    * b is per 1,000 at risk per log point of rent, so b/10 is roughly the
    * difference in move-ins that goes with 10% higher rent in that year, the
    * other two years' rent held fixed. Not an effect of rent.
    * rentform = diff: the regressors are rent_d1 (rent_t - rent_t1) and
    * rent_d2 (rent_t1 - rent_t2) instead, two rows per id (rent_d1 is the key
    * row), each b per log point of rent growth over that year, the other
    * year's growth held fixed. rentform = t or t1: rent_t or rent_t1 alone,
    * one row per id. Same ladder and cells. All the rows below (alt, income,
    * moves, same-metro) follow rentform the same way.
    * Each regression is a plain reghdfe command (rung r's fixed effects in
    * lad<r>), saved to the results file with _post, which reads it from e():
    * nothing is run twice, and what is saved is what is shown.
    *------------------------------------------------------------------------------
    `sh' di as txt _n "Main results. Rent: `mainrent', `rflab' (rentform = `rentform');"
    `sh' di as txt "no price control. A ladder of fixed effects, on the same cells (lsample) in every rung."
    local pm h(`H') sec(main) rent(`mainrent') xsd     // _post options shared by every main row
    * The rent regressors (rentform): rent_t rent_t1 rent_t2 (levels), rent_d1
    * rent_d2 (diff), rent_t (t) or rent_t1 (t1)
    local rents
    foreach s of local rsfx {
        local rents `rents' rent_`s'
    }
    local lab_h_new  "All new cohabitations"
    local lab_h_one  "One partner moved in"
    local lab_h_both "Both moved, from different places"
    local o 0
    foreach y in h_new h_one h_both {
        local ++o
        `sh' di as txt _n "main`o'1-main`o'5. `lab_`y'' (`y')"
        forvalues rg = 1/5 {
            `sh' di as txt _n "Rung `rg': `ladlab`rg''"
            `sh' reghdfe `y' `rents' if lsample [aw = atrisk], absorb(`lad`rg'') vce(cluster metro)
            `sh' _post, `pm' id(main`o'`rg') spec("`y': `ladlab`rg''")
            estimates store main`o'`rg'
        }
        `sh' di as txt _n "`y'. Columns: rungs 1-5 (main`o'1-main`o'5)"
        `sh' estimates table main`o'1 main`o'2 main`o'3 main`o'4 main`o'5, keep(`rents') ///
            b(%9.3f) se(%9.3f) p(%5.3f) stats(N N_clust)
    }


    *------------------------------------------------------------------------------
    * NEW COUPLES BY TENURE, EVERY RENT MEASURE: alt rows (sec altrent)
    * The main results' specification (rent in t, t-1 and t-2, along the same
    * five-rung ladder lad1-lad5) for new cohabitants in a rented home
    * (h_new_r) and in an owned home (h_new_o), with every rent measure in
    * rlist (only the main one with mainonly = 1). Across tenures: do new
    * couples who rent move with rent differently from those who own? Across
    * measures: does the result depend on how rent is measured?
    * Each measure runs on its own ladder sample (_lsamp: its rent in all three
    * years, no rung-5 singletons), the same cells in every rung. For the main
    * measure that is lsample, so alt1r<r> and alt1o<r> split main1<r> by
    * tenure (h_new_r + h_new_o is h_new less the new cohabitants whose home
    * has no tenure recorded).
    *   alt<j><t><r>  measure j in rlist (1 = the main measure), tenure t (r =
    *          rented, h_new_r; o = owned, h_new_o), rung r. Three rows each,
    *          one per rent coefficient: coef alt_t, alt_t1, alt_t2, measure j's
    *          log rent in t, t-1 and t-2 (alt_t is the key row). With
    *          rentform = diff, two rows: alt_d1 and alt_d2, its changes;
    *          with t or t1, one: alt_t or alt_t1
    *   weights  people at risk;  SEs clustered by unit
    *------------------------------------------------------------------------------
    `sh' di as txt _n "New couples by tenure: `rflab' along the ladder, every rent measure"
    local arents
    foreach s of local rsfx {
        local arents `arents' alt_`s'
    }
    local j 0
    foreach r of local rlist {
        local ++j
        foreach v in alt_t alt_t1 alt_t2 alt_d1 alt_d2 asample {
            capture drop `v'
        }
        gen double alt_t  = `r'_l0
        gen double alt_t1 = `r'_l1
        gen double alt_t2 = `r'_l2
        gen double alt_d1 = alt_t  - alt_t1
        gen double alt_d2 = alt_t1 - alt_t2
        _lsamp asample, rent(`r')
        `sh' di as txt _n "  `r'"
        foreach y in h_new_r h_new_o {
            local tn = substr("`y'", -1, 1)                     // r (rented) or o (owned)
            forvalues rg = 1/5 {
                `sh' _fp `y' `arents' if asample, h(`H') id(alt`j'`tn'`rg') sec(altrent) ///
                    absorb(`lad`rg'') w(atrisk) rent(`r') xsd spec("`y': `ladlab`rg''")
            }
        }
    }
    foreach v in alt_t alt_t1 alt_t2 alt_d1 alt_d2 asample {
        capture drop `v'
    }

    *------------------------------------------------------------------------------
    * RENT RELATIVE TO INCOME: inc rows (sec income)
    * Does it matter whether rent rises faster than local incomes? The main
    * results' specification (main rent measure in t, t-1 and t-2, along the
    * same five-rung ladder lad1-lad5) with log income in year t added. Income
    * is the log median of incmeas among people aged `alo'-`ahi' in the unit
    * (new_cohab_desc_build.do, section 1c), in year t whatever rtime is. With
    * log income held fixed, each rent coefficient is the association with rent
    * at a given income: rent rising relative to income. Income also rises in
    * local booms, so holding it fixed answers a narrower question than rent
    * alone.
    * ctlset = inc bartik also holds the Bartik shock in t and t-1 fixed
    * (bartik_t, bartik_t1: predicted employment growth from the unit's
    * industry mix, section 2b), here and in the movi and smi rows: each rent
    * coefficient is then rent rising relative to income, at a given level of
    * predicted hiring. Compare with a ctlset = inc run, on the same cells, for
    * what predicted hiring adds beyond income. At rung 1 (no year effects) the
    * Bartik shock partly stands in for the national cycle, and at rung 2 (no
    * unit effects) it compares growth since 2006-08 across units, so read what
    * it changes from rung 3 on.
    *   inc<o><r>  outcome o (1 h_new, 2 h_one, 3 h_both, as in main), rung r.
    *          Four rows each, one per coefficient: coef
    *          rent_t, rent_t1, rent_t2 (rent_t is the key row) and linc
    *          (other rentform values: main's rent regressors and linc;
    *          income stays the log level in year t); with ctlset = inc
    *          bartik, two more: bartik_t and bartik_t1
    *   sample   isample (_lsamp): the main results' cells that also have
    *            income and, when it is built, the Bartik shock in t and t-1
    *            (ineed, whatever ctlset is), the same cells in every rung. If
    *            those cover every cell, these are main's cells, so inc<o><r>
    *            compares directly with the same rung of main<o><r>.
    *   weights  people at risk;  SEs clustered by unit
    *------------------------------------------------------------------------------
    local doinc 0
    capture confirm variable `incmeas'_l0
    if !_rc {
        quietly count if `incmeas'_l0 < . & lsample
        if r(N) > 0 local doinc 1
    }
    if !`doinc' {
        noisily di as txt _n "Income rows skipped: no income measure (they need incwage or inctot in every"
        noisily di as txt "person extract; see new_cohab_desc_build.do, section 1c)."
    }
    else {
        foreach v in linc isample {
            capture drop `v'
        }
        quietly gen double linc = `incmeas'_l0
        label var linc "Log `inclab', year t"
        _lsamp isample, rent(`mainrent') need(`ineed')
        local irents `rents' `ictl'
        `sh' di as txt _n "Rent relative to income (income: `inclab', year t): `rflab'"
        `sh' di as txt "+ `ctlnote' (ctlset = `ctlset'), along the ladder"
        local o 0
        foreach y in h_new h_one h_both {
            local ++o
            `sh' di as txt _n "  `y'"
            forvalues rg = 1/5 {
                `sh' _fp `y' `irents' if isample, h(`H') id(inc`o'`rg') sec(income) ///
                    absorb(`lad`rg'') w(atrisk) rent(`mainrent') xsd ///
                    spec("`y' + `ctlsp': `ladlab`rg''")
            }
        }
    }

    *------------------------------------------------------------------------------
    * COMPARISON WITH OTHER MOVES: mov rows (sec moves)
    *
    * Is the rent association specific to new couples, or do high-rent years
    * come with more moves of every kind? The main results' specification (rent
    * in t, t-1 and t-2, along the same five-rung ladder lad1-lad5) for three
    * outcomes, all per 1,000 people aged `alo'-`ahi' in the cell (pop), so
    * they share one denominator:
    *   1 pb_new  all new cohabitants: one moved in or both moved (h_new's
    *             numerator)
    *   2 pb_mar  married couples who both moved from the same place (includes
    *             some newlyweds who lived together before marrying)
    *   3 pb_sin  singles who lived in another state or abroad a year ago
    * Each outcome is its own regression; compare their elasticities (el = b /
    * the outcome's mean on the sample, weighted by pop, in section 4). For the
    * j-th rent measure (the main one first, then those in cmprents with data):
    *   mov<j><o><r>  outcome o, rung r. Three rows each, one per rent
    *          coefficient: coef mv_t, mv_t1, mv_t2, measure j's log rent in
    *          t, t-1 and t-2 (mv_t is the key row). With rentform = diff,
    *          two rows: mv_d1 and mv_d2, its changes; with t or t1, one:
    *          mv_t or mv_t1
    *   movi<j><o><r>  the same with log income in year t added (linc, as in
    *          the income rows; needs income data): one more row, coef linc.
    *          Compare el across the three outcomes here too: with income held
    *          fixed, does pb_new still rise with rent faster than pb_mar and
    *          pb_sin, or did high-rent years only look like high-mobility
    *          years because they were high-income years? With ctlset = inc
    *          bartik, the Bartik shock in t and t-1 is held fixed too (two
    *          more rows, coef bartik_t and bartik_t1): does the gap survive
    *          years of predicted hiring, when people of every kind move?
    *   sample   msample (_lsamp): measure j's ladder cells with all three
    *            outcomes, the same cells in every rung and outcome. For the
    *            main measure, the main results' cells that nc_plcells covers.
    *            movi: msamplei, msample's cells that also have income and,
    *            when it is built, the Bartik shock (ineed, whatever ctlset
    *            is; the same cells if those cover them all)
    *   weights  people (pop);  SEs clustered by unit
    *------------------------------------------------------------------------------
    local pys pb_new pb_mar pb_sin
    local cmpr `mainrent' `cmprents'
    local cmpr : list uniq cmpr
    local cmpr : list cmpr & rlist
    local docmp = `hasplc' & "`cmpr'" != ""
    if !`docmp' {
        noisily di as txt _n "Comparison with other moves skipped: it needs nc_plcells (new_cohab_desc_build.do,"
        noisily di as txt "section 1b) and a rent measure in cmprents (`cmprents') with data."
    }
    else {
        `sh' di as txt _n "Comparison with other moves. Means per 1,000 people aged `alo'-`ahi', all cells:"
        foreach v of local pys {
            quietly summarize `v' [aw = pop]
            `sh' di as txt "  " %-8s "`v'" as res %9.2f r(mean)
        }
        local mrents
        foreach s of local rsfx {
            local mrents `mrents' mv_`s'
        }
        local j 0
        foreach r of local cmpr {
            local ++j
            foreach v in mv_t mv_t1 mv_t2 mv_d1 mv_d2 msample msamplei {
                capture drop `v'
            }
            gen double mv_t  = `r'_l0
            gen double mv_t1 = `r'_l1
            gen double mv_t2 = `r'_l2
            gen double mv_d1 = mv_t  - mv_t1
            gen double mv_d2 = mv_t1 - mv_t2
            _lsamp msample, rent(`r') need(`pys')
            `sh' di as txt _n "  `r'"
            local o 0
            foreach y of local pys {
                local ++o
                forvalues rg = 1/5 {
                    `sh' _fp `y' `mrents' if msample, h(`H') id(mov`j'`o'`rg') sec(moves) ///
                        absorb(`lad`rg'') w(pop) rent(`r') xsd spec("`y': `ladlab`rg''")
                }
            }
            * The same with log income in year t held fixed, and the Bartik
            * shock with ctlset = inc bartik (movi rows)
            if `doinc' {
                _lsamp msamplei, rent(`r') need(`pys' `ineed')
                `sh' di as txt _n "  `r' + `ctlsp'"
                local o 0
                foreach y of local pys {
                    local ++o
                    forvalues rg = 1/5 {
                        `sh' _fp `y' `mrents' `ictl' if msamplei, h(`H') id(movi`j'`o'`rg') ///
                            sec(moves) absorb(`lad`rg'') w(pop) rent(`r') xsd ///
                            spec("`y' + `ctlsp': `ladlab`rg''")
                    }
                }
            }
        }
        if !`doinc' noisily di as txt "Moves rows with log income (movi) skipped: no income data."
        foreach v in mv_t mv_t1 mv_t2 mv_d1 mv_d2 msample msamplei {
            capture drop `v'
        }
    }

    *------------------------------------------------------------------------------
    * SAME-METRO MOVERS: sm rows (sec samemetro)
    *
    * Do the rent associations come from local moves? The main results' full
    * specification (rent in t, t-1 and t-2, rung 5: unit x age and division x
    * year x age effects), with the outcomes counting only new couples whose
    * movers all moved within the unit: they lived elsewhere in the same metro
    * a year ago (for a state remainder, elsewhere in the remainder). Couples
    * with a partner from another metro, the rest of the state, another state
    * or abroad are left out. A move within the metro keeps the mover in the
    * same housing and labor market, so it is about where to live and with
    * whom, while moves from outside follow jobs and family more than local
    * rents; a rent association that is about the cost of housing should show
    * at least as strongly among same-metro movers. A mover's origin is a
    * migration PUMA, placed in a unit in new_cohab_desc_build.do, section 1e
    * (migshare). Same denominators (people at risk), so each outcome is part
    * of the one counting every mover:
    *   hm_new   hm_one + hm_both (part of h_new)
    *   hm_one   one partner moved in, from within the unit (part of h_one)
    *   hm_both  both moved, from different places, both from within the
    *            unit (part of h_both)
    *   sm<o>5   outcome o (1 hm_new, 2 hm_one, 3 hm_both), rung 5, rent in t,
    *            t-1 and t-2: main<o>5 with the same-metro outcome
    *   smi<o>5  the same + log income in year t (and the Bartik shock in t
    *            and t-1 with ctlset = inc bartik): the income rows' rung 5
    *            with the same-metro outcome (needs income data)
    * Three rows per id, one per rent coefficient (rent_t is the key row), and
    * a fourth for linc in smi (with ctlset = inc bartik, two more: bartik_t
    * and bartik_t1; other rentform values: main's rent regressors in place of
    * the three). Samples: the main results' cells (lsample) and
    * the income rows' cells (isample), less any without the same-metro
    * outcomes (_lsamp), so each row compares with main<o>5 or the matching
    * income row on the same cells. Weights people at risk; SEs clustered by
    * unit. The same-metro outcomes are smaller, so compare elasticities (el),
    * not b.
    *
    * Ambiguous movers. Unmarried couples who both moved from the same MIGPUMA
    * aren't counted as new couples: they may be an existing couple relocating
    * together, or two people who lived near each other (in the same MIGPUMA)
    * and moved in together. Within the unit:
    *   sm45  h_amb      both moved from the same MIGPUMA in the unit, per 1,000
    *                    at risk (weights: people at risk)
    *   sm55  m_amb      married couples relocating together the same way, per
    *                    1,000 married people (spouse present) who didn't marry
    *                    in the past 12 months (weights: those married people):
    *                    how often existing couples relocate within the unit
    *   sm65  h_amb_rel  m_amb's rate times the existing cohabitors (not in a new
    *                    couple), per 1,000 at risk: the relocations h_amb would
    *                    hold if cohabiting couples relocated like married ones
    *   sm75  h_amb_nb   h_amb - h_amb_rel: the new neighbor couples inside h_amb
    *   smi45-smi75      the same + log income in year t (and the Bartik shock
    *                    with ctlset = inc bartik)
    * If h_amb's el is close to m_amb's, h_amb moves with rent the way local
    * relocation of existing couples does; if it is above, the extra comes
    * from couples forming. h_amb = h_amb_rel + h_amb_nb in every cell, and the
    * three run on the same cells, weights and regressors, so their b add up:
    * b(h_amb) = b(h_amb_rel) + b(h_amb_nb). h_amb_rel's slope carries m_amb's
    * slope and that of the existing cohabitors relative to people at risk.
    * Cohabiting couples rent more than married ones of the same age, and
    * renters move more, so h_amb_rel may understate their relocations and
    * h_amb_nb overstate the new neighbor couples. m_amb needs MARRINYR, asked
    * from ACS 2008, so all four run on amsample (and amsamplei): cells with
    * all four outcomes (2008 on), less rung-5 singletons; h_amb loses 2007
    * so that it compares with m_amb on the same cells. Without MARRINYR only
    * h_amb runs (sm45, smi45), on every cell with it.
    *
    * Both moved from within the unit, every origin (bw rows). hm_both leaves
    * out couples who both moved from the same MIGPUMA, and in a unit with one
    * placed MIGPUMA every couple who both moved from within it did, so there
    * hm_both is 0 by construction. Two ways around it, all rung 5 with
    * rentform's rent regressors, weights people at risk:
    *   bw15  hm_both  on amsample (the ambiguous movers' cells, 2008 on): sm35
    *                  on those cells, the reference for bw25-bw45
    *   bw25  hb_nb    hm_both + h_amb_nb, on amsample: new couples who both
    *                  moved from within the unit, from different MIGPUMAs or
    *                  (estimated, as in sm75) from the same one.
    *                  b(bw25) = b(bw15) + b(sm75) exactly (same cells,
    *                  weights and regressors)
    *   bw35  hb_amb   hm_both + h_amb, on amsample: the upper bound on that
    *                  count, every same-MIGPUMA cohabiting couple counted as
    *                  new. b(bw35) = b(bw25) + b(sm65): an upper bound on the
    *                  level, not on the slope, which moves with h_amb_rel's
    *   bw45  hm_both  on amsample's cells in units with two or more MIGPUMAs
    *                  placed in them in each vintage (mig2), the only units
    *                  where hm_both can be nonzero in every year, less any
    *                  rung-5 singletons that leaves (bwsample). Against bw15:
    *                  what the units where it is 0 by construction did to it
    * With rentform = levels each id saves a fourth row, coef rent_sum: the sum
    * of the three rent coefficients (lincom, _lcsum), the slope on rent 1 log
    * point higher in t, t-1 and t-2 alike. Not with diff (the three implied
    * levels coefficients sum to 0 by construction) or t and t1 (one
    * coefficient). Without MARRINYR, bw25 is skipped and amsample is h_amb's
    * cells (2007 on).
    *
    * The 2012 MIGPUMA redraw (smg rows). hm_new, hm_one, hm_both, h_amb and the
    * hb_ outcomes depend on MIGPUMA geography, which changed in 2012. How many
    * local couples they catch depends on how many MIGPUMAs are placed in the
    * unit (nmig_v: hm_both needs partners from two different ones) and on how
    * much of the unit those placed MIGPUMAs cover (plshare_v: a mover counts
    * as local only if their origin is placed). Both are fixed within a unit
    * and vintage and change at 2012 (built with the cells, above), so each
    * acts as a scale factor on the outcome. In PPML a scale factor is
    * additive in logs, so lncnt = ln(nmig_v) and lnpsh = ln(plshare_v) can
    * stand in for unit x age x vintage effects. In the linear rows they only
    * shift intercepts, so there they are a rough check. rentform's rent
    * regressors, weights people at risk, SEs clustered by unit:
    *   smg<o><v>  outcome o (1 hm_new, 2 hm_one, 3 hm_both, 4 hb_amb),
    *              variant v:
    *     l0  linear (reghdfe, _fp), rung 5: the baseline for these cells
    *     l1  l0 + lncnt + lnpsh
    *     p1  PPML (ppmlhdfe, _fpp), rung-5 fixed effects
    *     p2  p1 + lncnt + lnpsh
    *     p3  PPML, unit x age x vintage + division x year x age effects
    *   smgr<o><v>  reference rows, no controls: p1 and p3 for h_new (o = 1),
    *              h_one (2) and h_both (3), to compare the same-metro
    *              elasticities with every mover's
    * Samples: s2 (cells in unit-vintages with nmig_v >= 2, so both logs exist
    * and hm_both isn't 0 by construction) intersected with the cells of the
    * existing linear row for the same outcome, less rung-5 singletons
    * (_lsamp), the same cells in every variant: sgsample (smsample's cells,
    * sm15 and sm25) for hm_new and hm_one; sgasample (amsample's, bw15 and
    * bw35) for hm_both and hb_amb; sgrsample (lsample's, main15-main35) for
    * the reference rows. If every unit with 2+ placed MIGPUMAs in one vintage
    * has 2+ in the other, s2 is mig2 on these cells, sgasample is bwsample and
    * smg3l0 is bw45; section 4 checks it. PPML drops the cells of groups whose
    * outcome is 0 throughout (and cells separated by the regressors), so its
    * N can be below l0's on the same sample: the N saved is the one ppmlhdfe
    * used. PPML coefficients are elasticities, saved with ymean = 1 so that
    * el = b (the outcome's own mean, on PPML's cells, is in section 4's
    * footer); the linear ones are per 1,000 at risk, el = b / mean. hb_nb and
    * h_amb_nb are left out: they can be negative, and PPML needs y >= 0. With
    * rentform = levels each id also saves the sum of its rent coefficients
    * (_lcsum, coef rent_sum). The PPML rows need ppmlhdfe (skipped without
    * it); l0 and l1 run either way.
    *------------------------------------------------------------------------------
    local dosm 0
    capture confirm variable hm_new
    if !_rc {
        quietly count if hm_new < . & lsample
        if r(N) > 0 local dosm 1
    }
    if !`dosm' {
        noisily di as txt _n "Same-metro rows skipped: they need nc_smcells (new_cohab_desc_build.do,"
        noisily di as txt "section 1e)."
    }
    else {
        `sh' di as txt _n "Same-metro movers: rung 5, `rflab' (sm), + `ctlsp' (smi)"
        local smy hm_new hm_one hm_both
        local ps h(`H') sec(samemetro) rent(`mainrent') xsd     // options shared by every sm row
        foreach v in smsample smsamplei {
            capture drop `v'
        }
        _lsamp smsample, rent(`mainrent') need(`smy')
        local o 0
        foreach y of local smy {
            local ++o
            `sh' _fp `y' `rents' if smsample, `ps' id(sm`o'5) absorb(`lad5') ///
                w(atrisk) spec("`y': `ladlab5'")
        }
        if `doinc' {
            _lsamp smsamplei, rent(`mainrent') need(`smy' `ineed')
            local o 0
            foreach y of local smy {
                local ++o
                `sh' _fp `y' `rents' `ictl' if smsamplei, `ps' id(smi`o'5) ///
                    absorb(`lad5') w(atrisk) spec("`y' + `ctlsp': `ladlab5'")
            }
        }
        else noisily di as txt "Same-metro rows with log income (smi) skipped: no income data."

        * Ambiguous movers: h_amb, m_amb, h_amb_rel, h_amb_nb (ids sm45-sm75,
        * smi45-smi75), on the same cells; each weighted by its denominator
        local domar 0
        quietly count if m_amb < . & lsample
        if r(N) > 0 local domar 1
        if `domar' {
            local amy h_amb m_amb h_amb_rel h_amb_nb
        }
        else {
            local amy h_amb
            noisily di as txt "Ambiguous-mover rows m_amb, h_amb_rel and h_amb_nb skipped: they need MARRINYR"
            noisily di as txt "(ACS 2008 on) in every person extract, or from msupp (see the settings)."
        }
        foreach v in amsample amsamplei {
            capture drop `v'
        }
        _lsamp amsample, rent(`mainrent') need(`amy')
        local o 3
        foreach y of local amy {
            local ++o
            local wy atrisk
            if "`y'" == "m_amb" local wy n_marold
            `sh' _fp `y' `rents' if amsample, `ps' id(sm`o'5) absorb(`lad5') ///
                w(`wy') spec("`y': `ladlab5'")
        }
        if `doinc' {
            _lsamp amsamplei, rent(`mainrent') need(`amy' `ineed')
            local o 3
            foreach y of local amy {
                local ++o
                local wy atrisk
                if "`y'" == "m_amb" local wy n_marold
                `sh' _fp `y' `rents' `ictl' if amsamplei, `ps' id(smi`o'5) ///
                    absorb(`lad5') w(`wy') spec("`y' + `ctlsp': `ladlab5'")
            }
        }

        * Both moved from within the unit, every origin (bw15-bw45; see the
        * comment block above). Rung 5, weights people at risk; with rentform =
        * levels each id also saves the sum of its three rent coefficients
        * (_lcsum, coef rent_sum)
        local dosum = "`rentform'" == "levels"
        local o 0
        foreach y in hm_both hb_nb hb_amb {
            local ++o
            if "`y'" == "hb_nb" & !`domar' {
                noisily di as txt "bw25 (hb_nb) skipped: h_amb_nb needs MARRINYR."
                continue
            }
            `sh' _fp `y' `rents' if amsample, `ps' id(bw`o'5) absorb(`lad5') ///
                w(atrisk) spec("`y': `ladlab5'")
            if `fp_ok' & `dosum' `sh' _lcsum, h(`H') id(bw`o'5) sec(samemetro) ///
                rent(`mainrent') coefs(`rents') spec("`y': `ladlab5'")
        }
        * hm_both in the units where it can be nonzero: two or more MIGPUMAs
        * placed in the unit in each vintage (mig2), on the cells above, less
        * any rung-5 singletons the restriction leaves
        capture drop bwsample
        _lsamp bwsample, rent(`mainrent') need(`amy' hm_both mig2)
        label var bwsample "bw45's cells: amsample's in units with 2+ placed MIGPUMAs in each vintage"
        count if bwsample
        if r(N) > 0 {
            `sh' _fp hm_both `rents' if bwsample, `ps' id(bw45) absorb(`lad5') ///
                w(atrisk) spec("hm_both, units 2+ MIGPUMAs: `ladlab5'")
            if `fp_ok' & `dosum' `sh' _lcsum, h(`H') id(bw45) sec(samemetro) ///
                rent(`mainrent') coefs(`rents') spec("hm_both, units 2+ MIGPUMAs: `ladlab5'")
        }
        else noisily di as txt "bw45 skipped: no unit has two or more MIGPUMAs placed in it in each vintage."
        * For section 4: units, cells, people at risk and hm_both's movers on
        * amsample that bw45 keeps, and the cells (any year) with hm_both > 0
        * in a unit and vintage with fewer than two placed MIGPUMAs (0 if
        * hm_both is 0 there by construction, as it should be)
        tempvar tg0 tg1
        egen byte `tg0' = tag(metro) if amsample
        egen byte `tg1' = tag(metro) if bwsample
        count if `tg0' == 1
        local bw_u0 = r(N)
        count if `tg1' == 1
        local bw_u1 = r(N)
        drop `tg0' `tg1'
        count if amsample
        local bw_c0 = r(N)
        count if bwsample
        local bw_c1 = r(N)
        foreach v in atrisk n_both_sm {
            summarize `v' if amsample, meanonly
            local t0 = r(sum)
            summarize `v' if bwsample, meanonly
            local bw_sh_`v' = cond(`t0' > 0, 100 * r(sum) / `t0', .)
        }
        count if n_migpl < 2 & n_both_sm > 0 & n_both_sm < .
        local bw_bad = r(N)

        * The 2012 MIGPUMA redraw (smg rows; see the comment block above).
        * First, how much the redraw moved each unit's geography (always
        * shown; section 4 repeats the counts): units whose nmig_v changed
        * between vintages, and their share of people at risk (all cells,
        * every year); units whose plshare_v moved by more than 0.05; units
        * with 2+ placed MIGPUMAs in one vintage only (where s2 and mig2 part);
        * and the change in lncnt and lnpsh across units
        preserve
            keep metro vint nmig_v plshare_v lncnt lnpsh atrisk
            collapse (max) nmig_v plshare_v lncnt lnpsh (sum) atrisk, by(metro vint)
            reshape wide nmig_v plshare_v lncnt lnpsh atrisk, i(metro) j(vint)
            foreach v in nmig_v plshare_v lncnt lnpsh atrisk {
                foreach k in 0 1 {
                    capture confirm variable `v'`k'
                    if _rc gen double `v'`k' = .
                }
            }
            egen double atr = rowtotal(atrisk0 atrisk1)
            gen byte both = nmig_v0 < . & nmig_v1 < .
            gen byte chn  = both & nmig_v1 != nmig_v0
            gen byte chp  = plshare_v0 < . & plshare_v1 < . & abs(plshare_v1 - plshare_v0) > 0.05
            gen byte one2 = both & ((nmig_v0 >= 2) != (nmig_v1 >= 2))
            gen byte two2 = both & nmig_v0 >= 2 & nmig_v1 >= 2
            gen double dlncnt = lncnt1 - lncnt0
            gen double dlnpsh = lnpsh1 - lnpsh0
            label var dlncnt "Change in lncnt, vintage 0 to 1"
            label var dlnpsh "Change in lnpsh, vintage 0 to 1"
            count if both
            local gu_n = r(N)
            summarize atr if both, meanonly
            local at0 = r(sum)
            foreach c in chn chp one2 {
                count if `c'
                local gu_`c' = r(N)
                summarize atr if `c', meanonly
                local gu_s`c' = cond(`at0' > 0, 100 * r(sum) / `at0', .)
            }
            noisily di as txt _n "The 2012 MIGPUMA redraw by unit (the smg rows' controls), vintage 0 (to 2011)"
            noisily di as txt "against 1 (from 2012), over the " as res `gu_n' as txt " units with cells in both."
            noisily di as txt "% at risk: their share of those units' people at risk, all cells, every year."
            noisily di as txt "  placed MIGPUMAs (nmig_v) changed:            " as res %5.0f `gu_chn' ///
                as txt " units, " as res %5.1f `gu_schn' as txt "% at risk"
            noisily di as txt "  placed share (plshare_v) moved by over 0.05: " as res %5.0f `gu_chp' ///
                as txt " units, " as res %5.1f `gu_schp' as txt "% at risk"
            noisily di as txt "  2+ placed MIGPUMAs in one vintage only:      " as res %5.0f `gu_one2' ///
                as txt " units, " as res %5.1f `gu_sone2' as txt "% at risk (smg3l0 = bw45 needs 0)"
            noisily di as txt "Change in lncnt and lnpsh from vintage 0 to 1, across units: every unit with"
            noisily di as txt "both defined, then the units with 2+ placed MIGPUMAs in each vintage (whose"
            noisily di as txt "changes are what identify the controls under unit x age effects)."
            count if dlncnt < . | dlnpsh < .
            if r(N) > 0 noisily tabstat dlncnt dlnpsh, ///
                statistics(n mean sd min p10 p25 p50 p75 p90 max) columns(statistics) format(%7.3f)
            count if two2 & (dlncnt < . | dlnpsh < .)
            if r(N) > 0 noisily tabstat dlncnt dlnpsh if two2, ///
                statistics(n mean sd min p10 p25 p50 p75 p90 max) columns(statistics) format(%7.3f)
        restore

        * The smg samples: s2 within the cells of each outcome's existing
        * linear row, less rung-5 singletons (lncnt and lnpsh exist wherever
        * s2 does; needing them too keeps every variant on the same cells)
        foreach v in sgsample sgasample sgrsample {
            capture drop `v'
        }
        _lsamp sgsample,  rent(`mainrent') need(`smy' s2 lncnt lnpsh)
        _lsamp sgasample, rent(`mainrent') need(`amy' hm_both s2 lncnt lnpsh)
        _lsamp sgrsample, rent(`mainrent') need(s2 lncnt lnpsh)
        label var sgsample  "smg rows for hm_new, hm_one: smsample's cells in s2"
        label var sgasample "smg rows for hm_both, hb_amb: amsample's cells in s2"
        label var sgrsample "smgr rows (h_new, h_one, h_both): lsample's cells in s2"
        * For section 4: cells where sgasample and bwsample part (0: smg3l0 is
        * bw45). And cells in s2 without both logs (should be 0)
        count if sgasample != bwsample
        local sg_dbw = r(N)
        count if s2 == 1 & (lncnt >= . | lnpsh >= .)
        if r(N) > 0 noisily di as txt "Note: " r(N) " cells in s2 lack lncnt or lnpsh; the smg rows leave them out."

        local hasppml 0
        capture which ppmlhdfe
        if !_rc local hasppml 1
        if !`hasppml' noisily di as txt "PPML rows (smg<o>p1-p3, smgr) skipped: ppmlhdfe not found (ssc install ppmlhdfe)."
        local gctl lncnt lnpsh
        local lad5v    metro#agegrp#vint division#year#agegrp
        local ladlab5v "unit x age x vintage + division x year x age"
        local pp h(`H') sec(samemetro) rent(`mainrent')     // options shared by every PPML row
        `sh' di as txt _n "The 2012 MIGPUMA redraw: rung 5, `rflab', in unit-vintages with 2+ placed"
        `sh' di as txt "MIGPUMAs (s2); l0-l1 linear, p1-p3 PPML (smg), and every mover by PPML (smgr)"
        local o 0
        foreach y in hm_new hm_one hm_both hb_amb {
            local ++o
            local ss sgsample
            if inlist("`y'", "hm_both", "hb_amb") local ss sgasample
            count if `ss'
            if r(N) == 0 {
                noisily di as txt "smg`o' rows (`y') skipped: no cells in unit-vintages with 2+ placed MIGPUMAs."
                continue
            }
            * l0, l1: linear, rung 5, without and with the controls
            local sp "`y', s2: `ladlab5'"
            `sh' _fp `y' `rents' if `ss', `ps' id(smg`o'l0) absorb(`lad5') w(atrisk) spec("`sp'")
            if `fp_ok' & `dosum' `sh' _lcsum, h(`H') id(smg`o'l0) sec(samemetro) ///
                rent(`mainrent') coefs(`rents') spec("`sp'")
            local sp "`y' + lncnt + lnpsh, s2: `ladlab5'"
            `sh' _fp `y' `rents' `gctl' if `ss', `ps' id(smg`o'l1) absorb(`lad5') w(atrisk) ///
                spec("`sp'")
            if `fp_ok' & `dosum' `sh' _lcsum, h(`H') id(smg`o'l1) sec(samemetro) ///
                rent(`mainrent') coefs(`rents') spec("`sp'")
            if !`hasppml' continue
            * p1-p3: PPML on the same cells. gym_<id> keeps the outcome's own
            * mean for section 4's footer
            foreach v in p1 p2 p3 {
                local xv  `rents'
                local pfe `lad5'
                local sp  "`y', PPML, s2: `ladlab5'"
                if "`v'" == "p2" {
                    local xv `rents' `gctl'
                    local sp "`y' + lncnt + lnpsh, PPML, s2: `ladlab5'"
                }
                if "`v'" == "p3" {
                    local pfe `lad5v'
                    local sp  "`y', PPML, s2: `ladlab5v'"
                }
                `sh' _fpp `y' `xv' if `ss', `pp' id(smg`o'`v') absorb(`pfe') w(atrisk) ///
                    spec("`sp'")
                if `fp_ok' local gym_smg`o'`v' `fp_ym'
                if `fp_ok' & `dosum' `sh' _lcsum, h(`H') id(smg`o'`v') sec(samemetro) ///
                    rent(`mainrent') coefs(`rents') spec("`sp'") dep(`y') ym(1)
            }
        }
        * Reference rows: every mover (h_new, h_one, h_both) by PPML on s2
        * (lsample's cells), p1 and p3, no controls
        if `hasppml' {
            count if sgrsample
            if r(N) == 0 {
                noisily di as txt "smgr rows skipped: no cells in unit-vintages with 2+ placed MIGPUMAs."
            }
            else {
                local o 0
                foreach y in h_new h_one h_both {
                    local ++o
                    foreach v in p1 p3 {
                        local pfe `lad5'
                        local sp  "`y', PPML, s2: `ladlab5'"
                        if "`v'" == "p3" {
                            local pfe `lad5v'
                            local sp  "`y', PPML, s2: `ladlab5v'"
                        }
                        `sh' _fpp `y' `rents' if sgrsample, `pp' id(smgr`o'`v') absorb(`pfe') ///
                            w(atrisk) spec("`sp'")
                        if `fp_ok' local gym_smgr`o'`v' `fp_ym'
                        if `fp_ok' & `dosum' `sh' _lcsum, h(`H') id(smgr`o'`v') ///
                            sec(samemetro) rent(`mainrent') coefs(`rents') spec("`sp'") ///
                            dep(`y') ym(1)
                    }
                }
            }
        }
        capture drop cnt
    }
    postclose `H'
}   // end of section 3's quietly block

*==============================================================================
* 4. Summary
*    Shown in the main log and written to its own short log,
*    new_cohab_desc_summary<tag>.log: a headline table of key rows from
*    across the groups, with notes on reading it, then each group's full
*    table. Every row is also in ncd_results. Runs inside one quietly block:
*    noi marks what is shown.
*==============================================================================
noisily di as txt _n "{hline 78}" _n "4. Summary" _n "{hline 78}"
local others : list rlist - mainrent
if "`others'" == "" local others "none"
if `mainonly' local others "none (mainonly = 1)"
local incnote "`inclab'"
if !`doinc' local incnote "not run (no income data)"
if `usebk'      local bknote "yes, in t and t-1 (ctlset = inc bartik)"
else if `hasbk' local bknote "no (ctlset = inc); their cells still need it, as with inc bartik"
else            local bknote "no (no Bartik shock: it needs nc_employment)"
quietly {
    use "`outdir'/ncd_results`tag'.dta", clear
    gen double el     = b / ymean
    gen double mde_el = 2.8 * se / ymean
    label var el     "b / mean of the outcome level (an elasticity; PPML rows, ymean = 1: b itself)"
    label var mde_el "Minimum detectable elasticity: 2.8 x SE / mean (80% power, 5% two-sided)"
    label var xsd    "SD of the rent regressor left after the fixed effects and other regressors"
    label var ylo    "First outcome year in the sample"
    label var yhi    "Last outcome year in the sample"
    label var sec    "Group: main altrent income moves samemetro"
    format b se ymean %9.3f
    format p ptest el mde_el xsd %6.3f
    save "`outdir'/ncd_results`tag'.dta", replace
    export delimited using "`outdir'/ncd_results`tag'.csv", replace
    local nrows = _N

    capture log close ncdsum
    log using "`outdir'/new_cohab_desc_summary`tag'.log", replace text name(ncdsum)
    noi di as txt "new_cohab_desc.do summary, " c(current_date) " " c(current_time)
    noi di as txt "Main results: `mainrent' in years t, t-1 and t-2: " as res %6.0fc `l_nc' ///
        as txt " cells (unit x year x age group), " as res `l_nu' as txt " units, outcome years " ///
        as res "`l_y0'-`l_y1'" as txt "."
    noi di as txt "Rent regressors in every table here (rentform = `rentform'): `rflab', on those cells."
    noi di as txt "new_cohab_desc_checks.do: `mainrent', `rtlab' (rtime = `rtime'): " as res %6.0fc `m_nc' ///
        as txt " cells, " as res `m_nu' as txt " units, outcome years " as res "`m_y0'-`m_y1'" ///
        as txt "."
    noi di as txt "Other rent measures: `others'."
    noi di as txt "Income in the income, movi and smi rows: `incnote'."
    noi di as txt "Bartik shock held fixed in those rows: `bknote'."
    noi di as txt "All " as res `nrows' as txt " results rows are in `outdir'/ncd_results`tag'.csv (and .dta)."

    *--------------------------------------------------------------------------
    * Headline table: key rows from across the groups (rows that weren't run,
    * e.g. income rows without income data, are left out)
    *--------------------------------------------------------------------------
    preserve
        gen int   row    = .
        gen str10 group  = ""
        gen str72 result = ""
        local k 0
        * Each group: one row per rent coefficient (rsfx, set by rentform),
        * labelled hl_<suffix>
        * Main: rung 5 of the ladder, each rent coefficient
        local o 0
        foreach y in h_new h_one h_both {
            local ++o
            if "`y'" == "h_new"  local yl "All new cohabitations (h_new)"
            if "`y'" == "h_one"  local yl "One partner moved in (h_one)"
            if "`y'" == "h_both" local yl "Both moved (h_both)"
            foreach s of local rsfx {
                _hl `++k' main`o'5, grp(Main) coef(rent_`s') lab("`yl': `hl_`s''")
            }
        }
        * Tenure: rung 5 for the main rent measure, each rent coefficient
        foreach tn in r o {
            if "`tn'" == "r" local yl "New couples, rented home (h_new_r)"
            if "`tn'" == "o" local yl "New couples, owned home (h_new_o)"
            foreach s of local rsfx {
                _hl `++k' alt1`tn'5, grp(Tenure) coef(alt_`s') lab("`yl': `hl_`s''")
            }
        }
        * Same metro: rung 5, same-metro outcomes, each rent coefficient
        local o 0
        foreach y in hm_new hm_one hm_both {
            local ++o
            foreach s of local rsfx {
                _hl `++k' sm`o'5, grp(Same metro) coef(rent_`s') ///
                    lab("`y', same-metro movers only: `hl_`s''")
            }
        }
        * Ambiguous: rung 5, h_amb next to m_amb, and the new neighbor couples
        * inside h_amb (h_amb_nb), each rent coefficient
        foreach o in 4 5 7 {
            if `o' == 4 local yl "h_amb, same-MIGPUMA cohabitors"
            if `o' == 5 local yl "m_amb, married couples relocating"
            if `o' == 7 local yl "h_amb_nb, new neighbor couples"
            foreach s of local rsfx {
                _hl `++k' sm`o'5, grp(Ambiguous) coef(rent_`s') lab("`yl': `hl_`s''")
            }
        }
        * Income: rung 5 with log income held fixed (and the Bartik shock with
        * ctlset = inc bartik), each rent coefficient
        local o 0
        foreach y in h_new h_one h_both {
            local ++o
            foreach s of local rsfx {
                _hl `++k' inc`o'5, grp(Income) coef(rent_`s') lab("`y', `hflab': `hl_`s''")
            }
        }
        * Moves: rung 5 for the main rent measure, each outcome's rent coefficients
        local o 0
        foreach y in pb_new pb_mar pb_sin {
            local ++o
            foreach s of local rsfx {
                _hl `++k' mov1`o'5, grp(Moves) coef(mv_`s') lab("`y' (per 1,000 people): `hl_`s''")
            }
        }
        * Moves inc: the same with log income held fixed (and the Bartik shock
        * with ctlset = inc bartik)
        local o 0
        foreach y in pb_new pb_mar pb_sin {
            local ++o
            foreach s of local rsfx {
                _hl `++k' movi1`o'5, grp(Moves inc) coef(mv_`s') ///
                    lab("`y', `hflab': `hl_`s''")
            }
        }
        keep if row < .
        sort row
        format b se %8.2f
        format p el %6.3f
        noi di as txt _n "Headline results (main rent measure: `mainrent')"
        noi list group result id b se p el, noobs abbreviate(8) sepby(group)
    restore

    noi di as txt _n "Reading the headline"
    if "`rentform'" == "levels" {
        noi di as txt "  Nothing here is an effect of rent: rent and move-ins can both follow local"
        noi di as txt "    booms. b: new cohabitations per 1,000 at risk per log point of rent in that"
        noi di as txt "    year, the other two years' rent held fixed, relative to the rest of the"
        noi di as txt "    division that year; b/10 is roughly the change for 10% higher rent."
        noi di as txt "    el = b / mean of the outcome, an elasticity."
        noi di as txt "  Main: rung 5 of the ladder (unit x age and division x year x age effects),"
        noi di as txt "    with rent in t, t-1 and t-2 in one regression: each b holds the other two"
        noi di as txt "    years' rent fixed. Every rung is in the Main results table below."
    }
    else if "`ryr'" != "" {
        noi di as txt "  Nothing here is an effect of rent: rent and move-ins can both follow local"
        noi di as txt "    booms. b: new cohabitations per 1,000 at risk per log point of rent in year"
        noi di as txt "    `ryr', relative to the rest of the division that year; b/10 is roughly the"
        noi di as txt "    change for 10% higher rent. el = b / mean of the outcome, an elasticity."
        noi di as txt "  Main: rung 5 of the ladder (unit x age and division x year x age effects),"
        noi di as txt "    with rent in `ryr' as the only rent regressor (rentform = `rentform'), on the"
        noi di as txt "    cells with rent in t, t-1 and t-2. With the other years left out, b also"
        noi di as txt "    carries rent in those years, as far as it moves with rent in `ryr'. Every"
        noi di as txt "    rung is in the Main results table below."
    }
    else {
        noi di as txt "  Nothing here is an effect of rent: rent and move-ins can both follow local"
        noi di as txt "    booms. b: new cohabitations per 1,000 at risk per log point of rent growth"
        noi di as txt "    over that year (t-1 to t, or t-2 to t-1), the other year's growth held"
        noi di as txt "    fixed, relative to the rest of the division that year; b/10 is roughly the"
        noi di as txt "    change for rent growing 10% more. el = b / mean of the outcome."
        noi di as txt "  Main: rung 5 of the ladder (unit x age and division x year x age effects),"
        noi di as txt "    with both changes in log rent in one regression and no rent level"
        noi di as txt "    (rentform = diff): the levels regression with its three rent coefficients"
        noi di as txt "    forced to sum to zero. Every rung is in the Main results table below."
    }
    noi di as txt "  Tenure, Same metro, Ambiguous, Income, Moves and Moves inc: the same regression"
    noi di as txt "    and rung."
    noi di as txt "  Both moved (h_both): both partners moved, from different places. One partner"
    noi di as txt "    moved in (h_one): one moved into the other's home."
    noi di as txt "  Same metro: h_new, h_one and h_both counting only new couples whose movers"
    noi di as txt "    all moved within the unit (hm_new, hm_one, hm_both): the same metro, or"
    noi di as txt "    for a state remainder the same remainder. Their means are smaller, so"
    noi di as txt "    compare el, not b, with the Main rows."
    noi di as txt "  Ambiguous: unmarried couples who both moved from the same MIGPUMA in the"
    noi di as txt "    unit (h_amb, per 1,000 at risk): existing couples relocating together, or"
    noi di as txt "    new couples who were neighbors. m_amb: married couples relocating the same"
    noi di as txt "    way, per 1,000 married people (spouse present) who didn't marry in the past"
    noi di as txt "    12 months (weights: those people; ACS 2008 on). h_amb_nb: h_amb less the"
    noi di as txt "    relocations m_amb's rate implies for existing cohabitors, the new neighbor"
    noi di as txt "    couples. All on the same cells (2008 on). h_amb's el close to m_amb's:"
    noi di as txt "    h_amb moves with rent like local relocation."
    noi di as txt "  Income held fixed: Main's regression with log `inclab'"
    noi di as txt "    (year t) added, i.e. rent rising relative to income."
    if `usebk' {
        noi di as txt "    ctlset = inc bartik: the Bartik shock in t and t-1 is held fixed too"
        noi di as txt "    (predicted employment growth from the unit's 2006-08 industry mix), so rent"
        noi di as txt "    rising relative to income at a given level of predicted hiring."
    }
    noi di as txt "  Moves: per 1,000 people (weights: people), so compare el, not b: new"
    noi di as txt "    cohabitants (pb_new), married couples relocating together (pb_mar), singles"
    noi di as txt "    from another state or abroad (pb_sin)."
    noi di as txt "  Moves inc: the Moves regressions with `ctlnote'"
    noi di as txt "    added. Compare el across pb_new, pb_mar and pb_sin as in Moves."
    noi di as txt "  Robustness checks (coverage, growth, timing, spec, vintage, noise, age,"
    noi di as txt "    demand): run new_cohab_desc_checks.do after this file."

    *--------------------------------------------------------------------------
    * Each group's full table
    *--------------------------------------------------------------------------
    noi di as txt _n "{hline 78}" _n "Full tables. Each column is one regression. For each coefficient: b with"
    noi di as txt "stars (* p < .10, ** p < .05, *** p < .01), (SE clustered by unit), and [el = b /"
    noi di as txt "mean of the outcome, an elasticity]. Below: each column's fixed effects, N, clusters,"
    noi di as txt "the outcome mean and the outcome years. mde_el and xsd are in ncd_results."
    * The rent regressors of each group (rentform): rent_*, alt_* and mv_*
    foreach p in rents arents mrents {
        local `p'
    }
    foreach s of local rsfx {
        local rents  `rents' rent_`s'
        local arents `arents' alt_`s'
        local mrents `mrents' mv_`s'
    }

    * Main results: one table per outcome, rungs 1-5
    if "`rentform'" == "levels" {
        noi di as txt _n "MAIN RESULTS: `mainrent' in t, t-1 and t-2 in one regression; columns (1)-(5) are"
    }
    else if "`ryr'" != "" {
        noi di as txt _n "MAIN RESULTS: log `mainrent' in year `ryr' only (rentform = `rentform'), on the"
        noi di as txt "cells with rent in t, t-1 and t-2; columns (1)-(5) are"
    }
    else {
        noi di as txt _n "MAIN RESULTS: the changes in log `mainrent' from t-1 to t and from t-2 to t-1"
        noi di as txt "(rentform = diff) in one regression, no rent level; columns (1)-(5) are"
    }
    noi di as txt "rungs 1-5 of the ladder, on the same cells. Weights: people at risk."
    local o 0
    foreach y in h_new h_one h_both {
        local ++o
        noi _rtab, ids(main`o'1 main`o'2 main`o'3 main`o'4 main`o'5) coefs(`rents') ///
            title("Main results: `y' (per 1,000 at risk; ids main`o'1-main`o'5)")
    }

    * New couples by tenure: one table per rent measure and tenure
    noi di as txt _n "NEW COUPLES BY TENURE: the main results' specification for h_new_r (rented"
    noi di as txt "home) and h_new_o (owned home); columns (1)-(5) are rungs 1-5."
    local j 0
    foreach r of local rlist {
        local ++j
        foreach tn in r o {
            local tl "a rented"
            if "`tn'" == "o" local tl "an owned"
            noi _rtab, ids(alt`j'`tn'1 alt`j'`tn'2 alt`j'`tn'3 alt`j'`tn'4 alt`j'`tn'5) ///
                coefs(`arents') ///
                title("h_new_`tn': new cohabitants in `tl' home, rent `r' (ids alt`j'`tn'1-alt`j'`tn'5)")
        }
    }

    * Rent relative to income: one table per outcome
    count if sec == "income"
    if r(N) > 0 {
        noi di as txt _n "RENT RELATIVE TO INCOME: the main results' specification with log income"
        noi di as txt "added (`inclab', year t);"
        if `usebk' {
            noi di as txt "and the Bartik shock in t and t-1 (ctlset = inc bartik; read it from rung 3 on);"
        }
        noi di as txt "columns (1)-(5) are rungs 1-5. Compare with the main results."
        local o 0
        foreach y in h_new h_one h_both {
            local ++o
            noi _rtab, ids(inc`o'1 inc`o'2 inc`o'3 inc`o'4 inc`o'5) coefs(`rents' `ictl') ///
                title("`y' + `ctlsp' (per 1,000 at risk; ids inc`o'1-inc`o'5)")
        }
    }

    * Comparison with other moves: one table per rent measure and outcome
    count if sec == "moves"
    if r(N) > 0 {
        noi di as txt _n "COMPARISON WITH OTHER MOVES: per 1,000 people aged `alo'-`ahi' (weights: people)."
        noi di as txt "Compare el across the three outcomes. For each rent measure: rung 5 side by side,"
        noi di as txt "without and with `ctlnote' (income: `inclab');"
        noi di as txt "then each outcome along the ladder (columns (1)-(5) are rungs 1-5), without and"
        noi di as txt "then with them (ctlset = `ctlset')."
        local j 0
        foreach r of local cmpr {
            local ++j
            noi _rtab, ids(mov`j'15 mov`j'25 mov`j'35 movi`j'15 movi`j'25 movi`j'35) ///
                coefs(`mrents' `ictl') heads(pb_new pb_mar pb_sin pb_new pb_mar pb_sin) ///
                title("Rung 5, rent `r': (1)-(3) mov`j'<o>5, (4)-(6) + `ctlsp', movi`j'<o>5")
            local o 0
            foreach y in pb_new pb_mar pb_sin {
                local ++o
                noi _rtab, ids(mov`j'`o'1 mov`j'`o'2 mov`j'`o'3 mov`j'`o'4 mov`j'`o'5) ///
                    coefs(`mrents') ///
                    title("`y' (per 1,000 people), rent `r' (ids mov`j'`o'1-mov`j'`o'5)")
                noi _rtab, ids(movi`j'`o'1 movi`j'`o'2 movi`j'`o'3 movi`j'`o'4 movi`j'`o'5) ///
                    coefs(`mrents' `ictl') ///
                    title("`y' + `ctlsp' (per 1,000 people), rent `r' (ids movi`j'`o'1-movi`j'`o'5)")
            }
        }
    }

    * Same-metro movers: one table, rung 5, with and without log income
    count if sec == "samemetro"
    if r(N) > 0 {
        noi di as txt _n "SAME-METRO MOVERS: h_new, h_one and h_both counting only new couples whose movers"
        noi di as txt "all moved within the unit (hm_new, hm_one, hm_both); rung 5. Columns (1)-(3):"
        noi di as txt "`rflab' (as main15, main25, main35); (4)-(6): + `ctlsp' (as"
        noi di as txt "inc15, inc25, inc35). Compare el with those, not b (the outcomes are smaller)."
        noi _rtab, ids(sm15 sm25 sm35 smi15 smi25 smi35) coefs(`rents' `ictl') ///
            heads(hm_new hm_one hm_both hm_new hm_one hm_both) ///
            title("Same-metro movers (per 1,000 at risk; ids sm15-sm35, smi15-smi35)")
    }

    count if sec == "samemetro" & substr(dep, 1, 3) == "hm_"
    if r(N) > 0 {
        noi di as txt _n "Same-metro movers against every mover, coefficient by coefficient. sm: the"
        noi di as txt "same-metro rows above; all: the same regression counting every mover (main<o>5"
        noi di as txt "for sm<o>5, inc<o>5 for smi<o>5). el = b / mean; share = sm mean / all mean."
        preserve
            * Pair each sm row with the every-mover row of the same regression:
            * the same rung (5), income control and outcome, and coefficient
            gen str3 grp = ""
            replace grp = "rnt" if sec == "main" | (sec == "samemetro" & substr(id, 1, 3) != "smi")
            replace grp = "inc" if sec == "income" | (sec == "samemetro" & substr(id, 1, 3) == "smi")
            * Only hm_new, hm_one and hm_both have an every-mover counterpart,
            * and only in the sm rows (not the bw rows' hm_both, nor the smg
            * rows, which have their own tables)
            replace grp = "" if sec == "samemetro" & substr(dep, 1, 3) != "hm_"
            replace grp = "" if sec == "samemetro" & substr(id, 1, 2) != "sm"
            replace grp = "" if substr(id, 1, 3) == "smg"
            keep if grp != "" & substr(id, -1, 1) == "5"
            gen str10 base = subinstr(dep, "hm_", "h_", 1)
            gen str3 g = cond(sec == "samemetro", "sm", "all")
            gen long seq = _n
            keep grp base coef g id dep b se p el ymean seq
            reshape wide id dep b se p el ymean seq, i(grp base coef) j(g) string
            keep if idsm != ""
            gen double share = ymeansm / ymeanall
            sort seqsm
            rename (idsm depsm) (id dep)
            format ball seall bsm sesm %8.2f
            format elall elsm psm share %6.3f
            noi list id dep coef ball seall elall bsm sesm psm elsm share, noobs abbreviate(8) ///
                sepby(id)
        restore
    }

    * Ambiguous movers: one table, rung 5, with and without log income
    count if inlist(id, "sm45", "smi45")
    if r(N) > 0 {
        noi di as txt _n "AMBIGUOUS MOVERS: unmarried couples who both moved from the same MIGPUMA in the"
        noi di as txt "unit (h_amb, per 1,000 at risk); married couples who didn't marry in the past 12"
        noi di as txt "months relocating the same way (m_amb, per 1,000 such married people, spouse"
        noi di as txt "present; weights: those people; ACS 2008 on); the relocations m_amb implies for"
        noi di as txt "existing cohabitors (h_amb_rel) and the rest of h_amb, the new neighbor couples"
        noi di as txt "(h_amb_nb), both per 1,000 at risk. Rung 5, all on the same cells. Columns"
        noi di as txt "(1)-(4): `rflab'; (5)-(8): + `ctlsp'."
        noi _rtab, ids(sm45 sm55 sm65 sm75 smi45 smi55 smi65 smi75) coefs(`rents' `ictl') ///
            heads(h_amb m_amb h_amb_rel h_amb_nb h_amb m_amb h_amb_rel h_amb_nb) ///
            title("Ambiguous movers (ids sm45-sm75, smi45-smi75)")
    }

    count if inlist(id, "sm55", "smi55")
    if r(N) > 0 {
        noi di as txt _n "h_amb against m_amb, coefficient by coefficient (rung 5, the same cells)."
        noi di as txt "el = b / mean; se_el = SE / mean; gap = el_h - el_m (h_amb less m_amb). h_amb's"
        noi di as txt "slope bh = brel (expected relocations, h_amb_rel) + bnb (new neighbor couples,"
        noi di as txt "h_amb_nb). share = mean of h_amb_nb / mean of h_amb: the part of h_amb"
        noi di as txt "estimated to be new neighbor couples."
        preserve
            keep if inlist(id, "sm45", "sm55", "sm65", "sm75", "smi45", "smi55", "smi65", "smi75")
            gen str3 grp = cond(substr(id, 1, 3) == "smi", "inc", "rnt")
            gen str3 g = ""
            replace g = "h"   if dep == "h_amb"
            replace g = "m"   if dep == "m_amb"
            replace g = "rel" if dep == "h_amb_rel"
            replace g = "nb"  if dep == "h_amb_nb"
            gen double sel = se / ymean
            gen long seq = _n
            keep grp coef g b el sel ymean seq
            reshape wide b el sel ymean seq, i(grp coef) j(g) string
            gen double gap   = elh - elm
            gen double share = ymeannb / ymeanh
            gen str24 regr = cond(grp == "inc", "+ `ctlsp'", "rent only")
            sort seqh
            rename (elh selh elm selm) (el_h se_el_h el_m se_el_m)
            format bh brel bnb %8.2f
            format el_h se_el_h el_m se_el_m gap share %6.3f
            noi list regr coef el_h se_el_h el_m se_el_m gap bh brel bnb share, noobs ///
                abbreviate(8) sepby(regr)
        restore
    }

    * Both moved from within the unit, every origin: one table, rung 5
    count if substr(id, 1, 2) == "bw"
    if r(N) > 0 {
        local sumc
        count if substr(id, 1, 2) == "bw" & coef == "rent_sum"
        if r(N) > 0 local sumc rent_sum
        noi di as txt _n "BOTH MOVED FROM WITHIN THE UNIT, EVERY ORIGIN: rung 5, `rflab';"
        noi di as txt "per 1,000 at risk."
        noi di as txt "(1) sm35, hm_both on its own cells (from the same-metro table). (2)-(4) on the"
        noi di as txt "ambiguous movers' cells (as sm45-sm75): (2) hm_both; (3) hb_nb = hm_both +"
        noi di as txt "h_amb_nb, new couples who both moved from within the unit, from different"
        noi di as txt "MIGPUMAs or (estimated) the same one; (4) hb_amb = hm_both + h_amb, its upper"
        noi di as txt "bound (every same-MIGPUMA couple counted as new). (5) hm_both on (2)'s cells in"
        noi di as txt "the units with two or more MIGPUMAs placed in them in each vintage, the only"
        noi di as txt "units where hm_both can be nonzero in every year."
        if "`sumc'" != "" {
            noi di as txt "Sum: rent t + t-1 + t-2 is lincom of the three rent coefficients, the slope on"
            noi di as txt "rent 1 log point higher in all three years (not run for sm35)."
        }
        noi _rtab, ids(sm35 bw15 bw25 bw35 bw45) coefs(`rents' `sumc') ///
            heads(hm_both hm_both hb_nb hb_amb hm_both) ///
            title("Both moved from within the unit (ids sm35, bw15-bw45)")
        if "`bw_c0'" != "" {
            noi di as txt "(5) keeps " as res `bw_u1' as txt " of (2)'s " as res `bw_u0' ///
                as txt " units and " as res %6.0fc `bw_c1' as txt " of its " as res %6.0fc `bw_c0' ///
                as txt " cells: " as res %5.1f `bw_sh_atrisk' as txt "% of its people at risk and " ///
                as res %5.1f `bw_sh_n_both_sm' as txt "% of hm_both's movers."
            noi di as txt "Cells (any year) with hm_both > 0 in a unit and vintage with fewer than two"
            noi di as txt "placed MIGPUMAs: " as res `bw_bad' ///
                as txt " (should be 0: hm_both is 0 there by construction)."
        }
        * b(hb_nb) = b(hm_both) + b(h_amb_nb) and b(hb_amb) = b(hb_nb) +
        * b(h_amb_rel) on the same cells: line them up, coefficient by
        * coefficient
        count if id == "bw25"
        if r(N) > 0 {
            noi di as txt _n "Their slopes, split (the same cells, weights and regressors, so they add up):"
            noi di as txt "b_hnb (hb_nb, bw25) = b_hmb (hm_both, bw15) + b_nb (h_amb_nb, sm75);"
            noi di as txt "b_hamb (hb_amb, bw35) = b_hnb + b_rel (h_amb_rel, sm65). el_* = b / mean of"
            noi di as txt "each outcome; share_nb = mean of h_amb_nb / mean of hb_nb, the part of hb_nb"
            noi di as txt "estimated from same-MIGPUMA couples. In the rent_sum row, b_nb and b_rel are"
            noi di as txt "the differences of the other sums (sm65 and sm75 save no sum of their own)."
            preserve
                keep if inlist(id, "bw15", "bw25", "bw35", "sm65", "sm75")
                gen str4 g = ""
                replace g = "hmb"  if id == "bw15"
                replace g = "hnb"  if id == "bw25"
                replace g = "hamb" if id == "bw35"
                replace g = "rel"  if id == "sm65"
                replace g = "nb"   if id == "sm75"
                gen long seq = _n
                keep coef g b el ymean seq
                reshape wide b el ymean seq, i(coef) j(g) string
                * sm65 and sm75 have no rent_sum row
                foreach v in bhmb bhnb bhamb brel bnb elhmb elhnb elhamb seqhmb ymeannb ymeanhnb {
                    capture confirm variable `v'
                    if _rc gen double `v' = .
                }
                * sm65 and sm75 save no sum: their parts of it follow from the
                * others, since the slopes add up coefficient by coefficient
                replace bnb  = bhnb  - bhmb if coef == "rent_sum"
                replace brel = bhamb - bhnb if coef == "rent_sum"
                gen double share_nb = ymeannb / ymeanhnb
                summarize share_nb, meanonly
                replace share_nb = r(mean) if share_nb == .
                sort seqhmb
                rename (bhmb bhnb bhamb brel bnb) (b_hmb b_hnb b_hamb b_rel b_nb)
                rename (elhmb elhnb elhamb) (el_hmb el_hnb el_hamb)
                format b_hmb b_nb b_hnb b_rel b_hamb %8.2f
                format el_hmb el_hnb el_hamb share_nb %6.3f
                noi list coef b_hmb b_nb b_hnb b_rel b_hamb el_hmb el_hnb el_hamb share_nb, ///
                    noobs abbreviate(8)
            restore
        }
    }

    * The 2012 MIGPUMA redraw: one table per outcome (smg<o>l0-smg<o>p3), then
    * the reference rows (smgr), then smg3l0 against bw45
    count if substr(id, 1, 3) == "smg"
    if r(N) > 0 {
        local sumc
        count if substr(id, 1, 3) == "smg" & coef == "rent_sum"
        if r(N) > 0 local sumc rent_sum
        noi di as txt _n "SAME-METRO MOVERS AND THE 2012 MIGPUMA REDRAW: rung 5, `rflab', in"
        noi di as txt "unit-vintages with two or more placed MIGPUMAs (s2), on each outcome's cells"
        noi di as txt "above (hm_new, hm_one: sm15, sm25; hm_both, hb_amb: bw15, bw35). Controls, each"
        noi di as txt "fixed within a unit and vintage: lncnt = log MIGPUMAs placed in the unit, lnpsh"
        noi di as txt "= log share of the unit's residents who live in them. L0 linear (reghdfe); L1"
        noi di as txt "+ the controls; P1 PPML (ppmlhdfe); P2 + the controls; P3 PPML with unit x age x"
        noi di as txt "vintage effects. Linear columns: b (SE) [el], per 1,000 at risk. PPML columns:"
        noi di as txt "the elasticity (SE), with N and the outcome mean on the cells PPML kept (it drops"
        noi di as txt "groups whose outcome is 0 throughout)."
        if "`gu_n'" != "" {
            noi di as txt "Units with cells in both vintages: " as res `gu_n' as txt ". Placed MIGPUMAs (nmig_v)"
            noi di as txt "changed in " as res `gu_chn' as txt " (" as res %4.1f `gu_schn' ///
                as txt "% of their people at risk); the placed share (plshare_v) moved"
            noi di as txt "by over 0.05 in " as res `gu_chp' as txt " (" as res %4.1f `gu_schp' ///
                as txt "%); 2+ placed MIGPUMAs in one vintage only: " as res `gu_one2' as txt "."
        }
        local o 0
        foreach y in hm_new hm_one hm_both hb_amb {
            local ++o
            local gids
            local mo
            local pids
            foreach v in l0 l1 p1 p2 p3 {
                local gids `gids' smg`o'`v'
                local t `gym_smg`o'`v''
                if "`t'" == "" local t .
                local mo `mo' `t'
                if substr("`v'", 1, 1) == "p" local pids `pids' smg`o'`v'
            }
            noi _rtab, ids(`gids') coefs(`rents' `sumc' lncnt lnpsh) heads(L0 L1 P1 P2 P3) ///
                elast(`pids') means(`mo') ctl(lncnt lnpsh) ///
                title("`y' and the 2012 MIGPUMA redraw (ids smg`o'l0-smg`o'p3)")
        }

        count if substr(id, 1, 4) == "smgr"
        if r(N) > 0 {
            local gids
            local mo
            foreach v in p1 p3 {
                forvalues o = 1/3 {
                    local gids `gids' smgr`o'`v'
                    local t `gym_smgr`o'`v''
                    if "`t'" == "" local t .
                    local mo `mo' `t'
                }
            }
            noi di as txt _n "Every mover on s2, for comparison: h_new, h_one and h_both on the main results'"
            noi di as txt "cells in unit-vintages with 2+ placed MIGPUMAs, PPML, no controls. (1)-(3) P1"
            noi di as txt "(rung-5 effects), (4)-(6) P3 (unit x age x vintage effects). Each b is an"
            noi di as txt "elasticity: set it beside P1 and P3 of the same-metro outcome above. hm_both's"
            noi di as txt "cells are the ambiguous movers' (2008 on with MARRINYR) and h_both's aren't:"
            noi di as txt "check the outcome years."
            noi _rtab, ids(`gids') coefs(`rents' `sumc') ///
                heads(h_new h_one h_both h_new h_one h_both) elast(`gids') means(`mo') ///
                title("Every mover, PPML on s2 (ids smgr1p1-smgr3p1, smgr1p3-smgr3p3)")
        }

        * smg3l0 against bw45: the same regression when s2 is mig2 on these cells
        count if id == "bw45"
        local n45 = r(N)
        count if id == "smg3l0"
        if `n45' > 0 & r(N) > 0 {
            preserve
                keep if inlist(id, "bw45", "smg3l0")
                keep id coef b se N
                replace id = cond(id == "bw45", "bw", "l0")
                reshape wide b se N, i(coef) j(id) string
                gen double db  = abs(bl0 - bbw)
                gen double dse = abs(sel0 - sebw)
                summarize db, meanonly
                local dbmax = r(max)
                summarize dse, meanonly
                local dsemax = r(max)
                summarize Nl0, meanonly
                local nl0 = r(max)
                summarize Nbw, meanonly
                local nbw = r(max)
            restore
            noi di as txt _n "smg3l0 (L0 for hm_both) against bw45: N " as res %6.0fc `nl0' as txt " and " ///
                as res %6.0fc `nbw' as txt "; largest difference in b " as res %8.1e `dbmax' ///
                as txt ", in SE " as res %8.1e `dsemax' as txt "."
            noi di as txt "Units with 2+ placed MIGPUMAs in one vintage only: " as res `gu_one2' ///
                as txt "; cells where the two samples part: " as res `sg_dbw' as txt "."
            noi di as txt "Both 0: the same cells and regression, so the differences are 0."
        }
    }

    *--------------------------------------------------------------------------
    * How to read the full tables
    *--------------------------------------------------------------------------
    noi di as txt _n "How to read the full tables"
    noi di as txt "  Main results: columns (1)-(5) are rungs 1-5. Rungs 1-2 compare units with"
    noi di as txt "    each other; from rung 3 on, a"
    noi di as txt "    unit's high-rent years with its own low-rent years, relative to the"
    noi di as txt "    national level that year (3), to the rest of its division that year (4),"
    noi di as txt "    and in rung 5 both separately for each age group. A coefficient that"
    noi di as txt "    shrinks as effects are added came from the comparisons they take out."
    if "`rentform'" == "levels" {
        noi di as txt "    Log rent in t-1 and t-2: rent one and two years earlier, holding rent in"
        noi di as txt "    t fixed."
    }
    else if "`ryr'" != "" {
        noi di as txt "    rentform = `rentform': rent in `ryr' is the only rent regressor, so b also"
        noi di as txt "    carries rent in the other two years, as far as it moves with rent in"
        noi di as txt "    `ryr'. Compare with a levels run (rentform = levels), on the same cells,"
        noi di as txt "    to see how much of it belongs to rent in `ryr' itself."
    }
    else {
        noi di as txt "    rentform = diff: read high-rent years as years of faster rent growth. Log"
        noi di as txt "    rent, t minus t-1: rent growth into the interview year; t-1 minus t-2:"
        noi di as txt "    growth the year before, each holding the other fixed. Implied levels"
        noi di as txt "    coefficients: rent in t = b(t minus t-1), t-1 = b(t-1 minus t-2) -"
        noi di as txt "    b(t minus t-1), t-2 = -b(t-1 minus t-2). Compare with a levels run"
        noi di as txt "    (rentform = levels) on the same cells to see whether the rent level"
        noi di as txt "    matters beyond its changes."
    }
    noi di as txt "  New couples by tenure: the main results split into new couples in rented"
    noi di as txt "    and in owned homes (for the main rent measure, on the main results' cells)."
    noi di as txt "    Do those who rent move with rent differently from those who own? With"
    noi di as txt "    other rent measures: does the result depend on how rent is measured?"
    noi di as txt "  Rent relative to income: holds income fixed. A rent coefficient close to"
    noi di as txt "    the same column of the main results' table means rent increases aren't just"
    noi di as txt "    income growth; larger means rent outpacing income goes with move-ins (as"
    noi di as txt "    cost-splitting would); smaller means high-rent years are mostly"
    noi di as txt "    high-income years. Check that N matches main's (the same cells)."
    noi di as txt "  Comparison with other moves: compare el across the three outcomes in the"
    noi di as txt "    same rung. If new cohabitants' el is above married couples relocating"
    noi di as txt "    together and single arrivals, high-rent years aren't just high-mobility"
    noi di as txt "    years for everyone. With log income held fixed (movi rows, columns (4)-(6)"
    noi di as txt "    of each rung-5 table): if pb_new's el stays above the other two, the gap"
    noi di as txt "    isn't because high-rent years are high-income years, when more people of"
    noi di as txt "    every kind move; if the gap closes, it was."
    if `usebk' {
        noi di as txt "  Bartik shock (ctlset = inc bartik): predicted log employment change since"
        noi di as txt "    2006-08, from the unit's 2006-08 industry mix and national employment"
        noi di as txt "    growth by industry (the unit left out). Held fixed in the income, movi and"
        noi di as txt "    smi rows, so their rent coefficients use only rent movement that predicted"
        noi di as txt "    hiring doesn't share. Compare with a ctlset = inc run (the same cells): the"
        noi di as txt "    difference is what predicted hiring adds beyond income. In the movi rows,"
        noi di as txt "    if pb_sin's or pb_mar's rent slopes fall and pb_new's don't, those moves"
        noi di as txt "    follow hiring and new couples follow rent. At rung 1 (no year effects) the"
        noi di as txt "    Bartik shock partly stands in for the national cycle, and at rung 2 (no"
        noi di as txt "    unit effects) it compares growth since 2006-08 across units; read what it"
        noi di as txt "    changes from rung 3 on."
    }
    noi di as txt "  Same-metro movers: compare each column's el with the same outcome in"
    noi di as txt "    column (5) of the main results (or of the income tables for (4)-(6)); the"
    noi di as txt "    table after it lines them up. For each coefficient, elsm close to elall"
    noi di as txt "    means moves within the metro and from outside it rise with rent alike."
    noi di as txt "    elsm above elall puts the association in moves within the metro, where"
    noi di as txt "    local rent should matter most; below, in moves from outside, which follow"
    noi di as txt "    jobs more than rents. share is the part of each outcome that same-metro"
    noi di as txt "    movers make up. Movers whose origin can't be placed in a unit (see"
    noi di as txt "    migshare) count as from outside, so share is a lower bound."
    noi di as txt "  Ambiguous movers: compare h_amb's el with m_amb's, coefficient by"
    noi di as txt "    coefficient (the table after it lines them up). Close: h_amb moves with"
    noi di as txt "    rent like married couples relocating within the unit, so its response looks"
    noi di as txt "    like local relocation. Above: the extra points to couples forming among"
    noi di as txt "    neighbors. bh = brel + bnb exactly (same cells, weights and regressors), so"
    noi di as txt "    bnb is the part of h_amb's slope left after the relocations m_amb implies;"
    noi di as txt "    brel carries m_amb's slope and that of the existing cohabitors relative to"
    noi di as txt "    people at risk. Cohabiting couples rent more than married ones and renters"
    noi di as txt "    move more, so brel may understate their relocations and bnb overstate the"
    noi di as txt "    new neighbor couples. If h_amb_nb's mean is near 0, read its b, not its el."
    noi di as txt "  Both moved from within the unit, every origin: hb_nb adds the new neighbor"
    noi di as txt "    couples (h_amb_nb) back into hm_both, which leaves out couples from the same"
    noi di as txt "    MIGPUMA. hb_amb counts every same-MIGPUMA couple as new: an upper bound on"
    noi di as txt "    the level, not on the slope (b_hamb - b_hnb is h_amb_rel's slope, of either"
    noi di as txt "    sign). hb_nb's slope above hm_both's (columns (3) and (2), the same cells):"
    noi di as txt "    leaving out couples who lived in the same MIGPUMA held hm_both's down."
    noi di as txt "    Column (5) against (2): hm_both without the units where it is 0 by"
    noi di as txt "    construction (one placed MIGPUMA or none in a vintage). Their cells can't"
    noi di as txt "    move with rent and they lower its mean, so compare el as well as b."
    noi di as txt "  Same-metro movers and the 2012 MIGPUMA redraw: a mover counts as local only"
    noi di as txt "    if their origin MIGPUMA is placed in the unit, and in hm_both only if the"
    noi di as txt "    partners came from two different ones, so these outcomes scale with the"
    noi di as txt "    placed share (lnpsh) and, through hm_both, the placed count (lncnt), both"
    noi di as txt "    redrawn in 2012. PPML columns are elasticities: compare them with the"
    noi di as txt "    linear columns' el, and with the reference rows for every mover."
    noi di as txt "    P2 close to P3: the two controls do what the vintage effects do."
    noi di as txt "    P2 close to P1: the 2012 redraw doesn't matter for this outcome."
    noi di as txt "    lncnt should be positive for hm_both, and lnpsh positive for every hm_"
    noi di as txt "    outcome (and hb_amb, whose movers need a placed origin too). A sign the"
    noi di as txt "    other way means the controls pick up something else. hm_one and hb_amb"
    noi di as txt "    don't need two MIGPUMAs (a finer split moves couples from h_amb into"
    noi di as txt "    hm_both, leaving hb_amb as it was), so lncnt should be small there."
    noi di as txt "    L1 against L0 is only a rough linear version: in levels, the controls"
    noi di as txt "    shift intercepts rather than rescale."
    noi di as txt "  ncd_cells`tag'.dta holds every variable used here, so any row can be rerun"
    noi di as txt "    by hand with its reghdfe line (the main results are written out in section 3;"
    noi di as txt "    for the others see _fp, and _fpp for PPML, in the Programs section)."
    noi di as txt _n "Finished " c(current_date) " " c(current_time)
    log close ncdsum
}
di as txt "Summary also written to `outdir'/new_cohab_desc_summary`tag'.log"
log close ncd
