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
*
* What changes from new_cohab.do
*   1. No house-price control in the main specification. Holding prices
*      fixed keeps only the rent movement that prices don't share, which
*      strips out the demand-driven reasons for rent rising. The price
*      control is one specification check (spec1; with mainrent = idx2,
*      spec1 is A1).
*   2. Levels and growth.
*        Levels (main1-main2, alternative rent measures)
*          h[u,t,a] = b lnR[u,t] + FE(unit x age x MIGPUMA vintage)
*                   + FE(division x year x age) + e
*          compare a unit's high-rent years with its own low-rent years,
*          relative to the rest of its division in the same year.
*        Differences (main3-main6, rent growth): k-year changes, k in fdk
*          h[u,t,a] - h[u,t-k,a] = b (lnR[u,t] - lnR[u,t-k])
*                   + FE(division x year x age) [+ FE(unit x age)] + e
*          compare k-year rent growth with k-year growth in move-ins.
*          Without unit x age effects, a unit's growth is compared with the
*          other units in its division over the same years. With them (unit
*          x age trends in levels), a unit's faster-growth periods are
*          compared with its own slower-growth periods: the literal "within
*          a metro, when rent goes up more" comparison. Differences that
*          span the 2012 MIGPUMA change get their own unit x age effects,
*          the counterpart of the vintage effects in levels. Weights
*          1 / (1/atrisk[t] + 1/atrisk[t-k]), to which a change's sampling
*          variance is about proportional.
*        No time effects (main7-main8): h_new in levels and differences
*          without year effects, SEs clustered by unit and year, so they
*          include the national co-movement of rents and move-ins.
*   3. Division x year x age effects stay: they define "more" (more than in
*      the rest of the division that year). spec2 uses national effects.
*   4. Rent measures (with use2020 = 0, 2020 is missing, which sets the
*      outcome years):
*        idx2     new_cohab.do's market-rent index, from renters who moved in
*                 within 23 months: rents on newly signed leases, closest to
*                 what a couple setting up a home would pay. Outcome years
*                 2007-2019. The main measure by default. It is built from
*                 recent movers, new couples included; lnR_all on the same
*                 cells (coverage rows) and new_cohab.do's idx2nc check
*                 answer that. Its stored sampling variance gives the noise
*                 rows.
*        lnR_all  all cash renters: fixed-weight index of 1-3 bedroom
*                 medians. Every unit, outcome years 2006-2019. Sitting
*                 tenants' rents lag market rents, so it is smoother than a
*                 market index.
*        lnZ      ZORI, Zillow's repeat-rent index of asking rents: rent
*                 changes for the same units. Metros only; complete years
*                 from 2015, so outcome years 2016-2019 and 2021. Needs
*                 zori_files (empty by default) and the crosswalk files.
*      The coverage rows rerun each pair of measures on the cells both
*      cover, so the measures' differences aren't differences between
*      samples. mainonly = 1 drops every measure but the main one, so no
*      other measure's results are run or shown.
*   5. Bartik shock, employment rate and in-migration are robustness checks
*      (local demand controls), not part of the main specification.
*   6. The placebo outcomes become the comparison with other moves: how fast
*      new couples who both moved rise with rent compared with other moves
*      (cohabiting and married couples relocating together, singles arriving
*      from another state or abroad), in levels and in fdmain-year
*      differences. The p rows (new couples minus the mean of the other
*      three) are the summary comparison.
*   7. Rent relative to income (income rows): the main results with log
*      median personal income (wage or total income, incmeas) held fixed,
*      so the rent coefficient is rent rising faster than income.
*   Also, for the main rent measure: timing of rent (rent in t, in t-1,
*   both, and leads), specification checks (prices, national effects,
*   vintage effects, unweighted, metros only) and results by age group.
*   Noise checks: the specification checks rerun main1, main2, main3 and
*   main5 on large units only (a fixed set with at least bigmin renter
*   households behind the rent measure in every year), and the noise rows
*   estimate how much ACS sampling noise in idx2 pulls b toward zero.
*   Dropped: the index checks (I rows), the demand-proxy rows (PD), the
*   tenure ladder (section B) and the checks against earlier files.
*
* Rent timing (rtime). The analysis uses _x, which holds rents, prices and
* income in year t (rtime = t or tall) or the mean of years t-1 and t
* (rtime = avg, as in new_cohab.do). The move-in happened in the 12 months
* before the interview, and year t's idx2 already covers leases signed in the
* 23 months before year t's interviews, so year t lines up with the moves;
* the mean reaches about a year further back. rtime = t keeps the cells the
* mean uses (it needs rent in t-1 too), so the two compare like for like;
* rtime = tall uses every cell with rent in year t, which adds outcome years
* 2006 and 2021. Regressions are weighted by people at risk (unless stated)
* and clustered by unit.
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
* Raw inputs, in root (the same as new_cohab.do)
*   hextract   IPUMS USA household extract: year serial hhwt gq stateicp
*              met2013 cpuma0010 ownershp rentgrs bedrooms cpi99 (ownershpd
*              optional)
*   pextracts  IPUMS USA person extracts: year serial perwt gq age marst
*              sploc relate cpuma0010 migrate1d migrate1d_sp migplac1
*              migpuma1 migplac1_sp migpuma1_sp; optional: incwage ind1990
*              (Bartik shock, employment rate), movedin (idx2), incwage and
*              inctot (income rows)
*   hpi_file   FHFA annual CBSA index (sheet "cbsa", data from row 7)
* Optional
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
*   0. Inputs: crosswalk, units (metros, state remainders), divisions, FHFA
*      prices, ZORI
*   1. Person pass: new cohabitations by unit x year x single year of age;
*      householders' MOVEDIN; workers by industry. 1b: comparison move
*      counts. 1c: income by unit and year. 1d: couples who both moved
*      from different states
*   2. Exposures: ACS rent indexes (lnR_all, idx2), prices, ZORI, Bartik
*      shock, employment rate, in-migration
*   3. Analysis, in twelve groups of results. Each group's name is the sec
*      variable in ncd_results, and its row ids start with the prefix shown:
*        main      Main results (main1-main8), written out as plain reghdfe
*                  commands
*        altrent   Alternative rent measures: levels for each measure on all
*                  the cells it covers (alt)
*        coverage  Controlling for coverage in alternative rent measures:
*                  each pair of measures on the cells both cover (cov)
*        growth    Rent growth: k-year differences (grow)
*        timing    Timing of rent: t, t-1 and leads (time)
*        spec      Specification checks of main1, and large units only (spec)
*        vintage   2012 geography check: outcomes with and without the 2012
*                  MIGPUMA effects (vinL levels, vinF differences)
*        noise     Noise in idx2: reliability and corrected b (noise)
*        age       Results by age group (age)
*        demand    Local demand controls (dem)
*        income    Rent relative to income (incL levels, incF differences)
*        moves     Comparison with other moves (movL levels, movF differences)
*      Each group's comment block in section 3 says what its id digits
*      mean. All but main's plain regressions use the helper _fp, or _stack
*      for moves.
*   4. Summary: a headline table of about 20 key rows from across the
*      groups, then the full tables of the groups shown (display,
*      showgroups). Also written to its own short log.
*
* Writes to outdir. Input files, shared with new_cohab.do and built once by
* either file (rebuilt with rebuild = 1): nc_cpuma_msa, nc_msa_titles,
* nc_metros, nc_metro_division, nc_persons, nc_popcells, nc_hhmovedin,
* nc_plcells, nc_employment, nc_rents, plus nc_income and nc_stcells
* (this file only);
* rebuilt every run: nc_fhfa, nc_zori.
* This file's own outputs: the log (new_cohab_desc), the summary log
* (new_cohab_desc_summary: section 4 only), ncd_exposures, ncd_cells,
* ncd_results (.dta and .csv; every row, whatever display shows). Names
* end in 0010, or 0010r with remainders.
*
* Packages: reghdfe and ftools.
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
local hpi_file   "hpi_at_cbsa.xlsx"  // FHFA annual CBSA index (required; prices enter spec1, alt<j>p)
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
                                     //   t-1 and t (as before)
