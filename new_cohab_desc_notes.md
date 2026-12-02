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

   **Rent form (`rentform`).** Every regression in the full tables (main,
   alt, income, moves and same-metro rows, and so the headline table) uses
   the rent regressors `rentform` picks, always with the same ladder and on
   the same cells (rent in t, t-1 and t-2), so the forms differ only in the
   regressors:
   - `levels` (the default): log rent in t, t-1 and t-2, the regression
     above.
   - `diff`: the two changes in log rent in place of the three levels:

     ```
     h[u,t,a] = c1 (lnR[u,t] - lnR[u,t-1]) + c2 (lnR[u,t-1] - lnR[u,t-2]) + FE + e
     ```

     The coefficients are `rent_d1` and `rent_d2` (`alt_d1`/`alt_d2`,
     `mv_d1`/`mv_d2`), two rows per id, labelled "Log rent, t minus t-1"
     and "Log rent, t-1 minus t-2". It is the levels regression with
     b0 + b1 + b2 = 0 (b0 = c1, b1 = c2 - c1, b2 = -c2): rent that is
     equally high in all three years adds nothing, only its changes count.
   - `t`: log rent in year t only (`rent_t`, `alt_t`, `mv_t`), one row per
     id.
   - `t1`: log rent in year t-1 only (`rent_t1`, `alt_t1`, `mv_t1`), one row
     per id.

   With `t` or `t1`, b also carries rent in the years left out, as far as it
   moves with the year kept; a `levels` run on the same cells shows how much
   belongs to that year itself. Rung 5 with `rentform = t` has the
   fixed effects of the checks' levels rows (without vintage effects), but
   on the cells with rent in all three years. Income in the income and smi
   rows stays the log level in year t whatever `rentform` is.

   **Single-rent regressions in `new_cohab_desc_checks.do`** (its base rows
   and the checks that vary them; `rentform` doesn't apply there). One rent
   regressor (year t or the mean of t-1 and t, by `rtime`), counting every
   mover:
   - *Levels* (baseL1-baseL3: h_new, h_one, h_both):

     ```
     h[u,t,a] = b lnR[u,t] + FE(unit x age [x MIGPUMA vintage])
              + FE(division x year x age) + e
     ```

   - *Differences* (baseF1, baseF3, and the growth rows for each k in
     `fdk`): k-year changes, k = `fdmain`:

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

   **With income held fixed** (the movi rows, `movi<j><o><r>`): the same
   regressions with log median income in year t added (`linc`, as in the
   income rows; `incmeas` picks wage or total income), on the mov rows'
   cells that have income. They ask whether `pb_new` still rises with rent
   faster than `pb_mar` and `pb_sin` once income is held fixed, or whether
   the gap came from high-rent years being high-income years, when more
   people of every kind move. Section 4 shows, for each rent measure, rung 5
   side by side (columns 1-3 without income, 4-6 with), then each outcome's
   ladder without and with income. The headline adds rung 5 for the main
   measure as "Moves inc". Skipped without income data.

7. **Rent relative to income** (the inc rows, `inc<o><r>`): the main
   results' specification and ladder (rent in t, t-1 and t-2, five rungs)
   with log median personal income in year t (wage or total income,
   `incmeas`) added, so each rent coefficient is rent rising faster than
   income. They run on the main results' cells that have income, so each row
   compares with the same rung of `main<o><r>`.

8. **Same-metro movers** (the sm rows; they replace the same-state rows):
   h_new, h_one and h_both counting only new couples whose movers all moved
   within the unit (hm_new, hm_one, hm_both): the same metro, or for a state
   remainder the same remainder. They show whether the rent association
   comes from moves within the local housing market rather than from other
   metros, the rest of the state, other states or abroad. Only rung 5 of the
   ladder, with rent in t, t-1 and t-2 (`sm<o>5`, compared with `main<o>5`)
   and with log income in year t added (`smi<o>5`, compared with the income
   rows' rung 5).

   A mover's origin is known only as a migration PUMA (MIGPLAC1 state +
   MIGPUMA1, 2000-based before 2012 and 2010-based from 2012), which doesn't
   nest in the units. `new_cohab_desc_build.do` (section 1e, `nc_smcells`)
   places each MIGPUMA in a unit using the extracts themselves. People who
   moved within their own MIGPUMA (MIGRATE1D 23) live in it now, so the
   weighted share of them in each unit, pooled over a MIGPUMA vintage, says
   where the MIGPUMA's residents live. A MIGPUMA goes to the unit with the
   largest share if that share is at least `migshare` (0.75 by default), and
   is left unplaced otherwise. A mover counts as from within the unit if they
   lived elsewhere in the US a year ago (MIGRATE1D 20-39, less 25) in a
   MIGPUMA placed in the unit they live in now. Moves across a state line
   count when the metro spans states. Movers from unplaced MIGPUMAs, from
   abroad or from an unknown place count as from outside, so the same-metro
   outcomes are lower bounds. The build prints how many MIGPUMAs were placed
   and what share of new cohabitants' moves came from a placed MIGPUMA.
   `nc_smcells` is rebuilt whenever `migshare` changes.

9. **Robustness checks are in `new_cohab_desc_checks.do`**, run after
   `new_cohab_desc.do`: coverage of the rent measures, rent growth over each
   length in its `fdk`, timing of rent (rent in t, in t-1, both, and leads),
   specification checks (prices, national effects, vintage effects,
   unweighted, metros only, large units only), the 2012 geography check,
   noise in idx2, results by age group and local demand controls.

**Dropped:** the index checks (I rows), the demand-proxy rows (PD), the
tenure ladder (section B) and the checks against earlier files.
