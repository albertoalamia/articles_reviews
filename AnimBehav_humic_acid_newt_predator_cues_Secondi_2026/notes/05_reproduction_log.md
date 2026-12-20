# Reproduction log — stage 2 (Secondi et al. 2026, P003)

**Status of the numbers.** Every number below is in the tables of `output/tables/`
(`reproduction_*.csv`, `checks_*.csv`) written by Alberto's run of the three scripts on
2026-11-28 (R 4.4.3, glmmTMB 1.1.10, emmeans 1.10.7, DHARMa 0.4.7, nix shell). The log was
drafted from a scratch run by Claude on the same day; the twelve tables and `sequences.csv` of
Alberto's run are identical to it byte for byte, so no number changed.

## What was run

| script | does | writes |
|---|---|---|
| `R/01_prepare_data.R` | tidy file of the 1,166 sequences, three copies of time moving | `data/derived/sequences.csv` |
| `R/04_reproduce_authors.R` | the authors' models, formulas as in their script, on each copy; comparison with Table 1, the Results, Tables S2–S3, R² | `output/tables/reproduction_*.csv` |
| `R/05_authors_model_checks.R` | residual shape, residual autocorrelation, AR(1), AIC/BIC and prediction of left-out newts for the authors' model and its two reduced versions; block Q, two activity states | `output/tables/checks_*.csv`, three figures |

Models, as in the supplementary script: `glmmTMB`, fixed part `ColorT*FishT*Trial` (slot as a
22-level factor), random intercepts `(1|Arena)+(1|SiteID/NewtID)`; normal errors on
log10(distance + 1); `ordbeta` on time moving / 1800; normal errors on distance to the feeder.
Likelihood ratio tests between nested maximum-likelihood fits. Contrasts with
`emmeans(..., ~ FishT | ColorT | Trial)` and `~ ColorT | FishT | Trial`, method `"tukey"`.

Departures from the script, all forced: the script does not run as supplied (it reads an
unsupplied file, calls `hist(b$DF.mean)`, `summary(m)`, `dredge(m_TD)` on objects that do not
exist or are the wrong model); it was not executed, its model and contrast calls were copied.
`MuMIn` and `performance` are not in the pinned environment: R² is computed by hand for the
normal model and not recomputed for the ordered beta model. The public (Zenodo) copy of the data
is used; stage 1 showed it identical to the supplement's copy in the three analysed columns.

## What reproduces

| item | printed | refit | data copy | verdict |
|---|---|---|---|---|
| Distance, three-way term, Results text | 75.113, 42 df, P = 0.001 | 75.113, 42 df, P = 0.0013 | as supplied (1,128 rows) | reproduced |
| Distance, three-way term, Table 1 | 75.209 | 75.113 | as supplied | 0.096 lower; same P to three decimals |
| Table S2, 198 distance contrasts | — | largest difference: estimate 0.005, SE 0.004, P 0.001; 198 of 198 on the same side of 0.05 | as supplied | reproduced |
| Distance, fish against no fish, slots below 0.05 | clear 1900, 2100, 2300; medium 1700, 2200; dark 1500–2000 | the same 11 slots | as supplied | reproduced |
| Distance, colour pairs, slots below 0.05 | 5 with fish, 4 without (Results) | the same slots and pairs | as supplied | reproduced |
| R² of the distance model | 0.200, 0.403 | 0.201, 0.402 | as supplied | reproduced |
| Time moving, three-way term, Table 1 | 62.697, 42 df, P = 0.021 | 55.942, P = 0.073 | as supplied (1,056 rows) | **not reproduced** |
| | | 62.593, P = 0.021 | 72 zeros restored (1,128 rows) | 0.104 lower; same P |
| | | 67.852, P = 0.007 | all 110 missing set to 0 (1,166 rows) | not reproduced |
| Time moving, fish against no fish, slots below 0.05 | clear 2000; medium 2300; dark 1600, 1700, 1800, 1900, 2100 | the same 7 slots | 72 zeros restored | reproduced |
| | | clear 1200; medium 2300, 0900; dark 1800–2200, 0200 | as supplied | not reproduced |
| | | clear 6 slots; medium 2300; dark 6 slots | all 110 set to 0 | not reproduced |
| Time moving, colour pairs with fish | 7 in the Results | 7; 6 the same; at 0600 the refit has clear against medium where the Results have dark against medium | 72 zeros restored | reproduced but one |
| Time moving, colour pairs without fish | one, dark against medium, slot not given | one: medium against dark at 0300 | 72 zeros restored | compatible |
| Table S3 (captioned time spent moving) | — | correlation of the 66 fish against no fish estimates with any time-moving refit 0.47 to 0.64; with the distance refit 0.999 | any | not a table of time-moving contrasts |
| Distance to the feeder, seven tests of Table 1 | — | statistics differ by up to 2.73 (Colour:Trial, 54.85 against 57.58) on the 1,130 supplied rows, by up to 1.43 on the 1,128 rows that also have a distance; all P on the same side of 0.05 | as supplied | conclusions reproduced, statistics not exact |