local incmeas    lnW                 // income rows: lnW (median INCWAGE of 18-44 year olds with
                                     //   wages) or lnI (median INCTOT, total personal income)
local vintfe     0                   // 1 = unit x age x MIGPUMA-vintage FE (and their counterpart
                                     //   in differences)
local fdk        1 3                 // rent growth rows: lengths of the differences, in years
local fdmain     3                   // the differences in main3-main8 and the comparison with other moves
local ctlout     h_new h_one h_both        // outcomes for the timing and local demand rows
local cmprents   lnR_all lnZ         // comparison with other moves: measures besides the main one
                                     //   (those without data, or all with mainonly = 1, are skipped)
local mincell_all 20                 // min renter households per unit-year-bedroom cell (lnR_all)
local mincell_mkt 30                 // min renter households per unit-year (idx2)
local bigmin_all 300                 // large units (spec6-spec9): renter households behind lnR_all
                                     //   (nR_all, 1-3 bedrooms) in every year; about 100 per bedroom group
local bigmin_mkt 100                 // the same for idx2 (households behind it, n2), when mainrent = idx2
local noisereps  20                  // noise rows: simulated draws of idx2's sampling noise
local display    brief               // brief: run and save every row, but show only the summary:
                                     //   the headline table (about 20 key rows) and the groups in
                                     //   showgroups. full: also show each regression as it runs
                                     //   and every group's table
local showgroups ""           // with display = brief, groups whose full tables are shown
                                     //   too, e.g. "income moves"; "" for none. Groups: main
                                     //   altrent coverage growth timing spec vintage noise age
                                     //   demand income moves

local okz : list mainrent in zori_names
if !inlist("`mainrent'", "idx2", "lnR_all") & !`okz' {
    di as error "mainrent must be lnR_all, idx2 or a name in zori_names (`zori_names')"
    exit 198
}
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
capture confirm integer number `fdmain'
if _rc {
    di as error "fdmain must be a positive whole number of years"
    exit 198
}
if `fdmain' < 1 {
    di as error "fdmain must be a positive whole number of years"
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
if !inlist("`incmeas'", "lnW", "lnI") {
    di as error "incmeas must be lnW (wage income) or lnI (total personal income)"
    exit 198
}
if !inlist("`display'", "brief", "full") {
    di as error "display must be brief or full"
    exit 198
}
local allgroups main altrent coverage growth timing spec vintage noise age demand income moves
local badg : list showgroups - allgroups
if "`badg'" != "" {
    di as error "showgroups: unknown group(s) `badg'. The groups: `allgroups'"
    exit 198
}
* Groups whose tables section 4 shows; sh (noisily with display = full)
* turns on each regression's output in section 3
local sgroups `showgroups'
if "`display'" == "full" local sgroups `allgroups'
local sh
if "`display'" == "full" local sh noisily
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

