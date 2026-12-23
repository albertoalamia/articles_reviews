# Anim Behav — Humic acid and the response of newts to predator olfactory cues (Secondi 2026)

Article-specific context for Claude Code. Repo-wide rules are in the root `CLAUDE.md`.

## Paper

- Citation: Secondi J., Blanchet C. C., Xu O., Loehr J., Arzel C. (2026). Increasing humic acid concentration alters the intensity and the diel response of newts to predator olfactory cues.
  *Animal Behaviour*, 241, 123735. Angers and Lyon 1 (Secondi, corresponding), Helsinki (Blanchet, Xu, Loehr),
  Turku and OMPO (Arzel). Received 9 Feb 2026, final acceptance 3 Aug 2026, online 19 Oct 2026.
- DOI: 10.1016/j.anbehav.2026.123735
- Version reviewed (preprint / accepted manuscript / version of record): version of record
  (8 pages, sha256 f0683c82…bf72, `paper/Secondi_2026_AnimBehav_123735.pdf`). Closed access; obtained
  by Alberto through the University of Milano-Bicocca library on 2026-11-25. **The PDF, supplements and the extracted full text are
  copyrighted and are not committed** (`.gitignore` covers `paper/` of this folder; see
  `paper/README.md`). Quote only what a review needs.
- Access and licence (`protocol/copyright.md`): class B (subscription; © 2026 ASAB, published by
  Elsevier, rights reservation printed; University of Milano-Bicocca library, 2026-11-25 and
  2026-11-27) | data: class C (CC BY 4.0, Zenodo 10.5281/zenodo.18200379). Local only: `paper/*`,
  `notes/01_reading_notes.md`, `data/raw/tableS2_S3_contrasts.csv`. Audit before every commit.
- Track: `systematic` — source: batch B02 (selection v0.3; Animal Behaviour drawn with
  `tools/journal_draw.py`, seed 20261125; October 2026; whole journal, no subfield filter; frame of
  11, rank 1, eligible on the title, no abstract indexed).
- Field: ethology
- Registry id: P003 — protocol version: 0.4
- Data availability as stated: "The data set and R script are provided as Supplementary Material.
  The data set is also available at https://doi.org/10.5281/zenodo.18200379." The Zenodo record
  is public (CC BY 4.0) and is in `data/raw/authors/`, committed. The supplement (R script,
  Tables S1–S3, Figures S1–S2, a 24-column copy of the dataset) is in
  `paper/ANBEH-D-26-00085_SuppMat/` since 2026-11-27, not committed.
- What the paper claims (two sentences; paraphrased since 2026-12-19, the authors' own sentences
  are quoted where they are discussed, in `notes/03_concerns.md` and `review.qmd`): fish cues
  reduced the newts' activity, and the reduction came earlier in dark water than in the control
  water, which the authors read as an interaction of predation risk and water colour that
  depends on time. They propose that newts anticipate the predator, whose activity peak would
  also come earlier in darker water.

## Design in one paragraph

Laboratory experiment on 53 male smooth newts (*Lissotriton vulgaris*) caught in five ponds in
southern Finland, May–June 2024. Between subjects: water colour (clear, medium, dark: 25, 165,
275 mg Pt/litre, by adding commercial humic acid) × olfactory cue (100 ml of water from a perch
tank, or aged water); 8 or 9 newts per cell, each tested once, alone, in a 30 × 25 cm arena.
Every run starts at 15:30, 30 min after the cue is added, and lasts 22 h: 22 half-hour video
sequences, one per hour, tracked with EthoVision. Responses per sequence: distance travelled, time
spent moving, mean distance to a feeder. Analysis as described: mixed models (glmmTMB) with the
three-way interaction colour × cue × time slot (time as a 22-level factor), random intercepts for
arena and for newt nested in site; normal errors on log(x + 1) distance, ordered beta for time
moving; likelihood ratio tests, backward selection, Tukey post hoc comparisons by slot (emmeans;
from the script: unadjusted for fish against no fish, over three colour pairs within a slot).
No estimate of any effect in the article; slot-wise contrasts with SE in supplementary Table S2.

## Files

- `paper/` — PDF(s), supplementary material, authors' code if any. Read-only.
- `notes/01_reading_notes.md` — section-by-section notes with page references. Local, gitignored
  (verbatim passages of a class B paper).
- `notes/02_methods_inventory.md` — protocol checklist A–H filled in.
- `notes/03_concerns.md` — one entry per concern, tagged confirmed / inferred / needs-data,
  mirrored as rows in `registry/issues.csv`.
- `notes/04_analysis_plan.md` — the shared specification for stages 3 (frequentist) and 4
  (Bayesian): estimands, family, structure, contrasts, priors; written before fitting.
- `correspondence/` — every message sent (`tools/send_email.py`) and received
  (`tools/fetch_email.py`), plus `contacts.md` with the log table.
- `data/raw/` — numbers as extracted from tables/figures (one CSV per table, with an
  `EXTRACTION_LOG.md` saying where each came from) or data received from the authors.
- `data/derived/` — tidy data and `*.json` for CmdStan, produced by `R/01_prepare_data.R`.
- `stan/` — `.stan` models, one per file, named by structure (`nb_crossover_order.stan`).
- `run_model.sh` — compiles with CmdStan and samples; draws go to `$FITS_DIR/<this dir>/<model>/`.
- `R/0x_*.R` — numbered scripts: prepare, consistency checks, post-process, figures.
  `R/00_parse_supplement.R` writes the local `data/raw/tableS2_S3_contrasts.csv` that block I reads.
  Stage 2: `R/01_prepare_data.R` (`data/derived/sequences.csv`), `R/04_reproduce_authors.R`
  (blocks J–M, `output/tables/reproduction_*.csv`; block U, 2026-12-20, the second file of
  the authors, `reproduction_U_*.csv`, skipped when the local files are absent, and
  `data/derived/sequences_second_file.csv`, local), `R/05_authors_model_checks.R` (blocks N–Q,
  `output/tables/checks_*.csv`, three figures); results read in `notes/05_reproduction_log.md`.
  Since 2026-11-29 these five scripts are in the R style of the root `CLAUDE.md`; the versions
  before that are in `R/legacy/` (same outputs; kept for reference, not run). `05` runs its
  cross-validation on parallel worker processes (`P003_CORES`, default all cores but one).
  Stage 3 (plan §8): `R/01_prepare_data.R` also writes `data/derived/design_M3.csv`,
  `design_columns.csv`, `folds.csv` and the tables `stage3_observed_T1_T2.csv`,
  `stage3_moving_by_distance.csv`; `R/06_fit_frequentist.R` (S1: block A, the authors' model,
  estimands on the cm scale, `output/tables/stage3_A_*.csv`; S2: blocks R, M, E, D, S, F, steps
  B and C, 19 more `stage3_*.csv` tables, figures `stage3_residuals.png` and
  `stage3_cue_ratio_by_hour.png`; `stage3_summary.csv` is the table to read first). Its
  functions are in `R/06_functions.R`, sourced by the script and by its worker processes
  (`P003_CORES`); stage 4 takes the estimand and score functions from there.
  Stage 4 (plan §8, S3): `stan/normal_spline_ar1.stan` (B), `twopart_lognormal_spline_ar1.stan`
  (C), `hmm2_spline_transitions.stan` (D); `R/01_prepare_data.R` also writes
  `data/derived/stan_data/<model>_<structure>.json` (10 files) and `stan_newts.csv`;
  `run_model.sh <model> <structure> [--prior-only] [--fold K] [--prior-scale X]` writes the
  draws to `$FITS_DIR/<art>/<model>/<model>_<suffix>_<chain>.csv`; `R/03_postprocess.R --prior`
  (functions in `R/03_functions.R`, which uses those of `R/06_functions.R`) writes
  `output/tables/stage4_prior_*.csv` (`stage4_prior_checks.csv` first) and
  `output/figures/stage4_prior_predictive.png`.
  Stage 4 (plan §8, S4): `run_all.sh` runs the 104 posterior runs through `run_model.sh` (9 on
  the full data, 90 on the folds, 5 of sensitivity; resumable; `P003_JOBS` runs side by side; a
  run with a divergent transition is done again at `adapt_delta` 0.99 and the first diagnose
  file kept as `*_diagnose_delta095.txt`). `rerun_longer.sh` (plan v1.9): the 12 runs that were
  outside the sampler thresholds, with 2,000 warmup and 4,000 sampling iterations per chain;
  first diagnose file kept as `*_diagnose_w1000.txt`. `Rscript <art>/R/03_postprocess.R` (no option)
  sources the main block, `R/03_posterior.R`: 19 tables `output/tables/stage4_*.csv`
  (`stage4_summary.csv` first, then `stage4_conditions.csv` and `stage4_comparison.csv`) and
  the figures `stage4_cue_ratio_by_hour.png`, `stage4_posterior_predictive.png`.
  `R/01_functions.R` holds T1 and T2, sourced by `01_prepare_data.R` and by `03_postprocess.R`.
  Check on one row (plan §7, v1.10): `R/01_prepare_data.R` also writes
  `stan_data/twopart_lognormal_spline_ar1_M3_s11.json`; after `run_model.sh
  twopart_lognormal_spline_ar1 M3_s11`, `R/07_check_row_s11.R` writes
  `output/tables/check_s11_summary.csv` and `check_s11_estimands.csv`.
- `output/figures`, `output/tables` — small artefacts only.
- `correspondence/` — what was sent to the authors and what came back, dated.
- `review.qmd` — the public review, complete since 2026-12-08 (protocol sections, stage 2,
  re-analysis, the models written out, H3 table); HTML and PDF. `draft: true` until the right
  of reply is satisfied.
- `primer.qmd`, `primer_it.qmd` — the plain-language companion, English and Italian, same
  tables as the review; HTML and PDF, `draft: true`.

## STATUS

