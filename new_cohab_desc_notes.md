# new_cohab_desc.do: how it differs from new_cohab.do

`new_cohab_desc.do` is the descriptive version of `new_cohab.do`. It keeps
the same outcomes (people who began living with an unmarried partner in the
12 months before the interview, per 1,000 people at risk, by unit x year x
age group), but reads every estimate as a conditional association (a rent
slope), not an effect of rent. These notes used to be the "What changes from
new_cohab.do" part of its header.

1. **No house-price control in the main specification.** Holding prices
   fixed keeps only the rent movement that prices don't share, which strips
   out the demand-driven reasons for rent rising. The price control is a
   check: `spec1` in `new_cohab_desc_checks.do` (with `mainrent = idx2`, `spec1` is
   `new_cohab.do`'s A1).

2. **Main results: rent in t, t-1 and t-2 along a fixed-effects ladder**
   (main11-main35). For h_new, h_one and h_both:

   ```
   h[u,t,a] = b0 lnR[u,t] + b1 lnR[u,t-1] + b2 lnR[u,t-2] + FE + e
   ```

   each b holding the other two years' rent fixed, with five sets of fixed
   effects (no MIGPUMA vintage effects in any of them):

   | rung | fixed effects |
   |---|---|
   | 1 | age group |
   | 2 | age group + year |
   | 3 | age group + year + unit |
   | 4 | age group + division x year + unit |
   | 5 | unit x age + division x year x age |

   Row id `main<o><r>`: outcome o (1 h_new, 2 h_one, 3 h_both), rung r; each
   id has a row for each of the three rent coefficients. Every rung runs on
   the same cells (`lsample`: rent in all three years, less the cells rung 5
   would drop as singletons), so the coefficients change along the ladder
   only because the fixed effects do. Rung 5 compares a unit's high-rent
   years with its own low-rent years, relative to the rest of its division in
   the same year, separately for each age group. Needing rent in t-2 costs
   the first outcome year (2006 with `lnR_all`). `rtime` doesn't apply to the
   main results.

   **New couples by tenure** (the alt rows, `alt<j><r|o><r>`): the same
   specification and ladder for new cohabitants in a rented home (`h_new_r`)
   and in an owned home (`h_new_o`), with every rent measure j (only the
   main one with `mainonly = 1`), each on its own ladder sample. For the main
   measure those are the main results' cells, so the two split h_new by
   tenure.

   **Single-rent regressions** (the same-state ss/ssa rows and the checks).
   One rent regressor (year t or the mean of t-1 and t, by `rtime`):
   - *Levels* (ssa1-ssa2, and ssa11 for h_one):

     ```
     h[u,t,a] = b lnR[u,t] + FE(unit x age [x MIGPUMA vintage])
              + FE(division x year x age) + e
     ```

   - *Differences* (ssa3-ssa6, rent growth): k-year changes, k = `fdmain`
     (the growth rows in `new_cohab_desc_checks.do` use each k in its `fdk`):

     ```
     h[u,t,a] - h[u,t-k,a] = b (lnR[u,t] - lnR[u,t-k])
                           + FE(division x year x age) [+ FE(unit x age)] + e
     ```

     compare k-year rent growth with k-year growth in move-ins. Without unit
     x age effects, a unit's growth is compared with the other units in its
     division over the same years. With them (unit x age trends in levels),
     a unit's faster-growth periods are compared with its own slower-growth
     periods. Differences that span the 2012 MIGPUMA change get their own
     unit x age effects, the counterpart of the vintage effects in levels.
     Weights 1 / (1/atrisk[t] + 1/atrisk[t-k]), to which a change's sampling
     variance is about proportional.
   - *No time effects* (ssa7-ssa8): h_new in levels and differences without
     year effects, SEs clustered by unit and year, so they include the
     national co-movement of rents and move-ins.
   - *Trends in levels* (ssa9-ssa10): ssa1-ssa2 plus unit x age linear
     trends.

   The ssa rows (in the samestate group, counting every mover) are what the
   same-state rows and the checks in `new_cohab_desc_checks.do` compare with.

3. **Division x year x age effects stay:** they define "more" (more than in
   the rest of the division that year). `spec2` (in
   `new_cohab_desc_checks.do`) uses national effects.

4. **Rent measures** (with `use2020 = 0`, 2020 is missing, which sets the
   outcome years). `mainrent` picks the main one; it is `lnR_all` by
   default.
   - `idx2`: `new_cohab.do`'s market-rent index and its main measure, from
     renters who moved in within 23 months: rents on newly signed leases,
     closest to what a couple setting up a home would pay. Outcome years
     2007-2019. It is built from recent movers, new couples included;
     `lnR_all` on the same cells (the coverage rows in
     `new_cohab_desc_checks.do`) and `new_cohab.do`'s idx2nc check answer
     that. Its stored sampling variance gives the noise rows there.
   - `lnR_all`: all cash renters, a fixed-weight index of 1-3 bedroom
     medians. Every unit, outcome years 2006-2019. Sitting tenants' rents lag
     market rents, so it is smoother than a market index.
   - `lnZ`: ZORI, Zillow's repeat-rent index of asking rents: rent changes
     for the same units. Metros only; complete years from 2015, so outcome
     years 2016-2019 and 2021. Needs `zori_files` (empty by default) and the
     crosswalk files.

   The coverage rows (`new_cohab_desc_checks.do`) rerun each pair of
   measures on the cells both cover, so the measures' differences aren't
   differences between samples. `mainonly = 1` drops every measure but the
   main one, so no other measure's results are run or shown.

5. **Bartik shock, employment rate and in-migration** are robustness checks
   (local demand controls, in `new_cohab_desc_checks.do`), not part of the
   main specification.

6. **The placebo outcomes become the comparison with other moves** (the
   mov rows, `mov<j><o><r>`): the main results' specification and ladder
   for three outcomes per 1,000 people aged 18-44 (weights: people): all new
   cohabitants (`pb_new`), married couples relocating together (`pb_mar`)
   and singles arriving from another state or abroad (`pb_sin`), each its
   own regression, for each rent measure in `cmprents` with data. Compare
   their elasticities: new cohabitants rising with rent faster than the
   other two says high-rent years aren't just high-mobility years.

7. **Rent relative to income** (the inc rows, `inc<o><r>`): the main
   results' specification and ladder (rent in t, t-1 and t-2, five rungs)
   with log median personal income in year t (wage or total income,
   `incmeas`) added, so each rent coefficient is rent rising faster than
   income. They run on the main results' cells that have income, so each row
   compares with the same rung of `main<o><r>`.

8. **Same-state movers** (the ss rows): the single-rent regressions ssa1-ssa11
   again, counting only new couples whose movers all moved within the state,
   to see whether the rent association comes from local moves rather than
   moves from other states or abroad.

9. **Robustness checks are in `new_cohab_desc_checks.do`**, run after
   `new_cohab_desc.do`: coverage of the rent measures, rent growth over each
   length in its `fdk`, timing of rent (rent in t, in t-1, both, and leads),
   specification checks (prices, national effects, vintage effects,
   unweighted, metros only, large units only), the 2012 geography check,
   noise in idx2, results by age group and local demand controls.

**Dropped:** the index checks (I rows), the demand-proxy rows (PD), the
tenure ladder (section B) and the checks against earlier files.
