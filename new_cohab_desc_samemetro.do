*==============================================================================
* new_cohab_desc_samemetro.do
* Same-metro movers for new_cohab_desc.do: its samemetro group of results.
* New couples whose movers all moved within the unit (hm_new, hm_one,
* hm_both), the ambiguous movers (h_amb, m_amb, h_amb_rel, h_amb_nb), every
* couple who both moved from within the unit (hb_nb, hb_amb) and the 2012
* MIGPUMA redraw (nmig_v, plshare_v, lncnt, lnpsh): the outcomes, the sm,
* smi, sm45-sm75, smi45-smi75, bw, smg and smgr rows, their tables and how
* to read them.
*
* Not a file to run on its own. new_cohab_desc.do includes it four times,
* with -quietly include-, so it uses that file's settings, locals, programs
* (_lsamp, _fp, _fpp, _lcsum, _rtab), data and results file. The local
* smpart, set just before each include, says which part runs:
*   cells   section 3, as the cells are built: the same-metro outcomes, and
*           the MIGPUMAs placed in each unit by vintage, counts and shares
*   rows    section 3, after the moves rows: every samemetro row
*   tables  section 4, after the moves tables: the samemetro tables
*   notes   section 4: the same-metro paragraphs of "How to read the full
*           tables"
* Its inputs are the counts new_cohab_desc_build.do (section 1e) saves in
* nc_smcells, merged into the cells in new_cohab_desc.do, section 3. Without
* nc_smcells the outcomes are missing and the rows and tables are skipped.
* The headline table's Same metro and Ambiguous rows (sm<o>5, sm45, sm55,
* sm75) stay in new_cohab_desc.do, section 4, with the other headline rows.
*==============================================================================
if !inlist("`smpart'", "cells", "rows", "tables", "notes") {
    noisily di as error "new_cohab_desc_samemetro.do is not a file to run on its own:"
    noisily di as error "new_cohab_desc.do includes it, with smpart = cells, rows, tables or notes."
    exit 198
}

*==============================================================================
* cells: the same-metro outcomes, and the MIGPUMAs placed in each unit by
*    vintage. new_cohab_desc.do, section 3: after the cells are built and
*    vint is set, before the rents and the samples; saved in ncd_cells.
*==============================================================================
if "`smpart'" == "cells" {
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
    * (part rows, below). vint = 1 from 2012.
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
}

*==============================================================================
* rows: every samemetro row. new_cohab_desc.do, section 3, after the moves
*    rows, posting to the same results file (H).
*==============================================================================
if "`smpart'" == "rows" {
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
    * and vintage and change at 2012 (part cells, above), so each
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
}

*==============================================================================
* tables: the samemetro tables. new_cohab_desc.do, section 4, after the
*    moves tables, so also in the summary log.
*==============================================================================
if "`smpart'" == "tables" {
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
}

*==============================================================================
* notes: the same-metro paragraphs of "How to read the full tables".
*    new_cohab_desc.do, section 4, after the Bartik shock's.
*==============================================================================
if "`smpart'" == "notes" {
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
}