### 2026-12-23 (later) — Stage 5: the authors' written answers in the concerns and the review; check on the row of newt s11
- Done, step 1 (commit `413420d`): the written answers of the corresponding author (our letter
  of 2026-11-28 annotated, received 2026-12-16; answers inside our letter of 2026-12-16,
  received 2026-12-17) are in `notes/03_concerns.md` (a header paragraph; a bullet "Answers" in
  14 entries; the other 9 named, with the reason for none: no question was put on them),
  `notes/02_methods_inventory.md` (B8, B9, C3 to C7, E3), `registry/issues.csv` (one sentence in
  the notes of three rows: time of day, perch, time moving) and `review.qmd` (ten edits: the
  paragraph on evidence tags; the boxes on humic acid, perch, time moving, untracked sequences
  and the family of the distance model; a paragraph on test days, with its numbers from
  `consistency_E_newts_day_by_cell.csv`; "What would settle the open points"; "Right of
  reply"). Drafted by Claude on scratch copies, applied as a patch and rendered by Alberto
  (review only, 22 pages); render checked. No severity and no tag changed: 23 entries, 23 rows.
- Done, step 2: the check on one row. `R/01_prepare_data.R` writes one more data file
  (`data/derived/stan_data/twopart_lognormal_spline_ar1_M3_s11.json`; its 17 earlier outputs
  unchanged, byte for byte); `R/07_check_row_s11.R`, new; plan v1.10 (one row in §7);
  `data/derived/DERIVATION_LOG.md`; `review.qmd` (a paragraph in "Data and estimands", its
  numbers in the setup chunk of the re-analysis, the plan version, one line in
  "Reproducibility"). Run by Alberto on 2026-12-23 (`run_model.sh twopart_lognormal_spline_ar1
  M3_s11`, 16:58, 184 s, then the script); his two tables are identical, byte for byte, to
  Claude's scratch run. Review rendered again (23 pages) and checked.
- Results of the check (`output/tables/check_s11_summary.csv`): the row is newt s11, slot 5
  (clear water, cue), distance 0 in the public dataset and no distance in the second file. C
  under M3 without it, against C with it, on the 10 headline rows of plan §6: stage 3, largest
  change of an estimate or limit 0.009 on the log scale (R clear 0.966 to 0.972); stage 4,
  largest change 0.08 (upper limit of G dark, 2.56 to 2.48), no change above 2.2 times its
  Monte Carlo SE; 0 of 20 intervals change side with respect to no effect; the run without the
  row is within the sampler thresholds (largest R-hat 1.0035, smallest tail ESS 1,379). With
  the row in, the script gives the estimands of stage 3 and stage 4 exactly. The four
  conditions of the rule hold: **the 104 runs are not repeated** and the analysis stays on the
  public dataset. `tools/quote_audit.py`: 377 words, as before.
- Decided (and why), by Alberto on 2026-12-23: (1) facts that fill something the paper does not
  state go into the review, marked "stated in writing by the corresponding author" with the
  date (two perch; minimal and maximum distance moved; light measured in the air, not in the
  water; tracking failures of unknown cause; first sequence at 15:30; body size not measured);
  his positions on the points raised (the recoding between two submissions, Table S3 as a
  mistake, the doubt on the adjustment, 75.209 as the right statistic) are in the concerns only
  and wait for his published reply. This narrows decision (2) of 2026-12-20. (2) No tag
  changes: an email is not the paper's material. (3) Centimetres kept on our evidence: he
  wrote millimetres on 2026-12-16 and on 2026-12-17 that millimetres do not fit, without
  writing cm. (4) A check on the row in place of the 104 runs, in this conversation; the
  thresholds of the rule (0.05 on the log scale at stage 3, 3 Monte Carlo SE at stage 4) stand.
  They were proposed by Claude after its scratch run, so the rule is not blind: plan §7 and
  the review say so. By Claude, for Alberto to overrule: the check covers C only (the
  conclusions rest on it), not B or D.
- Open questions: (a) how the tracking software derives "moving" under the two settings was
  not checked against its manual; the review says only that the settings do not give the rule.
  (b) The perch: together or in turn, and the water of each test day, from Blanchet through
  Secondi, by 2027-01-15. (c) The revised text is owed to the authors before publication
  (promises of 2026-12-08 and 2026-12-16): the review has changed twice since the copy they
  have. (d) When the corrected dataset is on Zenodo: block U and the check read the public
  copy, the qualifier and the two `major` entries on the deposit are looked at again. (e) Model
  training last checked off on 2026-11-28. (f) `notes/04_analysis_plan.md` line 148 still gives
  "the copy analysed is known only by inference" as a reason (open since 2026-12-23, earlier
  entry). (g) The primers are unchanged; they do not repeat the passages edited. (h) The
  patches and the scratch run were in the scratchpad and are not kept: the commits are the
  record, and the three commands of the check reproduce its tables.
- Dates in force: **2027-01-15**, movable, for the information still due (the perch only). No
  term for the response, no publication date.
- Next step: nothing until a message arrives or 2027-01-15. On a reply: fetch on every
  `*_SENT.md` of the paper, then what it changes. At the date, or when the perch answer is in:
  the revised review (and primer) rendered and sent to the authors, as promised. Done when the
  sent copy is filed.
- Open the next conversation with: `P003 correspondence: reply from Secondi`; at the date,
  `P003 correspondence: window closed` (2027-01-15, for the information only); to send the
  revised text, `P003 correspondence: send revised text`.

### 2026-12-23 — Stage 2 closed again: concerns, registry, inventory and review after block U
- Done: conversation opened on 2026-12-20, closed on 2026-12-23. One "Block U" bullet in six
  entries of `notes/03_concerns.md` (zero-distance sequences, untracked sequences, numbers
  within the paper, paper against dataset, Table S3, script and unsupplied file) and a header
  paragraph; a "Block U" sentence in the notes of the same six rows of `registry/issues.csv`;
  items A4, C4, C6, E1, E4 of `notes/02_methods_inventory.md`; 22 replacements in `review.qmd`.
  Drafted by Claude on scratch copies, read by Alberto as diffs, applied and rendered by Alberto
  on 2026-12-23 (review only: PDF of 22 pages, 21 on 2026-12-08). Render checked: Table 3 has
  the two rows of the second file, the new Table 5 (`tbl-copies`, which copy gives each
  published result) is on page 7, no link to a `.qmd` in the PDF, quality table unchanged in
  the freeze. `tools/quote_audit.py`: 377 words, as before. The primers are unchanged: they do
  not repeat these passages.
- Results (from `reproduction_U_*.csv`, as read by the review): no severity and no registry tag
  changed, 23 entries and 23 rows. Four statements go from `inferred` or `needs-data` to
  "confirmed on the second file (received from the authors, not public)": the content of the
  second file (71 of the 72 zeros), the cause of 75.113 against 75.209, what Table S3 is, and
  which copy gives which result. Public dataset: the statistic of the text and Table S2. Second
  file: Table 1 for the three responses, Table S3, the time-moving contrasts.
- Decided (and why), by Alberto on 2026-12-20: (1) the qualifier is written out each time,
  because `protocol/checklist.md` defines `confirmed` on the paper's own material; the
  definition is a row of `protocol/proposals.md` (2026-12-23, open). (2) The review states the
  facts about the files (received 2026-12-16 and 2026-12-17, not public until the deposit) and
  not his answers, which wait for the published reply. (3) His answers of 2026-12-16 on other
  entries are their own step. (4) "Right of reply" has one new sentence on the file; the rest
  of that paragraph is still that of 2026-12-08. (5) The zero-distance entry stays `major`
  until the deposit: with the public materials the three-way term is still P = 0.073. Also:
  the review no longer gives "the copy analysed is known only by inference" as a reason for
  re-analysing distance alone; the measurement argument is the reason left.
- Open questions: (a) `notes/04_analysis_plan.md` line 148 still gives that reason, as it stood
  when the plan was written: left as it is, or a row in its §7, Alberto's decision. (b) Stages
  3 and 4 used the public distances, with the zero of newt s11 that the second file has as
  missing: repeat the 104 runs or a check on that row (open since 2026-12-17). (c) His answers
  of 2026-12-16 by concern (cm, 5.19 days, two perch, EthoVision thresholds, light not
  measured, body size, cause of the lost sequences) are in no note, registry row or review
  text yet. (d) "Right of reply" does not say that the full text was sent on 2026-12-08.
  (e) Model training last checked off on 2026-11-28. (f) When the corrected dataset is on
  Zenodo: block U reads the public copy, the qualifier and the two `major` entries on the
  deposit are looked at again. (g) The draft and its apply script were in the scratchpad and
  are not kept: the commit is the record.
- Dates in force: **2027-01-15**, movable, for the information still due (the perch only). No
  term for the response, no publication date.
- Next step: Claude proposes, entry by entry, what the written answers of 2026-12-16 change in
  `notes/03_concerns.md`, `registry/issues.csv`, the inventory and `review.qmd` (source:
  `correspondence/2026-12-16_reply_secondi_RECEIVED.md` and his Word file, both local; only
  what he wrote himself is used); Alberto decides each, and decides (b). Done when each answer
  has either a line in its entry or a stated reason for none.
- Open the next conversation with: `P003 stage 5: the authors' answers of 2026-12-16 in the
  concerns and the review`; if he writes first, `P003 correspondence: reply from Secondi`.

### 2026-12-20 — Stage 2, block U: Table 1 and Table S3 reproduced on the second file
- Done: `R/01_prepare_data.R` reads the second file the authors' script reads (received
  2026-12-17) and writes `data/derived/sequences_second_file.csv` (local, new `.gitignore`
  line); `R/04_reproduce_authors.R` has block U, after the summary of blocks J–M, with its own
  `output/tables/reproduction_U_*.csv` (five tables, `reproduction_U_summary.csv` first).
  Without the two local files both scripts run as before and block U is skipped. Run by Alberto
  on 2026-12-20; his five tables are identical, byte for byte, to Claude's scratch run, and
  every earlier output of the two scripts is unchanged (compared on the scratch run). Read in
  `notes/05_reproduction_log.md`, section "Block U"; `data/derived/DERIVATION_LOG.md` has the
  new file.
- Results (from `reproduction_U_summary.csv`): the second file is identical to the public
  dataset wherever both have a value; one distance lost (newt s11, slot 5, 0 on Zenodo).
  Three-way term on 1,127 rows: distance 75.209, time moving 62.697 (P = 0.0208), both the
  statistics of Table 1. Table S3 is the distance model on the second file (198 of 198
  contrasts, largest difference in estimate 0.0006) and not its time-moving model (correlation
  0.64). The 198 time-moving contrasts he sent on 2026-12-16 are reproduced on the second file
  (largest difference 0.00002). Distance to the feeder: the seven statistics of Table 1 to
  0.001 (2.73 on the public dataset). Table S2 and the 75.113 of the text stay with the public
  dataset.
- Decided (and why): (1) block U sits after the summary of J–M and has its own summary, so
  that the committed tables do not depend on files that are not public. (2) The U tables are
  committed (Alberto, 2026-12-20): they hold our counts and comparisons, no row of his files.
  (3) The arena label takes the public spelling ("Arena 1"; "Arena1" in the second file); the
  labels of his spreadsheet have non-breaking spaces, replaced on reading. (4) The feeder
  sequence was added to the three comparisons planned, since Table 1 holds it.
- Open questions: (a) concerns, registry of issues and review are unchanged: open question (a)
  of 2026-12-17 can go from `inferred` to `confirmed`, the feeder row and the 75.209 row of the
  review change, and the review must say that the second file is not yet public. (b) Stages 3
  and 4 used the public distances, with the zero of newt s11 that the second file has as
  missing: repeat the 104 runs or a check on that row, Alberto's decision. (c) Model training
  last checked off on 2026-11-28: to check again (entry of 2026-12-19, point 4). (d) The
  perch, the summary of the call, the PDF links: as in the entries of 2026-12-17 and 2026-12-09.
- Dates in force: **2027-01-15**, movable, for the information still due (the perch only). No
  term for the response, no publication date.
- Next step: Claude proposes, concern by concern, the changes that block U brings to
  `notes/03_concerns.md`, `registry/issues.csv`, `notes/02_methods_inventory.md` and the
  stage 2 section of `review.qmd` (and the primers where they repeat it); Alberto decides each,
  then renders. Done when concerns and registry agree and the review reads from the U tables.
- Open the next conversation with: `P003 stage 2: concerns and review after the second file`;
  if he writes first, `P003 correspondence: reply from Secondi`.

### 2026-12-19 — Repository unit: copyright rule applied again; no change to the review
- Entry written in a `repo:` conversation (the proposals of `protocol/proposals.md`, with
  Alberto), because it changed three files of this folder.
- Done: `tools/quote_audit.py` now also reads the PDF in reading order. The paper is set in two
  columns, and the layout text alone missed the sentences that run over a line end: the count
  for this folder was 320 words and is 483 by the corrected audit, above the 400 of
  `copyright.md` §3. Brought to 377 by paraphrasing passages repeated outside the criticism:
  the "What the paper claims" line of the Paper block above, the data availability statement in
  `correspondence/contacts.md` and in `notes/02_methods_inventory.md` (A4; C1 and G2 reworded).
  `review.qmd`, the primers and `notes/03_concerns.md` are untouched. `copyright.md` is v1.1
  (reading with the assistant, six conditions); the local paths of this paper are in
  `protocol/local_zone.txt`.
- Decided (and why): the cuts were made in working files, not in the criticism, because a
  quotation there is discussed and one here only repeats.