## Reading

1. **The distance analysis reproduces from the public dataset**: the statistic of the Results
   text to the third decimal, Table S2 to rounding, every reported slot. The statistic printed in
   Table 1 (75.209) is not the one of the text and is not obtained from any copy tried.
2. **The time-moving analysis does not reproduce from the public dataset as deposited.** On the
   deposited file the three-way term has P = 0.073 and the slots below 0.05 are other slots. Table 1
   and the seven fish against no fish slots of the Results are obtained when the 72 sequences with
   zero distance, deposited as missing, are given a time moving of 0 and the 38 untracked sequences
   stay missing. That is, by inference, the content of the unsupplied file
   `VideotrackingData-reprise-time_moving.xlsx`. Tag: `inferred` (the file itself has not been
   seen); the mismatch with the deposited data is `confirmed`.
3. Both Table 1 statistics that could be matched are about 0.1 above the refit (75.209 against
   75.113; 62.697 against 62.593). Cause unknown (another software version, or a file that
   differs slightly from the deposited one). The P values agree to the third decimal.
4. Table S3 is confirmed as a near-copy of the distance contrasts. The time-moving contrasts that
   the supplement lacks are in `output/tables/reproduction_K_time_moving_contrasts_zeros_restored.csv`
   (logit scale; our computation on the CC BY data).
5. The arena variance of the distance model is estimated at zero; glmmTMB reports a
   non-positive-definite Hessian for two of the feeder models for the same reason (a variance at
   its boundary). Likelihoods are taken from the optimiser.

## Checks on the authors' models (point (a) of the STATUS of 2026-11-27, night)

| check | result |
|---|---|
| Distance, shape | 72 of 1,128 responses are exactly 0, a point mass outside the normal model (figure `authors_distance_residuals.png`); residual skewness −0.25; 3.0 % of residuals below −2 SD, 1.5 % above +2 SD. The DHARMa uniformity test the script calls does not flag it (D = 0.030, P = 0.26) |
| Time moving (zeros restored), shape | DHARMa uniformity D = 0.046, P = 0.017; dispersion ratio 1.06 |
| Residual autocorrelation within newt, distance | lag 1 h 0.39 (positive in 46 of 53 newts), lag 2 0.14, lag 3 0.05, lag 6 −0.17 |
| Residual autocorrelation within newt, time moving | lag 1 h 0.26 (positive in 37 of 53 newts), lag 2 0.08 |
| AR(1) within newt added to the distance model | likelihood ratio 215.9 on 2 df; AIC 2,718.0 against 2,929.9; lag-1 correlation 0.51; residual SD 0.26 against 0.75 |
| Three-way test with the AR(1) term | 63.26 on 42 df, P = 0.019 (75.11, P = 0.0013 without it) |

