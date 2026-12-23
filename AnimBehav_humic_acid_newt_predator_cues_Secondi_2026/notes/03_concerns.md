# Concerns — Secondi et al. 2026 (P003)

One entry per concern; each is a row in `registry/issues.csv`. Drafted by Claude Code on
2026-11-25 at stage 1, from the paper, its own numbers and the public dataset the paper cites.
"Confirmed" means: follows from the paper's text, table or figures, or from its published dataset,
with no assumption. Numbers quoted from the dataset are those of `R/02_consistency_checks.R`
(run by Alberto on 2026-11-27; same numbers as Claude's scratch run). Nothing here has been
refitted: every statement about what a different model would show waits for stage 2.

Revised on 2026-11-27 after the journal's supplement was obtained (Tables S1–S3, Figures S1–S2,
the R script, a copy of the dataset with the full EthoVision columns). The script settles how
the pairwise tests were adjusted, the supplement holds slot-wise contrasts with standard errors,
and two new entries were added (Table S3; the script and its missing input file). Block I of the
consistency script is from Claude's scratch run until Alberto re-runs it.

Revised on 2026-11-29 after stage 2 (`notes/05_reproduction_log.md`): the authors' models were
refitted on the public dataset and checked. Numbers marked "stage 2" are those of
`output/tables/reproduction_*.csv` and `checks_*.csv` (Alberto's runs of 2026-11-28 and
2026-11-29). Decisions by Alberto on 2026-11-29: the family concern is raised to major,
confirmed; the finding that the three-way model is not supported against its own reduced versions
goes inside "The fitted model cannot be read", not in a new entry; the authors are told about the
deposited file only after they reply. No entry was added or removed: 23 entries, 23 registry rows.

Revised on 2026-12-20 after block U of stage 2 (`notes/05_reproduction_log.md`, section "Block
U"): the authors' models were refitted on the second file their script reads, received from the
corresponding author on 2026-12-17 and not public until the authors deposit the corrected
dataset. Numbers marked "block U" are those of `output/tables/reproduction_U_*.csv` (Alberto's
run of 2026-12-20). Decisions by Alberto on 2026-12-20: (1) a statement that rests on that file
is written "confirmed on the second file (received from the authors, not public)" each time,
because the protocol's `confirmed` covers the paper's own material; the registry tags are not
touched and the definition is parked in `protocol/proposals.md`. (2) The review states the facts
about the files (what was received, when, that it is not public) and not the authors' answers,
which wait for their published reply. (3) The answers of 2026-12-16 that touch other entries
(unit, days in captivity, perch, tracking settings, light, body size) are left to their own
step. (4) The zero-distance entry stays `major` until the deposit. Six entries changed, none
added or removed, no severity and no registry tag changed: 23 entries, 23 registry rows.

Revised on 2026-12-23 with the written answers of the corresponding author: our letter of
2026-11-28 with his answers written into it (received 2026-12-16) and his answers inside our
letter of 2026-12-16 (received 2026-12-17); both local. Each is given in our own words in a bullet
"Answers". Decisions by Alberto on 2026-12-23: (1) a fact that fills something the paper does not
state goes into the review, written "stated by the corresponding author in writing (date), not in
the paper"; (2) his position on a point we raised (Table S3, the adjustment, the statistic he
holds right, the recoding between two submissions) is recorded here only and waits for his
published reply; (3) no severity and no registry tag changes, because the protocol's tags rest on
the paper's own material. Fourteen entries have an "Answers" bullet. The other nine have none
because no question on them was put to the authors: sample size, registration, repeated measures,
the 42-df test, no estimate, the timing claim, the anticipation, the detection of the cue, the
scope. 23 entries, 23 registry rows.

What is sound, for the record: the data are public under CC BY and the code is in the supplement;
the models in the script are the models the Methods describe; Table S2 agrees with the Results
text and with Figure 2 for distance travelled, slot by slot; allocation is balanced within capture site and within test day; tracking is automated; all nine P
values of Table 1 follow from their statistic and df; the raw data do show a large difference in
the dark water treatment in the first hours of the run. Stage 2: the analysis of distance
travelled reproduces from the public dataset (the statistic of the Results text to the third
decimal, the 198 contrasts of Table S2 to rounding, every reported slot, both R²). Block U: on
the second file Table 1 reproduces for the three responses (distance and time moving to the
third decimal, the seven statistics of the distance to the feeder to 0.001).

## Design

### Time of day cannot be separated from time since exposure
- Code: DES-CONF — Severity: major — Evidence: confirmed
- Location: Methods, "Experimental Design" (ll. 159–171); Abstract; Discussion paras 2–3
- What: every newt was put in its arena, received the cue water 15 min later, and was recorded
  from 15:30 for 22 h. The slot "1500" is the first half hour of recording for all 53 animals; the
  slot "2000" is the sixth. Time of day, time since handling and time since the cue was poured are
  one variable. No run started at another hour.
- Why it matters: the paper's main claim is about timing ("This response occurred earlier in the
  dark water group", "a progressive shift of the antipredator response towards an earlier start").
  The dark-water difference sits in slots 1–6, the first six hours after exposure, and is gone by
  about 21:00. A response that is strongest right after the cue is added and then wanes
  (habituation, cue decay, recovery from handling), at a rate that depends on water colour, gives
  the same figure. The design cannot tell "earlier in the day" from "sooner after exposure".