- Open questions: (1) the margin under 400 is 23 words: a new quotation in the review or the
  concerns replaces another; (2) `python3 tools/quote_check.py <dir>` lists the quotations with
  their page and those not found in the paper: to be read before publication (stage 5);
  (3) the history before 2026-11-28 still holds the reading notes and the whole Tables S2–S3
  (Alberto's decision, `proposals.md`); (4) the date on which model training was last checked
  off is 2026-11-28 (`copyright.md` §2.3, condition 1): to be checked again and written on
  the "Access and licence" line.
- Dates in force, next step and opening line: unchanged from the entry of 2026-12-17 below.

### 2026-12-17 — Correspondence: Secondi answers the questions and sends the second data file
- Done: two replies and one older message filed (local), two letters sent by Alberto to Secondi
  alone (2026-12-16, 19:00; 2026-12-17, 23:37). `correspondence/`: `2026-12-03_reply_secondi_RECEIVED.md`
  (logistics of the call, found at this fetch), `2026-12-16_reply_secondi_RECEIVED.md`,
  `2026-12-16_answer_SENT.md`, `2026-12-17_reply_secondi_RECEIVED.md`,
  `2026-12-17_acknowledgement_SENT.md`. Log rows in `contacts.md`, registry
  (`authors_contacted`, `reply_received`; status unchanged). Three files in `data/raw/authors/`
  (local, new `.gitignore` lines), hashed in `RECEIVED_LOG.md`: his answers written into our
  letter of 2026-11-28 (Word), the contrasts of time spent moving (two sheets, 66 and 132 rows,
  only the structure looked at), and `2026-12-17_VideotrackingData-reprise-time_moving.xlsx`,
  the second file the script reads.
- The data file against the Zenodo copy (Claude, scratch, counts and values only, no model): same
  1,166 sequences; time moving missing in 39 and 0 in 71 (Zenodo 110 and none); distance missing
  in 39 and 0 in 71 (Zenodo 38 and 72); feeder missing in 39 (36); every value present in both is
  identical. One distance differs: newt s11, sequence 5 (19:30, clear water, cue), 0 on Zenodo,
  missing here. So the 39 discards of the text are this file's.
- What he answered, by concern (nothing changed in the notes, the registry of issues or the
  review: that is for the stages). Time moving: recoded after the Zenodo deposit, between two
  submissions; his counts in words (72 missing, 34 zeros) are not those of either file.
  Table S3: a mistake, acknowledged. Multiple comparisons: a correction was intended, and he
  doubts that the code applied it. Unit: millimetres do not fit, he agrees; cm stays. 75.209 is
  the statistic he holds right. 22 sequences; 5.19 days; every run from 15:30. EthoVision:
  minimal distance moved 1.5 cm, maximum 3 cm; he thinks these are what defines moving, no
  velocity threshold given. Light not measured in the water of the arenas. Body size not
  measured, as far as he remembers. Lost sequences: tracking failure, cause unknown. Perch: two;
  he was not there and will ask Blanchet which fish and water served on which day.
- Decided (and why), by Alberto, by sending the letters: (1) to Secondi alone, as his own two
  messages were. (2) His files are not shared until the corrected dataset is on Zenodo, which he
  says he will do; the review then cites that version. (3) The question on the perch goes last
  and names the concern, as the least important. New promise: the review states that treatments
  were mixed over the test days (checked on the Zenodo file: cue and no cue on every day).
- Open questions: (a) **inferred, to test at stage 2**: Table S3 is the distance model on the
  second file, since the one changed distance is in the cell (clear, cue, 1900) of the three
  contrasts by which S3 differs from S2; the same file may give 75.209 and 62.697 in Table 1.
  (b) Stages 3 and 4 used the Zenodo distances: with one zero now missing, whether the 104 runs
  are repeated or a check on that row is enough is Alberto's decision, after stage 2. (c) The
  perch, from Blanchet through him. (d) The summary of the call is still not confirmed in
  writing; the facts he has now written himself can be used. (e) He has read the primer and not
  yet the review: the replies filed here are not the response to be published. (f) The letter
  of 2026-12-08 went out with an unfilled marker in the signature (`protocol/proposals.md`).
  Those of the entry of 2026-12-09 on the PDF links stand.
- Dates in force: **2027-01-15**, movable, for the information still due (the perch only). No
  term for the response, no publication date.
- Next step: stage 2 on the second file. Claude extends `R/01_prepare_data.R` and
  `R/04_reproduce_authors.R` to read it and to compare: the three-way statistics with Table 1
  (75.209, 62.697), the distance contrasts with Table S3, the time-moving contrasts with the
  spreadsheet he sent; Alberto runs them. The file is local, so the committed code must run
  without it until it is on Zenodo. Done when each of the three comparisons has a row in
  `output/tables/` and `notes/05_reproduction_log.md`. Then the concerns, the registry of issues
  and the review in their own step.
- Open the next conversation with: `P003 stage 2: reproduce on the authors' data`; if he writes
  first, `P003 correspondence: reply from Secondi`.

### 2026-12-09 — Correspondence: summary of the call and full text sent on 2026-12-08, recorded
- Done: one message to Secondi (Cc Blanchet, Loehr, Arzel) went out on 2026-12-08 at 17:47 CET,
  in the thread of his reply of 2026-12-02: `correspondence/2026-12-08_call_summary_and_full_text_SENT.md`
  (local; the `Sent:` line of the send script is its last line). Attached: the summary of the
  call of 2026-12-03, the R script of the supplement, the review (21 pages) and the English
  primer (3 pages), the two PDFs being the renders of 2026-12-08 (17:34 and 17:22) from the
  source at `e34d251`; copies and `SHA256SUMS` in `correspondence/attachments/` (local, new
  `.gitignore` line), checksums verified on 2026-12-09. The conversation that prepared and
  sent it closed without its record; written on 2026-12-09: the Log row in `contacts.md`, the
  registry (`authors_contacted`; status `draft` → `authors-contacted`, as `registry/README.md`
  has it once the draft is with the authors), this entry.
- Decided (and why), by Alberto, by sending the letter as drafted: (1) the summary of the call
  and the full text go together, since the text was nearly finished. (2) The text is sent
  before the information requested, with a new promise: what arrives by 2027-01-15 (or later
  on request) is worked into the review and the revised text is sent to the authors again
  before publication. (3) No term for their response and no publication date, as promised on
  2026-11-30; the letter asks roughly when he expects to respond. (4) The R script of the
  supplement attached, an exception to `protocol/copyright.md` (class B supplement): the
  authors' own file, to its authors only. (5) The Italian primer not attached.
- Open questions: the PDFs went out as rendered on 2026-12-08, so the links between the review
  and the primers open nothing in them and the review's first note offers an Italian version
  the authors do not have; to settle before the revised text is sent, not before. The summary
  of the call is not confirmed by Secondi: nothing from the call is used or quoted until he
  confirms it in writing. The Log holds messages only, so the call of 2026-12-03 has no row
  (proposal of 2026-11-30, open). Those of the entry below stand.
- Dates in force: information from Secondi by **2027-01-15**, movable. No reply window, no
  publication date; publication waits for their response to the full text, or for a date
  agreed with them.
- Next step: nothing until a message arrives or 2027-01-15. On a reply: fetch on every
  `*_SENT.md` of the paper, then the table of what it changes. The links in the PDFs and the
  Italian terms of the primer can be settled meanwhile in `P003 stage 5: links between the
  pages in the PDFs`.
- Open the next conversation with: `P003 correspondence: reply from Secondi`; at the date,
  `P003 correspondence: window closed` (2027-01-15, for the information only).

### 2026-12-08 — Stage 5, write-up: review and the two primers drafted and rendered (HTML)
- Done: `review.qmd` rewritten in full by Claude (about 2,060 lines): Summary and verdict,
  quality table, the six protocol sections with the 23 registry concerns and their tags, the
  stage 2 section (unchanged but for its helpers, moved to one setup chunk), Re-analysis
  (estimands as displayed equations with "where" lists, the four steps, stage 3, stage 4, the
  three conditions, the table of plan §6, prior sensitivity, scores, the two stage 4 figures,
  limits), The models written out (the chunk `fig-model-dags-p003` untouched), What the
  estimates mean (H3), What would settle the open points, Minor, Right of reply,
  Reproducibility. `primer.qmd` and `primer_it.qmd`, new. Every number is read from
  `output/tables/` or `data/raw/` by chunks; Claude ran every chunk and inline expression of the
  three files in scratch (no error) and read each value against its sentence. Rendered by
  Alberto on 2026-12-08 (review 17:03, primers 17:18; HTML); `render-check` followed on the
  three: no missing value, no unevaluated code, no unresolved reference, the four model graphs
  unchanged. One defect found by Alberto in the first render and corrected: inside a bullet, a
  source line that began with an inline value printing "0" followed by a full stop was read as
  a numbered list; four such line breaks moved. `tools/quote_audit.py`: 320 verbatim words
  (limit 400). Registry status `reanalysis` → `draft`; no new concern, `registry/issues.csv`
  unchanged (23 rows).
- Decided (and why): Alberto read the review and raised nothing but the list defect, so the
  following, proposed by Claude, stand until he says otherwise. (1) Verdict: "conclusions not
  supported" for the timing claim and its reading as anticipation, "major concerns" overall;
  the one positive statement is the large early reduction in dark water. (2) Tags of the three
  re-analysis results: dark-water evening effect confirmed (it holds in every fit); clear and
  medium not determined, confirmed; dark against clear in size and time course inferred (it
  depends on the cue-term prior). (3) Open question (c): the text says the two stages do not
  agree under the planned prior, shows the gap shrinking as the prior widens, and reports both
  side by side. (4) E6 and the heteroscedasticity stay results of the re-analysis, no registry
  rows. (5) New title and description; date left at 2026-11-25. (6) Right of reply: the
  exchange in our own words; nothing from the call of 2026-12-03 is used, and Claude did not
  open the call files. (7) Primers: both analyses (maximum likelihood, planned prior) are given
  for Q and G in dark water, the prior described as a cautious assumption against very large
  effects; the Italian primer drafted now at Alberto's request, not after the reply as for P001.
- Later the same day, after the commit of the drafts (`P003 stage 5` continued at Alberto's
  request): PDF format blocks added to the three pages (those of the P001 review and primers:
  XeLaTeX, A4, TeX Gyre Pagella, `fig-pos: H` and small longtables in the review). Rendered by
  Alberto at 17:22 (review again at 17:26, 17:32 and 17:34: 21 pages; primers 3 pages each); Claude read every page as a raster.
  Three defects of the review's PDF corrected in the source: the table of the four steps had no
  caption and took number 7 in the PDF only (now captioned, `tbl-steps`, so HTML and PDF number
  the tables alike, 1 to 13); the headers of the conditions table and of the quality table ran
  into each other (new helpers: `padded_kable`, as `kb` in P001, for the first;
  `set_column_widths`, which writes the dashes of the pipe table, for the second, where
  padding was not enough).
  Then the opening note of the review links to the two primers (as in P001).
- Open questions: Italian terms of the primer for Alberto to check
  (tritone punteggiato, pesce persico, prova). In the PDFs the links between the three pages
  point to `primer.qmd`, `primer_it.qmd` and `review.qmd` as written and open nothing (in the
  HTML they resolve); to settle before the PDFs go to the authors.
  Carried over: the second data file and the seven requests; the 0.1 gap in Table 1; which copy
  gives Table S3; R² of the ordered beta model; history before `daba5a5`; Table S1 and Figure
  S2; in DAG panel C the edge from τ_z to π; a gamma model as stage 4 model (parked).
- Dates in force: information requested from Secondi by **2027-01-15**, movable. No reply
  window, no publication date.
- Next step: the summary of the call (its own unit). Then, for publication: the links
  between the pages in the PDFs, a last render, full text (the three PDFs) sent to the authors. Done
  when the sent copy is filed.
- Open the next conversation with:
  `P003 correspondence: send summary of the call of 2026-12-03`; then
  `P003 stage 5: render and publish`.

<!-- Update at the end of every session. Newest entry first. -->

### 2026-12-04 — Stage 4, S4 closed: the 12 runs done again with longer chains; all 104 within the thresholds
- Done: `rerun_longer.sh` (new, plan v1.9) run by Alberto on 2026-12-03 (the 12 runs ended between 23:08 and 23:47), then
  `R/03_postprocess.R` (tables written 2026-12-04, 08:14). The 12 runs now have 16,000 draws
  (2,000 warmup, 4,000 sampling per chain), the other 92 have 4,000. This entry replaces the
  numbers of the entry below where they differ; the tables of the first runs are in `7b7db77`.
  - Sampler (`stage4_runs.csv`): **104 of 104 runs within the thresholds**; no divergent
    transition, no run at 0.99. In the 12: largest R-hat 1.002; smallest tail ESS 702 (sigma,
    C M2 fold 5). Over all runs: largest R-hat 1.009, smallest bulk ESS 621, tail ESS 404.
  - Conditions for D (`stage4_conditions.csv`): 1 sampling **met** (11 of 11; largest R-hat
    1.009); 2 prediction not met (D − C +22.6, SE 36.3, ratio 0.62); 3 posterior predictive
    not met (T2: data 0.398, replicates 0.148 to 0.304; T1 inside). The conclusions rest on C.
    C, reported only: condition 1 met (11 of 11), condition 3 not met (T1 and T2 outside).
  - Sensitivity, G dark (`stage4_sensitivity.csv`): C planned 1.16 (−0.23 to 2.56), × 2 **1.59
    (−0.02 to 3.16)**, × 4 1.80 (0.07 to 3.45); D planned 0.65 (−0.02 to 1.34), × 2 0.82 (0.03
    to 1.62), × 4 0.88 (0.10 to 1.70). So in C the interval excludes 0 only at × 4 (the first,
    unconverged × 2 run had 0.01 to 3.17); in D at × 2 and × 4. Stage 3 against stage 4 for C at
    × 2: largest gap 0.33 (G dark), median 0.21.
  - E6: C M3 − M1 −0.4 (SE 2.4); D M1 − M0 +0.8 (6.3), M2 − M1 −3.7 (4.7), M3 − M2 +1.7 (1.6),
    M3 − M1 −2.0 (4.3); the others as below. The estimands under the planned priors (full-data
    runs under M3) are unchanged: those runs were not among the 12.
- Decided (and why): nothing new; plan v1.9 §7 has the rerun and says it was not blind.
- Open questions: (b) to (e) of the entry below, unchanged; (a) is closed.
- Dates in force: information requested from Secondi by **2027-01-15**, movable.
- Next step: stage 5, `review.qmd`: the table of plan §6 from `stage4_comparison.csv`, the
  conditions, the sensitivity, the two figures; render, `render-check`. Done when the review
  renders with every number read from `output/tables/`.
- Open the next conversation with: `P003 stage 5: write-up`; for the call,
  `P003 correspondence: send summary of the call of 2026-12-03`.

### 2026-12-03 (night) — Stage 4, S4 done: 104 runs, the three conditions read; conclusions rest on C
- Done: `run_all.sh`, new (104 runs through `run_model.sh`, `P003_JOBS` side by side, resumable,
  one rerun at adapt_delta 0.99 after a divergence). `R/03_posterior.R`, new (the main block,
  sourced by `R/03_postprocess.R` when `--prior` is absent). `R/03_functions.R` extended.
  `R/01_functions.R`, new (T1 and T2, moved unchanged out of `R/01_prepare_data.R`; its 17
  outputs sha256-identical in a scratch run). Plan v1.8 (§7, ten points, written with the
  scripts and before the runs). Written by Claude and tried on scratch short chains (300
  warmup, 250 draws, outputs in the scratchpad only). Run in the tree by Alberto on 2026-12-03:
  `run_all.sh`, then `R/03_postprocess.R` (tables written 22:31). 19 tables
  `output/tables/stage4_*.csv` (read `stage4_summary.csv` first) and two figures. All numbers
  below are from those files.
  - Sampler (`stage4_runs.csv`): 104 runs, 4 chains, 4,000 draws each; no divergent transition
    in any run, so no rerun at 0.99; no iteration at the maximum tree depth; smallest E-BFMI
    0.50. 92 of 104 runs within the thresholds of plan §5. The 12 outside: R-hat of tau in five
    D runs (1.010 to 1.016; M3 fold 2, M0 folds 3 and 7, M1 fold 7, M2 fold 10) and of beta[19]
    in D M3 × 4 (1.011); tail ESS of sigma or tau in five C runs (M1 full 387; M3 fold 1 362;
    M1 fold 3 369; M2 fold 4 290; M2 fold 5 117, R-hat 1.011); **C M3 × 2: R-hat 1.034, bulk
    ESS 139, tail ESS 32, all on sigma**. Full-data runs under M3: B, C and D all within.
  - The three conditions for D (`stage4_conditions.csv`): **none met**. 1 sampling: 10 of 11
    runs (M3 fold 2, R-hat of tau 1.0102 against below 1.01). 2 prediction: 10-fold log score
    D − C +22.7, SE 36.3, ratio 0.63 (needed 2). 3 posterior predictive: T1 data 0.464,
    replicates 0.459 to 0.541 (inside); T2 data 0.398, replicates 0.148 to 0.304 (outside).
    By plan §5 the conclusions rest on C with the spline, D reported as it is. For C, reported
    only: condition 1 not met (M3 fold 1, tail ESS of sigma 362); T1 replicates 0.303 to 0.372
    and T2 0.174 to 0.380, data outside both.
  - Estimands under M3, posterior median and central 95 % interval (`stage4_comparison.csv`).
    Evening R: C clear 0.77 (0.33–1.92), medium 0.58 (0.20–1.66), dark 0.23 (0.08–0.64); D 0.72
    (0.46–1.11), 0.64 (0.38–1.00), 0.22 (0.13–0.39). Q dark: C 0.31 (0.09–1.04), D 0.30
    (0.17–0.60). F dark: C 0.97 (−0.12 to 2.06), D 0.47 (−0.07 to 1.07). G dark: C 1.16 (−0.23
    to 2.56), D 0.65 (−0.02 to 1.34). t* in dark water in the evening window: share of draws B
    0.975, C 0.87, D 0.83 (`stage4_deepest_hour.csv`).
  - Stage 3 against stage 4 (`stage4_against_stage3.csv`): C under the planned prior, largest
    gap 0.76 on the log scale (G dark 1.92 against 1.16), median absolute gap 0.43; with the
    SDs × 4, largest 0.22, median 0.12 (G dark 1.80, 0.07 to 3.45); × 2, G dark 1.61 (0.01 to
    3.17), from the run that did not converge. D: G dark 0.82 (0.03 to 1.62) at × 2, 0.89 (0.11
    to 1.74) at × 4, 0.54 (−0.18 to 1.27) with one active-state mean. The scratch values of the
    S3 entry are confirmed: the interval of G dark includes 0 under N(0, 1.5) and excludes it
    under the wider priors, in C and in D.
  - E6, 10-fold log score between mean structures (`stage4_score_differences.csv`): C, M1 − M0
    +0.4 (SE 2.3), M2 − M1 −2.7 (1.0), M3 − M2 +2.3 (2.2), M3 − M1 −0.3 (2.4); D, +0.9 (6.3),
    −3.7 (4.8), +1.8 (1.6), −1.9 (4.2). No mean structure predicts better than M0 by 2 SE.
    PSIS-LOO, newts with Pareto k above 0.7, M0 to M3: C 0, 0, 0, 1; D 1, 3, 4, 6.
  - Replicated datasets, by cell and window (decide nothing): share above 100 cm, C 18 of 18
    inside, D 17 of 18; share of zeros, C 18 of 18, D 13 of 18.
  - `tools/quote_audit.py`: 288 verbatim words (limit 400). Registry unchanged (`reanalysis`);
    no new concern. `.gitignore`: `**/correspondence/*_brief.pdf` added (call papers stay
    local; the glossary for the call, md and PDF, is in `correspondence/`, not committed).
- Decided (and why): the ten points of plan §7 v1.8, by Claude, each for Alberto to overrule
  (divergence rule on every run; posterior median; log score as the log of the posterior mean
  density per newt; condition 1 on a fixed list of variables, constants skipped, t* allowed no
  tail ESS; 1,000 replicates; the gap between the stages reported without a threshold).
  Condition 1 is read as written: 1.0102 is not below 1.01. It changes nothing, since
  conditions 2 and 3 fail by a wide margin.
- Decided by Alberto, 2026-12-03 (night), after reading the results above: the 12 runs are
  done again with 2,000 warmup and 4,000 sampling iterations per chain, same seeds
  (`rerun_longer.sh`, new; plan v1.9, §7; first diagnose files kept as `_diagnose_w1000.txt`).
  The numbers of this entry are those of the first runs, committed before the rerun.
- Open questions (Alberto): (a) the 12 runs outside the thresholds (decided, see above). The plan allows one rerun
  for divergences only. Proposal by Claude: run the 12 again with longer chains (2,000 warmup,
  4,000 draws), as a deviation logged in plan §7, before the write-up; C M3 × 2 is the one
  that matters, its numbers should not be quoted as they are. (b) sigma in C (and the residual
  SD in B, 0.30, 0.02 to 0.47) is weakly separated from the AR(1) SD; this is the source of
  the low tail ESS and belongs in the review's diagnostics. (c) How the review words the
  dependence of F and G in dark water on the cue prior (plan §6 expected agreement of the two
  stages; it holds only at × 4). (d) A gamma model with log link as main model instead of the
  lognormal: asked by Alberto on 2026-12-03; stage 3 sensitivity (d) already has it for R and
  Q; as a stage 4 model it would be a plan change; parked. (e) Carried over unchanged:
  whether E6 and the heteroscedasticity become concerns; the second data file and the seven
  requests; the 0.1 gap in Table 1; which copy gives Table S3; R² of the ordered beta model;
  history before `daba5a5`; Table S1 and Figure S2; in DAG panel C the edge from τ_z to π.
- Dates in force: the call with Secondi was set for 2026-12-03, 15:00 CET (its summary is its
  own unit); information requested from him by **2027-01-15**, movable. No reply window, no
  publication date.
- Next step: stage 5. First, if Alberto agrees to (a), the 12 reruns (an option of
  `run_all.sh` or 12 calls of `run_model.sh` with `--warmup 2000 --sampling 4000`, plan §7
  row) and `Rscript <art>/R/03_postprocess.R` again. Then `review.qmd`: the table of plan §6
  from `stage4_comparison.csv`, the conditions, the sensitivity, the two figures; render,
  `render-check`. Done when the review renders with every number read from `output/tables/`.
- Open the next conversation with: `P003 stage 5: write-up`; for the call,
  `P003 correspondence: send summary of the call of 2026-12-03`.

### 2026-12-03 — Stage 4, S3 done: three Stan programs, data, prior predictive; priors changed (plan v1.6)
- Done: `stan/normal_spline_ar1.stan` (B), `stan/twopart_lognormal_spline_ar1.stan` (C),
  `stan/hmm2_spline_transitions.stan` (D), one program for M0–M3 (the design of the 132 cells
  is data). `R/01_prepare_data.R`: stage 4 block (10 JSON files in `data/derived/stan_data/`,
  `stan_newts.csv`); the files of stages 2–3 are unchanged (sha256 checked before and after).
  `run_model.sh` rewritten (`<model> <structure>`, `--prior-only`, `--fold`, `--prior-scale`,
  9 significant figures, `SKIP_DONE`). `R/03_functions.R`, new; `R/03_postprocess.R --prior`.
  Chunk `fig-model-dags-p003` in `review.qmd` (four panels). Plan v1.5 and v1.6 (§3b.2 E4 and E5
  in symbols, §3b.5, §5 priors, three rows in §7; the v1.3 and v1.4 rows, which sat under the §8
  table, moved back into §7). `DERIVATION_LOG.md`. Written by Claude with scratch runs; run in
  the tree on 2026-12-03 by Alberto (prior runs and a render at 10:06–10:07) and again by
  Claude at his request (10:09–10:10, same seeds, draws overwritten). All numbers below are in
  `output/tables/stage4_prior_checks.csv` unless marked as scratch.
  - The four checks of S3. (1) The three programs compile; prior-only runs under M3: 0
    divergent, largest R-hat 1.004, smallest bulk ESS 2,434. (2) Generated quantities, Stan
    against R (cell means, E1–E3, t*, density of each newt's series): largest difference
    1.3e-05 (B), 1.6e-07 (C), 9.9e-08 (D), limit 1e-4
    (`stage4_prior_generated_quantities.csv`). (3) Forward algorithm against the sum over 64
    state paths, 265 series of six slots: 4.4e-12. (4) Prior predictive, share inside the
    plan's ranges in the evening, night and morning windows: cell means in 1–10,000 cm B 0.69,
    0.69, 0.68; C 0.71, 0.72, 0.71; D 0.76, 0.75, 0.76; R in 0.01–100 B 1.00, 0.99, 0.99; C
    1.00, 1.00, 1.00; D 0.94, 0.94, 0.94 (`stage4_prior_predictive.csv`,
    `output/figures/stage4_prior_predictive.png`).
  - A defect found by check (2) and corrected: t* taken from `sort_indices_asc` on a matrix
    row was wrong in most draws; replaced by a loop in the three files (plan §7).
  - `tools/quote_audit.py`: 288 verbatim words (limit 400). Registry unchanged (`reanalysis`);
    no new concern.
- Decided (and why): **priors of the spline coefficients on the values of each broken line at
  t = 0, 8, 13, 21, by Alberto, 2026-12-02**, on Claude's proposal, because under the first
  priors (level and slope terms) B and C failed the prior predictive check in the morning
  window (cell means 0.42 and 0.44; R 0.52 and 0.53). The change is not blind: Claude had seen
  scratch posteriors before proposing it, and plan §7 (v1.6) says so. The nine points of plan
  §7 v1.5 by Claude (data layout, seeds, replicates, the reading of "mostly" as more than half,
  the 1e-4 rule), each for Alberto to overrule before S4.
- To keep in mind for S4, **scratch values, not in any file** (the scratchpad was cleared; S4
  reproduces them): under the v1.6 priors the full-data runs under M3 took about 3 minutes
  each, no divergence. Stage 4 does not agree with stage 3 to "a few percent" as plan §6
  expects: C, evening R clear 0.77 against 0.97, dark 0.23 against 0.15; G dark 1.16 (−0.23 to
  2.56) against 1.92 (0.27 to 3.52); B and D alike in direction. With the cue-term SDs
  multiplied by 4, C returns to stage 3 (G dark 1.80, 0.07 to 3.45): the gap is the prior
  N(0, 1.5) on the cue terms, not the code. The standard errors of the dark-water cue terms are
  about 1 on the log scale, so that prior is not weak for these data, and the conclusion on
  the time course in dark water is sensitive to it.
- Open questions (Alberto): (a) Decided by Alberto on 2026-12-03: D keeps the knot-value
  priors, although it had passed the check under the first ones, so that C and D differ by
  the model and not by the kind of prior. (b) Decided by Alberto on 2026-12-03, after the commit of S3: the
  cue prior stays N(0, 1.5) and the sensitivity runs are both × 2 and × 4 (plan v1.7, §7). (c) The
  sentence of plan §6 on the expected agreement of the two stages is left as written; the
  review will have to say that it did not hold. (d) The functions of T1 and T2 are inside
  `R/01_prepare_data.R`; S4 needs them in a functions file. Carried over unchanged: whether E6
  and the heteroscedasticity become concerns; the second data file and the seven requests; the
  0.1 gap in Table 1; which copy gives Table S3; R² of the ordered beta model; history before
  `daba5a5`; Table S1 and Figure S2.
- Render: Alberto rendered `review.qmd` at 10:07 (HTML; the 90-byte draft page is expected).
  After that render Claude changed the chunk (in panel D the node u moved off the edge from κ;
  in panel C the label of the zero indicator shortened), so **the review must be rendered once
  more**, and the stale tracked file `_freeze/<art>/review/figure-html/fig-model-dags-1.png`
  (the template's chunk label) removed with `git rm`. Done by Alberto at 10:16 and committed
  (`6e788fc`); the four panels checked by Claude afterwards. Left for the write-up: in panel C
  the edge from τ_z to π touches the node of the zero-part predictor.
- Dates in force: call with Secondi **2026-12-03, 15:00 CET**; information requested from him by
  **2027-01-15**, movable. No reply window, no publication date.
- Next step: S4 of plan §8. Claude writes `run_all.sh` (9 full and 90 fold runs, the two
  sensitivity runs, resumable with `SKIP_DONE=1`) and the main block of `R/03_postprocess.R`
  (diagnostics, the three conditions, estimands, scores, the tables of plan §6). Alberto runs
  `./<art>/run_all.sh` and `Rscript <art>/R/03_postprocess.R`. Done when the thresholds of
  plan §5 are read for every run and stage 3 is set against stage 4 as plan §6 asks.
- Open the next conversation with: `P003 stage 4: runs and post-processing`; after the call,
  `P003 correspondence: send summary of the call of 2026-12-03`.

### 2026-12-02 (night) — Stage 3, S2 done: steps B and C fitted; stage 3 closed
- Done: `R/06_functions.R`, new (estimands, designs, quadrature, covariance of a newt's series,
  fits, draws, scores). `R/06_fit_frequentist.R`: block A as committed, then blocks R, M, E, D,
  S, F. Plan v1.4 (one row in §7, eight points). Prepared by Claude with scratch runs; run by
  Alberto on 2026-12-02 (about 1.5 minutes on 11 workers); every table and both figures in the
  tree are byte-identical to the scratch run, the three `stage3_A_*` tables to commit 35fc67b,
  `sequences.csv` unchanged. A serial run (`P003_CORES=1`) gave the same tables in scratch. All
  numbers below are in `output/tables/stage3_summary.csv` unless a file is named.
  - The three checks of S2. (1) The 10 fits of B and C (M0–M3 and cell means, R1) and the zero
    part converge with a positive-definite Hessian, no SD at the boundary; 0 of 100 fold fits
    not converged. (2) M3 against the 132 cell means, 10-fold log score: +65.3 (SE 16.4) in B,
    +73.2 (SE 14.4) in C; AIC lower by 72.2 and 86.5. (3) C, whole run, six cells: share of
    zeros observed 0.005 to 0.108, fitted 0.023 to 0.154, largest absolute difference 0.046;
    fitted mean distance 1.17 to 2.06 times the observed (B: 1.60 to 3.02).
  - Random structures under M3. The unstructured random slopes fail in B R2, B R3 and C R3 and
    are refitted diagonal; C R2 converges unstructured. Log score minus R1: B R0 −116.1 (SE
    19.7), B R2 −107.5 (16.9), B R3 0.0; C R0 −138.6 (21.9), C R2 −41.6 (16.6), C R3 0.0 (R3
    diagonal has three slope SDs at the boundary and is R1). **R1 goes on.**
  - Code checks: the authors' model refitted with cell-means columns has the likelihood of
    block A (difference 1.8e-08); the log-likelihoods of B and C (M3) recomputed with the
    scoring functions agree with glmmTMB (4.3e-12, 5.2e-12); the zero part by 21-node
    quadrature −227.675 against −227.534 by Laplace.
  - E1, evening R_c: B clear 0.66 (0.19 to 2.26), medium 0.34 (0.10 to 1.22), dark 0.10 (0.03
    to 0.34); C clear 0.97 (0.30 to 2.97), medium 0.45 (0.14 to 1.42), dark 0.15 (0.05 to
    0.44); raw 0.94, 0.75, 0.15. E2, Q dark, evening: B 0.15 (0.03 to 0.89), C 0.15 (0.03 to
    0.74). E3a, dark: F 1.82 (0.68 to 2.98) in B, 1.36 (0.23 to 2.48) in C; G 2.12 (0.46 to
    3.83) in B, 1.92 (0.27 to 3.52) in C; F for clear and medium and G for medium include 0
    (`stage3_B_estimands.csv`, `stage3_C_estimands.csv`). E3b, t*: dark 0 (0 to 0) in B, 0 (0
    to 13) in C; clear 8 (8 to 21) in both; medium 8 (0 to 13) and 8 (0 to 21)
    (`stage3_*_deepest_hour.csv`). E5: B newt SD 0.353, AR(1) SD 0.765, correlation 0.483,
    residual SD 0.289 (log10); C positive part 0.671, 1.458, 0.637, 0.802 (ln); zero part newt
    SD 1.33 (`stage3_E5_dependence.csv`).
  - E6, 10-fold log score. B: M1 − M0 3.2 (SE 4.0), M2 − M1 −4.1 (1.2), M3 − M2 2.8 (5.5),
    M3 − M1 −1.3 (5.6). C: −0.6 (3.3), −4.1 (1.3), −0.2 (4.5), −4.3 (4.9). A, B, C under M3:
    CRPS 0.5509, 0.5387, 0.5346 (log10 scale); log score of B minus A 168.9 (SE 27.2,
    `stage3_score_differences.csv`).
  - Diagnostics, residuals decorrelated by the fitted covariance: lag-1 autocorrelation 0.52 to
    0.01 (B), 0.55 to −0.01 (C); SD by band of fitted value 0.95 to 1.32 (B), 0.50 to 1.07 (C);
    mean by hour within ±0.34; heavy left tail (`stage3_residuals.png`).
  - Sensitivity (a)–(e) on C, all fits converge: dark water, evening R 0.12 to 0.16, Q 0.13 to
    0.18 (upper limits 0.63 to 0.92), G 1.72 to 2.29, every interval of G above 0 (lowest
    lower limit 0.06, in (d)).
  - 7 glmmTMB warnings, all from the failed unstructured fits and one fold fit of B R3.
  - `tools/quote_audit.py`: 288 verbatim words (limit 400). Nothing rendered; registry
    unchanged (`reanalysis`); no new concern entered (see Open questions).
- Decided (and why): **10 folds kept, by Alberto, 2026-12-02** (at most one newt of a cell per
  fold; closes the open question of S1). R1 goes on, by the rule of plan §4 (no random-slope
  structure beats it; R2 is worse by more than 2 SE). The eight points of plan §7 v1.4, by
  Claude, fixed in the code before any result was read; Alberto ran the script without
  overruling any, and each can still be reopened before S3 since stage 4 copies them.
- To state in the review, both together: the dark-water intervals exclude no effect (R, Q, F,
  G) in B and in C and across the sensitivity analyses, while the cue terms (M1, M2, M3) do not
  improve the prediction of left-out newts by 2 SE over M0 or M1. Absolute means are inflated
  in B and less in C; ratios are what is read. C's positive part is not homoscedastic (SD 0.50
  to 1.07 by fitted band): a point for the HMM of stage 4 (step D) and for T1/T2 there.
- Open questions: whether the E6 result and the heteroscedasticity become rows in
  `notes/03_concerns.md` or stay as results of the re-analysis (Alberto, at the write-up; not
  entered now). Carried over unchanged: the second data file and the seven requests; the 0.1
  gap in Table 1; which copy gives Table S3; R² of the ordered beta model; history before
  `daba5a5`; Table S1 and Figure S2.
- Dates in force: call with Secondi **2026-12-03, 15:00 CET**; information requested from him by
  **2027-01-15**, movable. No reply window, no publication date.
- Next step: S3 of plan §8. Claude writes the three Stan programs (`normal_spline_ar1.stan` and
  the two others of plan §5), JSON per run from `R/01_prepare_data.R`, the `run_model.sh`
  switches, the prior-predictive block of `R/03_postprocess.R`, the DAGs (`dagify`). Alberto
  runs the prior-only runs and `Rscript <art>/R/03_postprocess.R --prior`. Done when the
  programs compile, the generated quantities are recomputed in R within 1e-4, the forward
  algorithm matches a brute-force sum on a short series, and the prior predictive is as in §5.
- Open the next conversation with: `P003 stage 4: programs and prior predictive`; after the
  call, `P003 correspondence: send summary of the call of 2026-12-03`.

### 2026-12-02 — Stage 3, S1 done: design, folds, T1 and T2, estimands of the authors' model
- Done: `R/01_prepare_data.R` extended (stage 2 part untouched): hours of the run, basis, design
  matrix of M3 with M0–M2 as subsets of its columns (12, 16, 18, 24; rank 24 on the tracked
  rows), folds, observed T1 and T2, time moving against distance. `R/06_fit_frequentist.R`, new,
  first block (step A). Plan v1.3 (three rows in §7; the version line, left at 1.1, corrected).
  `data/derived/DERIVATION_LOG.md`. Prepared by Claude on 2026-11-30 with a scratch run; both
  scripts run by Alberto on 2026-12-02, outputs read by Claude in the tree. The checks of S1:
  `sequences.csv` unchanged (sha256 `e9b08654…7c4c`); folds of 6 5 5 6 6 5 5 5 5 5 newts, at
  most one newt of a cell in a fold; the refit is that of stage 2 (four SDs within 1e-16,
  converged, no warning); evening R_c of A against the raw ratio of means, same direction in the
  three colours: clear 0.71 (0.23 to 2.09) against 0.94, medium 0.32 (0.11 to 1.02) against
  0.75, dark 0.09 (0.03 to 0.27) against 0.15 (`output/tables/stage3_summary.csv`). Observed
  T1 = 0.464 (1,056 sequences), T2 = 0.398 (1,060 pairs) (`stage3_observed_T1_T2.csv`).
  `tools/quote_audit.py`: 288 verbatim words (limit 400). Nothing rendered; registry unchanged
  (`reanalysis`); no new concern.
- Decided (and why), all by Claude and each for Alberto to overrule before S2 (plan §7, v1.3):
  (1) **folds**: the plan's check "every cell in each fold" is impossible (cells of 8 or 9
  newts, 10 folds); 10 folds kept, at most one newt of a cell per fold, so seven folds lack one
  cell; the alternative is 8 folds. Alberto asked what a fold and a cell are and whether the
  article cross-validates (it does not: none in the text or the script) and has **not yet said
  which of the two he keeps**. (2) A random-effect SD below 0.001 is held at its estimate in the
  draws (arena: 0.00004, standard error of its log about 2,000); 135 of 136 parameters drawn.
  (3) T1 with the small-sample skewness and kurtosis; T2 the Pearson correlation over pooled
  consecutive tracked pairs, as block O. The two functions are in `R/01_prepare_data.R` and
  stage 4 must use the same.
- To keep in mind, not part of the S1 check: A's absolute means are 0.99 to 3.83 times the raw
  ones in the evening window (back-transformation factor 7.35, v² = 0.752) and their upper
  limits are very wide (the log SD of site is poorly determined); the ratios are less affected.
  F of E3a for medium water is +0.44 (−0.48 to 1.36) in A and −0.27 in the raw means; for dark
  water 2.12 (1.22 to 3.06) and 0.93. T1 observed is below 0.556 (the value of a uniform
  distribution): the pooled non-zero log distances are not bimodal by this coefficient, the
  two kinds of sequence of block Q being within cells; condition 3 of plan §5 only asks that
  the replicates cover the observed value. t* of E3b in A: clear 6 (4 to 21), medium 2 (1 to
  17), dark 2 (2 to 4) (`stage3_A_deepest_hour.csv`).
- Open questions: the folds (above). Carried over unchanged:
  the second data file and the seven requests; the 0.1 gap in Table 1; which copy gives Table
  S3; R² of the ordered beta model; history before `daba5a5`; Table S1 and Figure S2.
- Dates in force: call with Secondi **2026-12-03, 15:00 CET**; information requested from him by
  **2027-01-15**, movable (correspondence entry below). No reply window, no publication date.
- Next step: S2 of plan §8, after this commit. Claude extends `R/06_fit_frequentist.R`: the
  random structures R0–R3 under M3 and the rule of §4, then B and C under M0–M3, estimands,
  diagnostics, the 10-fold scores, sensitivity (a)–(e); tables `output/tables/stage3_*.csv`,
  figures. Alberto runs `Rscript <art>/R/06_fit_frequentist.R` (`P003_CORES`). Done when all
  fits converge with a positive-definite Hessian (or the rule of §4 for R2 and R3 is applied
  and reported), M3 is compared with the 132 cell means, and C's fitted share of zeros and
  cell means are set against the observed.
- Open the next conversation with: `P003 stage 3: fit` (S2; it may continue in this
  conversation once S1 is committed); after the call,
  `P003 correspondence: send summary of the call of 2026-12-03`.

### 2026-12-02 — Correspondence: Secondi confirms the call; the email exchange becomes local
- Done: `correspondence/2026-12-02_reply_secondi_RECEIVED.md` filed (Gmail id
  `1a23750260e82cc9`): he confirms Thursday 2026-12-03, 15:00 CET, leaves the link to Alberto
  and will try to gather some of the information before the meeting; no attachment. Log row and
  registry `reply_received`. `correspondence/2026-12-02_acknowledgement_SENT.md` (local), sent
  by Alberto at 22:26 (Gmail id `1a238a67dad1933c`): the Google Meet link and the planning date
  below. Log row and registry `authors_contacted`. (A first report of "sent" at about 22:00 was
  the dry run only; the text was revised before the real send.)
- Decided (and why), by Alberto: (1) a loose date for the information requested on 2026-11-28:
  **Friday 2027-01-15**, moved if Secondi asks; after it the analysis proceeds on what is
  available, and what arrives later is used until the full text is sent (revised in the evening
  from "no term": with no date the review has nothing to close on; mid-January because he is
  busy until 2026-12-18 and the holidays follow). Written to him on 2026-12-02 (binding); to be
  repeated in the written summary of the call. (2) **The email exchange with authors is
  private and stays local**: `*_RECEIVED.md`, `*_SENT.md` and `*_DRAFT.md` are gitignored, and the
  three P003 messages already pushed are removed from the index (kept on disk; the history is
  not rewritten for now). The Log in `contacts.md` stays committed; from now on a received
  message is summarised there in our own words. Rules updated in the root `CLAUDE.md`,
  `CONVERSATIONS.md`, the template and the skill `correspondence`; open points in
  `protocol/proposals.md` (2026-12-02). (3) The meeting link is kept out of every committed file.
- Dates in force: call 2026-12-03, 15:00 CET; information requested by **2027-01-15**, movable.
  No publication date; the response to the full text has no term (answer of 2026-11-30).
- Open questions: The Log
  rows of 2026-11-30 still quote Secondi's message verbatim. The local messages have no copy in
  git and need a backup. The open questions of 2026-11-30 stand.
- Next step: the call; Alberto takes notes for the written summary. A later fetch is run on the
  three `_SENT.md` files. Stage 3 continues from its own entry (above).
- Open the next conversation with: `P003 stage 3: fit`; after the call,
  `P003 correspondence: send summary of the call of 2026-12-03`.

### 2026-11-30 — Correspondence: Secondi replies and engages; answer sent; call on 2026-12-03
- Done: `correspondence/2026-11-30_reply_secondi_RECEIVED.md` (fetched by Alberto at 18:23; Gmail
  id `1a22cf9e622c58e7`, same thread as the notice; no attachment, no address left, no personal
  data beyond names). Secondi asks what the commentary is for, accepts his study being taken as
  an example of a more refined method, offers "the details that seem to be missing", proposes an
  online meeting (slots in the week of 2026-11-30, little availability until 2026-12-18) and
  asks for the timeline. None of the seven points or seven requests is answered yet.
  `correspondence/2026-11-30_answer_SENT.md`, drafted by Claude, sent by Alberto at 18:57 (Gmail
  id `1a22d9b1b2913a81`), Cc Blanchet, Loehr, Arzel. Log rows in `contacts.md`; registry
  `authors_contacted` and `reply_received`. `tools/quote_audit.py`: 288 verbatim words (limit 400).
  Nothing changed in the notes, the plan, `review.qmd` or `registry/issues.csv`.
- Decided (and why), by Alberto: (1) the meeting is accepted, **Thursday 2026-12-03, 15:00 CET**
  (the quickest way to the facts requested). (2) A written summary follows the call, sent to
  Secondi to correct; only what he confirms in writing is used or quoted (every message is on
  record; a call is not a message). (3) No publication date. Since he has answered, the term of
  2026-12-19 no longer applies: the authors receive the full text first and have **all the time
  they need** for the response, with no term, and it is published with the review. (4) The
  update on the deposited file, parked on 2026-11-29, went in this answer (numbers from
  `output/tables/reproduction_J_three_way_lrt.csv`). (5) Place of publication named to the
  authors: the programme's site only. **No PubPeer for now**; if that changes they are told with
  the full text. (6) Purpose stated in Alberto's words (refined methods made usable, support on
  request; the programme's broader aim). By Claude, kept by Alberto: the sentence that the
  commentary has two parts, the second an appraisal of the article's methods and reporting with
  critical remarks, so that his agreement does not rest on the "example for a method" reading.
- Dates in force: call 2026-12-03 15:00 CET. No reply window and no publication date: publication
  waits for the full text and for the authors' response, without a term. A consequence to keep
  in mind at stage 5: with no term, a silent author after the full text has no date to close on;
  a date would have to be agreed with them in writing.
- Open questions: who sends the link for the call (the letter offers either). The second data
  file and the seven requests, expected at or after the call. The skill `correspondence` has no
  procedure for a call (row in `protocol/proposals.md`, 2026-11-30). Carried over unchanged from
  2026-11-29 (evening): Alberto's reading of the plan; the 0.1 gap in Table 1; which copy gives
  Table S3; R² of the ordered beta model; history before `daba5a5`; Table S1 and Figure S2.
  Closed: "the update to the authors on the deposited file".
- Next step: stage 3 resumes where the entry of 2026-11-29 (evening) left it (S1 of plan §8:
  `R/01_prepare_data.R` and the first block of `R/06_fit_frequentist.R`; its "done when" stands).
  After the call: Alberto's notes of it become `correspondence/2026-12-03_call_summary_DRAFT.md`,
  sent to Secondi for correction. A later fetch is run on both `_SENT.md` files (the answer may
  have opened its own Gmail thread). Anything he sends (the second file, contrasts) is filed
  under `data/raw/authors/` and stays local: add the `.gitignore` line before that commit.
- Open the next conversation with: `P003 stage 3: fit`; after the call,
  `P003 correspondence: send summary of the call of 2026-12-03`; if he writes first,
  `P003 correspondence: reply from Secondi`.

### 2026-11-29 (evening) — Stage 3 plan v1.0 drafted, for Alberto's reading
- Done: `notes/04_analysis_plan.md` v1.0 (sections 1–8; nothing fitted, no script written, no
  new look at the data). Four steps: A the authors' model (stage 2, estimands on the cm scale
  to be added), B normal on log10(d + 1) with the spline and AR(1), C two-part log-normal with
  the same structure, D two-state hidden Markov model in Stan with the spline on the
  transitions. One linear predictor in B, C, D: linear spline in hours of the run, knots at
  lights off and lights on (t = 8, 13), nested structures M0–M3 (12, 16, 18, 24 parameters).
  Estimands E1–E6 on the scale of distance, windows evening (slots 1–8), night (9–13), morning
  (14–22). The three conditions for D as thresholds (§5). Priors, scoring rules, sensitivity
  analyses, the paper's model and its P values in notation, dagitty code, schedule S1–S5.
  Claude's checks, read-only: `hmm_marginal` in the pinned CmdStan 2.36 takes one transition
  matrix for the whole series (source header), so D uses a forward algorithm written by hand;
  glmmTMB 1.1.10's `lognormal` family has variance phi² on the data scale; the dagitty code
  parses (13 nodes, 18 edges, acyclic); `tools/quote_audit.py`: 288 verbatim words (limit 400).
