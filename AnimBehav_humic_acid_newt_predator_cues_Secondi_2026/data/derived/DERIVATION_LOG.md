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

## Stage 4 (2026-12-03, plan v1.6, step S3)

`sequences.csv`, `design_M3.csv`, `design_columns.csv` and `folds.csv` are unchanged (compared
byte for byte after the script was extended).

| file | written by | from | content |
|---|---|---|---|
| `stan_data/<program>_<structure>.json` | `R/01_prepare_data.R` | `sequences.csv`, `folds.csv`, the design of the 132 cells | the data of one Stan program under one mean structure: 10 files (`normal_spline_ar1_M3`; `twopart_lognormal_spline_ar1_M0` to `_M3`; `hmm2_spline_transitions_M0` to `_M3` and `_M3_gcommon`) |
| `stan_data/twopart_lognormal_spline_ar1_M3_s11.json` | `R/01_prepare_data.R` (2026-12-23) | the file of C under M3 | the same data with one sequence untracked: newt s11, slot 5 (distance 0 in the public dataset, no distance in the second file of the authors). For the check of plan section 7 (v1.10), read by `R/07_check_row_s11.R`; the 10 files above are unchanged |
| `stan_newts.csv` | `R/01_prepare_data.R` | `folds.csv` | the 53 newts in the order of the Stan data (alphabetical): `newt`, `colour`, `fish`, `fold`, `cell` |

Keys of a JSON file: `J` = 53 newts; `T` = 22 slots; `cell` of each newt (1 clear no fish,
2 clear fish, 3 medium no fish, 4 medium fish, 5 dark no fish, 6 dark fish); `tracked` (53 × 22,
1 if the sequence has a distance); `distance` (53 × 22, cm as supplied, −1 where untracked: the
programs never read those entries); `fold` of each newt; `K`, `X` (132 × K: the design of the
cells, row = (cell − 1) × 22 + slot, the columns of the mean structure), `knot_design` (K × K:
it turns the coefficients into the values of each broken line at t = 0, 8, 13, 21, on which the
priors are set; plan v1.6) and `term` (kind of each value: 1 of the curve of a colour, 2 of a
cue term). Program C adds `Z` (132 × 5: intercept, medium, dark, cue, t / 10)
and the 21 Gauss-Hermite nodes and weights of stage 3 (`n_nodes`, `node`, `weight`). Program D
adds the nodes and the design of ln g for the six cells (`K_g`, `X_g`, `g_term`: one g per colour
under M0, colour plus cue under M1, one per cell under M2 and M3, one in all in `_gcommon`).
The switches `holdout_fold` = 0, `prior_only` = 0, `prior_scale` = 1 are written at these
defaults; `run_model.sh` sets them in a copy on the archive disk, never in these files.
No value of the authors is changed; 1,128 tracked sequences and 72 zeros are counted again
before writing.

## Stage 2, second file (2026-12-20)

`sequences_second_file.csv` (local, gitignored; written by `R/01_prepare_data.R` only when the
file is present): the 1,166 sequences of
`data/raw/authors/2026-12-17_VideotrackingData-reprise-time_moving.xlsx`, the second file the
authors' script reads, received by email (`data/raw/authors/RECEIVED_LOG.md`). Columns `newt`,
`site`, `arena`, `colour`, `fish`, `slot`, `hour`, `distance`, `feeder`, `moving`, named as in
`sequences.csv`; values untouched, no row dropped. One label is respelled: the arenas are
"Arena1" in this file and "Arena 1" in the public dataset, and the public spelling is kept. The
script stops if newts, sites, arenas, treatments and slots are not those of `sequences.csv`, row
by row, or if the counts are not 39 missing for each of the three responses and 71 zeros for
distance and for time moving. `sequences.csv` and every other file of this folder are unchanged
by the new block (compared byte for byte on a scratch run, 2026-12-20). Used by block U of
`R/04_reproduce_authors.R`.