- Answers (2026-12-16): the same protocol was followed for all individuals, all tests started at
  the same time and the first sequence was recorded from 15:30. "No run started at another hour",
  read at stage 1 from the Methods and the dataset, is now also stated by the corresponding author
  in writing (2026-12-16), not in the paper. Nothing changes in the entry.
- How to check further: not checkable in these data. Stage 2 can describe the time course as a
  function of hours since exposure (onset, half-recovery time by cell); only runs started at
  different hours would separate the two.

### Water colour is manipulated with humic acid, which changes more than light
- Code: DES-CONF — Severity: major — Evidence: inferred
- Location: Methods (ll. 173–177, 215–220); Discussion para 5 ("DOC has been reported to impair
  olfaction")
- What: the three colours are three concentrations of a commercial humic acid product. Light in
  the water of the arenas was not measured; pH is reported (7.86–8.08). The Discussion itself notes
  that dissolved organic carbon impairs olfaction in aquatic vertebrates, and the cue is olfactory.
- Why it matters: the interpretation is visual ("tune their diel activity to the visual
  environment", "predation risk is perceived as higher when visibility is lower"). A chemical
  effect of humic substances on the cue, on its detection or on the animal would also produce a
  colour × cue interaction. The assumption here is that no evidence in the paper isolates the
  optical route; hence "inferred".
- Answers (2026-12-16): light was not measured in the water of the arenas; it was measured in the
  air, at water level. The concentrations of the three treatments were set from a dilution curve
  of the commercial solution. Stated by the corresponding author in writing (2026-12-16), not in
  the paper. That light in the water was not measured, read at stage 1 from the paper's silence,
  is no longer an assumption. The tag stays `inferred`: its assumption is that nothing isolates
  the optical route from a chemical one, and the answer does not touch it. The irradiance by
  treatment asked under "How to check further" does not exist.
- How to check further: ask the authors for irradiance in the arenas by treatment; a design with
  neutral-density filters or dyes without humic substances would separate light from chemistry.

### One source of predator cue
- Code: DES-UNIT — Severity: minor — Evidence: needs-data
- Location: Methods (ll. 179–185)
- What: cue water came from one 70-litre tank holding "a European perch (minimum length: 22 cm,
  maximum length: 26 cm)" for 2–3 days. The number of perch used over the eight test days is not
  stated; each day's eight arenas share one cue batch.
- Why it matters: the cue treatment is replicated across newts but not across cue sources; day and
  batch are not in the model.
- Answers (2026-12-16, 2026-12-17): two perch (stated by the corresponding author in writing,
  2026-12-16, not in the paper). He was not present at the tests and will ask the co-author who
  ran them whether the two fish were in the tank together or in turn, and which fish and water
  served on which test day (expected by 2027-01-15, a date that moves if he asks). He adds that
  newts of different treatments were tested on each day, so that a bias would apply to all
  treatments. Our reading, from `output/tables/consistency_E_newts_day_by_cell.csv`: cue and no
  cue were tested on each of the eight days, and the newts with cue of a day are spread over the
  three colours on five days and over two on three days, so a batch of cue water is not tied to
  one colour and the comparison of the cue effect between colours is protected. It does not hold
  for cue against no cue: only the newts with cue receive water from the fish tank, so the cue
  effect itself is that of these two fish and their batches. Stays `minor`, `needs-data`: the
  batch per day is still due.
- How to check further: ask how many perch, and which batch on which day; add test day to the
  model at stage 3.

### No sample size justification; eight or nine newts per cell
- Code: DES-POWER — Severity: minor — Evidence: confirmed
- Location: Methods; dataset
- What: 53 newts in six cells (8 or 9 each); no power analysis or precision target. The fitted
  model has 132 cell-by-slot means.
- Why it matters: each slot-wise comparison of two cells rests on at most 9 against 9 animals.
- How to check further: stage 3 reports intervals for the contrasts that matter.

### No registration; the timing prediction differs from the finding
- Code: DES-PREREG — Severity: minor — Evidence: confirmed
- Location: Introduction (ll. 101–119); Discussion para 3
- What: no registration. Two opposite directional predictions for water colour are both stated.
  The one specific prediction is a change "stronger at dusk than during the rest of the day"; the
  finding is a difference in the afternoon, "long before sunset and twilight", "while we predicted
  a reduction of activity around sunset in all treatments".
- Why it matters: the interpretation of the timing was formed after seeing the data.
- How to check further: none; a matter of how the result is framed.

## Measurement

### Sequences with zero distance are missing from the time-moving data as deposited
- Code: MEA-MISSING — Severity: major — Evidence: confirmed
- Location: Results para 1 ("we discarded 39 sequences (3.3%)"); dataset, column `Mov.cum`
- What: the dataset has distance travelled missing in 38 sequences and time spent moving missing
  in 110 (9.4 %). The 72 extra missing values are exactly the 72 sequences whose distance
  travelled is 0. A newt that did not move for 30 minutes is recorded as "not available", not as
  0 s moving. Of the 110, 77 are in the fish-cue treatment and 33 in the no-cue treatment; by
  cell, from 1 (clear, no cue) to 35 (dark, cue).
- Why it matters: the model of time spent moving (ordered beta, R² 0.46 and 0.85, the second
  significant triple interaction) is fitted without the least active sequences, which are more
  frequent with cues. The paper reports 39 discards for all analyses.
- Added 2026-11-27 (supplement): the authors' script reads the dataset twice, first
  `VideotrackingData.xlsx` ("original dataset"), then, overwriting it,
  `VideotrackingData-reprise-time_moving.xlsx` with the comment "NAs converted to 0". The second
  file is not in the supplement and not on Zenodo; the supplied file has the 110 missing values
  and no zero in `Mov.cum`. So the published analysis may have used zeros; which missing values
  were set to 0 (the 72 zero-distance sequences only, or also the 38 untracked ones, which would
  then count as "no movement") cannot be told from the supplied materials. The evidence tag stays
  `confirmed` for the dataset as published; what the fitted model used is `needs-data`.
- Stage 2 (2026-11-29, block J and K): on the deposited file, with the 110 missing values
  dropped (1,056 rows), the three-way term of the time-moving model has a likelihood ratio of
  55.942 on 42 df, P = 0.073, against 62.697, P = 0.021 in Table 1, and the fish against no fish
  slots below 0.05 are not those of the Results. With the 72 zero-distance sequences given a time
  moving of 0 and the 38 untracked ones left missing (1,128 rows) the refit gives 62.593,
  P = 0.021, and the same seven slots as the Results. With all 110 set to 0 it gives 67.852,
  P = 0.007, and other slots. Tags: that the published time-moving results are not obtained from
  the deposited data is `confirmed`; that the unsupplied file holds the 72 zeros and no others is
  `inferred` (it rests on the match, the file has not been seen). The entry stays `major`,
  `confirmed`: the tag was already `confirmed` for the dataset, and the part that was
  `needs-data` (what the fitted model used) is now `inferred`.
- Block U (2026-12-20): the second file has time moving missing in 39 sequences and 0 in 71. The
  71 zeros are all sequences where the public dataset has a missing value, and every value
  present in both files is identical. The refit on its 1,127 rows gives 62.697 on 42 df,
  P = 0.0208: the statistic of Table 1. The inference of 2026-11-29 was close and not exact: the
  file holds 71 of the 72 zeros, because the sequence of newt s11 at slot 5 (distance 0 in the
  public dataset) has no distance and no time moving in it. The 39 discards of the text are the
  count of this file. Tag: the content of the second file goes from `inferred` to
  confirmed on the second file (received from the authors, not public). Why: the file
  itself was read and the refit gives Table 1 to the third decimal, so no assumption is left.
  The title of the entry now says "data as deposited": the published fit did include the zeros.
  The entry stays `major`, `confirmed` (Alberto, 2026-12-20): what remains is the deposit, and
  a reader with the public materials still obtains P = 0.073. To be looked at again when the
  corrected dataset is on Zenodo.
- Answers (2026-12-16): the corresponding author writes that time moving was first analysed
  without these sequences; that he later judged this unjustified, a distance of 0 being
  necessarily a time moving of 0, and recoded the variable; that the dataset had been deposited on
  Zenodo for an earlier submission to another journal and the recoding came after it, before the
  submission to Animal Behaviour; and that the final dataset is the file he sends. His counts in
  words (72 sequences without time moving, the 38 without distance among them, so 34 zeros) are
  those of neither file: 110 and 72 in the public dataset, 39 missing and 71 zeros in the second
  file (block U). Recorded here only: his account waits for his published reply, and the review
  states what the files show.
- How to check further: the second file was asked on 2026-11-28 (point 1 of the letter) and
  received on 2026-12-17. Stage 3 keeps the zeros in the model.

### What "time spent moving" measures
- Code: MEA-CONSTR — Severity: major — Evidence: inferred
- Location: Methods, "Statistical Analysis" (l. 188); Figure 1b; dataset
- What: no definition of "moving" is given. The median is 1,579 s out of 1,800: by this measure a
  newt moves 88 % of the time. In the 72 sequences with less than 10 units of distance travelled
  (the minimum recorded step is 1.5), 40 have more than 600 s "moving". Rank correlation with
  distance travelled 0.60.
- Why it matters: the variable is presented as a second measure of activity that confirms the
  first. A measure near its ceiling that registers minutes of movement without displacement is
  measuring something else (body or tail movement, tracking jitter); the assumption is about what
  the software setting was.
- Answers (2026-12-16, 2026-12-17): the protocol file of the tracking has "minimal distance moved"
  at 1.5 cm and "maximum distance moved" at 3 cm (stated by the corresponding author in writing,
  2026-12-16, not in the paper). Asked for the velocity thresholds at which the software starts
  and stops counting a newt as moving, he answers that he thinks moving corresponds to those two
  values, as distances between two frames; no threshold is given. Our reading: the first setting
  is the floor of the distances (smallest value above 0: 1.50,
  `output/tables/consistency_C_units_ranges.csv`). It does not by itself give the variable: under
  a rule of steps of at least 1.5 cm, less than 10 cm is at most six steps, and 40 of the 72
  sequences below 10 cm have more than 600 s of moving (median 795 s). How the software derives
  the time moving from the track under these settings has not been checked against its manual
  (open). Stays `major`, `inferred`: the assumption is still about the rule that defines moving,
  now narrower.
- How to check further: ask for the EthoVision movement thresholds; stage 2 looks at the joint
  distribution.

### Untracked sequences are concentrated in the fish-cue treatment
- Code: MEA-MISSING — Severity: minor — Evidence: confirmed
- Location: Results para 1; dataset
- What: 38 sequences have no distance (the text says 39): 32 with fish cues, 6 without. Three
  newts account for 23 of them.
- Why it matters: "could not be tracked with enough reliability" depends on the treatment, so the
  discards are not ignorable by default; an immobile or hidden animal is both harder to track and
  less active.
- Stage 2 (block J and K): with the 38 untracked sequences set to a distance of 0 the three-way
  statistic for distance is 79.928 (P = 0.0004) against 75.113, and the slots below 0.05 change
  (clear water: five in place of three; dark water: five in place of six). A bound, not an
  estimate: nothing says that an untracked newt was still.
- Block U (2026-12-20): the second file has 39 sequences without a distance, the number of the
  text. The one more is newt s11 at slot 5 (1900, clear water, fish cue), 0 in the public
  dataset. The counts by treatment above are those of the public dataset.
- Answers (2026-12-16): the tracking failed to return data for these sequences; the authors do not
  know why, the setup being the same throughout, and the tests could not be repeated (new animals,
  time, permit). Stated by the corresponding author in writing (2026-12-16), not in the paper. No
  reason by sequence is given, so whether an untracked newt was still or hidden cannot be checked
  on any file. Stays `minor`, `confirmed`.
- How to check further: asked on 2026-11-28 (request 5) and answered on 2026-12-16: the cause is
  not known to the authors.

### Body size, test day and time in captivity not used
- Code: MEA-COVAR — Severity: minor — Evidence: confirmed
- Location: Discussion (limitations); Methods
- What: body size was not a covariate (acknowledged by the authors). Test day (eight sessions) and
  days since capture (3 to 8) are in the dataset and not in the models.
- Why it matters: with 8 or 9 animals per cell, a between-animal covariate can matter.
- Answers (2026-12-16): body size was not measured in this experiment, as far as the corresponding
  author remembers (it requires anaesthesia and time). In writing, not in the paper. It agrees
  with the entry; nothing changes.
- How to check further: stage 3.

## Model adequacy

### Twenty-two repeated measures per newt, time as an unordered factor
- Code: MOD-STRUCT — Severity: major — Evidence: confirmed
- Location: Methods, "Statistical Analysis" (ll. 189–195)
- What: time enters as a factor with 22 levels in a three-way interaction (132 cell means, 42 df
  for the interaction); the repeated measures of a newt are handled by a random intercept only.
  No serial correlation, no random slope, no smooth of time; test day is absent.
- Why it matters: consecutive half hours of the same animal are not exchangeable. A random
  intercept assumes they are, which makes slot-wise standard errors too small when activity runs in
  bouts, and the likelihood ratio test of the interaction anticonservative. Treating the hours as
  unordered also discards the information that makes a claim about timing testable.
- Stage 2 (2026-11-29, block O): in the refitted distance model the residuals of the same newt
  one hour apart correlate 0.39 (positive in 46 of 53 newts), 0.14 at two hours; for time moving
  0.26 (37 of 53). An AR(1) term within newt added to the authors' distance model: likelihood
  ratio 215.9 on 2 df, AIC 2,718.0 against 2,929.9, residual SD 0.26 against 0.75. With that term
  in both models the three-way test is 63.26 on 42 df, P = 0.019, against 75.11, P = 0.0013. The
  statement that the random intercept does not account for the dependence, `confirmed` at stage 1
  as a description of the model, is now `confirmed` on the data as well. The AR(1) term is a
  check on the authors' model, not the model this review proposes.
- How to check further: stage 3 fits time as a smooth, with a structure for the serial
  correlation.

### About 200 slot-wise comparisons per response, the fish comparisons unadjusted
- Code: MOD-MULT — Severity: major — Evidence: confirmed
- Location: Results paras 2–4 ("Tukey test: P < 0.05"); Figure 2; supplement, Table S2 and R script
- What: for each response the Results compare fish against no fish in each colour at each slot
  (66 comparisons) and each pair of colours within each cue treatment at each slot (132): 198 per
  response, 396 for the two responses. 34 are reported as significant at P < 0.05, all as "Tukey"
  tests. The script computes them as `emmeans(m, ~ FishT | ColorT | Trial)` followed by
  `contrast(., "tukey")`: one comparison per colour and slot, so there is nothing to adjust, and
  for colours (`~ ColorT | FishT | Trial`) the adjustment covers the three pairs of one slot, not
  the 22 slots. Table S2 confirms it: the 66 printed P values of the fish comparisons equal the
  unadjusted two-sided normal P of the printed z ratio (largest difference 0.004, rounding).
- Why it matters: 3.3 of the 66 fish comparisons would pass 0.05 with no difference anywhere. The
  five significant slots outside dark water (clear at 1900, 2100, 2300; medium at 1700, 2200; z
  between −2.0 and −2.3) are what such noise looks like; the block of six in dark water (z down to
  −5.1) is not. With a Holm adjustment over the 66 tests, computed from the printed z, two remain
  (dark water at 1700 and 1900). The Discussion's "over 3 h" in clear water and the reading that
  the response in clear water comes later both rest on the five.
- Answers (2026-12-16): the corresponding author writes that he meant to correct for multiple
  comparisons, without comparing all the time slots with one another, and that he now doubts that
  the code did what he intended (he expected the time slot to enter the comparisons). Recorded
  here only; it waits for his published reply. The entry rests on Table S2 and on the script and
  is unchanged.
- How to check further: stage 2 reproduces the contrasts from the script; stage 3 replaces them
  with a few planned contrasts.

### Families chosen after trying others
- Code: MOD-FAMILY — Severity: major — Evidence: confirmed
- Location: Methods (ll. 196–202)
- What: distance travelled is modelled as normal after log(x + 1), "after unsuccessfully attempting
  to fit other distributions"; 72 of 1,128 values are exact zeros and the smallest non-zero value
  is 1.5, a floor of the tracking. Diagnostics are said to confirm the fit; none is shown.
- Why it matters: a point mass at zero that is more frequent in one treatment is part of the
  effect, and a log(x + 1) normal model spreads it into the variance.
- Alberto, 2026-11-27: reads the log(x + 1) normal model as a fallback, not a modelling choice.
  The paper's own words support no more than this: it was adopted "after unsuccessfully
  attempting to fit other distributions", and which ones is not said. Stays `minor`, `inferred`
  until the residuals of the refitted model are seen; to be raised if they show misfit.
- Stage 2 (2026-11-29, blocks N and Q), and the change of severity and tag. The DHARMa
  uniformity test the script calls does not flag the refitted distance model (D = 0.030,
  P = 0.26), so the sentence of the Methods is reproduced as far as it goes. What the test does
  not show: (1) 72 of the 1,128 responses are exactly 0, a point mass outside a normal model;
  (2) the residual SD is not one number: 0.81 where the fitted value is below 1.5, 0.44 where it
  is 3 or above, against the single 0.75 of the model; (3) with the authors' own reference line
  (log10 = 2) the sequences are 72 at 0, 485 low and 571 active, and 113 of the 132 cells hold
  both kinds in shares between 0.2 and 0.8; a two-normal mixture on the non-zero log distances
  has AIC 2,357.0 against 2,584.9 for one normal. The standard errors of Table S2 and the 198
  slot-wise tests rest on the single SD. Alberto, 2026-11-29: raised to `major`, as foreseen on
  2026-11-27 ("to be raised if they show misfit"). `inferred` → `confirmed`: at stage 1 the
  consequence of the zeros for the fit was an assumption; the misfit is now read on the refitted
  model. What stays `inferred` is the title's point, that the family was a fallback. Caveats kept
  from the log: the cut at 2 is the authors' line, not estimated; the mixture has no covariates
  and places its boundary at 2.90; no two-state model has been fitted.
- Answers (2026-12-16): the floor at 1.5 named under "What" is the "minimal distance moved" of the
  tracking, set at 1.5 cm (stated by the corresponding author in writing, 2026-12-16, not in the
  paper). Our reading of the setting: a displacement below it adds nothing to the distance, so an
  exact 0 is a sequence without a step of 1.5 cm, which is not necessarily a still newt. Nothing
  else changes.
- How to check further: stage 3 (zeros as their own part, distance on a log link; a two-state
  model at stage 4), as in the direction recorded in the STATUS of 2026-11-28 (evening).

### The fitted model cannot be read: one 42-df test per response
- Code: MOD-SELECT — Severity: major — Evidence: confirmed
- Location: Methods (ll. 205–207); Table 1; supplement, R script
- What: the model is `colour * cue * time slot` with time as a 22-level factor: 132 fixed-effect
  parameters (3 main effects, 3 two-way interactions, the three-way interaction) for 53 newts.
  "A backward procedure was conducted to select the minimal model"; for distance and for time
  spent moving it stops at the first step, and Table 1 prints one row per response, the
  likelihood ratio test of the three-way interaction on 42 df. No coefficient, no lower-order
  term and no variance component is reported, in the article or in the supplement.
- Why it matters: a 42-df test says that the 132 cell means are not additive in some way; it
  does not say in which way, at which hours, or in which direction. The question of the paper
  (does the cue effect differ between colours, and when) needs an interaction of the three
  factors, so the interaction is not the problem; its form is. With time unordered, nothing in
  the model can express "earlier" or "later", and the answer is then sought in 198 slot-wise
  comparisons. A model with a few interpretable parameters (for example a cue effect per colour
  in the early and late part of the run, or a smooth of time by cell) would carry the estimate
  the claim needs.
- The test itself (added 2026-11-27 as `inferred`; `confirmed` at stage 2, see the next point):
  the likelihood ratio test
  treats the 22 recordings of a newt as independent given its random intercept. They are
  consecutive hours of one animal; if the residuals are serially correlated the test is too
  liberal, and "P = 0.001" for the 42-df interaction overstates the evidence. A model with 132
  cell means also fits the sample better than a smaller one by construction, so in-sample fit
  (the R² of 0.46 and 0.85) says nothing about whether the extra parameters describe newts or
  noise.
- Stage 2 (2026-11-29, blocks O and P; placed here, not in a new entry, at Alberto's decision):
  both parts hold on the data. Serial correlation: lag-1 residual autocorrelation 0.39, and the
  three-way P is 0.019 with an AR(1) term against 0.0013 without (entry "Twenty-two repeated
  measures"). Overfitting: of the authors' model and its two reduced versions, the authors' is
  the worst on every index, for both responses.

  | response | model | parameters | AIC | BIC | RMSE, left-out newts |
  |---|---|---|---|---|---|
  | distance, log10(x + 1) | three-way (authors) | 136 | 2,929.9 | 3,613.8 | 0.961 |
  | | two-way interactions only | 94 | 2,921.0 | 3,393.7 | 0.954 |
  | | additive | 29 | 2,864.9 | 3,010.8 | 0.925 |
  | time moving, zeros restored | three-way (authors) | 138 | −1,036.5 | −342.6 | 0.315 |
  | | two-way interactions only | 96 | −1,057.9 | −575.2 | 0.314 |
  | | additive | 31 | −1,127.4 | −971.5 | 0.309 |

  The 42-df term passes its likelihood ratio test (75.1) and does not pay for its parameters by
  AIC (it would need more than 84), by BIC, or in predicting newts left out of the fit (each of
  the 53 in turn for distance; 10 folds of newts for time moving). What this does not say: that
  there is no cue by colour effect. The three candidates are the authors' nested models, in which
  that effect enters through 0, 2 or 44 parameters; the differences in RMSE are small (0.961
  against 0.925) and have no interval. The paragraph "The test itself" is now `confirmed`.
- History: drafted on 2026-11-25 as "Backward selection, one row reported", minor. Raised to
  major and rewritten on 2026-11-27 at Alberto's decision after his reading of the paper: the
  model as reported gives the reader nothing to interpret. The script (2026-11-27) shows the
  selection sequence for distance to the feeder (seven refits, down to time slot only) and none
  for the other two responses, as described; it also calls `MuMIn::dredge` on the distance model
  under the name of the feeder model, with no result reported.
- Variance components of the refitted distance model (stage 2, block M; log10 units): arena
  0.000, site 0.212, newt 0.380, residual 0.750. The arena variance is estimated at zero.
- How to check further: stage 3 specifies the alternative in `notes/04_analysis_plan.md` before
  fitting.

## Internal consistency

### Numbers that disagree within the paper
- Code: CON-XREF — Severity: minor — Evidence: confirmed
- Location: Results para 1; Table 1; Methods; Figures 1–2
- What: "1166 video sequences (53 individuals × 20 sequences)": 53 × 20 = 1,060; 53 × 22 = 1,166.
  The likelihood ratio statistic for total distance is 75.113 in the text and 75.209 in Table 1.
  Placement "75 min before testing" against 15 + 30 min in the next paragraph. Figure 2 prints
  "0010" for 0100; its caption says "(log10 + 1)"; the Figure 1 caption has a stray "(right)" and
  calls the box plots "Bars".
- Stage 2 (block J): the refit on the public dataset gives 75.113, the statistic of the text.
  Table 1's 75.209 is obtained from no copy tried. For time moving, Table 1 has 62.697 and the
  refit that matches everything else 62.593. Both printed statistics are about 0.1 above the
  refit, with the same P to three decimals; cause not known (`needs-data` for the cause only).
- Block U (2026-12-20): the refit on the second file gives 75.209 for distance (P = 0.0012) and
  62.697 for time moving, the two statistics of Table 1. The text prints the statistic of the
  public dataset and Table 1 that of the second file: the same model on two versions of the
  data, which differ for distance by one sequence. The cause, `needs-data` on 2026-11-29, is
  confirmed on the second file (received from the authors, not public): both refits match
  the printed numbers to the third decimal. The sentence above on statistics "about 0.1 above
  the refit" is superseded.
- Why it matters: none of these changes a result; they are recorded.
- Answers (2026-12-16): 22 sequences per newt, as in the figures; of the two statistics he holds
  75.209 right, the text not having been changed between the two submissions. Recorded here only
  (his position; block U has the facts). Not asked: the 75 minutes, the figure captions.
- How to check further: none needed.

### The paper against its dataset
- Code: CON-XREF — Severity: minor — Evidence: confirmed
- Location: Methods; Results para 1; Figure 1; Zenodo record
- What: distances are in mm in the paper and in cm in the dataset's dictionary; distance to the
  feeder reaches 32.7 in a 30 × 25 cm arena, so cm (the metadata sheet of the supplement's copy
  also says cm for every EthoVision distance; the script labels the axis mm in three panels of
  Figure 2 and cm in two). Discards: 39 in the text; 38, 36 and 110
  missing values in the three columns. Capture-to-test interval: 4.89 ± 1.83 days in the text,
  5.19 ± 1.80 in the dataset (range 3–8 in both). First capture 28 May in the text, 29 May in the
  dataset. Test-day labels do not follow the dates (the day labelled 1 is 5 June, after the days
  labelled 2, 4 and 5), and the first five test dates are not "four consecutive days" plus a fifth.
- Stage 2 (block L), distance to the feeder: the seven likelihood ratio statistics of Table 1
  are not obtained exactly. On the 1,130 rows that have the response the largest difference is
  2.73 (colour by slot: 54.85 against 57.58); on the 1,128 rows that also have a distance
  travelled it is 1.43. All seven P values fall on the same side of 0.05 as in Table 1.
- Block U (2026-12-20): in the second file each of the three responses is missing in 39
  sequences, the number of the text (38, 36 and 110 in the public dataset). Distance to the
  feeder: the seven likelihood ratio statistics of Table 1 are obtained on its 1,127 rows, with
  a largest difference of 0.001 (colour by slot), against 2.73 on the public dataset. On these
  two points the text and Table 1 agree with the second file and not with the deposit
  (confirmed on the second file (received from the authors, not public)).
- Why it matters: the unit is a factor of ten on every distance in the figures; the dates matter
  only if day enters a model. The missing-value count is its own entry above. The feeder
  statistics change no conclusion.
- Answers (2026-12-16, 2026-12-17): unit: in the annotated letter he writes that the distances
  cannot be centimetres and are millimetres; after our reply (smallest distance 1.50 against the
  setting of 1.5 cm; 32.7 from the feeder in an arena of 30 × 25 cm) he writes that millimetres do
  not make much sense given the videos. He has not written that they are centimetres. The review
  keeps cm on the evidence above, to which the tracking setting adds: it is given in cm and equals
  the smallest distance above 0. Days from capture to test: he obtains 5.19 from the data, one
  value per newt, and cannot trace the 4.89 of the text. Not asked: the date of the first capture,
  the labels of the test days.
- How to check further: ask the authors which is right.

### Supplementary Table S3 repeats Table S2
- Code: CON-XREF — Severity: major — Evidence: confirmed
- Location: supplement, Tables S2 and S3; Results para 4 ("Supplementary Table S2—S3, Fig. S2")
- What: Table S2 is captioned as the contrasts for distance travelled, Table S3 as those for the
  proportion of time spent moving (an ordered beta model, on another scale). Of the 198 estimates
  of S3, 195 are within 0.02 of the corresponding estimate of S2 (162 within 0.005; correlation
  0.999); the standard errors differ by 0.01 at most. The three rows that differ are
  the comparisons involving clear water with fish cues at 1900. The slots S3 marks below 0.05 for
  fish against no fish (clear 2100, 2300; medium 1700, 2200; dark 1500 to 2000) are not those the
  Results give for time spent moving (clear 2000; medium 2300; dark 1600 to 1900 and 2100).
- Why it matters: the contrasts behind every statement of the Results on time spent moving are
  not in the supplement; what is printed in their place reads as a second fit of the distance
  model on a slightly different copy of the data (inferred: the script's Figure 2 code carries
  two sets of asterisks, one commented "Not NA_corrected dataset", and they are the sets of S2
  and of S3).
- Stage 2 (2026-11-29, block K): Table S3 resembles no refit of the time-moving model. The
  correlation of its 66 fish against no fish estimates with those of the time-moving refits is
  0.47 (deposited file), 0.64 (72 zeros restored) and 0.63 (all 110 set to 0); with the distance
  refit it is 0.999. Stays `major`, `confirmed`. Which copy of the data gives S3 exactly is not
  found: the distance refit on the deposited file differs from S3 by up to 0.21 in the estimate,
  and restoring the 72 zeros of time moving leaves the distance column as it is. The distance
  refit with the 38 untracked sequences set to 0 was not compared with S3 (open). The time-moving contrasts the supplement lacks are
  computed in `output/tables/reproduction_K_time_moving_contrasts_zeros_restored.csv` (logit
  scale, from the CC BY data).
- Block U (2026-12-20): Table S3 is the distance model fitted on the second file: 198 of 198
  contrasts on the same side of 0.05, largest difference 0.0006 in the estimate, 0.0005 in the
  SE, 0.0010 in P. Against the time-moving model of the same file it is not reproduced
  (correlation of the estimates 0.64 for fish against no fish, 0.67 for colour pairs). What was
  `inferred` under "Why it matters" (a second fit of the distance model on another copy of the
  data) is confirmed on the second file (received from the authors, not public), by
  the refit. The copy that gives S3 exactly, not found on 2026-11-29, is this file; the
  comparison left open then (38 untracked set to 0) is no longer needed. Table S2 is the public
  dataset's (block K) and is not reproduced on the second file (largest difference 0.21 in the
  estimate; 197 of 198 on the same side of 0.05). The 198 time-moving contrasts the authors sent
  on 2026-12-16 (local) are reproduced on the second file (largest difference 0.00002); those of
  `reproduction_K_time_moving_contrasts_zeros_restored.csv` differ from them by up to 0.16 in
  the estimate, with 198 of 198 on the same side of 0.05. Stays `major`, `confirmed`: the
  time-moving contrasts are still not in the supplement.
- Answers (2026-12-16): the corresponding author writes that there is a mistake, the values of
  Table S3 being those of Table S2; he ran the script again and sent the contrasts for time moving
  (block U). Recorded here only; it waits for his published reply.
- How to check further: the time-moving contrasts and the data behind S3 were asked on
  2026-11-28 (point 2 of the letter) and received on 2026-12-16 and 2026-12-17.

## Reporting

### The script does not run as supplied and reads a file that is not supplied
- Code: REP-CODE — Severity: major — Evidence: confirmed
- Location: supplement, `ESM- R Script_newts_videotracking_2024.Rmd`; Data Availability
- What: the script loads `VideotrackingData-reprise-time_moving.xlsx` ("NAs converted to 0")
  over the supplied dataset; that file is in neither the supplement nor the Zenodo record. Some
  chunks call objects that are never created (`b`, `m`, a model with `treatment:hour_cat`). The
  asterisks of the figures are typed by hand (`annotate("text", label = "*", x = ...)`), in two
  versions for Figure 2 ("Not NA_corrected dataset" kept as a comment). The published Figure 2
  and Table S2 carry the "not corrected" set (clear water: 1900, 2100, 2300); the script as
  supplied draws the other (2100, 2300), which is the set of Table S3.
- Why it matters: at least one reported asterisk (clear water, 1900: P 0.024 in S2, 0.091 in S3)
  depends on which copy of the data is used, and the supplied materials do not say which copy
  produced which published result. Sharing the script is what makes this visible, and is to the
  authors' credit.
- Stage 2 (2026-11-29): the condition written here at stage 1 for lowering the severity
  ("`minor` is defensible if stage 2 reproduces everything from the supplied file") is not met.
  Distance reproduces from the supplied file; time moving does not (P = 0.073 against 0.021),
  and does once the 72 zeros are restored, which is by inference the content of the missing
  file. Stays `major`, `confirmed`. For Alberto: this follows the stage 1 note and was not asked
  again on 2026-11-29; say if it should be otherwise.
- Block U (2026-12-20): the second file was received on 2026-12-17 and is not public until the
  authors deposit the corrected dataset. With it, which copy gives which published result is
  known (confirmed on the second file (received from the authors, not public)): the
  public dataset gives the statistic of the Results text for distance (75.113) and Table S2; the
  second file gives Table 1 for the three responses, Table S3 (as the distance model) and the
  time-moving contrasts behind the Results (those the authors sent are reproduced on it, and
  are on the same side of 0.05, 198 of 198, as those of the copy with the zeros restored, which
  gives the seven slots of the Results). The supplied materials still do not say it, and the
  published results for time moving are still not obtained from them. Stays `major`,
  `confirmed` until the file is deposited (Alberto, 2026-12-20).
- Answers (2026-12-17): the corresponding author writes that he will upload the corrected dataset
  to Zenodo. No date. Until then his files are not shared (our letters of 2026-12-16 and
  2026-12-17).
- How to check further: the second file was asked on 2026-11-28 and received on 2026-12-17;
  what remains is its deposit.

### No estimate of any effect in the article
- Code: REP-EFFECT — Severity: major — Evidence: confirmed
- Location: Abstract; Results; Table 1; supplement, Table S2
- What: the article reports likelihood ratio tests, R² and asterisks. No mean, difference, ratio
  or interval is given for any contrast, in the text or in a table; Figure 1 pools the 22 hours.
  "Predation risk strongly attenuated activity" has no number. Revised 2026-11-27: the
  supplement does hold estimates. Table S2 gives the 198 slot-wise contrasts for distance on the
  log10(x + 1) scale with standard errors (for example −2.08, SE 0.41, in dark water at 1700: a
  ratio of about 1 to 120 on the shifted scale). Its caption announces lower and upper 95 %
  limits; the table has no such columns. No contrast is aggregated over hours, none is
  back-transformed, and nothing estimates the difference in timing between colours.
- Why it matters: the reader of the article cannot tell how large the reduction is, in which
  units, with what uncertainty; the reader of the supplement gets 198 numbers and no summary. The
  dataset shows the reduction is large in dark water early in the run (median distance 21 against
  1,415 in slots 1–6) and absent in clear water in the same slots (423 against 363).
- Alberto, 2026-11-27: stays `major`. Slot-wise contrasts are of little use to a reader; what
  is missing is the estimates of the parameters of a model that answers the question, and the
  quantity the title is about (a shift in timing) has no estimate anywhere.
- How to check further: stage 3 supplies the estimates.

### Reporting guideline, randomisation, cue source
- Code: REP-GUIDE — Severity: minor — Evidence: confirmed
- Location: Methods
- What: no guideline cited (ARRIVE); the randomisation method, the definition of "moving", the
  number of perch and the reasons for discarding sequences are not given.
- Why it matters: each is needed to judge a concern above.
- Answers (2026-12-16, 2026-12-17): three of the four items are now answered outside the paper:
  two perch; discards from tracking failures of unknown cause; two tracking settings, without the
  rule that defines moving. The method of randomisation was not asked. Stays `minor`, `confirmed`:
  the entry is about what the article reports.
- How to check further: questions to the authors.

## Inference

### A claim about timing rests on which slots pass P < 0.05
- Code: INF-FOLLOW — Severity: major — Evidence: confirmed
- Location: Abstract; Results para 2; Discussion para 3
- What: "This response occurred earlier in the dark water group than in the control group" is
  read off the position of the asterisks: 1500–2000 in dark water, 1900, 2100 and 2300 in clear
  water. "distance travelled was reduced over 6 h in dark water and over 3 h in clear water" counts
  significant slots. No quantity describing timing (onset, peak, duration) is estimated or
  compared between colours.
- Why it matters: a difference between "significant here" and "not significant there" is not a
  test of a shift. The same data are also described by "a large early effect in dark water, little
  or none in clear water": a difference in size, not in timing. Together with the first design
  concern, the timing claim of the title and abstract is not established by the analysis reported.
- How to check further: stage 3 estimates the cue effect by block of hours and its difference
  between colours, with intervals.

### "Newts may anticipate the shift in the activity of the predator"
- Code: INF-MECH — Severity: major — Evidence: confirmed
- Location: Abstract; Discussion para 3
- What: the explanation offered is that newts anticipate an earlier activity peak of perch in
  darker water. No perch activity was measured; light was constant through the day; the first
  hours are also the hours after handling and cue addition.
- Why it matters: it is the sentence of the abstract that gives the result its meaning, and it has
  no data behind it in this study. The authors mark it with "may".
- How to check further: none in these data.

### "perch cues were well detected in all water colour treatments"
- Code: INF-FOLLOW — Severity: minor — Evidence: confirmed
- Location: Discussion para 5
- What: "our results demonstrate that perch cues were well detected in all water colour
  treatments". In clear water the fish and no-fish curves differ at three non-adjacent slots out
  of 22, and in the first six slots the medians are 423 and 363.
- Why it matters: if the cue had little effect in clear water, the paper's reading of the colour
  effect (same detection, different response) loses its premise.
- How to check further: stage 3, cue effect in clear water with its interval.

### Males of one population in a bare arena
- Code: INF-GENER — Severity: minor — Evidence: confirmed
- Location: Title; Discussion (limitations)
- What: 53 males from five ponds of one area, tested alone in a glass tank; the title says
  "newts", and the closing paragraph speaks of water browning in boreal freshwaters. The authors
  state both limits.
- Why it matters: scope of the conclusion.
- How to check further: none.
