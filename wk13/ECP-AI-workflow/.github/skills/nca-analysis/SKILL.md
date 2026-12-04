---
name: nca-analysis
description: PKNCA NCA - AUCinf, Cmax, Tmax, half-life, fit acceptance criteria, per-ID fit figure. Use for NCA/PK parameter requests.
---

# NCA analysis with PKNCA

Follow the project conventions: R scripts in `scripts/`, deliverables in `deliv/`, packages only via
`rig proj add` + `rig proj sync`, scripts run from the project root. Every new R script gets the
metadata header (see the `r-script-metadata` skill).

## Programs (separate files)

1. `scripts/nca-data-wrangle.R` - data wrangling only.
   - Read `data/*.csv`; concentrations are `EVID == 0` (`ID, TIME, DV`), doses are dose records
     (`EVID == 101`: `ID, TIME, AMT`).
   - Validate: no missing DV, one dose per ID, dose at time 0, same IDs in both sets (`stopifnot`).
   - Write `data/derived/nca-conc.csv` and `data/derived/nca-dose.csv`.
2. `scripts/nca-analysis.R` - NCA only; reads the derived files.
3. `scripts/g-nca-lambdaz-fit.R` - figure of the terminal regression per ID.

## NCA settings

- `PKNCAconc(conc, DV ~ TIME | ID)`, `PKNCAdose(dose, AMT ~ TIME | ID, route = ...)`.
- Confirm the route (extravascular vs intravenous) from the data/user; the study data had no route column,
  and profiles peaking at ~1-3.5 h were treated as extravascular. Units are not in the data - do not invent them.
- Interval `start = 0, end = Inf` requesting: `cmax, tmax, half.life, aucinf.obs, adj.r.squared,
  span.ratio, aucpext.obs, lambda.z, lambda.z.time.first, lambda.z.n.points, clast.obs`.
- `pk.nca()` then `as.data.frame(res)` -> pivot wide (`PPTESTCD`, `PPORRES`).

## Acceptance criteria (terminal-phase fit)

Defined as variables at the top of the script (change there only):

| Criterion | Rule |
|---|---|
| `min_adj_r2` | adj R2 > 0.9 |
| `min_span_ratio` | span ratio >= 2 |
| `max_aucpext` | AUC extrapolated < 20 % |

- Per ID, add `PASS_ADJ_R2`, `PASS_SPAN`, `PASS_EXTRAP` and `ACCEPTED` (all three; NA counts as fail).
- Keep all values in the individual table; do not delete failing results.
- For rejected IDs set `res$result$exclude` for lambda_z-dependent parameters (`half.life, aucinf.obs,
  adj.r.squared, span.ratio, aucpext.obs`) so `summary(res)` uses accepted IDs only. Cmax/Tmax stay for all IDs.

## Outputs

- `deliv/tables/nca-individual.csv` - per-ID AUCINF, CMAX, TMAX, HALFLIFE, fit metrics, pass flags, ACCEPTED.
- `deliv/tables/nca-summary.csv` - `summary(res)` (geo-mean/CV for cmax and aucinf, median/range for tmax).
- `data/derived/nca-lambdaz-fit.csv` - ID, lambda.z, lambda.z.time.first, lambda.z.n.points, ADJ_R2, ACCEPTED.
- `deliv/figures/nca-lambdaz-fit.pdf` - one facet per ID, log-scale concentration; terminal points
  (`TIME >= lambda.z.time.first`) highlighted, `lm(log(DV) ~ TIME)` line, strip showing adj R2 and
  accepted/rejected. Saved with `mrggsave` (set `options(mrg.script = ...)` and
  `options(mrggsave.path.type = "none")`, since there is no RStudio project root).

## Reporting

Report summary values (and which IDs were rejected and why) in the reply, and mention how excluding
rejected IDs changed the summaries. Verify by running the scripts and checking the rendered figure.
