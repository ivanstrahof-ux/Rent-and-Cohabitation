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
   main specification. The Bartik shock is built in `new_cohab_desc.do`'s
   section 2b from `nc_employment` and saved with the cells (`bartik_l0`,
   `bartik_l1`, and the employment rate `emprate`), so the checks read it from
   `ncd_cells`. It is the predicted log employment change since 2006-08: each
   unit's 2006-08 industry mix (eight groups, workers aged 18-44 with wage
   income) applied to national employment growth by industry, with the unit
   itself left out of the national totals. With `ctlset = inc bartik` the
   income, movi and smi rows hold it fixed too (item 7). In-migration stays
   out of those rows: it counts every 18-44 year old arriving from another
   state or abroad, so it contains `pb_sin`'s numerator and part of
   `pb_new`'s and `pb_mar`'s.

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
   measure as "Moves inc". Skipped without income data. With
   `ctlset = inc bartik` (item 7) these rows hold the Bartik shock fixed too:
   if `pb_sin`'s or `pb_mar`'s rent slopes fall and `pb_new`'s don't, those
   moves follow predicted hiring and new couples follow rent.

7. **Rent relative to income** (the inc rows, `inc<o><r>`): the main
   results' specification and ladder (rent in t, t-1 and t-2, five rungs)
   with log median personal income in year t (wage or total income,
   `incmeas`) added, so each rent coefficient is rent rising faster than
   income. They run on the main results' cells that have income, so each row
   compares with the same rung of `main<o><r>`.

   **What these rows hold fixed (`ctlset`).** `inc` (the default): log income
   alone. `inc bartik`: log income and the Bartik shock in t and t-1
   (`bartik_t`, `bartik_t1`; item 5), in every row that holds income fixed:
   the inc, movi and smi rows (the ambiguous movers' smi rows included) and
   their headline lines ("income and Bartik held fixed"). Each rent
   coefficient is then rent rising relative to income at a given level of
   predicted hiring. Whatever `ctlset` is, these rows' samples need the Bartik
   shock whenever it is built, so a run with each setting uses the same cells,
   and the change between the two runs is what predicted hiring adds beyond
   income. The t-1 term matters because single arrivals' strongest rent term
   is last year's rent growth; t-2 would cost the 2007 cells (`nc_employment`
   starts in 2006). At rung 1 (no year effects) the Bartik shock partly stands
   in for the national cycle, and at rung 2 (no unit effects) it compares
   growth since 2006-08 across units, so read what it changes from rung 3 on.
   Without `nc_employment`, `inc bartik` falls back to `inc` and says so.