| response | model | parameters | AIC | BIC | RMSE, left-out newts | mean log density, left-out newts |
|---|---|---|---|---|---|---|
| distance, log10(x + 1) | three-way (authors) | 136 | 2,929.9 | 3,613.8 | 0.961 | −1.404 |
| | two-way interactions only | 94 | 2,921.0 | 3,393.7 | 0.954 | −1.387 |
| | additive | 29 | 2,864.9 | 3,010.8 | 0.925 | −1.347 |
| time moving, zeros restored | three-way (authors) | 138 | −1,036.5 | −342.6 | 0.315 | — |
| | two-way interactions only | 96 | −1,057.9 | −575.2 | 0.314 | — |
| | additive | 31 | −1,127.4 | −971.5 | 0.309 | — |

Distance: each of the 53 newts left out in turn. Time moving: 10 folds of newts (seed
20261128). A left-out newt is predicted from the fixed part and the fitted site and arena
intercepts; the log density adds the newt variance to the residual variance and treats the
sequences of a newt as independent.

Reading. The authors' model is the worst of the three on every index, for both responses: the
term the paper's conclusion rests on is "significant" by its likelihood ratio test (75.1 on 42
df) and does not pay for its 42 parameters by AIC (a term of 42 df needs more than 84), by BIC,
or in predicting newts it has not seen. The additive model, with no cue by colour term at all,
predicts best. This does not say there is no cue by colour effect: the three candidates are the
authors' nested models, in which that effect enters through 0, 2 or 44 parameters.
A model that spends few parameters on it is the business of stage 3. The serial correlation is
large, and with it in the model the three-way P moves from 0.001 to 0.019.

## Block Q: two activity states? (added 2026-11-28 after Alberto read the residual figure)

**Status of these numbers:** all from `output/tables/checks_Q_*.csv` (seven tables) written by
Alberto's reruns of `R/05_authors_model_checks.R` on 2026-11-28, identical to the scratch runs
by Claude from which this section was drafted.

Alberto's observations on `authors_distance_residuals.png`: the response is bimodal, the
residuals against the fitted values fill a square, the Q-Q plot does not look bad. Block Q
describes the response on either side of log10 = 2 (100 distance units), the reference line the
authors' figure code draws; the cut is not searched in the data.

| quantity | value |
|---|---|
| sequences at 0, low (below the cut), active (at or above) | 72, 485, 571 of 1,128 |
| low sequences: mean, SD (log10) | 1.47, 0.40 |
| active sequences: mean, SD | 2.86, 0.48 |
| all sequences: SD | 0.96 |
| active with the cut at 2.3, at 2.5 | 467, 409 |
| active in the next hour, when active now / not active now (within newt, raw) | 69 % (545 pairs) / 27 % (515 pairs) |

| fitted value | rows | residual SD (model: 0.75) | share active |
|---|---|---|---|
| below 1.5 | 173 | 0.81 | 11 % |
| 1.5 to 2 | 325 | 0.80 | 32 % |
| 2 to 2.5 | 370 | 0.75 | 56 % |
| 2.5 to 3 | 184 | 0.56 | 89 % |
| 3 and above | 76 | 0.44 | 97 % |

| share of active sequences in the cell | cells (of 132) | mean SD within cell |
|---|---|---|
| 0 to 0.2 | 9 | 0.73 |
| 0.2 to 0.4 | 36 | 0.86 |
| 0.4 to 0.6 | 45 | 0.92 |
| 0.6 to 0.8 | 32 | 0.97 |
| 0.8 to 1 | 10 | 0.56 |

| slots 1–6 | % active, fish | % active, no fish | median distance when active, fish | no fish | % at 0, fish | no fish |
|---|---|---|---|---|---|---|
| clear | 64 | 76 | 1,041 | 817 | 11 | 0 |
| medium | 64 | 78 | 1,259 | 1,306 | 13 | 4 |
| dark | 25 | 74 | 312 | 1,992 | 27 | 13 |