- Decided (and why), all by Claude in the draft and each for Alberto to overrule before S1
  (plan §3, "Choices inside the table", and §4–5): (1) B keeps the authors' response, so each
  step changes one thing; (2) C is fitted in glmmTMB as two models (Bernoulli; normal on ln d),
  which is the hurdle likelihood exactly, because glmmTMB's `lognormal` is not Stan's;
  log-normal and not gamma so that a left-out newt's density is exact (gamma is a sensitivity
  analysis); (3) newt intercept, AR(1) and residual as the planned random part, site, day and
  arena in a sensitivity analysis only; **changed by Alberto on 2026-11-29**: random spline
  slopes per newt are tried at stage 3 (structures R0–R3 of plan §4; R0, a plain random
  intercept with no AR(1), is the reference) and replace the planned
  structure in both stages only if they converge and predict left-out newts better by at
  least 2 SE, in B and in C; (4) a small zero part (72 zeros); (5) D: one predictor
  and one persistence parameter on the transitions, the active state's mean by cell; (6) time
  moving and distance to the feeder are not re-analysed; (7) 10 folds of newts stratified by
  cell in both stages, log score within a response scale, CRPS across the four steps; (8)
  thresholds: no divergence (one rerun at 0.99 allowed), R-hat below 1.01, ESS above 400;
  10-fold log score of D above C by at least 2 SE; observed bimodality coefficient and lag-1
  autocorrelation inside the central 95 % of the replicates. E1–E3 always from M3.