* _fp ("fit and post"): run one regression quietly, print one line (b and SE
* on the first regressor, N, clusters) and save one row per regressor to the
* results file. Used for every row but the main table, where writing out
* each regression and its bookkeeping by hand would bury the specifications.
*
*     _fp y x1 [x2 ...] [if], h(handle) id(alt11) sec(altrent) absorb(<FE>) ///
*         spec("description") [w(wt) rent(lnR_all) dep(h_new) ymvar(h_new) ///
*         xsd test(vars) vce(cluster metro year)]
*
* runs, quietly,
*
*     reghdfe y x1 x2 ... [if] [aw = wt], absorb(<FE>) vce(cluster metro)
*
* (or with the vce() given).
*
* The options:
*   h()      the results file (the postfile opened in section 3)
*   id()     row name;  sec()  which section 4 table it goes in
*   spec()   description;  rent()  rent measure (label only)
*   dep()    outcome label (default: y)
*   absorb() fixed effects, as in reghdfe;  w()  aweight (none: unweighted)
*   ymvar()  variable whose mean in the sample is the outcome mean for the
*            elasticity (default: y): the level, for outcomes in differences
*   xsd      also save the SD of x1 left after the fixed effects and the
*            other regressors, i.e. the variation its coefficient uses
*   test()   also save the p-value of a joint test of these regressors
*   vce()    variance option for reghdfe (default: cluster metro)
* Also saves the first and last outcome year in the sample. Sets fp_ok and
* fp_ym in the caller and leaves the estimates in e().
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
        (`p') (e(N)) (e(N_clust)) (`ym') (.) (.) (.) (.)
    di as txt "         " %-52s "`spec'" " " as res %9.3f `b' as txt " (" as res %8.3f `se' ///
        as txt ")"
end

* _stack: the four comparison outcomes y1-y4 in memory (each divided by its
* mean, so coefficients are elasticities) stacked into one regression on
* varname, with the regressor and every fixed effect interacted with the
* outcome (k = 1-4). Each outcome's coefficient equals its own regression;
* the standard errors allow for the outcomes sharing cells (clustered by
* unit). Posts each outcome's elasticity (rows idp1-idp4), each other move
* minus new couples (idp2d-idp4d) and new couples minus the mean of the
* other three (idpp). absorb() takes terms as reghdfe does (variables joined
* by #); each term is interacted with k here. Changes the data in memory:
* call it inside preserve.
*     _stack x, h(handle) idp(movL1) rent(lnR_all) absorb(<FE>) w(pop) ///
*         lab("levels") outs(pb_both pb_amb pb_mar pb_sin)
capture program drop _stack
program define _stack
    syntax varname, H(name) IDP(string) RENT(string) ABSorb(string) W(varname) ///
        LAB(string) OUTS(string)
    local fev : subinstr local absorb "#" " ", all
    local kv metro `varlist' `w' `fev'
    local kv : list uniq kv
    keep `kv' y1 y2 y3 y4
    quietly gen long cid = _n
    quietly reshape long y, i(cid) j(k)
    forvalues j = 1/4 {
        quietly gen double xk`j' = `varlist' * (k == `j')
    }
    local afe
    foreach t of local absorb {
        local afe `afe' `t'#k
    }
    capture quietly reghdfe y xk1 xk2 xk3 xk4 [aw = `w'], absorb(`afe') vce(cluster metro)
    if _rc {
        noisily di as error "  `idp': reghdfe failed (rc = " _rc ")"
        exit
    }
    di as txt _n "  `rent', `lab': each move's elasticity to rent; each other move minus new"
    di as txt "  couples; new couples minus the mean of the other three"
    forvalues j = 1/4 {
        local v : word `j' of `outs'
        _lc xk`j', h(`h') id(`idp'`j') sec(moves) dep(`v') rent(`rent') coef(el) ym(1) ///
            spec("`lab': `v'")
    }
    forvalues j = 2/4 {
        local v : word `j' of `outs'
        _lc xk`j' - xk1, h(`h') id(`idp'`j'd) sec(moves) dep(`v') rent(`rent') coef(diff) ///
            ym(1) spec("`lab': `v' minus pb_both")
    }
    _lc xk1 - (xk2 + xk3 + xk4) / 3, h(`h') id(`idp'p) sec(moves) dep(pb_both) ///
        rent(`rent') coef(diff) ym(1) spec("`lab': pb_both minus the other three's mean")
end

* _noise: reliability of a rent regressor and attenuation-corrected b
* (section 3's noise rows).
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

* _hl: mark one results row for section 4's headline table
*     _hl k id, grp(Main) lab("description") [dep(h_both) coef(b_corr) ptest]
* k is the row's place in the table. Without coef(), the row is the id's key
* row (its first regressor). ptest shows the joint p-value of the leads in
* place of b and p (time4). Needs row, group and result in the data.
capture program drop _hl
program define _hl
    syntax anything, GRP(string) LAB(string) [DEP(string) COEF(string) PTEST]
    gettoken k id : anything
    local id = strtrim("`id'")
    tempvar m
    if "`coef'" != "" quietly gen byte `m' = id == "`id'" & coef == "`coef'"
    else quietly gen byte `m' = id == "`id'" & key == 1
    if "`dep'" != "" quietly replace `m' = 0 if dep != "`dep'"
    quietly replace row    = `k'     if `m'
    quietly replace group  = "`grp'" if `m'
    quietly replace result = "`lab'" if `m'
    if "`ptest'" != "" {
        quietly replace p  = ptest if `m'
        quietly replace b  = .     if `m'
        quietly replace se = .     if `m'
        quietly replace el = .     if `m'
    }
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
*     2013 codes), and the State Nonmetropolitan Areas index for remainders.
*     Here prices enter only the price-control rows (spec1, alt<j>p).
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
*    tenure of the home each person lives in now; single householders who
*    stayed in their home and were at risk (new_cohab.do's section B; not
*    used here, but built in the same pass); householders' MOVEDIN; workers
*    by industry.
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

*------------------------------------------------------------------------------
* 1b. Comparison move counts by unit x year x single year of age, people
*     aged `alo'-`ahi' (section 3's comparison with other moves; same
*     persons and filters as nc_popcells). new_cohab.do builds the same file
*     (its section 1c).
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
* 1c. Income by unit x year (section 3's income rows). Medians among people
*     aged `alo'-`ahi' in the unit, whatever their partner status (singles
*     only would shift as higher earners move in with partners), weighted by
*     PERWT, in 1999 dollars (CPI99 by year, from the household extract):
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
*     year x single year of age (section 3's 2012 geography check). State
*     and country codes (MIGPLAC1) didn't change in 2012, unlike MIGPUMAs,
*     so this count doesn't depend on the MIGPUMA vintage. Same persons and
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

*==============================================================================
* 2. Exposures by unit and year
*    2a. ACS rent indexes (1999 dollars) from cash renter households:
*        lnR_all  fixed-weight index of 1-3 bedroom medians, all cash renters
*        idx2     market rent: unit x year effects of one weighted regression
*                 of ln(gross rent) for renters whose householder moved in
*                 within 23 months (MOVEDIN 1-2), with unit x bedroom (0-4)
*                 effects and a division x year second-year discount, as in
*                 tenure_contrast.do; levels made comparable across units
*    2b. Bartik shock and employment rate (year t)
*    2c. In-migration: share of people `alo'-`ahi' who lived in another state
*        or abroad a year ago (year t). A rough proxy for arrivals: moves
*        between states inside a metro count too.
*    2d. Panel: rents, prices and income as used in the analysis (_x: year t
*        or the mean of years t-1 and t, by rtime), and levels in t, t-1,
*        t+1 and t+2 (_l0, _l1, _f1, _f2)
*==============================================================================
di as txt _n "{hline 78}" _n "2. Exposures" _n "{hline 78}"
capture confirm file "`outdir'/nc_rents`tag'.dta"
if _rc | `rebuild' == 1 {
    di as txt "2a. ACS rent indexes"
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
    label var lnR_all "Log rent index, all cash renters (1-3 BR medians, 1999 dollars)"
    label var nR_all  "Renter households in the lnR_all cells"
    label var idx2    "Log market rent index: movers within 23 months (typical unit, 1999 dollars)"
    capture label var v2 "Sampling variance of idx2"
    capture label var n2 "Households behind idx2"
    save "`outdir'/nc_rents`tag'.dta", replace
}

* 2b. Bartik shock and employment rate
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

* 2c. In-migration
use "`outdir'/nc_popcells`tag'.dta", clear
collapse (sum) pop n_inmig, by(metro year)
gen double inmig = n_inmig / pop
keep metro year inmig
label var inmig "Share of `alo'-`ahi' year olds who lived in another state or abroad a year ago"
tempfile im
save `im'

* 2d. Unit x year panel, 2003-2025, so leads and lags line up across gaps
use `mlist', clear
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
* Income (section 1c), in logs: lnW (wage income), lnI (total personal income)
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
merge 1:1 metro year using `im', keep(master match) nogen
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
    gen double `v'_f1 = F.`v'
    gen double `v'_f2 = F2.`v'
    * rtime: _x becomes year t, on the mean's cells (t) or on every cell (tall)
    if "`rtime'" == "t"    quietly replace `v'_x = `v'_l0 if `v'_x < .
    if "`rtime'" == "tall" quietly replace `v'_x = `v'_l0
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

* Large units (spec6-spec9): units that have the main rent measure, with at
* least bigmin renter households behind it, in every year the measure
* covers. A fixed set, so each unit is in or out for all years. With ZORI as
* the main measure, the ACS count behind lnR_all stands in for size.
local cntvar nR_all
local bigmin `bigmin_all'
if "`mainrent'" == "idx2" {
    local cntvar n2
    local bigmin `bigmin_mkt'
}
quietly {
    bysort year: egen byte _yr = max(`mainrent' < .)
    gen byte _ok = `mainrent' < . & `cntvar' >= `bigmin' & `cntvar' < . if _yr
    bysort metro: egen byte bigunit = min(_ok)
    replace bigunit = 0 if bigunit == .
    drop _yr _ok
}
label var bigunit "Large unit: `mainrent' present, with `cntvar' >= `bigmin', in every year"
label var v2 "Sampling variance of idx2 (year t)"
local ctlvars inmig
if `hasemp' local ctlvars bartik emprate inmig
di as txt "Rent measures with data: `rlist'. Main: `mainrent'. Local demand controls: `ctlvars'."
keep metro year *_x *_l0 *_l1 *_f1 *_f2 `ctlvars' bigunit v2
local svars
foreach v in `rlist' lnp `ivl' {
    local svars `svars' `v'_x
}
summarize `svars' `ctlvars'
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
local bigsh = .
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
    capture confirm file "`outdir'/nc_stcells`tag'.dta"
    local hasstc = _rc == 0
    if `hasstc' {
        merge 1:1 metro year age using "`outdir'/nc_stcells`tag'.dta", keepusing(n_bst) ///
            keep(master match) nogen
    }
    else gen double n_bst = .
    _agegrp "`agecuts'"
    keep if agegrp < .
    collapse (sum) pop n_single n_one n_both n_amb n_new_r n_new_o n_mar n_sin n_bst nobs, ///
        by(metro year agegrp)
    replace n_bst = . if !`hasstc'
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
    gen double n_new   = n_one + n_both
    gen double atrisk  = n_single + n_new
    gen double h_one   = 1000 * n_one   / atrisk
    gen double h_both  = 1000 * n_both  / atrisk
    gen double h_new   = 1000 * n_new   / atrisk
    gen double h_new_r = 1000 * n_new_r / atrisk
    gen double h_new_o = 1000 * n_new_o / atrisk
    * Comparison with other moves, per 1,000 people aged `alo'-`ahi'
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
    label var pb_both "Per 1,000 people: new couples who both moved, from different places"
    label var pb_amb  "Per 1,000 people: cohabiting couples who both moved from the same place"
    label var pb_mar  "Per 1,000 people: married couples who both moved from the same place"
    label var pb_sin  "Per 1,000 people: singles from another state or abroad"
    merge m:1 metro using "`outdir'/nc_metro_division`tag'.dta", keepusing(division) ///
        keep(match) nogen
    merge m:1 metro year using "`outdir'/ncd_exposures`tag'.dta", keep(master match) nogen
    gen byte rem  = metro >= 90000
    gen byte vint = year >= 2012                  // MIGPUMA vintage (2010-based from 2012)

    * The main rent measure and prices, under short names
    gen double rent  = `mainrent'_x               // log rent, year t or mean of t-1 and t (rtime)
    gen double price = lnp_x                      // log FHFA price index, same timing (spec1)
    label var rent  "Log rent (`mainrent'), `rtlab'"
    label var price "Log FHFA house price index, `rtlab'"

    * Fixed effects in levels, written the way reghdfe's absorb() reads them:
    * metro#agegrp#vint is one effect for each unit x age group x MIGPUMA vintage,
    * division#year#agegrp one for each division x year x age group.
    *   fe_main  the main specification
    *   fe_natl  national year x age effects instead of division x year x age (spec2)
    *   fe_alt   the other choice of MIGPUMA-vintage effects (spec3)
    *   fe_unit  the unit effects alone, no time effects (main7)
    if `vintfe' {
        local fe_main metro#agegrp#vint division#year#agegrp
        local fe_natl metro#agegrp#vint year#agegrp
        local fe_alt  metro#agegrp division#year#agegrp
        local fe_unit metro#agegrp#vint
        local alt_lab "Without"
    }
    else {
        local fe_main metro#agegrp division#year#agegrp
        local fe_natl metro#agegrp year#agegrp
        local fe_alt  metro#agegrp#vint division#year#agegrp
        local fe_unit metro#agegrp
        local alt_lab "With"
    }
    local fevl "unit x age x MIGPUMA vintage"
    if !`vintfe' local fevl "unit x age"

    * For the differences: the panel is unit x age group (g_ma); division x year
    * x age (g_dya) are the time effects
    egen long g_ma  = group(metro agegrp)
    egen long g_dya = group(division year agegrp)
    quietly xtset g_ma year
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
        using "`outdir'/ncd_results`tag'.dta", replace

    *------------------------------------------------------------------------------
    * MAIN RESULTS: main1-main8 (sec main; the main rent measure)
    *
    * One observation = unit (metro or state remainder) x year x age group.
    *   main1-main2  levels
    *            outcome = b * rent + FE(unit x age x MIGPUMA vintage)
    *                    + FE(division x year x age) + error
    *          weights: people at risk
    *   main3-main6  fdmain-year differences (3 by default)
    *            change in outcome = b * change in rent + FE(division x year x age)
    *                    [+ FE(unit x age): main4, main6]
    *                    + FE(unit x age, for differences spanning 2012) + error
    *          weights: 1 / (1/atrisk[t] + 1/atrisk[t-fdmain])
    *   main7-main8  h_new without time effects: levels with unit x age x
    *          vintage effects (main7), and fdmain-year differences with unit x
    *          age effects and the 2012 effects (main8). They compare a unit's
    *          high-rent (fast-growth) years with its own low-rent (slow-growth)
    *          years without netting out what happened elsewhere that year, so
    *          they include the national co-movement of rents and move-ins. SEs
    *          clustered by unit and year; with about a dozen years they are
    *          rough.
    *   rent   log rent (mainrent), year t or mean of years t-1 and t (rtime);
    *          no price control
    *   SEs clustered by unit (main1-main6)
    * b is per 1,000 at risk per log point of rent, so b/10 is roughly the
    * difference in move-ins that goes with 10% higher rent (levels) or 10
    * percentage points more rent growth (differences). Not an effect of rent.
    * The regressions are written out below as plain reghdfe commands, then
    * saved to the results file with _fp (nothing new is estimated there).
    * main1-main6 are also rows alt11, alt13, grow1k1, grow1k1t, grow1k3 and
    * grow1k3t (k = fdmain) of the results file, when fdk includes fdmain.
    *------------------------------------------------------------------------------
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
    `sh' di as txt _n "Main results. Rent: `mainrent', `rtlab'; no price control."
    `sh' di as txt "Levels: FE `fe_main'. Differences: `fdmain' years, FE g_dya (division x year x age)"
    `sh' di as txt "and gj_m (differences spanning 2012); + g_ma (unit x age) for trends."

    `sh' di as txt _n "main1. All new cohabitations, levels"
    `sh' reghdfe h_new rent [aw = atrisk], absorb(`fe_main') vce(cluster metro)
    estimates store main1

    `sh' di as txt _n "main2. Both moved, from different places, levels"
    `sh' reghdfe h_both rent [aw = atrisk], absorb(`fe_main') vce(cluster metro)
    estimates store main2

    `sh' di as txt _n "main3. All new cohabitations, `fdmain'-year differences"
    `sh' reghdfe dh_new drent [aw = wd_m], absorb(g_dya gj_m) vce(cluster metro)
    estimates store main3

    `sh' di as txt _n "main4. All new cohabitations, `fdmain'-year differences, + unit x age trends"
    `sh' reghdfe dh_new drent [aw = wd_m], absorb(g_dya gj_m g_ma) vce(cluster metro)
    estimates store main4

    `sh' di as txt _n "main5. Both moved, `fdmain'-year differences"
    `sh' reghdfe dh_both drent [aw = wd_m], absorb(g_dya gj_m) vce(cluster metro)
    estimates store main5

    `sh' di as txt _n "main6. Both moved, `fdmain'-year differences, + unit x age trends"
    `sh' reghdfe dh_both drent [aw = wd_m], absorb(g_dya gj_m g_ma) vce(cluster metro)
    estimates store main6

    `sh' di as txt _n "main7. All new cohabitations, levels, no time effects (SEs by unit and year)"
    `sh' reghdfe h_new rent [aw = atrisk], absorb(`fe_unit') vce(cluster metro year)
    estimates store main7

    `sh' di as txt _n "main8. All new cohabitations, `fdmain'-year differences, no time effects"
    `sh' di as txt "(SEs by unit and year)"
    `sh' reghdfe dh_new drent [aw = wd_m], absorb(g_ma gj_m) vce(cluster metro year)
    estimates store main8

	`sh' di as txt _n "main9. All new cohabitations, levels, + unit x age trends"
    `sh' di as txt "(SEs by unit and year)"
    `sh' reghdfe h_new rent [aw = atrisk], absorb(`fe_unit' g_ma#c.year) vce(cluster metro year)
    estimates store main9
	
	`sh' di as txt _n "main10. Both moved, levels, + unit x age trends"
    `sh' di as txt "(SEs by unit and year)"
    `sh' reghdfe h_both rent [aw = atrisk], absorb(`fe_unit' g_ma#c.year) vce(cluster metro year)
    estimates store main10
	
    `sh' di as txt _n "Levels. Columns: main1 h_new, main2 h_both, main7 h_new without time effects"
    `sh' estimates table main1 main2 main7, keep(rent) b(%9.3f) se(%9.3f) p(%5.3f) stats(N N_clust)
    `sh' di as txt _n "`fdmain'-year differences. Columns: main3 h_new, main4 + trends, main5 h_both,"
    `sh' di as txt "main6 + trends, main8 h_new without time effects"
    `sh' estimates table main3 main4 main5 main6 main8, keep(drent) b(%9.3f) se(%9.3f) p(%5.3f) ///
        stats(N N_clust)
    local inf : list fdmain in fdk
    if `inf' {
        `sh' di as txt "(Results rows alt11, alt13, grow1`fdmain'1, grow1`fdmain'1t, grow1`fdmain'3 and"
        `sh' di as txt "grow1`fdmain'3t are main1-main6 again, next to the other rent measures.)"
    }

    * Save main1-main8 to the results file, with elasticities and the rent
    * variation each one uses. Bookkeeping only: the same regressions as above,
    * one line each.
    local dsf dh_new < . & drent < . & wd_m < .
    local dsb dh_both < . & drent < . & wd_m < .
    `sh' _fp h_new rent if rent < ., h(`H') id(main1) sec(main) absorb(`fe_main') w(atrisk) ///
        rent(`mainrent') xsd spec("h_new, levels")
    `sh' _fp h_both rent if rent < ., h(`H') id(main2) sec(main) absorb(`fe_main') w(atrisk) ///
        rent(`mainrent') xsd spec("h_both, levels")
    `sh' _fp dh_new drent if `dsf', h(`H') id(main3) sec(main) dep(h_new) ymvar(h_new) ///
        absorb(g_dya gj_m) w(wd_m) rent(`mainrent') xsd spec("h_new, `fdmain'-year differences")
    `sh' _fp dh_new drent if `dsf', h(`H') id(main4) sec(main) dep(h_new) ymvar(h_new) ///
        absorb(g_dya gj_m g_ma) w(wd_m) rent(`mainrent') xsd ///
        spec("h_new, `fdmain'-year differences, + unit x age trends")
    `sh' _fp dh_both drent if `dsb', h(`H') id(main5) sec(main) dep(h_both) ymvar(h_both) ///
        absorb(g_dya gj_m) w(wd_m) rent(`mainrent') xsd spec("h_both, `fdmain'-year differences")
    `sh' _fp dh_both drent if `dsb', h(`H') id(main6) sec(main) dep(h_both) ymvar(h_both) ///
        absorb(g_dya gj_m g_ma) w(wd_m) rent(`mainrent') xsd ///
        spec("h_both, `fdmain'-year differences, + unit x age trends")
    `sh' _fp h_new rent if rent < ., h(`H') id(main7) sec(main) absorb(`fe_unit') w(atrisk) ///
        vce(cluster metro year) rent(`mainrent') xsd spec("h_new, levels, no time effects")
    `sh' _fp dh_new drent if `dsf', h(`H') id(main8) sec(main) dep(h_new) ymvar(h_new) ///
        absorb(g_ma gj_m) w(wd_m) vce(cluster metro year) rent(`mainrent') xsd ///
        spec("h_new, `fdmain'-year differences, no time effects")
	`sh' _fp h_new rent if rent < ., h(`H') id(main9) sec(main) absorb(`fe_main' g_ma#c.year) ///
    w(atrisk) rent(`mainrent') xsd spec("h_new, levels, + unit x age trends")
	`sh' _fp h_both rent if rent < ., h(`H') id(main10) sec(main) absorb(`fe_main' g_ma#c.year) ///
    w(atrisk) rent(`mainrent') xsd spec("h_both, levels, + unit x age trends")


    *------------------------------------------------------------------------------
    * ALTERNATIVE RENT MEASURES: alt rows (sec altrent)
    * Levels, as in main1-main2, for every rent measure, each on all the cells
    * it covers. Across measures: does the result depend on how rent is
    * measured? Across outcomes: which kind of new couple drives the total?
    * alt<j><i>: measure j in rlist (1 = the main measure), outcome i in lout.
    * alt<j>p: h_new with the price control, on the cells with prices.
    *------------------------------------------------------------------------------
    local lout h_new h_one h_both h_new_r h_new_o
    `sh' di as txt _n "Alternative rent measures: levels, every rent measure (outcomes: `lout')"
    local j 0
    foreach r of local rlist {
        local ++j
        `sh' di as txt _n "  `r'"
        local i 0
        foreach y of local lout {
            local ++i
            `sh' _fp `y' `r'_x if `r'_x < ., h(`H') id(alt`j'`i') sec(altrent) absorb(`fe_main') ///
                w(atrisk) rent(`r') xsd spec("Levels: `y'")
        }
        `sh' _fp h_new `r'_x price if `r'_x < . & price < ., h(`H') id(alt`j'p) sec(altrent) ///
            absorb(`fe_main') w(atrisk) rent(`r') xsd spec("Levels: h_new, + price control")
    }

    *------------------------------------------------------------------------------
    * CONTROLLING FOR COVERAGE IN ALTERNATIVE RENT MEASURES: cov rows (sec
    * coverage)
    * The measures cover different years and units, so the alt rows can differ
    * just because their samples do. These rows run each pair of measures on the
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
    * main3-main6: does faster rent growth go with faster growth in move-ins,
    * or do the levels only reflect slow trends? grow<j><k><i>: measure j,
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
    *   time0  the main timing (rtime), as main1, on this sample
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
    * main1 (h_new, main rent measure, levels) with one modelling choice changed
    * at a time, to show how much the estimate depends on each:
    *   spec0  cells with prices, no price control (spec1's cells)
    *   spec1  + price control (new_cohab.do's A1 specification)
    *   spec2  national year x age effects instead of division x year x age
    *   spec3  the other choice of MIGPUMA-vintage effects
    *   spec4  unweighted
    *   spec5  metros only
    * Large units only (bigunit, built in section 2d): a fixed set of units that
    * have the main rent measure, with at least bigmin renter households behind
    * it, in every year, so each unit is in or out for all years. Their rent
    * measure is less noisy, so if b is much larger here, noise is pulling the
    * main estimates toward zero, or large metros respond more (the noise rows
    * below separate the two for idx2). Compare with main1, main2, main3, main5:
    *   spec6  h_new, levels             spec7  h_both, levels
    *   spec8  h_new, fdmain-year diffs  spec9  h_both, fdmain-year diffs
    *------------------------------------------------------------------------------
    gen byte psample = rent < . & price < .
    `sh' di as txt _n "Specification checks of main1"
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
        w(atrisk) rent(`mainrent') xsd spec("Large units: h_new, levels (main1)")
    `sh' _fp h_both rent if rent < . & bigunit, h(`H') id(spec7) sec(spec) absorb(`fe_main') ///
        w(atrisk) rent(`mainrent') xsd spec("Large units: h_both, levels (main2)")
    `sh' _fp dh_new drent if `dsf' & bigunit, h(`H') id(spec8) sec(spec) dep(h_new) ymvar(h_new) ///
        absorb(g_dya gj_m) w(wd_m) rent(`mainrent') xsd ///
        spec("Large units: h_new, `fdmain'-year differences (main3)")
    `sh' _fp dh_both drent if `dsb' & bigunit, h(`H') id(spec9) sec(spec) dep(h_both) ///
        ymvar(h_both) absorb(g_dya gj_m) w(wd_m) rent(`mainrent') xsd ///
        spec("Large units: h_both, `fdmain'-year differences (main5)")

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
    *              section 1d)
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
            noisily di as txt "  `y' has no data: vin rows `i' skipped (hu_bst needs section 1d)."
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
    * these rows use idx2, on the same cells as its alt and grow rows.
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
    * Rows (outcome i: 1 h_new, 3 h_both, numbered as in the alt and grow rows):
    *   noiseL<i>   levels (as alt<j><i>, j = idx2's position in rlist)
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
            w(atrisk) h(`H') id(noiseL1) spec("Levels: h_new (alt`pidx'1)")
        `sh' _noise h_both idx2_x if idx2_x < ., nvar(ns) reps(`noisereps') absorb(`fe_main') ///
            w(atrisk) h(`H') id(noiseL3) spec("Levels: h_both (alt`pidx'3)")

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
    * main1 within each age group: the association could differ by life stage.
    *------------------------------------------------------------------------------
    `sh' di as txt _n "Results by age group (main1 within each age group)"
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
    * Labor demand and in-migration (year t) added to main1 and main2, one at a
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

    *------------------------------------------------------------------------------
    * RENT RELATIVE TO INCOME: inc rows (sec income)
    * Does it matter whether rent rises faster than local incomes? Income is the
    * log median of incmeas among people aged `alo'-`ahi' in the unit (section
    * 1c), timed like rent (rtime). With log income held fixed, the
    * rent coefficient is the association with log(rent / income) at a given
    * income: rent rising relative to income. Income also rises in local booms,
    * so holding it fixed answers a narrower question than the main results.
    * Main rent measure, outcomes in ctlout, one sample (cells with income):
    *   incL0  levels: rent alone, on the income cells (as main1/main2)
    *   incL1  levels: rent + log income
    *   incL2  levels: log income alone
    *   incL3  levels: log rent-to-income ratio alone
    *   incF0-incF3  the same in fdmain-year differences (as main3/main5)
    *------------------------------------------------------------------------------
    local doinc 0
    capture confirm variable `incmeas'_x
    if !_rc {
        quietly count if `incmeas'_x < . & rent < .
        if r(N) > 0 local doinc 1
    }
    if !`doinc' {
        noisily di as txt _n "Income rows skipped: no income measure (they need incwage or inctot in every"
        noisily di as txt "person extract; see section 1c)."
    }
    else {
        foreach v in linc lratio dinc dratio isample {
            capture drop `v'
        }
        quietly gen double linc   = `incmeas'_x
        quietly gen double lratio = rent - linc
        quietly gen double dinc   = linc - L`fdmain'.linc
        quietly gen double dratio = drent - dinc
        quietly gen byte isample  = rent < . & linc < .
        label var linc   "Log `inclab', `rtlab'"
        label var lratio "Log rent-to-income ratio (`mainrent' / `incmeas')"
        `sh' di as txt _n "Rent relative to income (income: `inclab')"
        foreach y of local ctlout {
            `sh' _fp `y' rent if isample, h(`H') id(incL0) sec(income) absorb(`fe_main') w(atrisk) ///
                rent(`mainrent') xsd spec("`y', levels: rent alone (income cells)")
            `sh' _fp `y' rent linc if isample, h(`H') id(incL1) sec(income) absorb(`fe_main') w(atrisk) ///
                rent(`mainrent') xsd spec("`y', levels: rent + log income")
            `sh' _fp `y' linc if isample, h(`H') id(incL2) sec(income) absorb(`fe_main') w(atrisk) ///
                rent(`incmeas') xsd spec("`y', levels: log income alone")
            `sh' _fp `y' lratio if isample, h(`H') id(incL3) sec(income) absorb(`fe_main') w(atrisk) ///
                rent(`mainrent') xsd spec("`y', levels: log rent-to-income ratio")
            * Differences: the changes main3-main6 use (dh_new, dh_both)
            capture confirm variable d`y'
            if _rc {
                `sh' di as txt "  No d`y': income rows in differences are only for h_new and h_both."
                continue
            }
            local dy d`y'
            local dsi `dy' < . & drent < . & dinc < . & wd_m < .
            `sh' _fp `dy' drent if `dsi', h(`H') id(incF0) sec(income) dep(`y') ymvar(`y') ///
                absorb(g_dya gj_m) w(wd_m) rent(`mainrent') xsd ///
                spec("`y', `fdmain'-yr differences: rent alone (income cells)")
            `sh' _fp `dy' drent dinc if `dsi', h(`H') id(incF1) sec(income) dep(`y') ymvar(`y') ///
                absorb(g_dya gj_m) w(wd_m) rent(`mainrent') xsd ///
                spec("`y', `fdmain'-yr differences: rent + log income")
            `sh' _fp `dy' dinc if `dsi', h(`H') id(incF2) sec(income) dep(`y') ymvar(`y') ///
                absorb(g_dya gj_m) w(wd_m) rent(`incmeas') xsd ///
                spec("`y', `fdmain'-yr differences: log income alone")
            `sh' _fp `dy' dratio if `dsi', h(`H') id(incF3) sec(income) dep(`y') ymvar(`y') ///
                absorb(g_dya gj_m) w(wd_m) rent(`mainrent') xsd ///
                spec("`y', `fdmain'-yr differences: rent-to-income ratio")
        }
    }

    *------------------------------------------------------------------------------
    * COMPARISON WITH OTHER MOVES: mov rows (sec moves)
    *
    * Is the rent association specific to new couples, or do high-rent years
    * (and fast rent growth) come with more moves of every kind? Four outcomes,
    * all per 1,000 people aged `alo'-`ahi' in the cell (pop), so they share one
    * denominator:
    *   1 pb_both  new couples who both moved, from different places (h_both's
    *              numerator)
    *   2 pb_amb   cohabiting couples who both moved from the same place (mostly
    *              existing couples relocating together)
    *   3 pb_mar   married couples who both moved from the same place
    *   4 pb_sin   singles who lived in another state or abroad a year ago
    * Each outcome is divided by its weighted mean, so b is an elasticity, and
    * the four are stacked (program _stack). For the j-th rent measure (the
    * main one first, then those in cmprents):
    *   movL<j>  levels: fe_main, weights pop
    *   movF<j>  fdmain-year differences: division x year x age effects and the
    *            2012 effects, as in the grow rows; weights 1 / (1/pop[t] +
    *            1/pop[t-fdmain])
    * Rows 1-4: each move's elasticity; 2d-4d: each other move minus new
    * couples; p: new couples minus the mean of the other three. pb_mar includes
    * some newlyweds who lived together before marrying.
    *------------------------------------------------------------------------------
    local pys pb_both pb_amb pb_mar pb_sin
    local cmpr `mainrent' `cmprents'
    local cmpr : list uniq cmpr
    local cmpr : list cmpr & rlist
    local docmp = `hasplc' & "`cmpr'" != ""
    if !`docmp' {
        noisily di as txt _n "Comparison with other moves skipped: it needs nc_plcells (section 1b) and a"
        noisily di as txt "rent measure in cmprents (`cmprents') with data."
    }
    else {
        `sh' di as txt _n "Comparison with other moves. Means per 1,000 people aged `alo'-`ahi', all cells:"
        foreach v of local pys {
            quietly summarize `v' [aw = pop]
            `sh' di as txt "  " %-8s "`v'" as res %9.2f r(mean)
        }
        local m 0
        foreach r of local cmpr {
            local ++m
            * Levels
            preserve
                quietly keep if `r'_x < .
                forvalues j = 1/4 {
                    local v : word `j' of `pys'
                    quietly summarize `v' [aw = pop]
                    quietly gen double y`j' = `v' / r(mean)
                }
                quietly gen double x = `r'_x
                `sh' _stack x, h(`H') idp(movL`m') rent(`r') absorb(`fe_main') w(pop) lab("levels") ///
                    outs(`pys')
            restore
            * fdmain-year differences
            preserve
                quietly xtset g_ma year
                quietly gen double x   = `r'_x - L`fdmain'.`r'_x
                quietly gen double wdp = 1 / (1 / pop + 1 / L`fdmain'.pop)
                forvalues j = 1/4 {
                    local v : word `j' of `pys'
                    quietly gen double dv`j' = `v' - L`fdmain'.`v'
                }
                quietly keep if x < . & wdp < . & dv1 < . & dv2 < . & dv3 < . & dv4 < .
                quietly gen byte span_k = `vintfe' & year >= 2012 & year - `fdmain' < 2012
                quietly egen long gj_k = group(g_ma) if span_k
                quietly replace gj_k = 0 if gj_k == .
                forvalues j = 1/4 {
                    local v : word `j' of `pys'
                    quietly summarize `v' [aw = wdp]
                    quietly gen double y`j' = dv`j' / r(mean)
                }
                `sh' _stack x, h(`H') idp(movF`m') rent(`r') absorb(g_dya gj_k) w(wdp) ///
                    lab("`fdmain'-year differences") outs(`pys')
            restore
        }
    }
    postclose `H'
}   // end of section 3's quietly block

*==============================================================================
* 4. Summary
*    Shown in the main log and written to its own short log,
*    new_cohab_desc_summary<tag>.log. Always: a headline table of about 20
*    key rows from across the groups, with notes on reading it. Then each
*    group's full table: every group with display = full, only the groups in
*    showgroups with display = brief. Every row is in ncd_results either way.
*    Runs inside one quietly block: noi marks what is shown.
*==============================================================================
noisily di as txt _n "{hline 78}" _n "4. Summary" _n "{hline 78}"
foreach g of local allgroups {
    local s_`g' : list posof "`g'" in sgroups
}
local dlast : word count `ctlvars'
local ++dlast
local altl = lower("`alt_lab'")
local others : list rlist - mainrent
if "`others'" == "" local others "none"
if `mainonly' local others "none (mainonly = 1)"
local incnote "`inclab'"
if !`doinc' local incnote "not run (no income data)"
local sgl "`showgroups'"
if "`sgl'" == "" local sgl "none"
quietly {
    use "`outdir'/ncd_results`tag'.dta", clear
    gen double el     = b / ymean
    gen double mde_el = 2.8 * se / ymean
    label var el     "b / mean of the outcome level (an elasticity; mov rows: b itself)"
    label var mde_el "Minimum detectable elasticity: 2.8 x SE / mean (80% power, 5% two-sided)"
    label var xsd    "SD of the rent regressor left after the fixed effects and other regressors"
    label var ylo    "First outcome year in the sample"
    label var yhi    "Last outcome year in the sample"
    label var sec    "Group: main altrent coverage growth timing spec vintage noise age demand income moves"
    format b se ymean %9.3f
    format p ptest el mde_el xsd %6.3f
    save "`outdir'/ncd_results`tag'.dta", replace
    export delimited using "`outdir'/ncd_results`tag'.csv", replace
    local nrows = _N

    capture log close ncdsum
    log using "`outdir'/new_cohab_desc_summary`tag'.log", replace text name(ncdsum)
    noi di as txt "new_cohab_desc.do summary, " c(current_date) " " c(current_time)
    noi di as txt "Main rent measure: `mainrent', `rtlab' (rtime = `rtime'): " as res %6.0fc `m_nc' ///
        as txt " cells (unit x year x age group), " as res `m_nu' as txt " units,"
    noi di as txt "outcome years " as res "`m_y0'-`m_y1'" as txt ". Other rent measures: `others'."
    noi di as txt "Income in the income rows: `incnote'."
    if "`display'" == "full" noi di as txt "display = full: the headline table, then every group's table."
    else noi di as txt "display = brief: the headline table, then the groups in showgroups (`sgl')."
    noi di as txt "All " as res `nrows' as txt " results rows are in `outdir'/ncd_results`tag'.csv (and .dta)."

    *--------------------------------------------------------------------------
    * Headline table: key rows from across the groups (rows that weren't run,
    * e.g. noise rows without idx2, are left out)
    *--------------------------------------------------------------------------
    preserve
        gen int   row    = .
        gen str8  group  = ""
        gen str60 result = ""
        local k 0
        _hl `++k' main1, grp(Main) lab("All new cohabitations (h_new), levels")
		_hl `++k' alt12, grp(Main) lab("One partner moved in (h_one), levels")
        _hl `++k' main2, grp(Main) lab("Both moved (h_both), levels")
		_hl `++k' main7, grp(Main) lab("All new, levels, no time effects")
        _hl `++k' alt14, grp(Main) lab("New couples in a rented home, levels")
		_hl `++k' alt15, grp(Main) lab("New couples in an owned home, levels")
        _hl `++k' incL1, grp(Income) dep(h_new) lab("All new, levels, income held fixed")
		_hl `++k' incL1, grp(Income) dep(h_one) lab("One moved, levels, income held fixed")
		_hl `++k' incL1, grp(Income) dep(h_both) lab("Both moved, levels, income held fixed")
        _hl `++k' movL1p, grp(Moves) coef(diff) lab("New couples minus other moves, levels")
        _hl `++k' movF1p, grp(Moves) coef(diff) lab("New couples minus other moves, `fdmain'-yr")
        _hl `++k' movL14d, grp(Moves) coef(diff) lab("Single arrivals minus new couples, levels")
        keep if row < .
        sort row
        format b se %8.2f
        format p el %6.3f
        noi di as txt _n "Headline results (main rent measure: `mainrent')"
        noi list group result id b se p el, noobs abbreviate(8) sepby(group)
    restore

    noi di as txt _n "Reading the headline"
    noi di as txt "  Nothing here is an effect of rent: rent and move-ins can both follow local"
    noi di as txt "    booms. b: new cohabitations per 1,000 at risk per log point of rent"
    noi di as txt "    (levels) or of rent growth (`fdmain'-yr changes), relative to the rest of the"
    noi di as txt "    division that year; b/10 is roughly the change for 10% higher rent."
    noi di as txt "    el = b / mean of the outcome, an elasticity."
    noi di as txt "  Both moved (h_both): both partners moved, from different places. One partner"
    noi di as txt "    moved in (h_one): one moved into the other's home."
    noi di as txt "  Noise-corrected: b / reliability, the share of idx2's rent variation that"
    noi di as txt "    isn't ACS sampling noise (p as for b)."
    noi di as txt "  Timing: the t+1 and t+2 row shows only the joint p-value of the two leads; a"
    noi di as txt "    large p means future rent doesn't predict this year's move-ins."
    noi di as txt "  Income held fixed: the rent coefficient with log `inclab'"
    noi di as txt "    in the regression, i.e. rent rising relative to income."
    noi di as txt "  Moves: b and el are differences in elasticities. New couples minus other"
    noi di as txt "    moves > 0: new couples rise with rent faster than the mean of the other three."
    if "`display'" == "brief" {
        noi di as txt "  More: list groups in showgroups (`allgroups'),"
        noi di as txt "    or set display to full."
    }

    *--------------------------------------------------------------------------
    * Each group's full table, for the groups shown
    *--------------------------------------------------------------------------
    local any 0
    foreach g of local allgroups {
        if `s_`g'' local any 1
    }
    if `any' {
        noi di as txt _n "{hline 78}" _n "Full tables. el = b / mean of the outcome level; mde_el = 2.8 x"
        noi di as txt "SE / mean; xsd = rent variation the regression uses; ylo-yhi = outcome years."
    }
    if `s_main' {
        noi di as txt _n "Main results (main1-main8; main7-main8: no time effects, SEs by unit and year)"
        noi list id spec b se p el mde_el xsd N G ylo yhi if sec == "main" & key, noobs ///
            abbreviate(8) separator(0)
    }
    if `s_altrent' {
        noi di as txt _n "Alternative rent measures: alt<measure><outcome>; alt<measure>p adds the price"
        noi di as txt "control. Measure 1 is `mainrent'."
        noi list id rent spec b se p el mde_el xsd N G ylo yhi if sec == "altrent" & key, noobs ///
            abbreviate(8) sepby(rent)
    }
    count if sec == "coverage"
    local ncov = r(N)
    if `ncov' > 0 & `s_coverage' {
        noi di as txt _n "Controlling for coverage in alternative rent measures: each pair of measures"
        noi di as txt "on the cells both cover (cov<pair><measure used><outcome>)"
        gen str5 pr = substr(id, 1, 5)
        noi list id rent spec b se p el mde_el xsd N G ylo yhi if sec == "coverage" & key, noobs ///
            abbreviate(8) sepby(pr)
        drop pr
    }
    if `ncov' == 0 & `s_coverage' {
        noi di as txt _n "Controlling for coverage: no rows (they need two rent measures)."
    }
    if `s_growth' {
        noi di as txt _n "Rent growth: grow<measure><years><outcome>; t = + unit x age trends"
        noi list id rent spec b se p el mde_el xsd N G ylo yhi if sec == "growth" & key, noobs ///
            abbreviate(8) sepby(rent)
    }
    if `s_timing' {
        noi di as txt _n "Timing of rent (`mainrent'; ptest in time4: joint p-value of the leads)"
        noi list id dep spec coef b se p ptest N if sec == "timing", noobs abbreviate(8) ///
            sepby(dep id)
    }
    if `s_spec' {
        noi di as txt _n "Specification checks of main1 (spec1 also shows the price coefficient)."
        noi di as txt "spec6-spec9: large units only, to compare with main1, main2, main3 and main5"
        noi di as txt "(" as res `nbig' as txt " units with `cntvar' >= `bigmin' in every year, holding " ///
            as res %4.1f `bigsh' as txt "% of the people at risk)"
        noi list id spec coef b se p el mde_el xsd N G if sec == "spec", noobs abbreviate(8) ///
            sepby(id)
    }
    count if sec == "vintage"
    if r(N) > 0 & `s_vintage' {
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
    if r(N) > 0 & `s_noise' {
        noi di as txt _n "Noise in idx2: b as estimated, the reliability of the rent variation it uses"
        noi di as txt "(1 - the share that is sampling noise), and b / reliability. xsd: SD of the"
        noi di as txt "rent variation used. Only sampling noise is counted, so b_corr may still understate."
        noi list id dep spec coef b se p xsd N if sec == "noise", noobs abbreviate(8) sepby(id)
    }
    if `s_age' {
        noi di as txt _n "Results by age group (main1 within each age group)"
        noi list id spec b se p el mde_el xsd N G if sec == "age" & key, noobs abbreviate(8) ///
            separator(0)
    }
    if `s_demand' {
        noi di as txt _n "Local demand controls (robustness only)"
        noi list id dep spec coef b se p N if sec == "demand", noobs abbreviate(8) sepby(dep id)
    }
    count if sec == "income"
    if r(N) > 0 & `s_income' {
        noi di as txt _n "Rent relative to income (income: `inclab'). incL: levels; incF:"
        noi di as txt "`fdmain'-year differences. In incL1 and incF1 the rent coefficient is rent"
        noi di as txt "rising faster than income."
        noi list id dep spec coef b se p el xsd N if sec == "income", noobs abbreviate(8) ///
            sepby(dep id)
    }
    count if sec == "moves"
    if r(N) > 0 & `s_moves' {
        noi di as txt _n "Comparison with other moves, per 1,000 people aged `alo'-`ahi'. b is each"
        noi di as txt "move's elasticity to rent; ids ending in d: that move minus new couples"
        noi di as txt "(pb_both); ending in p: new couples minus the mean of the other three. movL:"
        noi di as txt "levels; movF: `fdmain'-year differences. N counts the four stacked outcomes."
        noi list id rent spec b se p N G if sec == "moves", noobs abbreviate(8) separator(8)
    }

    *--------------------------------------------------------------------------
    * How to read the full tables shown
    *--------------------------------------------------------------------------
    if `any' noi di as txt _n "How to read the full tables"
    if `s_main' {
        noi di as txt "  Main results: levels compare a unit's high-rent years with its own low-rent"
        noi di as txt "    years; differences compare k-year rent growth with k-year growth in"
        noi di as txt "    move-ins (with trends, relative to the unit's own average growth)."
        noi di as txt "    main7-main8 drop the year effects, so they include national co-movement."
    }
    if `s_altrent' {
        noi di as txt "  Alternative rent measures: does the result depend on how rent is measured,"
        noi di as txt "    and which kind of new couple drives it?"
    }
    local nrs : word count `rlist'
    if `nrs' > 1 & `s_coverage' {
        noi di as txt "  Controlling for coverage: the same comparison on the cells both measures"
        noi di as txt "    cover. An idx2 slope well above lnR_all's or lnZ's there would suggest"
        noi di as txt "    that idx2's recent-mover sample, not rents, drives part of its slope."
        noi di as txt "    lnR_all lags market rents, so a smaller lnR_all slope says less."
    }
    if `s_growth' {
        noi di as txt "  Rent growth: close to the levels means the association isn't just slow"
        noi di as txt "    co-trends. 1-year differences of the ACS indexes are attenuated by"
        noi di as txt "    sampling noise; read the longer differences (and lnZ, if run)."
    }
    if `s_timing' {
        noi di as txt "  Timing of rent: time1 vs time2 shows whether move-ins line up with this"
        noi di as txt "    year's or last year's rent. Leads that predict move-ins (time4, small"
        noi di as txt "    ptest) point to lasting local booms more than a response to rent."
    }
    if `s_spec' {
        noi di as txt "  Specification checks: spec1 vs spec0 is what the price control does on the"
        noi di as txt "    same cells; a large swing in any row needs that choice defended."
        noi di as txt "  Large units (spec6-spec9): if b is much larger than in main1-main5, noise in"
        noi di as txt "    the rent measure is pulling the main estimates toward zero, or large metros"
        noi di as txt "    respond more."
    }
    if `s_vintage' {
        noi di as txt "  2012 geography check: if rows 3-6 barely move without the 2012 effects while"
        noi di as txt "    rows 1-2 jump, the jump is the 2012 MIGPUMA reclassification and the effects"
        noi di as txt "    should stay. If rows 3-6 jump too, the effects remove real variation in rent"
        noi di as txt "    from before 2012 to after. Rows 3 and 5 include existing couples who"
        noi di as txt "    relocated together, so their elasticities are diluted; compare b with b"
        noi di as txt "    within a row, not across rows."
    }
    if `s_noise' {
        noi di as txt "  Noise in idx2: a reliability near 1 means little attenuation, and b_corr is"
        noi di as txt "    b without it."
    }
    if `s_age' {
        noi di as txt "  Results by age group: whether the association differs by life stage."
    }
    if `s_demand' {
        noi di as txt "  Local demand controls: if b falls, part of the rent association moves with"
        noi di as txt "    observed demand. For this question that describes what high-rent years"
        noi di as txt "    are like."
    }
    if `s_income' {
        noi di as txt "  Rent relative to income: incL1 and incF1 hold income fixed. A rent"
        noi di as txt "    coefficient close to incL0/incF0 means rent increases aren't just income"
        noi di as txt "    growth; larger means rent outpacing income goes with move-ins (as"
        noi di as txt "    cost-splitting would); smaller means high-rent years are mostly"
        noi di as txt "    high-income years. The ratio rows (incL3, incF3) assume income enters"
        noi di as txt "    with the same size as rent and the opposite sign."
    }
    if `s_moves' {
        noi di as txt "  Comparison with other moves: the p rows are the headline. A positive p row"
        noi di as txt "    says new couples rise with rent faster than other moves, so high-rent"
        noi di as txt "    years aren't just high-mobility years for everyone."
    }
    if `any' {
        noi di as txt "  ncd_cells`tag'.dta holds every variable used here, so any row can be rerun"
        noi di as txt "    by hand with its reghdfe line (see _fp in the Programs section)."
    }
    noi di as txt _n "Finished " c(current_date) " " c(current_time)
    log close ncdsum
}
di as txt "Summary also written to `outdir'/new_cohab_desc_summary`tag'.log"
log close ncd
