# cps_motive_marriage.do: do cost-motivated new couples marry at the same rate?

`cps_motive_marriage.do` is a couple-level check in the CPS ASEC on the ACS
files. `new_cohab_desc.do` finds more new cohabitations in a unit's high-rent
years. `new_cohab_marriage.do` asks whether those extra couples marry, but the
ACS can't settle it:

1. **The ACS doesn't follow couples.** A year later, new couples can't be told
   apart from established couples who relocated together.
2. **Rent reaches marriage through other channels.** Same-year newlyweds rise
   with rent, and the N4 placebo (newlyweds in c-1) moves as much as the c+1
   follow-up. Comparing high- and low-rent cells mixes the extra couples'
   marriage rate with rent's direct effect on everyone.

The CPS ASEC gets around both problems:

- **It asks every mover the main reason for moving** (WHYMOVE). One answer is
  "wanted cheaper housing". From 2020 there is also "relationship with
  unmarried partner".
- **It interviews households again a year later.** Households in
  months-in-sample (MISH) 1-4 in March are interviewed again the next March
  (MISH 5-8), and IPUMS's CPSIDV links the same people.

Each new cohabiting couple is classified at baseline: is it new, and why did
its mover move? It is then followed a year later. Cost-motivated and other new
couples are compared within the same state and year, so rent's direct effect
applies to both groups. **Every estimate is descriptive:** β is a gap between
two kinds of couples, not an effect of rent.

## Data

The file reads one IPUMS CPS extract (`extract`, in `root`), in Stata format
with value labels. It needs ASEC samples 2008-2026, because each baseline year
needs the next year's ASEC. The required variables are listed in the header,
and the file stops and names any that are missing. Section 7 can also read
`new_cohab_desc.do`'s `ncd_exposures<tag>.dta` (`rentfile`).

- **Main baselines:** 2008-2018 (`firstbase`-`lastbase`), with follow-ups
  through 2019, as in the ACS files.
- **2020+ check:** baselines 2022-2025 (`extbase`), with follow-ups 2023-2026.
- **2014:** the ASEC has two subsamples (HFLAG 1 is the 3/8 file with the
  redesigned income questions, HFLAG 0 is the 5/8 file). Each is weighted to
  the whole population, so used together they count it twice. By default
  (`hflag14 = both`) the file keeps both and halves ASECWT in 2014. The
  3/8 file's SERIALs are offset if they collide with the 5/8 file's. Setting
  `hflag14` to 0 or 1 keeps one subsample instead.
- **Oversample records** (ASECOVERP = 1) have no linking key. They count at
  baseline but are never eligible for the follow-up.

## Definitions

**Couple:** two people in a household who name each other as unmarried
partner (reciprocal PECOHAB), neither married with spouse present. IPUMS
describes PECOHAB as the partner's line number. With `pcpoint = auto`, the
file tries it both as LINENO and as PERNUM and keeps whichever reading gives
more reciprocal links. Section 1 prints PECOHAB's and SPLOC's reciprocity by
year; both should be above 0.99. The main sample needs both partners aged
`ages` (18-44); row R2 needs only one.

**Type,** from each partner's MIGRATE1, MIGSTA1 and MIGCOUNTY1. A mover is
anyone not in the same house a year ago (MIGRATE1 2-6). The codes are checked
against the value labels.

| type | meaning |
|---|---|
| 1 `one_in` | exactly one partner moved |
| 2 `both_diff` | both moved from different places: a different state a year ago; or the same state, with both counties known and different; or MIGRATE1 categories that can't share a county (within the county, another county in the state, another state, abroad: any two different ones) |
| 3 `both_same` | both moved, but not shown to come from different places. These may be existing couples relocating or new neighbor couples. They are counted but left out of the sample |
| 0 | neither moved: not a new couple |

New couples are types 1 and 2, as `p_new` in the ACS files. The CPS
identifies counties where the ACS has MIGPUMAs, so a few more couples count
as `both_diff` here.

**Motive** comes from WHYMOVE, grouped by **value-label text**, not codes.
Section 2 prints the label-to-group mapping. For `one_in` couples it is the
mover's reason; when both moved, it is the higher-priority reason of the two:

| motive | labels |
|---|---|
| 1 cost | "cheaper housing" |
| 2 evict | "foreclosure", "eviction" (`cost_broad` = 1 or 2) |
| 3 partner | "unmarried partner" (2020 on) |
| 4 family | "marital status", "own household", any other "family" reason |
| 5 other | everything else |

`alloc` = 1 if QWHYMOVE flags an allocated reason for a mover whose reason was
used. Two cautions:

- **Census recodes some write-ins.** From 2016-2019 on, some "other" write-ins
  are recoded into listed reasons; for example, a write-in about cheaper
  housing can become "wanted cheaper housing". Group sizes therefore shift
  across years, and every row has year effects.
- **People who moved with the householder get the householder's reason**
  (Census documentation). Row M7 (`one_in` only) uses the mover's own reason
  most cleanly.

**Couple covariates (X):**