- Open questions: Alberto's reading of the plan, the eight points above first. Registry status
  `authors-contacted` → `reanalysis` (Alberto, 2026-11-29, as P002 after its stage 2).
  Carried over: the 0.1 gap in Table 1; which copy gives Table S3; R² of the ordered beta
  model; the update to the authors on the deposited file (after their reply); history before
  `daba5a5`; Table S1 and Figure S2 not read by Claude.
- Next step: Alberto reads `notes/04_analysis_plan.md`; changes go in the text and the version
  line (still 1.0 until committed), then the commit. After that S1 of plan §8:
  `R/01_prepare_data.R` (time, basis, design matrices, `folds.csv`, observed T1 and T2, joint
  table of time moving and distance) and the first block of `R/06_fit_frequentist.R`
  (estimands of A on the cm scale). Done when `sequences.csv` is unchanged, the folds hold 5 or
  6 newts with every cell in each, and A's evening ratios agree in direction with the raw
  ratios of means. Reply window closes 2026-12-19; a reply opens
  `P003 correspondence: reply from <name>` first.
- Later the same day: v1.0 committed by Alberto (`04fd1ff`, with the structures R0–R3 and the
  registry change). Then **v1.1**: reading the scratch render, Alberto asked that every
  equation be followed at once by the description of each of its elements, introduced by
  "where", as in statistical textbooks: lists under the estimands of §1 (now displayed
  equations; the contrasts of E2 and E3a named Q_c and G_c), the equation of §3, the paper's
  model in §3b.1, and B, C and D in §3b.2, with a row in §7. No model, estimand,
  prior, threshold or rule changed. The readable render is in the session scratchpad
  (`quarto pandoc notes/04_analysis_plan.md -s --mathml --toc -o <file>.html` reproduces it).
  To commit: this file and the plan. Committed as `d295e14`.
