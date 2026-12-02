# Derivation log — Secondi et al. 2026 (P003)

| file | written by | from | content |
|---|---|---|---|
| `sequences.csv` | `R/01_prepare_data.R` | `data/raw/authors/2026-11-25_zenodo_18200380_dataset.xlsx` (Zenodo 10.5281/zenodo.18200379, CC BY 4.0, Secondi, Blanchet, Xu, Arzel; unchanged) | 1,166 rows, one per newt and time slot (53 × 22) |
| `design_M3.csv` | `R/01_prepare_data.R` | `sequences.csv` columns `colour`, `fish`, `slot` | 1,166 rows: `newt`, `slot`, `t` = slot − 1 (hours of the run), and the 24 columns of the design matrix of mean structure M3 (plan §3) |
| `design_columns.csv` | `R/01_prepare_data.R` | — | 24 rows: for each design column its block (`alpha_<colour>`, `gamma`, `delta_<colour>`), element (0–3), meaning, and whether M0, M1, M2, M3 use it (12, 16, 18, 24 columns) |
| `folds.csv` | `R/01_prepare_data.R` | the 53 newts of `sequences.csv` | `newt`, `colour`, `fish`, `fold` (1–10); seed 20261129 |

Columns of `sequences.csv`: `newt`, `site`, `arena`, `test_date`, `colour` (clear, medium, dark),
`fish` (fish, no fish), `slot` (1–22), `hour` (the paper's name of the slot: `1500` is
15:30–16:00), `distance`, `feeder`, `moving` (the authors' `D.tot`, `DF.mean`, `Mov.cum`, values
untouched), `tracked` (distance not missing), `zero_distance` (distance equal to 0), and two
copies of time moving made for the reproduction:

| column | rule | missing |
|---|---|---|
| `moving` | as supplied | 110 |
| `moving_zeros_restored` | 0 where the newt was tracked and travelled 0 (72 sequences); otherwise as supplied | 38 |
| `moving_all_missing_0` | 0 wherever `moving` is missing (the 72 above and the 38 untracked sequences) | 0 |

No row is dropped, no value of the authors is changed, nothing is simulated or digitised. The
script stops if the counts above (38, 36, 110 missing; 72 zeros) are not found. The two copies
exist because the authors' script reads a second data file, "NAs converted to 0", that is not
supplied; `notes/05_reproduction_log.md` says which copy reproduces what.

## Stage 3 (2026-11-30, plan v1.3, step S1)

`sequences.csv` is unchanged (sha256 `e9b08654…7c4c` before and after the script was extended).

Design: basis b(t) = (1, t, (t − 8)+, (t − 13)+), knots at lights off and lights on. A design
column is the basis term times an indicator: `alpha_<colour>_k` for the colour, `gamma_k` for
the cue (perch water), `delta_medium_k` and `delta_dark_k` for the cue in that colour. M0–M2 are
subsets of the columns of M3, listed in `design_columns.csv`. The rows of the 38 untracked
sequences are kept (the hidden Markov model of stage 4 runs through them).

Folds: newts shuffled within their cell, cells laid end to end (clear, medium, dark; no fish,
fish), folds dealt in turn in a random order. Folds of 5 or 6 newts with at most one newt of a
cell each; a fold cannot hold all six cells every time, the cells having 8 or 9 newts (plan §7).
The script stops if a fold breaks either rule.