- mean age and its square, and the age gap
- highest and lowest education of the two partners
- asinh of the couple's wage earnings
- number of partners employed and number ever married
- whether any partner is Hispanic, Black, Asian or of another race
- children: whether there are any, and the youngest and eldest child's ages
- whether they own the home
- same-sex couple
- `both_diff`

**Area:** STATEFIP; METFIPS (0 if not identified); census division. Row M4's
metro is METFIPS where it is identified, else the state remainder.

**Weight:** the mean of the two partners' ASECWT, used as a pweight. Row R1
is unweighted.

**Follow-up.** A couple is eligible if both partners have CPSIDV > 0 and MISH
1-4 at baseline, and ASEC t+1 is in the extract. Each partner is looked up by
CPSIDV in ASEC t+1, among MISH 5-8. A match counts only if the sex is the same
and the age is 0-2 years higher; match and validation rates are printed by
year. The outcomes are mutually exclusive:

| outcome | meaning |
|---|---|
| `married` | both found, married to each other (SPLOC links them, both MARST 1) |
| `cohab` | both found and still partners (PECOHAB, or a SPLOC link with neither married spouse present) |
| `split` | at least one found, not living together as partners or spouses (includes a partner who left) |
| `lost` | neither found |

`found` = at least one partner found. The main outcome is `married` among
found couples. `marother` flags a partner married to someone else.

## Rows

All rows are linear probability models (reghdfe), with SEs clustered by state.
Each reports β, its SE, N, the number of cost couples, the mean of the outcome
among the other couples, and mde = 2.8 × SE (the smallest gap detected 80% of
the time at 5%).

| id | outcome, sample | fixed effects, controls |
|---|---|---|
| M1 | married, found new couples | state + year; no controls |
| M2 | the same | state + year; X |
| M3 | the same | state × year; X. Nets out anything common to a state-year, rent's direct effect included. Prints how many state-years have both groups |
| M4 | the same | metro + division × year; X |
| M5 | M2 with `cost_broad` | |
| M6 | M2 without allocated reasons | |
| M7 | M2, `one_in` only | |
| R1 | M2 unweighted | |
| R2 | M2 with at least one partner in `ages` | |
| O1, O2 | cohab, split; found couples | as M2 |
| O3 | lost; eligible couples (does attrition differ by motive?) | as M2 |
| E1 | married; found cost vs partner couples, `extbase` | state + year; X |
| L1, L2 | cost on rent; all new couples (not only eligible ones) | unit (or state) + division × year; L2 with X |
| D1 | M2 + cost × (rent − its mean) | as M2 |

With `rentfile`, M1, M2 and M4-M7 also hold log rent in t fixed.

## Rent (section 2c and section 7; optional)

`new_cohab_desc.do`'s units are 2013 MSAs (MET2013 codes, which are CBSA
codes) or state remainders (90000 + STATEICP); see `new_cohab_desc_build.do`,
section 0b. A couple's unit is its METFIPS if that code is one of
`rentfile`'s units, else its state's remainder.

METFIPS follows the delineation of its year, and the CPS used the 2003
delineation before adopting the 2013 one. So a few metros whose codes changed
fall to the remainder; the share matched is printed by year.

Rent is `rentvar` (`lnR_all_l0`, log rent in year t) for the couple's unit.
Where the unit has none, or with `rentlevel = state`, the file uses a state
× year rent instead: the ASECWT-weighted mean of the units' rent over people
aged `ages` in the state. If fewer than half the main years' new couples match
a unit with rent, the whole run switches to state rent and says so.

**How to read section 7:**

- **L1-L2:** π > 0 means cost-motivated couples are a larger share of new
  couples in high-rent years. That ties this test to the ACS association.
- **D1:** an interaction that is small relative to β suggests rent's direct
  effect is about the same for both groups.

## Reading the results

- **M2-M4 β near 0, with a small mde:** cost-motivated couples marry about as
  often as other new couples. The extra couples of high-rent years need not
  add fewer marriages.
- **β < 0:** they marry less often.
- **An mde close to the other couples' mean:** the data can't tell.
- **β moving from M2 to M3:** cost couples sit in state-years with different
  marriage rates.
- **O3 ≠ 0:** attrition differs by motive, so the married gap among found
  couples partly reflects who is lost.
- **Section 4's go/no-go:** it compares the linked cost couples in the main
  sample with `minlinked` (250) and warns if the main test is underpowered.
- **Section 4's sanity check:** weighted new cohabitants per 1,000 people
  aged 18-44, against the ACS's p_new (about 12.6 for 2008-2019).

## Outputs (in `outdir`)

| file | contents |
|---|---|
| `cps_motive_marriage.log` | the run's log |
| `cps_motive_couples.dta` | one row per baseline couple, with every variable used and the sample flags `s_main`, `s_elig`, `s_found`, `s_ext` |
| `cps_motive_feas.dta` | the feasibility table |
| `cps_motive_results.dta` / `.csv` | one row per reported coefficient |
| `cps_motive_tables.tex` | booktabs + threeparttable: (1) feasibility, (2) main β table, (3) other outcomes and the 2020+ check, (4) the rent link and the direct-effect check |