- Then **v1.2** (`5ce8cfc`): the lists under C and D in §3b.2 define logit, inverse logit, the
  indicator 1[s = 2] and s (Alberto, reading D: the inverse logit had no description); row in
  §7; nothing else changed. The notation rule and the scratch render command, with the repair
  of pandoc's MathML scripts on named operators, are now in the root `CLAUDE.md`
  (Mathematical notation; `0ccd369`, `d62a4d2`).
- Also in this conversation, outside the unit and at Alberto's request: the publish workflow,
  failing since 2026-11-25, repaired (`b0839e1`, `5f0a273`, `9bb1e94`: Italian babel packages
  for TinyTeX); the site is current again at `9bb1e94`. Rows in `protocol/proposals.md`, one
  open (a failed publish run goes unnoticed). Nothing of P003 was fitted or rendered.
- Open the next conversation with: `P003 stage 3: fit`

### 2026-11-29 (later) — Stage 2 closed: concerns, registry, inventory and review updated after the reproduction
- Done: `notes/03_concerns.md` revised entry by entry with the stage 2 numbers (header note of
  2026-11-29); `registry/issues.csv` (seven P003 rows: notes extended, one severity and tag
  changed); `notes/02_methods_inventory.md` (C4, C6, D1–D4, D7, E1, E4, F4, H1); `review.qmd`:
  new section "Reproducing the authors' analysis" before "Re-analysis" (four tables, one
  figure, four evidence boxes; every number read from `output/tables/reproduction_*.csv` and
  `checks_*.csv` by chunks in the R style). Counts: 23 entries, 23 rows, same codes, severities
  and tags in both files (checked by script); now 13 major and 10 minor, 20 confirmed, 2
  inferred, 1 needs-data. Claude's runs, read-only or scratch: `quality_table("P003")` builds
  (six domains, all "major concerns"); the chunks and the 33 inline expressions of the new
  section were evaluated by a scratch script and agree with `notes/05_reproduction_log.md`;
  `tools/quote_audit.py`: 288 verbatim words (limit 400). **The review has not been rendered**:
  Alberto's `quarto render` is the last step of this unit.
- Decided (and why), by Alberto on 2026-11-29: (1) "Families chosen after trying others"
  (MOD-FAMILY) goes from minor, inferred to **major, confirmed**: the residual SD of the refit
  runs from 0.81 to 0.44 across fitted values and 113 of 132 cells mix low and active sequences,
  the misfit his note of 2026-11-27 named as the condition. (2) The finding that the three-way
  model is the worst of three by AIC, BIC and left-out prediction is **not a new entry**: it
  goes inside "The fitted model cannot be read" (MOD-SELECT), whose paragraph "The test itself"
  becomes confirmed. (3) The authors are **not** told now that the deposited file does not give
  the time-moving results: wait for their reply, then send an update. By Claude, for Alberto to
  overrule: REP-CODE stays major, since the condition written at stage 1 for lowering it
  (everything reproduces from the supplied file) is not met; the missing-data entry stays
  major, confirmed, with the content of the second file `inferred`; the new review section is
  placed before "Re-analysis" and the other template sections are left as they are (stage 5);
  point (f) is taken as settled by the direction of 2026-11-28 (zeros as their own part, log
  link; two-state model at stage 4) and goes to the stage 3 plan.