Reading. (1) The residual SD is not one number: it falls from 0.81 to 0.44 as the fitted value
rises, and the spread within a cell is largest in the cells that mix the two kinds of sequence
and smallest in the cells where nearly all are active. The normal model with a single SD does
not describe this; the pooled Q-Q plot and the DHARMa test do not show it. (2) Most of the 132
cells (113) hold both kinds of sequence in proportions between 0.2 and 0.8, so the bimodality is
within cells, not only between them. (3) The state persists from hour to hour (69 % against
27 %; raw, so it also carries differences between newts and cells). (4) In dark water in the
first six slots the cue goes with fewer active sequences (25 % against 74 %) and with shorter
distances when active (312 against 1,992); in clear and medium water the share active differs by
12 to 14 points and the distance when active does not. Caveats: the means and SDs on either side
of a cut are partly produced by the cut; nothing here is a fitted two-state model; these are
descriptions for the stage 3 plan, point (f), where a zero-only two-part model would leave the
485 low sequences in the positive part.

**A two-component normal mixture** (Alberto's question, 2026-11-28) on the 1,056 non-zero log
distances, by maximum likelihood, with no covariates and no newt effects:

| component | share | mean (log10) | SD |
|---|---|---|---|
| lower | 74 % | 1.86 | 0.63 |
| upper | 26 % | 3.25 | 0.21 |

AIC 2,357.0 against 2,584.9 for one normal; the three starting points reach the same optimum.
The components cross at 2.90, not at the cut of 2: the mixture isolates a narrow group of very
active sequences near the top of the range and leaves everything from 1 to 2.8 in one broad
component. So the data reject one normal, but do not by themselves place the boundary between
"still" and "active" at 100 units; the tables above depend on that cut, and a two-part model
with a fixed cut would need a sensitivity analysis over cuts. The fit is marginal: a
description, not a model of the experiment.

**Without the transformation.** Non-zero distances: quartiles 40, 123 and 989, 95th centile
2,869, maximum 4,889; skewness 1.70 on the raw scale, −0.05 on the log10 scale. The log
stretches the lower end: 30 against 60 units weighs as much as 1,500 against 3,000.

## Proposed changes to `notes/03_concerns.md` (for Alberto; nothing changed yet)

- Time moving and the 72 zeros (major): add that the published time-moving results are not
  obtained from the deposited data (P = 0.073) and are obtained with the zeros restored; the
  description of the second file becomes `inferred` from this, the mismatch `confirmed`.
- Table S3: stays major, `confirmed`; add that no copy of the time-moving contrasts resembles it.
- log(x + 1) normal family: severity for Alberto in the light of block Q (residual SD from 0.81
  to 0.44 across fitted values; two kinds of sequence within most cells); `inferred` → `confirmed` for the point mass (72 zeros),
  with the note that the authors' own diagnostic does not flag it. Alberto's point (f), log scale
  or two-part model, can now be decided: the zeros are 6.4 % of sequences.
- Random intercept only, time as an unordered factor (major): `confirmed` with the lag-1
  autocorrelation 0.39 and the AR(1) likelihood ratio.
- New, for Alberto's judgment: the model the conclusion rests on is not supported against its own
  reduced versions by AIC, BIC or prediction of left-out newts.
- Table 1 statistic for distance differs from the text and from the refit (already recorded as
  an inconsistency in block A): unchanged, minor.

## Block U: the second file the authors' script reads (added 2026-12-20)

**Status of the numbers.** Every number of this section is in `output/tables/reproduction_U_*.csv`,
written by Alberto's run of `R/01_prepare_data.R` and `R/04_reproduce_authors.R` on 2026-12-20
(R 4.4.3, glmmTMB 1.1.10, emmeans 1.10.7, nix shell); the five tables are identical, byte for
byte, to those of Claude's scratch run of the same day. The tables of blocks J–M are unchanged
by the new block. Read `reproduction_U_summary.csv` first.

**Inputs, both local** until the authors deposit the corrected dataset
(`data/raw/authors/RECEIVED_LOG.md`): the data file received on 2026-12-17, which is the second
file the supplementary script reads, and the spreadsheet of time-moving contrasts received on
2026-12-16. Without them block U is skipped and the script ends as before. Models, tests and
contrasts are those of blocks J–L, with the same functions.

**The second file against the public dataset** (`reproduction_U_second_file_against_public.csv`).
Same 1,166 sequences. Wherever both files have a value the values are identical.

| response | missing, second file | missing, public | zero, second file | zero, public | in both, identical |
|---|---|---|---|---|---|
| distance | 39 | 38 | 71 | 72 | 1,127 of 1,127 |
| distance to the feeder | 39 | 36 | 0 | 0 | 1,127 of 1,127 |
| time moving | 39 | 110 | 71 | 0 | 1,056 of 1,056 |

One distance is in the public dataset and not in the second file: newt s11, slot 5 (1900, clear
water, fish cue), 0 in the public dataset. The 71 zeros of time moving are all sequences where
the public dataset has a missing value; three distances to the feeder present in the public
dataset are missing in the second file.

**What the second file reproduces.**

| item | printed | refit, second file (1,127 rows) | refit, public dataset | verdict |
|---|---|---|---|---|
| Distance, three-way term, Table 1 | 75.209, P = 0.001 | 75.209, 42 df, P = 0.0012 | 75.113 | reproduced |
| Time moving, three-way term, Table 1 | 62.697, P = 0.021 | 62.697, 42 df, P = 0.0208 | 55.942 as supplied; 62.593 with the 72 zeros restored | reproduced |
| Table S3, 198 contrasts, against the **distance** model | — | largest difference: estimate 0.0006, SE 0.0005, P 0.0010; 198 of 198 on the same side of 0.05 | — | reproduced |
| Table S3 against the time-moving model | — | largest difference in estimate 1.35; correlation of the estimates 0.64 (fish against no fish), 0.67 (colour pairs) | no copy reproduces it (block K) | not reproduced |
| Table S2 against the distance model | — | largest difference: estimate 0.21, SE 0.010; 197 of 198 on the same side of 0.05 | reproduced (block K) | Table S2 is the public dataset's |
| Time-moving contrasts sent on 2026-12-16 (198) | — | largest difference: estimate 0.00002, SE 0.000002, P 0.00002 | zeros restored: estimate 0.16, SE 0.009; 198 of 198 on the same side of 0.05 | reproduced |
| Distance to the feeder, seven tests of Table 1 | — | largest difference in the statistic 0.001 (Colour:Trial) | 2.73 | reproduced |

**Reading.**

- Table 1 is computed on the second file, for the three responses. The statistic of the Results
  text for distance (75.113) and Table S2 are computed on the public dataset. The two files
  differ, for distance, by one sequence: the paper reports the same model on two versions of
  the data. The difference is small (75.209 against 75.113; one of the 66 cue contrasts of
  Table S2 is on the other side of 0.05 on the second file).
- Table S3, captioned as time spent moving, is the distance model fitted on the second file.
  The inference of 2026-12-17 is confirmed by the refit: the tag can go from `inferred` to
  `confirmed`, on a file that is not yet public. The time-moving contrasts are therefore not
  in the supplement; the authors sent them on 2026-12-16, and they are reproduced on the second
  file to the fifth decimal.
- The published time-moving results are obtained from the second file and not from the public
  dataset as deposited (block J: P = 0.073). The copy "72 zeros restored" of stage 2 was a close
  guess (62.593 against 62.697): it differs from the second file by the one sequence of newt s11.
- The distance to the feeder, "same conclusions, statistics not exact" on the public dataset
  (block L), is exact on the second file.
- Warnings: one glmmTMB message (non-positive-definite Hessian) for the two fits of the feeder
  sequence that involve the `Trial`-only model, as on the public dataset. The likelihood ratio
  statistics come from the optimiser's objective and agree with Table 1.

**Not done here** (their own step): `notes/03_concerns.md`, `registry/issues.csv` and
`review.qmd` are unchanged. Stages 3 and 4 used the public distances, with the zero of newt s11
that the second file has as missing: whether the fits are repeated is Alberto's decision.