8. **Same-metro movers** (the sm rows; they replace the same-state rows):
   h_new, h_one and h_both counting only new couples whose movers all moved
   within the unit (hm_new, hm_one, hm_both): the same metro, or for a state
   remainder the same remainder. They show whether the rent association
   comes from moves within the local housing market rather than from other
   metros, the rest of the state, other states or abroad. Only rung 5 of the
   ladder, with rent in t, t-1 and t-2 (`sm<o>5`, compared with `main<o>5`)
   and with log income in year t added (`smi<o>5`, compared with the income
   rows' rung 5).

   The code is in `new_cohab_desc_samemetro.do`: the same-metro outcomes and
   the MIGPUMA counts and shares by unit and vintage, every same-metro row
   (sm, smi, the ambiguous movers, bw, smg and smgr), their tables and the
   notes on reading them. `new_cohab_desc.do` includes it four times, with
   the local `smpart` naming the part (cells, rows, tables, notes), each time
   at the top level between its quietly blocks: Stata warns against
   `include` inside a program and doesn't say how it behaves inside a block
   or loop. The headline table's Same metro and Ambiguous rows, and the
   `_lcsum` and `_fpp` programs, stay in `new_cohab_desc.do`.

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
   `nc_smcells` is rebuilt whenever `migshare` or the source of MARRINYR
   changes, or when it lacks any of the counts it should hold (`n_migpl`
   included, so a file built before it is rebuilt once).

   **Ambiguous movers** (`sm45`-`sm75`, and `smi45`-`smi75` with log income;
   all rung 5 with `rentform`'s rent regressors). Unmarried couples who both
   moved from the same MIGPUMA aren't counted as new couples: they may be an
   existing couple relocating together, or two people who lived in the same
   MIGPUMA a year ago and moved in together. Four outcomes, for moves within
   the unit only (the shared MIGPUMA is placed in the unit they live in now):

   | id | outcome | definition | weights |
   |---|---|---|---|
   | sm45 | `h_amb` | unmarried couples who both moved from the same MIGPUMA in the unit, per 1,000 at risk | people at risk |
   | sm55 | `m_amb` | married people (spouse present) who didn't marry in the past 12 months (MARRINYR = 1) and both moved from the same MIGPUMA in the unit, per 1,000 married people (spouse present) who didn't marry in the past 12 months: the relocation rate of existing married couples | those married people |
   | sm65 | `h_amb_rel` | `m_amb` / 1,000 x existing cohabitors (cohabitors not in a new couple), per 1,000 at risk: the relocations `h_amb` would hold if cohabiting couples relocated like married ones | people at risk |
   | sm75 | `h_amb_nb` | `h_amb` - `h_amb_rel`: the new neighbor couples inside `h_amb` (can be negative in a cell) | people at risk |

   Every count, in every group, counts each person once, in their own age
   group, aged 18-44: each partner in `h_amb`, each spouse in `m_amb`'s
   numerator and denominator, each cohabitor in the stock. `h_amb` shares
   `hm_new`'s denominator, so `h_amb_nb` adds to it directly.

   If `h_amb`'s elasticity is close to `m_amb`'s, `h_amb` moves with rent the
   way local relocation of existing couples does; above it, the extra points
   to couples forming among neighbors. `h_amb = h_amb_rel + h_amb_nb` in every
   cell and the three share cells, weights and regressors, so their slopes add
   up exactly. `h_amb_rel`'s slope carries `m_amb`'s and that of the stock of
   existing cohabitors relative to people at risk. Cohabiting couples rent
   more than married couples of the same age, and renters move more, so
   `h_amb_rel` may understate their relocations (and `h_amb_nb` overstate the
   new neighbor couples). Section 4 lines up `h_amb` and `m_amb` coefficient
   by coefficient (el, its SE, the gap) with the split of `h_amb`'s slope and
   the share of `h_amb` estimated to be new neighbor couples.

   MARRINYR is asked from ACS 2008, so all four run on the cells with all four
   outcomes (2008 on, less rung-5 singletons): `h_amb` loses 2007 so that it
   compares with `m_amb` on the same cells. MARRINYR comes from every person
   extract or, failing that, from `msupp` (as in `new_cohab_marriage.do`).
   Without it only `h_amb` runs.

   **Both moved from within the unit, every origin** (`bw15`-`bw45`, rung 5
   with `rentform`'s rent regressors, weights people at risk). `hm_both`
   leaves out couples who both moved from the same MIGPUMA, and in a unit with
   fewer than two placed MIGPUMAs every couple who both moved from within it
   did, so there `hm_both` is 0 by construction. Two ways around it:

   | id | outcome | cells |
   |---|---|---|
   | bw15 | `hm_both` | the ambiguous movers' cells (2008 on): `sm35` on them, the reference |
   | bw25 | `hb_nb` = `hm_both` + `h_amb_nb` | the same |
   | bw35 | `hb_amb` = `hm_both` + `h_amb` | the same |
   | bw45 | `hm_both` | the same, in units with two or more MIGPUMAs placed in them in each vintage (`mig2`), less rung-5 singletons |

   `hb_nb` counts new couples who both moved from within the unit, from
   different MIGPUMAs or (estimated) from the same one; `hb_amb` counts every
   same-MIGPUMA cohabiting couple as new, the upper bound on that count. On the
   same cells, b(`hb_nb`) = b(`hm_both`) + b(`h_amb_nb`) and b(`hb_amb`) =
   b(`hb_nb`) + b(`h_amb_rel`), so `hb_amb` bounds the level from above but not
   the slope. With `rentform = levels` each id also saves the sum of its three
   rent coefficients (`lincom`, coef `rent_sum`): the slope on rent 1 log point
   higher in t, t-1 and t-2 alike. `bw45` against `bw15` shows what the units
   where `hm_both` is 0 by construction did to its slope. The number of
   MIGPUMAs placed in each unit, by vintage, is `n_migpl` in `nc_smcells`
   (`nmig_lo` and `mig2` in `ncd_cells`); section 4 checks that no cell has
   `hm_both` > 0 where the unit has fewer than two that vintage.

   **The 2012 MIGPUMA redraw** (`smg<o><v>` and `smgr<o><v>`, `rentform`'s
   rent regressors, weights people at risk). The same-metro outcomes depend
   on MIGPUMA geography, which changed in 2012. How many local couples they
   catch depends on how many MIGPUMAs are placed in the unit (`nmig_v`, the
   count `bw45` uses: `hm_both` needs partners from two different ones) and on
   how much of the unit those MIGPUMAs cover (`plshare_v`: a mover counts as
   local only if their origin is placed). Both are fixed within a unit and
   vintage and change at 2012, so each acts as a scale factor on the outcome.
   In PPML a scale factor is additive in logs, so `lncnt` = ln(`nmig_v`) and
   `lnpsh` = ln(`plshare_v`) can stand in for unit x age x vintage effects. In
   the linear rows they only shift intercepts, so there they are a rough
   check.

   `plshare_v` (`migpl_sh` in `nc_smcells`) comes from the people the
   placement itself uses: of those who moved within their own MIGPUMA
   (MIGRATE1D 23) and live in the unit, pooled over the vintage's years, the
   weighted share whose MIGPUMA is placed in the unit. They are the only
   people whose current MIGPUMA the extracts give (the extracts hold
   CPUMA0010, not the PUMA), and they are movers, like the origins being
   placed. `migshare` is one threshold for every MIGPUMA, not a value by unit
   and vintage, so it can't stand in. `nc_smcells` is rebuilt once to add
   `migpl_sh`; its other counts don't change.

   | variant | estimator | fixed effects | controls |
   |---|---|---|---|
   | l0 | linear (reghdfe) | unit x age + division x year x age (rung 5) | none |
   | l1 | linear | the same | `lncnt`, `lnpsh` |
   | p1 | PPML (ppmlhdfe) | the same | none |
   | p2 | PPML | the same | `lncnt`, `lnpsh` |
   | p3 | PPML | unit x age x vintage + division x year x age | none |

   Outcomes o: 1 `hm_new`, 2 `hm_one`, 3 `hm_both`, 4 `hb_amb`. Reference rows
   `smgr<o>p1` and `smgr<o>p3`, no controls: 1 `h_new`, 2 `h_one`, 3 `h_both`.
   `hb_nb` and `h_amb_nb` are left out: they can be negative, and PPML needs
   y >= 0. Cells: those in unit-vintages with two or more placed MIGPUMAs
   (`s2`: both logs exist and `hm_both` isn't 0 by construction), within the
   cells of the existing linear row for the same outcome (`sm15` and `sm25`
   for `hm_new` and `hm_one`, `bw15` and `bw35` for `hm_both` and `hb_amb`,
   `main15`-`main35` for the reference rows), less rung-5 singletons. If
   every unit with two or more placed MIGPUMAs in one vintage has two or more
   in the other, `s2` is `mig2` on these cells and `smg3l0` is `bw45`; section
   4 checks it and prints the largest difference.

   PPML (`_fpp`) runs `ppmlhdfe` on the count y x atrisk / 1,000 with
   exposure atrisk, the same estimates as PPML on y weighted by atrisk. Its
   coefficients are elasticities, saved with ymean = 1 so that `el` = b; the
   outcome's own mean is in the table footer. Its N is the cells it kept
   (after dropping groups whose outcome is 0 throughout and separated cells).
   p-values use the normal when `ppmlhdfe` sets no `e(df_r)`, in `_fpp` and
   `_lcsum`. With `rentform = levels` each id also saves the sum of its rent
   coefficients. `ppmlhdfe` is optional: without it only l0 and l1 run.
   Section 3 prints how many units' `nmig_v` changed between vintages (with
   their share of people at risk), how many units' `plshare_v` moved by more
   than 0.05, and the distribution of the change in `lncnt` and `lnpsh`.

   Reading: P2 close to P3, the two controls do what the vintage effects do;
   P2 close to P1, the redraw doesn't matter for that outcome. `lncnt` should
   be positive for `hm_both`, and `lnpsh` positive for every `hm_` outcome; a
   sign the other way means the controls pick up something else. L1 against
   L0 is only a rough linear version: in levels the controls shift
   intercepts rather than rescale.

9. **Robustness checks are in `new_cohab_desc_checks.do`**, run after
   `new_cohab_desc.do`: coverage of the rent measures, rent growth over each
   length in its `fdk`, timing of rent (rent in t, in t-1, both, and leads),
   specification checks (prices, national effects, vintage effects,
   unweighted, metros only, large units only), the 2012 geography check,
   noise in idx2, results by age group and local demand controls.

**Dropped:** the index checks (I rows), the demand-proxy rows (PD), the
tenure ladder (section B) and the checks against earlier files.