- Open questions: the 0.1 gap between both Table 1 statistics and the refits; which copy of the
  data gives Table S3 exactly (the distance refit with the 38 untracked set to 0 was not
  compared with S3); "What 'time spent moving' measures" promised a look at the joint
  distribution at stage 2, not done (for the stage 3 plan or to be dropped from the entry); R²
  of the ordered beta model not recomputed (`MuMIn`, `protocol/proposals.md`). Pending for a
  correspondence conversation, once the authors reply: the update on the deposited file. Still
  open from before: history before `daba5a5`; Table S1 and Figure S2 not read by Claude.
- Next step: stage 3 plan. Write `notes/04_analysis_plan.md` before any fit, from the direction
  and the decisions in the entry of 2026-11-28 (evening): the three steps (authors' refit,
  intermediate model, hurdle model in both engines and hidden Markov model in Stan), the spline
  in time with knots fixed in advance, estimands on the scale of distance that every step can
  produce, the three conditions for the hidden Markov model as thresholds, whether
  `hmm_marginal` takes time-varying transition matrices. Done when plan v1.0 is committed.
  Reply window closes 2026-12-19; a reply opens `P003 correspondence: reply from <name>` first.
- Open the next conversation with: `P003 stage 3: plan`

### 2026-11-29 — The five R scripts rewritten in the R style; old versions in `R/legacy/`
- Done: `R/00_parse_supplement.R`, `01_prepare_data.R`, `02_consistency_checks.R`,
  `04_reproduce_authors.R`, `05_authors_model_checks.R` are now the versions written in the R
  style of the root `CLAUDE.md` (one statement per line, `%>%`, named objects, named functions
  with `lapply`); the versions of 2026-11-25 to 2026-11-28 moved to `R/legacy/` with a header
  note. Outputs: every table (26 + 7 + 12), the three figures, `sequences.csv` and the local
  Tables S2–S3 file come out identical, byte for byte, to the committed ones (Claude's runs into
  the scratchpad, before and after the move; Alberto's run of `05` and `04` on 2026-11-29 left
  `output/` unchanged in git). `05` runs the 189 cross-validation fits on worker processes: 2 min
  20 s with 8 workers on Alberto's run, against about 6 min serially. Root `CLAUDE.md`, R style:
  rewrites and `R/legacy/`, `lapply` with named functions, parallel runs, redirected outputs.
- Decided (and why): Alberto, 2026-11-29: the rewritten scripts replace the originals, which are
  kept in `R/legacy/`; `lapply` is fine where readable and useful; the cross-validation runs in
  parallel. Workers are separate processes (`makeCluster`, `parLapply`) because the first
  attempt with forked processes (`mclapply`) hung. `03_postprocess.R` is still the template stub
  and was not touched. No number, table, figure, concern or log changed.
- Open questions: none from this unit. Everything in the entry of 2026-11-28 (evening) stands.
- Next step: as in the entry below.
- Open the next conversation with: `P003 stage 2: update the concerns and the review after the reproduction`
  (then `P003 stage 3: analysis plan`)

### 2026-11-28 (evening) — Stage 2: reproduction and checks run by Alberto; concerns not yet updated
- Done: `R/01_prepare_data.R` (tidy `data/derived/sequences.csv`, three copies of time moving,
  with `data/derived/DERIVATION_LOG.md`), `R/04_reproduce_authors.R` (the authors' glmmTMB models,
  formulas copied from their script, on each copy; blocks J–M), `R/05_authors_model_checks.R`
  (blocks N–Q), `notes/05_reproduction_log.md`. Alberto ran the three scripts on 2026-11-28
  (21:17–21:22); the twelve tables in `output/tables/` and `sequences.csv` are identical, byte
  for byte, to Claude's earlier scratch run from which the log was drafted, so the log stands on
  his run. Figures in `output/figures/`. Results: (1) distance
  reproduces from the public dataset (three-way statistic 75.113 as in the Results text, Table S2
  to rounding, all reported slots, R² 0.201 and 0.402); Table 1's 75.209 is not obtained.
  (2) Time moving does not reproduce from the deposited file (three-way P = 0.073, other slots);
  with the 72 zeros restored and the 38 untracked left missing it does (62.593 against 62.697,
  P = 0.021, the same seven fish against no fish slots); with all 110 set to 0 it does not
  (P = 0.007). (3) Table S3 resembles no time-moving refit (correlation at most 0.64).
  (4) Feeder: conclusions of Table 1 reproduced, statistics off by up to 2.7. (5) Checks:
  lag-1 residual autocorrelation within newt 0.39 (distance) and 0.26 (time moving); AR(1)
  likelihood ratio 215.9 on 2 df, three-way P then 0.019; the authors' model is the worst of
  three (three-way, two-way only, additive) by AIC, BIC and prediction of left-out newts, for
  both responses; 72 of 1,128 log distances are exactly 0, not flagged by the DHARMa test
  (P = 0.26).
- Decided (and why): the authors' script is not executed (it does not run as supplied); its
  model and contrast calls are copied. The public Zenodo copy is the input (identical to the
  supplement's in the analysed columns, and committable). Likelihoods are taken from the
  optimiser because `logLik()` is NA when a variance sits at zero (arena). R² by hand for the
  normal model; not recomputed for the ordered beta model (`MuMIn` not in the nix shell: parked,
  `protocol/proposals.md`). The refitted distance contrasts are not written out whole (they equal
  Table S2; `protocol/copyright.md` §3); the time-moving contrasts, which the supplement does not
  print, are. Left-out prediction: every newt in turn for distance, 10 folds of newts for time
  moving (run time). The reduced models of block P are the authors' nested models, not ours.
  The scripts honour `P003_DERIVED`, `P003_TABLES`, `P003_FIGURES` so that scratch runs write
  outside the tree.
- Open questions: for Alberto, the proposed changes to `notes/03_concerns.md` listed at the end
  of `notes/05_reproduction_log.md` (none made; `registry/issues.csv` untouched), among them a
  possible new concern (the three-way model is not supported against its own reduced versions)
  and point (f), log scale or two-part model, now decidable. The 0.1 gap between both Table 1
  statistics and the refits is unexplained. Whether to tell the authors now that the deposited
  file does not give the time-moving results (it sharpens point 3 of the letter) or to leave it
  for the review. `review.qmd` has no stage 2 section yet. Still open from before: history before
  `daba5a5`; Table S1 and Figure S2 not read by Claude; estimands of the time-varying effect
  (stage 3 plan).
- Seen by Alberto with `acf()` on the distance residuals (2026-11-28): positive up to lag 3,
  negative from lag 5 on, as in `checks_O_residual_autocorrelation.csv`; for time moving only
  lag 1 is clearly positive (different residual scale, ceiling near 1: not comparable as is).
  The negative lags are largely forced: residuals centred within newt have autocorrelations that
  sum to about −0.5, so +0.58 over lags 1–3 leaves about −0.06 per remaining lag. Claude's first
  reading (newts differ in the shape of their profile) is weak and untested.
- Block Q, added at Alberto's request after he read the residual figure (bimodal response,
  square residual plot, acceptable Q-Q plot): with the cut at log10 = 2 (the authors' reference
  line) 72 sequences are at 0, 485 low, 571 active; residual SD falls from 0.81 to 0.44 as the
  fitted value rises (model: one SD, 0.75); 113 of 132 cells mix the two kinds of sequence;
  state persistence 69 % against 27 %; in dark water, slots 1–6, the cue goes with 25 % against
  74 % active and 312 against 1,992 when active. **These numbers are from Claude's scratch run
  of block Q; Alberto's rerun of script 05 writes `checks_Q_*.csv` and
  `authors_distance_by_cell.png`** (done: Alberto's rerun, identical). Added after that rerun,
  and confirmed by a further rerun of Alberto (22:36, all tables identical to scratch): a
  two-normal mixture on the 1,056 non-zero
  log distances (74 % at 1.86, SD 0.63; 26 % at 3.25, SD 0.21; crossing at 2.90, not at 2; AIC
  2,357.0 against 2,584.9) and the raw-scale quartiles (40, 123, 989), in
  `checks_Q_mixture_nonzero.csv` and `checks_Q_distance_raw_scale.csv`. Point (f)
  now has a third candidate: two states (active or not, distance when active), not only a
  zero-only two-part model.
- Direction for stages 3–4 (Alberto, 2026-11-28; to be written in `notes/04_analysis_plan.md`
  before any fit, in the stage 3 conversation): three steps, from the pure refit of the authors'
  model (stage 2, done), to a simpler intermediate model that both glmmTMB and Stan fit, to a
  "best" model in each world (hurdle-gamma or hurdle-log-normal in glmmTMB, a hidden Markov
  model in Stan), then the comparison. Claude's points, for the plan, none decided: (i) the
  root rule that stages 3 and 4 share one model holds as is for the intermediate step; at the
  last step a hurdle model in glmmTMB against a hidden Markov model in Stan would mix the change
  of engine with the change of model, so the hurdle model is fitted in Stan too and the hidden
  Markov model is compared with it inside Stan (leave-one-newt-out); (ii) estimands that every
  step can produce, on the scale of distance, so that all steps enter one table; (iii) the model
  that carries the review's conclusion is named before fitting, and the plan says that the
  choice of family was made after looking at these data (block Q); (iv) the transformation:
  mean distance with a log link and the zeros as their own part, in place of log10(x + 1).
- Decided by Alberto (2026-11-28) on those points: the time structure of Fitzmaurice, Laird
  and Ware (spline in time, knots fixed in advance, cue effect varying over time and by colour)
  is in every step: on the mean of the response in the intermediate and hurdle models, on the
  transition probabilities in the hidden Markov model, where the time-varying cue effect is a
  derived quantity. The hurdle model is fitted in both engines; the hidden Markov model, in Stan
  only, is the **primary model conditionally**, the conditions being fixed in the plan before any
  fit: (1) it samples without divergences and with acceptable convergence diagnostics; (2) it
  predicts left-out newts better than the hurdle model fitted in Stan; (3) its posterior
  predictive checks reproduce the bimodality of the distances and the lag-1 autocorrelation. If
  any fails, the hurdle model with the spline, in both engines, carries the conclusion. Both are
  reported either way. The plan must turn the three conditions into thresholds, and check
  whether Stan's `hmm_marginal` accepts transition matrices that change over time (Claude
  recalls it does not: forward algorithm by hand).
- Next step: Alberto decides on the proposed changes to the concerns (end of
  `notes/05_reproduction_log.md`), on telling the authors about the deposited file, and on
  point (f). Claude then updates `notes/03_concerns.md`, `registry/issues.csv`,
  `notes/02_methods_inventory.md` and adds the stage 2 section to `review.qmd`, reading the
  numbers from `output/tables/reproduction_*.csv` and `checks_*.csv`. Done when concerns and
  registry agree and the review renders. Reply window closes 2026-12-19.
- Open the next conversation with: `P003 stage 2: update the concerns and the review after the reproduction`
  (then `P003 stage 3: analysis plan`)

### 2026-11-28 (afternoon) — Notice and questions sent; three-week window to 2026-12-19
- Done: Alberto sent the letter with `tools/send_email.py` on 2026-11-28 at 16:12 (CET), to
  Secondi with Blanchet, Loehr and Arzel in Cc; filed as
  `correspondence/2026-11-28_notice_and_questions_SENT.md` (renamed from the 2026-11-25 draft to
  the sending date, `Sent:` line appended by the script). Log row in `contacts.md`; registry
  `inventory` → `authors-contacted`, `authors_contacted` = 2026-11-28. Before sending, Claude
  checked the seven numbered points of the letter against `output/tables/consistency_summary.csv`
  (all agree). `python3 tools/quote_audit.py` on this folder: 288 verbatim words (limit 400).
- Decided (and why), all by Alberto on 2026-11-28: (1) co-authors informed in Cc. Only
  Secondi's address is in the article; Blanchet's and Loehr's were reconstructed by Claude from
  their University of Helsinki research-portal pages (printed there without the "@") and
  checked by Alberto; Arzel's was entered by Alberto. O. Xu is not in Cc (no first name or
  address found). (2) Email line added to the signature, as in the Shi letter; "currently
  training as an ethologist" added to the opening sentence and "ethologist in training" to the
  signature. (3) The letter describes the planned model as a spline model in which the effect of
  the cue varies over time, "along the lines of" Fitzmaurice, Laird and Ware (2nd ed., 2011),
  and says the models are not yet specified in detail. It replaces "a daily activity curve, a
  response to the cue that starts at exposure and may fade", and the promise of "size and
  duration" of the effect became "estimates with intervals for each water colour". Kept generic
  on purpose: no knots, random effects, covariance pattern or section numbers are promised.
  Claude read §6.3 (scanned chapter 6, pp. 149–152) and the two spline case studies of §8.8 in
  Alberto's copy for this; the content agrees with point (g) of the STATUS of 2026-11-27 (night).
- Open questions: point (b) of the STATUS of 2026-11-27 (night) (a cue effect that "starts at
  exposure and fades", size and duration as the two quantities) is now superseded in the letter
  by the spline, time-varying formulation; `notes/04_analysis_plan.md` (stage 3) must say which
  estimands summarise the time-varying effect. Still open from before: history before `daba5a5`
  (`protocol/proposals.md` row 3); Table S1 and Figure S2 not read by Claude.
- Next step: stage 2 does not wait for a reply. Run the authors' models from their script on the
  supplied data, with the 72 zeros restored and with all 110 missing set to 0, and see which
  copy gives Table 1, Tables S2 and S3 and the time-moving slots of the Results; residual
  autocorrelation and the overfitting checks of point (a), 2026-11-27 (night). Done when the
  reproduction log and tables are committed. If a reply arrives first, file it with
  `tools/fetch_email.py` in a conversation opened with `P003 correspondence: reply from <name>`.
  If none arrives by 2026-12-19, publication may proceed without a second notice.
- Open the next conversation with: `P003 stage 2: reproduce the authors' analysis`

### 2026-11-28 — Copyright compliance (`protocol/copyright.md` v1.0, class B)
- Done: `notes/01_reading_notes.md` and `data/raw/tableS2_S3_contrasts.csv` (the complete copy
  of Tables S2–S3) are local and gitignored; `R/00_parse_supplement.R` (committed) writes the
  second from the local supplement. Block I of `R/02_consistency_checks.R` no longer writes the
  two tables side by side: it writes `consistency_I_S2_against_S3_summary.csv` (198 pairs, 195
  within 0.02, 162 within 0.005), `..._differing.csv` (the 3 pairs that differ by more than
  0.02) and `consistency_I_significant_contrasts.csv` (the 21 fish against no fish contrasts
  printed below 0.05, with Holm-adjusted P). Outputs on disk are from a run of 2026-11-28 12:18;
  `consistency_summary.csv` came out identical to the committed one. Alberto re-ran the script
  on 2026-11-28 after the commit: every table in `output/tables/` reproduced exactly (empty
  `git status`), so blocks A–I rest on his run. "Access and licence" line,
  `paper/README.md`, extraction log and the draft letter (paragraph on the planned models,
  after the STATUS of 2026-11-27 night) updated. `python3 tools/quote_audit.py` on this folder:
  **288 verbatim words** in the committed files (limit 400; 1,111 before), checked by Claude
  on 2026-11-28.
- Decided (and why): the first half of this work (the `.gitignore` lines, the parser, the
  removal of the three files from the repository) went out in commit `daba5a5`, titled as a
  `repo:` commit, because it was already staged when that commit was made; the history is left
  as it is and this commit completes it. From 2026-11-28 the assistant reads this paper on the
  basis written in `protocol/copyright_v1.1_DRAFT.md` §2 (Alberto's decision; draft, v1.0 in force).
- Open questions: the pushed history before `daba5a5` still holds the reading notes (823
  verbatim words) and the whole Tables S2–S3: rewrite it or not (Alberto; `protocol/proposals.md`
  row 3). Table S1 and Figure S2 (EMF pictures) still not read by Claude. The letter is not sent.
- Next step: Alberto reads `correspondence/2026-11-25_notice_and_questions_DRAFT.md` and sends
  it with the send script in `tools/` (the three-week clock starts that day; registry
  `authors_contacted` and status then change). Done when the sent copy is filed in
  `correspondence/` and `contacts.md` has the log line.
- Open the next conversation with: `P003 correspondence: send the notice and questions`

### 2026-11-27 (night) — Alberto has read the paper
- Decided (Alberto): the model-reporting concern is raised to major and rewritten ("The fitted
  model cannot be read: one 42-df test per response"); count now 12 major, 11 minor, none
  critical. "No estimate" stays major: slot-wise contrasts are not what a reader needs, the
  parameters of a model that answers the question are. The log(x + 1) normal family stays minor
  and inferred until stage 2 shows the residuals. A three-way interaction with an unordered
  22-level time factor is the wrong form for a question about timing; stage 3 is to use few
  interpretable parameters.
- Agreed for the next stages (Alberto and Claude, 2026-11-27; to be written properly in
  `notes/04_analysis_plan.md` before any fit):
  (a) stage 2 checks whether the authors' 132-parameter model overfits: residual
  autocorrelation within newt, and out-of-sample prediction with whole newts left out, against
  reduced models (no three-way term; no interaction at all);
  (b) the candidate replacement is a longitudinal model: a daily activity curve shared by all
  newts, a cue effect that starts at exposure and fades (size and duration), those two
  quantities allowed to differ by colour as the only interaction, serial correlation within
  newt; about a dozen parameters;
  (c) the interaction is tested by comparing predictive performance with and without it
  (cue effect common to the three colours against colour-specific), by newt-level
  cross-validation in stage 3 and leave-one-newt-out in stage 4, not by a P value alone;
  (d) fading: model the fading of the response, not of the cue; the two cannot be separated
  in this design (the paper quotes cue half-lives of 35.6 to 126.92 h, i.e. 65–89 % left after
  22 h), and time since exposure equals time of day for every newt, so a fading term and the
  daily curve are separated only by the no-cue groups.
  (e) performance indices (Alberto, 2026-11-27): not prediction of left-out newts alone; also
  AIC and BIC for the frequentist fits (maximum likelihood, same rows, same response scale;
  marginal AIC, with the number of parameters stated) and WAIC next to LOO for the Bayesian
  ones, all in one table per comparison. Models on different response scales (log-normal
  against two-part) are compared only after putting the likelihoods on the same scale;
  (f) log scale or two-part model for distance: decided after the stage 2 residuals.
  (g) reference for the longitudinal models: Fitzmaurice, Laird and Ware, *Applied Longitudinal
  Analysis*, 2nd ed. (Alberto's copy, `~/Documents/books/Fitz`, outside the repo). The authors'
  model is what ch. 5–6 call the analysis of response profiles (time saturated), with the
  drawbacks listed in §6.1: an omnibus interaction test that "does not indicate the specific
  ways in which the mean response profiles differ", and time-ordering ignored. Candidate from
  §6.3 and the CD4 case study of §8.8: a linear spline in time (truncated line functions, one
  or two knots), slopes by group, random intercept and random spline slopes per newt (ch. 8),
  serial correlation by an autoregressive or exponential pattern (§7.4). Knots fixed in
  advance from the design (for instance lights off and lights on), not searched in the data.
  §7.5 advises against BIC for choosing the covariance model; ML, not REML, to compare means.
- Open: Alberto's further modelling points, if any; the letter not sent. Block I was run by
  Alberto on 2026-11-27 (identical to the scratch run) and the review re-rendered after the
  last registry change.

### 2026-11-27 — Supplement read; stage 1 revised
- Done: Alberto ran `R/02_consistency_checks.R` (blocks A–H: same numbers as the scratch run),
  rendered `review.qmd`, and filed the supplement. Claude read the R script and the supplement
  document, compared the supplement's dataset with the Zenodo copy (identical in the three
  analysed columns), transcribed Tables S2–S3 (`data/raw/tableS2_S3_contrasts.csv`, 396 rows,
  parsed, not typed), added block I to the consistency script, revised `notes/03_concerns.md`
  (23 entries: 11 major, 12 minor, none critical), `notes/02_methods_inventory.md`, the
  extraction log, the registry rows and the draft letter.
- What the supplement changed: (1) "Tukey" settled: the 66 fish against no fish comparisons per
  response are unadjusted, and the P values of Table S2 are the plain normal P of z; of the 11
  significant ones, 2 remain after Holm over the 66 (dark water, 1700 and 1900); the 5 outside
  dark water have z between −2.0 and −2.3. (2) Table S3, captioned time spent moving, repeats
  Table S2 (195 of 198 estimates within 0.02) and does not hold the slots the Results report for
  time moving: new concern, major. (3) The script reads a second data file ("NAs converted to
  0") that is not supplied, does not run as supplied, and types the asterisks by hand in two
  versions; the asterisk for clear water at 1900 exists in one version only: new concern, major.
  (4) "No estimate of any effect" narrowed to the article: Table S2 has slot-wise contrasts with
  SE (no intervals, none aggregated). (5) What is sound: the script's models are those of the
  Methods; Table S2 matches the Results text and Figure 2 for distance, slot by slot.
- Decided (and why): the transcribed contrasts (numbers only) are committed like Table 1; the
  supplement files are not. The letter no longer asks for the script; it asks for the second
  data file and the time-moving contrasts, and has two new numbered points (S3, adjustment).
- Open questions: block I comes from Claude's scratch run until Alberto re-runs the script.
  Table S1 and Figure S2 are EMF pictures in the docx that Claude did not read. Severity of the
  two new concerns and of "No estimate..." is for Alberto. Everything else as on 2026-11-25:
  Alberto has not read the paper.
- Next step: Alberto re-runs the consistency script, reads the paper, the concerns and the
  letter, sends the letter (three-week clock), commits. Stage 2 in a fresh conversation: run the
  authors' models from their script on the supplied data, with the 72 zeros restored and with
  all 110 missing set to 0, and see which copy gives Table 1, Table S2, Table S3 and the
  time-moving slots of the Results.

### 2026-11-25 (evening) — Stage 1 written; the authors' dataset is public
- Done: PDF filed (renamed, hashed), full text extracted, figure rasters in `paper/figures/` (all
  local, not committed). The paper cites a public dataset (Zenodo, CC BY 4.0): downloaded to
  `data/raw/authors/` with `RECEIVED_LOG.md`, md5 verified. `data/raw/` (Table 1, text numbers,
  the pairwise differences reported as significant) with `EXTRACTION_LOG.md`;
  `notes/01_reading_notes.md`, `notes/02_methods_inventory.md` (protocol 0.4),
  `notes/03_concerns.md` (21 entries, mirrored in `registry/issues.csv`: 9 major, 12 minor, none
  critical); `R/02_consistency_checks.R` (blocks A–H: Table 1 P values, sequence counts and
  missing values, units, dates, the design as the data show it, number of pairwise tests, raw
  medians by cell and block of hours; no model fitted). A scratch copy was run by Claude with
  outputs in the scratchpad only; the numbers in the notes come from it and Alberto's run is the
  reference. `correspondence/contacts.md` and a draft letter
  (`2026-11-25_notice_and_questions_DRAFT.md`). Registry status `inventory`.
- Main points: (1) every run starts at 15:30, so time of day and time since exposure are one
  variable, and the claim that the response "occurred earlier" in dark water cannot be told from
  "sooner after exposure"; (2) that claim is read off the positions of P < 0.05 among about 200
  slot-wise comparisons per response; (3) the 72 sequences with zero distance are coded as missing
  for time spent moving and drop out of that analysis (110 missing against 39 reported); (4) time
  as a 22-level factor with a random intercept only; (5) no effect estimate anywhere. The raw data
  do show a large cue effect in dark water in the first six hours (median distance 21 against
  1,415) and none in clear water in the same hours (423 against 363).
- Decided (and why): because the data are public the letter is a notice of the commentary with
  questions, not a data request; the three-week clock still starts when it is sent. Provisional
  verdict `major concerns`. The article's copyright line reserves text and data mining; the review
  uses the full text for criticism and quotation only and nothing of it is redistributed (Alberto
  to judge whether more caution is needed).
- Open questions: Alberto has not read the paper yet: every concern is a draft for his reading.
  The supplement (Tables S1–S3, Fig. S1–S2, the R script) is not in `paper/` yet; with the script,
  stage 2 can refit the authors' models exactly. Family of the Tukey adjustment; definition of
  "moving"; number of perch.
- Next step: Alberto runs `Rscript AnimBehav_humic_acid_newt_predator_cues_Secondi_2026/R/02_consistency_checks.R`,
  renders `review.qmd` once, downloads the supplement into `paper/`, reads the paper and the
  concerns, then sends the letter. Commit. Stage 2 in a fresh conversation: refit the described
  models on the dataset (glmmTMB, as in the script), reproduce Table 1 and the asterisks, residual
  autocorrelation, the time-moving model with the zeros restored.

### 2026-11-25
- Done: second paper of the `systematic` track, first under selection v0.3. Journal drawn at
  random among the ten ethology journals (Animal Behaviour), frame of 11 articles of October 2026
  from OpenAlex (`registry/batches/B02_*`), rank 1 screened eligible on the title; folder
  scaffolded from the template; registry row P003 (status `reading`); `registry/batches.csv` row
  B02.
- Decided (and why): eligibility on the title only (no abstract indexed), as for B01; closed
  access is not a reason to skip (selection v0.3, Access); the copyrighted PDF and full text stay
  out of the public repository, unlike the two CC-licensed Scientific Reports papers.
- Open questions: version, data availability statement, design, sample sizes, models: all from
  the PDF. (Alberto confirmed on 2026-11-25 that no author is known to him.)
- Next step: Alberto saves the PDF and any supplement in `paper/` (names in `paper/README.md`);
  then stage 1: full text extraction and hashes, `notes/01_reading_notes.md`,
  `notes/02_methods_inventory.md` (protocol 0.4), numbers to `data/raw/` with
  `EXTRACTION_LOG.md`, `R/02_consistency_checks.R`, `notes/03_concerns.md`, contacts and the
  data request.
