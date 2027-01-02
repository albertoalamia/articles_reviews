# Sci Rep — Baseline cognitive impairment and cerebrovascular events in stroke-free adults (Shi 2026)

Article-specific context for Claude Code. Repo-wide rules are in the root `CLAUDE.md`.

## Paper

- Citation: Shi Z., Wang A., Meng X., Tian X., Sun Y., Li J., Zhang X., Han X. (2026). Baseline
  cognitive impairment predicts cerebrovascular events in stroke-free chinese adults. *Scientific
  Reports*. Received 21 Jul 2026, accepted 26 Oct 2026, online 29 Oct 2026 (Article in Press).
  Kaifeng Central Hospital and Beijing Tiantan Hospital (APAC study). Corresponding author
  Xinsheng Han (address in `correspondence/contacts.md`).
- DOI: 10.1038/s41598-026-78298-4
- Version reviewed: Article in Press, the typeset accepted manuscript (9 pages, PDF dated
  2026-10-29, sha256 78b36511…783b); CC BY-NC-ND 4.0. The version of record will replace it.
- Track: `systematic` — source: batch B01 (selection v0.2; Scientific Reports, October 2026,
  OpenAlex subfield Psychiatry and Mental health, seed 20261120, rank 1 of 30, eligible on the title).
- Field: psychiatry
- Registry id: P002 — protocol version: 0.4 (0.4 of 2026-11-23 adds B10–B13 and four design codes for
  observational studies, three issues recoded; stages run under 0.1; 0.2 of 2026-11-21 adds G7 and the
  H2 quality table and H3 estimates table; 0.3 of 2026-11-22 adds H4, the models written out;
  both applied before publication)
- Data availability as stated: "not publicly available due to privacy or ethical restrictions, but
  are available from the corresponding author on reasonable request"; no code; SAS 9.4.
- What the paper claims (in the authors' terms): baseline cognitive impairment (MMSE < 24)
  "independently forecasted the occurrence of ischemic stroke (aHR = 2.55, 95% CI 1.33–4.87) and
  any stroke (aHR = 2.32, 1.24–4.36), but not all-cause mortality (aHR = 1.79, 0.96–3.36)" over a
  median 4.1 years in 3,875 stroke-free Chinese adults aged 40+; therefore "cognitive screening
  could be valuable for identifying stroke-free adults who are at a greater risk".

## Design in one paragraph

Secondary analysis of the APAC community cohort (Beijing Tiantan / Kailuan): 5,440 adults aged
≥ 40 free of CVD, TIA and stroke at the 2010/2011 baseline (risk factors, transcranial Doppler,
carotid duplex). MMSE administered once at the first follow-up visit in 2012/2013; 1,512 without
MMSE and 53 with stroke/CVD before that visit excluded; 3,875 analysed, 192 (5.0 %) with MMSE < 24.
Follow-up by two-yearly visits, death certificates and hospital records until 2015-12-31.
Outcomes: first ischaemic stroke, any stroke, all-cause death (81, 90, 86 events; 15 of each in
the impaired group). Cox models: unadjusted; Model 1 age, gender, education; Model 2 adds
homocysteine, ICAS, hypertension, occupation (covariates chosen by "established association" and
Table 1 imbalance). Kaplan–Meier curves with log-rank tests (Fig. 2). Time origin, age functional
form and handling of death as a competing event not stated.

## Files

- `paper/` — PDF(s), supplementary material, authors' code if any. Read-only.
- `notes/01_reading_notes.md` — section-by-section notes with page references.
- `notes/02_methods_inventory.md` — protocol checklist A–G filled in.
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
- `output/figures`, `output/tables` — small artefacts only.
- `correspondence/` — what was sent to the authors and what came back, dated.
- `review.qmd` — the public review. `draft: true` until authors have been contacted.

## STATUS

<!-- Update at the end of every session. Newest entry first. -->

### 2026-11-20
- Done: first paper of the `systematic` track. Selection rule fixed (protocol/selection.md v0.2,
  50 % cap on `selected`), frame of 30 drawn from OpenAlex with `tools/sample_frame.py`
  (registry/batches/B01_*), rank 1 screened eligible on the title (no abstract indexed); folder
  scaffolded from the template; registry row P002 (status `reading`).
- Decided (and why): eligibility judged on the title only, the rule allows it and no exclusion
  reason applied; the paper is cognitive epidemiology rather than core psychiatry, kept because the
  field is defined by the frame, not by topic taste (noted for the next batch's filter).
- Open questions: full author list, affiliations and data availability (from the PDF); whether the
  version online is the version of record; design (cohort? registry? n, follow-up, outcome
  definition, model).
- Next step: Alberto files the PDF in `paper/` (https://www.nature.com/articles/s41598-026-78298-4.pdf)
  and any supplement; then stage 1: `notes/01_reading_notes.md`, `notes/02_methods_inventory.md`,
  transcription of every reported number to `data/raw/` with `EXTRACTION_LOG.md`,
  `R/02_consistency_checks.R`, `notes/03_concerns.md`, data request to the corresponding author.

### 2026-11-20 (evening) — Stage 1 written, checks run, supplement read
- Done: PDF and supplement (docx, Table S1) filed and hashed; `paper/Shi_2026_fulltext.txt`;
  `data/raw/` (Table 1, Table 2, Table S1, Fig. 2 numbers at risk and curve features, text
  numbers, two rasters) with `EXTRACTION_LOG.md`; `notes/01_reading_notes.md`,
  `notes/02_methods_inventory.md`, `notes/03_concerns.md` (18 entries, mirrored in
  `registry/issues.csv`); `R/02_consistency_checks.R` blocks A–H run once by Alberto (outputs in
  `output/tables/`), block H then rewritten around Table S1 and to be rerun;
  data request sent by Alberto 2026-11-20 23:19 (`correspondence/2026-11-20_data_request_SENT.md`,
  logged in `contacts.md`; reply window to 2026-12-11); registry status `inventory`,
  authors_contacted filled.
- Decided (and why): Fig. 2 graded `major` not `critical` because the HRs in Table 2 are
  arithmetically coherent with the event counts (CI widths match 1/15 + 1/d) and do not depend on
  the figure; the timeline contradiction graded `major confirmed` with its resolution `needs-data`;
  the manual-worker row re-read after S1: the p of 0.0005 is probably computed on the ~2,740 with
  occupation data while the percentages use 3683 and 192, so the finding is "percentages and p from
  different denominators, 29 % missing never disclosed, Model 2 on an undisclosed subset"
  (CON-STAT kept, new MEA-MISSING confirmed); provisional verdict `major concerns`. Alberto's
  reading (2026-11-20): the KM curves look odd, 15 exposed events are too few for the HR precision
  claimed and for any PH assessment, Cox has its own limits, and Table 1 p-values test no
  hypothesis and should not have been used to pick covariates; all four are in `03_concerns.md`.
- Open questions: time origin of the follow-up (2010/2011 baseline or 2012/2013 MMSE visit);
  which visit supplies the covariates; what dataset Fig. 2 was drawn from; why at least half of the
  deaths must fall after year 4 given the numbers at risk; n and events in Model 2; reasons for
  missing MMSE and occupation.
- Next step: Alberto reruns `Rscript SciRep_cognitive_impairment_cerebrovascular_events_Shi_2026/R/02_consistency_checks.R`
  in the nix shell (block H now reads `suppl_table_s1.csv`); Claude checks the H rows; commit.
  If the authors reply, ask for n and events per model (the request went out before S1 was read,
  so it names the 51.9 % vs 73.3 % discrepancy only indirectly through the P = 0.0005). Then stage 2:
  reconstruct the Cox and Kaplan–Meier results from Table 2 and the numbers at risk while waiting
  for data.

### 2026-11-21 — Protocol v0.2 applied
- Done: `review.qmd` gains the quality table chunk (H2) and the "What the estimates mean" section
  (H3) with the left half fixed from the paper (cause-specific HR conditional on seven covariates
  in an unsized complete-case subset, read by the Discussion as "2.32 to 2.55 times higher risk");
  params protocol_version 0.2; registry 0.2; inventory G7 and H1–H3 filled; G7 note added to the
  screening concern.
- Decided (and why): v0.2 applied at stage 1 since nothing is published; the right half of the H3
  table waits for the stage 3–4 estimands.
- Open questions: as in the previous entry.
- Next step: Alberto renders `review.qmd` once so the freeze matches; stage 2 in a fresh
  conversation (reconstruction from Table 2 and the numbers at risk; H3 right half defined in
  `notes/04_analysis_plan.md` with an interpretation sentence per estimand).

### 2026-11-21 (evening) — Stage 2 run: reconstruction, reproduction, Model 1 calibration
- Done: `R/01_prepare_data.R` rebuilds 3,875 persons from Table 2 and the Fig. 2 numbers at risk
  under three timing scenarios (log `data/derived/RECONSTRUCTION_LOG.md`, assumptions A1–A6,
  results §4); `R/04_reproduce_cox_km.R` refits the unadjusted Cox, log-rank, 1 − KM and
  Aalen–Johansen curves and interval rates; `R/05_model1_age_confounding.R` calibrates an
  exponential model to the Table 2 counts and asks what age effect reproduces Model 1. Run three
  times by Alberto (two reconstruction bugs fixed: tail events censored before they happened;
  survivors censored before the tail events in the deterministic scenarios). Outputs
  `output/tables/stage2_*.csv`, two figures. Concerns, registry notes and status `reanalysis`
  updated; no evidence tag changed.
- Results in one line each: the three unadjusted HRs, CIs and log-rank p reproduce to the second
  decimal; the curves the numbers imply end at 8 % (CI) and 2 % (NCI) against the 100 % and
  0.45–0.70 drawn; two thirds of the exposed strokes and 60 % of the exposed deaths are forced
  into the last 0.2 years (rates 28–85 times those before); Model 1 is reproduced only if age
  multiplies the stroke hazard by ~1.5–1.7 per decade, and with a doubling per decade the
  adjusted HR would be 1.6–1.8 with a CI including 1.
- Decided (and why): the age distribution above the Table 1 quartiles is an explicit assumption
  (A6, log-normal truncated at 90, sensitivity 80–100) because an untruncated log-normal with
  that spread produces ages above 200 and made the first run meaningless; the figure is drawn
  from the deterministic scenario so that nothing in it is random; the KM value at the axis end
  under uniform timing (0.26) is reported as an artefact of A3–A4, not as a finding.
- Open questions: as before, plus whether the authors' Model 1 used age linear, categorical or as
  time scale (determines whether the calibration applies).
- Next step: stage 3 in a fresh conversation: `notes/04_analysis_plan.md` with estimands and an
  interpretation sentence each (cumulative incidence with death competing by group; exposure HR
  as a function of the age effect, with the age effect as a parameter; added value of MMSE over
  age for screening in the calibrated population), then the frequentist fit and the matching Stan
  model (stage 4) sharing the same likelihood. On the authors' data, if it arrives, the plan
  switches to the measured covariates and the continuous MMSE.

### 2026-11-22 — Stage 3 plan drafted; protocol v0.3 (the models written out)
- Done: `notes/04_analysis_plan.md` v1.0 (E1 piecewise-exponential competing risks on the
  reconstructed life table; E2 exposure HR as a function of the age effect, profiled in stage 3
  and under three priors in stage 4; E3 age-equivalent, c-index gain, screening metrics vs an age
  rule; section 8 steps S1–S5) with section 3b: the paper's Cox model and KM in notation, the
  p-value table, the re-analysis models, the parameter table, the causal diagram as dagitty code
  with every edge sourced (P/D/A/H) and the adjustment-set reading, the plate diagrams to draw in
  S3. Protocol v0.3 (checklist H4) applied: `review.qmd` gains "The models, written out" with
  the equations, the p-value table and the DAG chunk (adjustment sets computed in the chunk);
  params and registry 0.3. `lib/plate_diagram.R` added for the stage 4 figures; `shell.nix` gains
  dagitty and ggdag.
- Decided (and why): the DAG carries U (subclinical cerebrovascular disease) as an explicit
  assumed node because it separates the paper's prediction wording, which survives it, from its
  causal wording, which does not; the prior P2 reference for the age effect is left for Alberto
  to choose before stage 5.
- Open questions: as before; Alberto's reading of the plan (estimands, priors, the DAG edges).
- Later the same day: the DAG of protocol H4e is the graph of the Bayesian model (Levy–Mislevy
  convention, `lib/model_dag.R`), not a causal diagram; the two planned programs are drawn that
  way in the review from plan §3 and §5 (to be redrawn from the programs in S3); the causal
  structure stays as dagitty code in §3b.4 and is computed, not drawn, in the review.
- Next step: Alberto runs the tests and renders; commit; then S1 of the plan.

### 2026-11-22 (evening) — Skills; P2 confirmed; S1 of the stage 3 plan prepared
- Done: repo skills `dagify`, `render-check`, `new-review` and `tools/stan_to_dag.R` (committed).
  Alberto read the plan and confirmed P2 = LogNormal(log 2, 0.15) (plan §5; reference to quote at
  stage 5). S1 written: `R/lib_population.R` (A6 population code moved verbatim out of `R/05`,
  which now sources it), S1 block at the end of `R/01_prepare_data.R` writing
  `data/derived/pem_counts.csv`, `calibrated_population.csv` and nine JSON files in
  `data/derived/stan_data/`; `RECONSTRUCTION_LOG.md` §5; plan §7 records the file layout. A scratch
  copy of the block run by Claude on the committed reconstruction (outputs in the scratchpad only):
  events match Table 2 in all 28 scenario × model × group blocks; tail person-years 359 (uniform),
  709 (early), 723 (late) in the NCI group, isch model.
  On Alberto's question about censoring: the life table has no censoring before year 4 (A1, A4),
  which the paper's own design implies (non-attenders followed through records, nobody censored);
  a new concern "Loss to follow-up not reported; follow-up treated as complete through records"
  (REP-GUIDE, major, confirmed) added to `03_concerns.md`, `registry/issues.csv` (19 entries now),
  inventory B8 and F1, log §5. The quality table in `review.qmd` picks it up at the next render.
- Decided (and why): one exposure JSON per outcome with the ages at all three ceilings and an
  `age_max` switch, so the population is not written three times per outcome; ages to 3 decimals so
  that stages 3 and 4 read the same numbers; the E1 wide prior is a `beta_sd` key. The new concern
  is graded major because the exposed count (15) is sensitive to a few missed non-fatal strokes and
  the direction of the bias is not knowable from the paper; `confirmed` because the omission and
  the numbers at risk are the paper's own; the ascertainment argument is stated as a consequence.
- Open questions: as before.
- S1 run by Alberto and committed (recon_* and stage2_* unchanged; 9 JSON files; events match
  Table 2 in all 28 blocks). S2 prepared: `R/06_fit_frequentist.R` (E1 two models × three scenarios
  with 10,000-draw bootstrap, E1b vs stage 2 Cox and Table 2, E1c crude tail ratios and the group HR
  split at year 4, E2 profiled over θ_age ∈ {1, 1.25, 1.5, 1.75, 2, 2.5, implied} at three ceilings
  with profile-likelihood intervals, E3 age-equivalent, expected c-index and screening metrics for
  three flag rules, four checks of plan §8, two figures). Parse-checked only: the permission layer
  does not let Claude execute analysis scripts, so the first run is Alberto's.
- First run of `R/06` by Alberto: a bug in E2 (the per-decade age effect divided by 10 a second
  time, so the adjustment barely acted and HR(θ_implied) was 4.1, not 2.47) found by check 4 and
  fixed; two tolerances revised (plan §7); E1 gains the split-at-year-4 structure next to the
  proportional one, because the proportional model gives the exposed group 4.3 % by year 4 against
  2.6 % observed; the 4.2-year risks and the figure now come from the early scenario (plan §7).
  Confirmed by that run: E1b HRs 4.52 / 3.96 / 4.21 within 1–3 % of Table 2; tail rates 28–85 times
  the first four years; group HR for stroke 2.5 (0.99–6.4) before year 4 and 7.5 (3.6–15.5) after.
  Agreed with Alberto: a latent-variable (psychometric) model of cognition measured by the MMSE is
  added to the plan as a pre-specified source-B analysis after S2 (needs item or domain scores).
- Second run: all seven checks pass; figures checked (two rows, two columns; HR on a log scale).
  Stage 3 results: E1b 4.52 / 3.96 / 4.21; stroke HR 2.5 (0.99–6.4) before year 4, 7.5 (3.6–15.5)
  after; exposed CIF by year 4 4.3 % under proportionality against 2.6 % observed; 4.2-year risk
  8.1 vs 1.8 per 100 (RD 6, 3–12); E2 ischaemic stroke 4.4 → 2.47 (θ 1.56) → 1.84 (0.98–3.27, θ 2)
  → 1.47 (θ 2.5); death crosses 1 at θ 2; E3 at θ 2: 9 years of age (0.4–17), c 0.74 → 0.74
  (+0.003), "age ≥ 65" catches 53 % of future strokes vs 19 % for MMSE < 24. Committed as S2.
  Plan addition after S2: §1 E5 and §3c, cognition as a latent variable (GRM with education in the
  item locations, structural part, PEM outcome), source B only; §7 row; contacts.md notes the data
  to ask for if the authors engage.
- Next step: S3 in a fresh conversation: `stan/pem_competing.stan`, `stan/exposure_age.stan`,
  `run_model.sh` (switches prior_only, beta_sd, prior, age_max), prior-predictive section of
  `R/03_postprocess.R`, DAGs redrawn from the programs (dagify skill), review chunk updated.

### 2026-11-22 (night) — S3 of the plan prepared: the two Stan programs, the runner, the prior-predictive script
- Done: `stan/pem_competing.stan` (E1, E1b, E1c; switches `prior_only`, `beta_sd`, `split`) and
  `stan/exposure_age.stan` (E2, E3; switches `prior_only`, `prior`, `age_max`; the expected c-index
  and the screening metrics of `R/06` as generated quantities), both accepted by `stanc`
  (syntax and types only; not compiled, not sampled). `run_model.sh` rewritten from P001's
  (`--prior-only`, `--beta-sd`, `--split`, `--prior P1|P2|P3`, `--age-max`; draws in
  `$FITS_DIR/<article>/<model>/`, suffix scheme and seeds in its header; chain output to a log
  file per chain). `R/03_postprocess.R --prior`: prior predictive of the cell counts, cumulative
  incidences, HRs and tail ratios against the life table and Table 2, sampler diagnostics of the
  prior runs, and mapping checks (CIF, tail ratio, E, c-index, screening metrics recomputed in R
  from the parameter draws, tolerance 1e-4); parse-checked, helpers tried on synthetic draws.
  `R/01_prepare_data.R` writes a `split` key in the six `pem_*.json`. DAGs redrawn from the
  programs (12 and 17 nodes; scratch drawings checked for layout) in the `review.qmd` chunk;
  plan §3b.5, §7 (S3 row) and §8 (S3 row) updated.
- Decided (and why): the split-at-year-4 structure is a switch of the same program, because
  stage 3 reports E1 from both structures (plan §7, S2) and the side-by-side table needs both;
  the exposure prior runs use one outcome file, the prior being the same for the three; μ and
  the 4.2-year risk share one node in the DAG (same hazard, two horizons).
- Open questions: as before. To watch in the prior predictive: the tail cells of the exposed
  group (10 strokes and 9 deaths in 17.8 person-years, a rate about 100 times the prior median
  of α) may fall outside the prior 95 %; if so it is the tail anomaly of E1c showing up against a
  prior written for ordinary rates, and Alberto decides whether the α prior stays as planned.
  `R/06_fit_frequentist.R` and the `stage3_*` outputs were still untracked at the start of this
  session although S2 is recorded as committed: they go in the S3 commit.
- Next step: Alberto runs, from the repo root in the nix shell: `Rscript <art>/R/01_prepare_data.R`
  (only the six `pem_*.json` should change); the five prior runs (plan §8, S3 row);
  `Rscript <art>/R/03_postprocess.R --prior`. Claude checks the three tables and two figures;
  render `review.qmd` (render-check skill); commit. Then S4: `run_all.sh` and the main section of
  `R/03_postprocess.R`.
- S3 run by Alberto (2026-11-22): `R/01` changed only the six `pem_*.json`; both programs compile;
  the five prior runs pass the §5 thresholds (R-hat 1.00, ESS > 1,600, no divergences); the 16
  mapping checks are below 3e-6 against a tolerance of 1e-4 (one bug fixed in the `convergence()`
  helper of `R/03`: a column named `run` masked the run object). Prior predictive: 51 of 58 cell
  and group counts within the prior 95 %. Outside: the six tail cells with 9–41 events (all but the
  27 strokes of the unexposed) and the unexposed (0, 1] cell of ischaemic stroke (0 events where
  the prior median is 18); the four crude tail ratios (23–85) lie above the prior 95 % (upper limit
  13–16). Cumulative incidences at 4.2 years: prior 95 % 0.3–43 %, crude values at percentiles
  0.16–0.70. The exposure priors cover the two counts of the three outcomes (percentiles 0.33–0.63).
- Open for Alberto: whether the α prior stays as planned given the tail cells (Claude's proposal:
  keep it; the cells have 9–41 events against a prior SD of 1.5, and the comparison with stage 3
  shows any shrinkage). Expected in S4: under `--split` the tail group effect rests on 10 exposed
  events, so Normal(0, 1) will pull the stage 3 HR of 7.5 towards about 6; the `--beta-sd 2` run
  measures that.

### 2026-11-22 (late) — S3 committed; α prior kept; S4 prepared
- Done: S3 committed by Alberto (`e5e791f`, render checked: draft page, two DAG files in the
  freeze, no stale files). S4 written: `run_all.sh` (29 runs through `run_model.sh`, resumable,
  `--dry-run`) and the main section of `R/03_postprocess.R` (no argument): `stage4_convergence.csv`,
  `stage4_ppc.csv`, `stage4_estimates.csv`, `stage4_side_by_side.csv` (paper, stage 2, stage 3 and
  stage 4 per estimand, joined on model, scenario, structure, prior, ceiling and term),
  `stage4_ppc_pem.png`, `stage4_hr_by_prior.png`. A scratch copy of the main section was run by
  Claude on the five prior-only runs (outputs in the scratchpad only): it runs end to end and the
  stage 3 and paper columns land on the right rows; the split runs and the 80/100 ceilings were
  not exercised.
- Decided (and why): the α prior stays as planned (Alberto; plan §7): written before the data,
  not to be tuned to the tail anomaly. One run per outcome added, `--split --beta-sd 2`, to
  measure the shrinkage of the tail group effect. P1 is read beside the stage 3 profile at the
  implied θ_age and P2 beside θ_age = 2; P3 has no stage 3 counterpart.
- Open, cosmetic: the two-line DAG labels (RD/RR, c/sens, μ/r) overflow their nodes slightly; to
  fix when the section is rewritten in S5.
- Next step: Alberto runs `./<art>/run_all.sh` then `Rscript <art>/R/03_postprocess.R`; Claude
  checks the four tables and two figures against plan §6; commit. Then S5: H3 right half and the
  results sections of `review.qmd`, the P2 literature reference, registry status.

### 2026-11-23 — S4 run: 29 posterior runs, side-by-side table
- Done: Alberto ran `run_all.sh` (29 of 29) and `R/03_postprocess.R`. All runs pass the §5 thresholds
  (R-hat ≤ 1.01, ESS ≥ 920, no divergences, E-BFMI ≥ 0.86); 310 of 310 posterior predictive counts
  within the 95 %; both figures checked.
- Results: E1b HR 3.9 / 3.5 / 3.7 (isch / any / death), 12–14 % below stage 3 under Normal(0, 1),
  5–7 % below under Normal(0, 2). Split at year 4, ischaemic stroke: 1.9 (0.71–4.3) before,
  5.9 (2.7–12) after (stage 3: 2.5, 7.5); with SD 2: 2.2 and 7.1. E2 ischaemic stroke: P1 2.25
  (1.17–3.96), P2 1.68 (0.85–3.30), P3 1.93 (0.83–4.55); all three outcomes include 1 under P2 and
  P3, none under P1. E3 under P2: age-equivalent 6–7 years with intervals from below 0 to 21–24; c gain 0.001–0.002.
- Decided (and why): the P1 counterpart for death is the stage 3 grid point 1.5, not the implied
  1.88 (plan §7); the E1 shrinkage is larger than the "few percent" of §6 and is logged, prior kept.
- Open for S5: P1 is not "as Model 1 implies" for death (implied 1.88): say so, or read death under
  P2 only. The proportional-model tail ratio is common to both groups by construction, so its
  stage 3 column (crude, by group) is comparable only in the split runs. The P3 age-equivalent has
  an upper limit above 200 years (θ_age near 1): report the median and the share above 10 years.
- Next step: Alberto reruns `Rscript <art>/R/03_postprocess.R` (pairing fix; only the stage 3
  columns of the death P1 rows and the grey P1 point of the death panel change), commit; then S5.

### 2026-11-23 (later) — S4 committed; S5 written: re-analysis sections of the review
- Done: S4 committed (`19ee88b`). `review.qmd`: header callout; Re-analysis (data, stage 2, E1 hazard
  ratios, split at year 4, tail rates, cumulative incidences, E2 by prior, E3; seven tables, three
  figures, six evidence boxes, all numbers inline from `output/tables/`); "What this review fits"
  (equations, priors, limitations) and "Parameters side by side"; "What the estimates mean" (five
  rows); Right of reply; Reproducibility. Two-line DAG labels reduced so that they stay inside the
  nodes. `R/03_postprocess.R`: x label of `stage4_hr_by_prior.png` no longer says "P1 as Model 1
  implies". `references.bib`: Kelly-Hayes 2010 for P2. A scratch run of every chunk and inline
  expression by Claude (tables printed to the terminal only, system R): no error, no missing value.
- Decided (and why): absolute risks are quoted from the early-scenario split-at-year-4 run, because
  it is the structure that reproduces both the year-4 and the 4.2-year crude proportions (plan §7,
  S2); the death row under P1 is kept in the tables and labelled as not corresponding to Model 1;
  the P3 age-equivalent is shown with a sentence on why its upper limit is not interpretable.
  Registry status stays `reanalysis`: the stage 1 sections of the review are not drafted yet.
- Open: Alberto checks the Kelly-Hayes wording against the full text (the search excerpt says
  "after the age of 45"); Summary and verdict, What the paper does, Design, Measurement, Model
  adequacy, Internal consistency, Reporting, Do the conclusions follow, What would settle the open
  points and Minor are still the template text (stage 5 proper, from `notes/01`–`03` and the
  consistency tables); the primer.
- Next step: Alberto reruns `Rscript <art>/R/03_postprocess.R` (figure label), renders
  `review.qmd`; Claude checks the render (render-check skill); commit. Then the stage 1 sections.

### 2026-11-23 (evening) — S5 committed; stage 1 sections of the review drafted
- Done: S5 committed (`ed4a3d7`, render checked). `review.qmd` now has every section: Summary and
  verdict, What the paper does (the paper's Table 2), Design (time origin, two "baselines",
  exclusion for missing MMSE, loss to follow-up), Measurement (cut-off and schooling, occupation
  missing for about 29 %, outcome ascertainment), Model adequacy (age and schooling, death as
  censoring, 15 exposed events, covariates chosen by p-values), Internal consistency (what is
  consistent; Figure 2 against Table 2; numbers at risk against event counts; Table 1 and S1),
  Reporting, Do the conclusions follow, What would settle the open points, Minor. Four new tables;
  evidence boxes carry the tags of `notes/03_concerns.md` unchanged. One setup chunk at the top
  reads all raw, consistency and stage 2–4 tables. Scratch run of all chunks and inline expressions
  by Claude: no error, no missing value (two table bugs found and fixed that way). Registry status
  `draft`.
- Decided (and why): verdict drafted as "major concerns", with "not supported" for the screening
  recommendation only: the registry rule gives major concerns (no critical issue) and the screening
  claim is the one the paper's own counts contradict. It is Alberto's decision; the registry
  `verdict` cell is left empty until he confirms.
- Open: Alberto confirms or rewords the verdict; Kelly-Hayes wording to check against the full
  text; the plain-language primer; the full text goes to the authors only if they engage (right of
  reply), otherwise publication on or after 2026-12-11.
- Next step: Alberto renders `review.qmd`; render-check; commit. Then the primer.

### 2026-11-23 (night) — Protocol 0.4: design codes for observational studies
- Done: render of the full draft checked (clean). Alberto noticed that the quality table showed no
  design issue while the Design section discusses four. Cause: the taxonomy's design codes covered
  experiments only. Protocol 0.4: checklist B10–B13 (time origin and exposure timing, selection
  into the analysed sample, follow-up and attrition, temporal order) and codes `DES-ORIGIN`,
  `DES-SELECT`, `DES-ATTRIT`, `DES-TEMPORAL`. Three P002 issues recoded in `registry/issues.csv`
  and `notes/03_concerns.md` (follow-up timeline CON-XREF to DES-ORIGIN; exclusion for missing MMSE
  MEA-MISSING to DES-SELECT; loss to follow-up REP-GUIDE to DES-ATTRIT), severity and tags
  unchanged. Inventory B10–B13 filled; params and registry 0.4; templates updated.
- Decided (and why): applied before publication, as 0.2 and 0.3 were; it moves issues between
  domains and does not change what counts as a flaw. The two "baselines" stay MEA-COVAR (covariate
  timing). A short paragraph under the quality table names the three points discussed in one
  section and counted in another row.
- Open: as above (verdict, Kelly-Hayes wording, primer, right of reply). Outcome ascertainment
  differing by group has no code of its own (B12 mentions it); to decide when a paper needs it.
- Next step: Alberto runs `Rscript lib/tests/run_tests.R`, renders the review and `protocol.qmd`;
  render-check; commit.

### 2026-11-25 — Protocol 0.4 and selection v0.3 committed and pushed; primer drafted
- Done: `cd8e4e7` (stage 1 sections, protocol 0.4) and `938a031` (selection rule v0.3: ten journals
  per field, one drawn at random per batch with `tools/journal_draw.py`; field journals without the
  subfield filter; paywalled papers obtained by library, authors or purchase; colleagues' requests
  in the selected track, disclosed) pushed. `primer.qmd` drafted (HTML only, `draft: true`): what
  the study did, what we did, the quality table in plain labels, five things a reader should know
  (screening misses four in five; the age gap; schooling; figure against table; dates), the
  re-analysis in five bullets, a five-row table, what it does and does not mean. Every number
  inline from `data/raw/` and `output/tables/`; scratch run of all chunks and inline expressions by
  Claude: no error, no missing value. The review's opening callout links the primer.
- Decided (and why): absolute risks from the early-scenario split run, as in the review; the
  adjusted ratio shown under the three age-effect priors in words ("about one and a half",
  "doubles", "we do not know").
- Open: verdict wording and registry `verdict`; Kelly-Hayes wording against the full text;
  right of reply (publication on or after 2026-12-11 if no reply).
- Next step: Alberto reads the primer, renders `primer.qmd` and `review.qmd`; render-check; commit.

### 2026-11-25 (later) — Primer committed; verdict confirmed
- Done: primer committed and pushed with the new site motto ("Science anyone can check"; footer
  and front page). Alberto confirmed the verdict: `major concerns`, with the screening
  recommendation described as not supported by the reported counts. Registry `verdict` filled.
- Decided (and why): not `conclusions not supported`: no issue is graded critical; the screening
  claim is contradicted by the paper's own table (confirmed), while "independently forecasted" is
  shown to depend on an unreported age effect, on reconstructed data (inferred).
- Open: Kelly-Hayes wording against the full text; right of reply: if no reply by 2026-12-11,
  fill the Right of reply section, set `draft: false` in `review.qmd` and `primer.qmd`, registry
  status `published` with the date; if the authors engage, they get the full text first.
- Next step: nothing until a reply arrives or 2026-12-11.

### 2026-11-25 (evening) — Italian primer drafted
- Done: verdict commit pushed (`471d57a`, render checked). `primer_it.qmd` drafted: a translation
  of `primer.qmd` with the same chunks and inline numbers (`lang: it`, decimal comma, `draft: true`);
  the two primers link each other; `_quarto.yml` renders `*/primer_it.qmd`. Scratch run by Claude:
  no error, no missing value.
- Decided (and why): the paper's sentences stay quoted in English with an Italian gloss, so that
  the quotation remains exact.
- Open: Alberto reads the Italian; Kelly-Hayes wording; right of reply (2026-12-11).
- Next step: Alberto renders both primers; render-check; commit.

### 2026-11-25 (night) — Kelly-Hayes wording checked
- Done: Italian primer committed and pushed. The P2 reference read in full (PMC3006180, the
  author manuscript; not the publisher's typeset pages). Its sentence: "The risk increases with
  age, the incidence doubling with each decade after the age of 45 years", in the Discussion,
  stated for both sexes together and without a reference of its own. Bibliographic details in
  `references.bib` confirmed (J Am Geriatr Soc 2010;58 Suppl 2:S325-S328, PMID 21029062).
  `review.qmd` now quotes the sentence, with the age threshold, instead of paraphrasing it, and
  notes that the cohort enrols from 40.
- Decided (and why): the reference is kept as the stated source of P2: it is a narrative review
  by a Framingham investigator and the prior was fixed on it; the review says what kind of source
  it is. A primary source with rates by decade of age would be stronger; not required for the
  argument, which shows the result under three priors.
- Open: right of reply (a reply, or 2026-12-11).
- Next step: Alberto renders `review.qmd`; render-check; commit.

### 2026-12-14 — Correspondence: window closed, no reply
- Done: the reply window closed on 2026-12-11 (data request sent 2026-11-20 23:19 CET, plus 21
  days; the only message sent, `correspondence/2026-11-20_data_request_SENT.md`). Check by Alberto
  on 2026-12-14 at 19:24 CET: the fetch script run on that file filed zero messages; spam folder
  empty. No reply had been received by 2026-12-14. The authors have not engaged. No file other
  than this one changed: the Log holds messages only, the registry row stands (`authors_contacted`
  2026-11-20 data request; `reply_received` empty; status `draft`). `tools/quote_audit.py`: 1,120
  verbatim words, class A (CC BY-NC-ND 4.0), no ceiling.
- Decided (and why): no second notice and no reminder: the request states that the commentary is
  published without further notice after three weeks. The second route named in `contacts.md`
  (Tiantan epidemiology office) was not used. Publication proceeds on the reported numbers.
- Open questions: none on correspondence. A reply that arrives after publication is published as
  a dated addendum, in a new correspondence conversation.
- Next step: stage 5. In `review.qmd`, replace the TODO of the Right of reply section (line 957)
  with "No reply had been received by 2026-12-14." and the "reply: pending" of the opening callout
  (line 17); set `draft: false` in `review.qmd`, `primer.qmd` and `primer_it.qmd`; Alberto runs
  `quarto render`; render-check; registry status `published` with `date_review_published`;
  README index. Done when the three pages are live on reviews.telepsichiatria.org.
- Open the next conversation with: `P002 stage 5: right of reply and publication`

### 2026-12-14 (evening) — Stage 5: right of reply filled, publication prepared
- Done: `review.qmd`: `draft: false`, `date: 2026-12-14`, opening callout ("no reply had been
  received by 2026-12-14"), Right of reply section (no reply; published on the reported numbers; a
  later reply is published there with its date). `primer.qmd` and `primer_it.qmd`: `draft: false`,
  `date: 2026-12-14`, callout sentence on the missing reply. Registry: status `published`,
  `date_review_published` 2026-12-14. README index row. Rendered by Alberto (`quarto render`, then
  `quarto render index.qmd`); render checked by Claude: the three pages are full pages, the frozen
  results changed only in the edited lines, no computed number moved, no stray file; the home page
  lists Shi 2026 in both tables (programme row: 0 critical, 13 major, 6 minor; 14 confirmed,
  4 inferred, 1 needs-data; 19 issues, as in `registry/issues.csv`).
- Decided (and why): the registry was set to `published` before the render, not after as the
  previous entry said: the home page tables are built from the registry. The front-matter date
  of the three pages is the publication date, as for P001. `index.qmd` was rendered by name: with
  `freeze: auto` the full render reused its frozen results of 2026-12-13, because its own source
  had not changed, and the two tables showed P001 only.
- Checklist I: I1 data request and notice by email on 2026-11-20; I2 no reply; I3 the site only,
  so far.
- Open questions: whether a PubPeer comment is posted for P002 (Alberto; `pubpeer_url` is empty).
  Parked in `protocol/proposals.md`: the render-check skill does not say that `index.qmd` must be
  rendered by name when the registry changes. The P002 pages are HTML only; the links between
  pages in PDF (proposal of 2026-12-12) do not concern them.
- Next step: Alberto commits and pushes; done when the GitHub Action is green and the three pages
  and the home page row are live on reviews.telepsichiatria.org. A reply from the authors opens a
  correspondence conversation and is published as a dated addendum.
- Open the next conversation with: `P002 correspondence: reply received` (only if one arrives);
  for PubPeer, `P002 stage 5: PubPeer comment`.

### 2026-12-14 (night) — Stage 5: live; PubPeer comment drafted
- Done: `5a06245` pushed by Alberto after his own reading of the local site. The GitHub Action
  ended in success at 19:42 CET; at 19:50 the three P002 pages and the home page on
  reviews.telepsichiatria.org had the same sizes in bytes as the local `_site/` files
  (397,371; 85,826; 89,563; 72,413), the home page lists Shi et al. 2026 and the review carries
  the Right of reply sentence. `notes/05_pubpeer_comment.md` drafted by Claude in the same
  conversation, at Alberto's request (by `CONVERSATIONS.md` rule 2 it was a new conversation):
  five points (Figure 2 against Table 2; follow-up dates against the median follow-up; numbers
  at risk against the deaths; the manual-worker row and the size of Model 2; screening), two
  tables, link to the review, the data request and the missing reply. Numbers read from
  `data/raw/` and `output/tables/` and copied by hand; quotations checked against the full text.
  Crossref on 2026-12-14: still Article in Press, no correction.
- Decided (and why): nothing yet; the draft is not read by Alberto and not posted.
- Open questions, for Alberto: (1) point 3 is tagged `needs-data` in the concerns (the
  arithmetic is the paper's, the explanation is unknown): keep it, or post four points; (2) a
  letter to the editorial office or a Matters Arising, as for P001, or PubPeer only; (3) the
  draft becomes public in the repository when committed and pushed: commit it now, or after the
  posting, as P001's was.
- Next step: Alberto reads `notes/05_pubpeer_comment.md`; corrections; he posts it, signed; then
  registry `pubpeer_url`, `quarto render index.qmd` (the home page table reads the registry),
  checklist I3, title line of the notes file.
- Open the next conversation with: `P002 stage 5: PubPeer comment, after Alberto's reading`

### 2026-12-14 (night, later) — Stage 5: PubPeer comment posted; link on the home page
- Done: Alberto posted the comment on PubPeer on 2026-12-14:
  https://pubpeer.com/publications/140B7054C367E3A4E9AA1058AACE1B. He put the address in
  `registry/papers.csv` (`pubpeer_url`) and ran `quarto render index.qmd` (20:01 CET). Checked by
  Claude: the registry has 18 fields in every row; the frozen home page changed in one line and
  its "Reviews" table now has a Comment link in both rows (Shi, Bukhari); `_site/index.html`
  carries the address. `notes/05_pubpeer_comment.md`: title line, address, note.
- Decided (and why): the link goes on the home page at once, as for P001, without waiting for
  PubPeer's moderation.
- Checklist I3: the site (2026-12-14); PubPeer (2026-12-14; moderation outcome not recorded).
- Open questions, for Alberto: (1) whether the comment was posted word for word as in
  `notes/05_pubpeer_comment.md` (five points, two tables) or with changes: if changed, the file
  takes the posted text; (2) moderation outcome, to record when known; (3) a letter to the
  editorial office or a Matters Arising, or PubPeer only; (4) the review page itself does not
  link the PubPeer comment (P001: same question, open).
- Next step: none in force. A reply from the authors, on PubPeer or by email, opens a
  correspondence conversation.
- Open the next conversation with: `P002 correspondence: reply received` (if one arrives)

### 2026-12-14 (late night) — Stage 5: letter to the editorial office and Matters Arising drafted
- Done: `37d2513` pushed by Alberto; at 22:10 CET the live home page carried the PubPeer link
  for P002 and had the size of the local file (72,498 bytes). Alberto decided that a letter to
  the editorial office and a Matters Arising follow, as for P001. Three drafts by Claude, none
  read by Alberto, none sent or submitted, all local: `notes/06_matters_arising.md` (main text
  1,062 words, abstract 152, one table, three references; five points: screening, the curves of
  Figure 2, numbers at risk and dates, the sample of Model 2, age), a line in `.gitignore` for
  it as for P001's; `correspondence/2026-12-14_letter_to_editor_DRAFT.md` (four points on the
  record, the submission announced); `correspondence/2026-12-14_cover_letter_matters_arising_DRAFT.md`.
  Numbers copied by hand from `data/raw/`, `output/tables/` and the review as published;
  the journal's policy page was not read again (format as recorded for P001 on 2026-12-12).
- Decided (and why): both routes, as for P001 (Alberto). The drafts were written in the
  conversation of the publication at his request (`CONVERSATIONS.md` rule 2 would open another).
- Checklist I3: the site (2026-12-14); PubPeer (2026-12-14; moderation outcome not recorded);
  letter to the editorial office and Matters Arising: drafted, not sent.
- Open questions, for Alberto: (1) the Age paragraph of the manuscript is `inferred` and rests
  on the reconstruction: keep it, or submit the four points checkable from the article alone;
  (2) the deaths after year 4 are `needs-data` as to their explanation; (3) the authors have
  not seen the full review: read on the journal's page whether a Matters Arising expects that,
  and if so send the corresponding author the links first (a correspondence unit, with a Log
  row); (4) competing interests: only the public review is named; (5) order and timing of
  letter and submission; the sentence on the article being still in press; (6) the signature
  block and the editorial address key (`scirep_editorial` is in P001's `addresses.local` only);
  (7) whether the PubPeer comment was posted word for word as in `notes/05_pubpeer_comment.md`.
- Next step: Alberto reads the three drafts and answers the points above; then corrections, the
  letter sent with `tools/send_email.py` (dry run first), the `.docx` files and the attachment
  as for P001 (2026-12-13), the submission; each recorded in the Log of `contacts.md` and in I3.
- Open the next conversation with: `P002 stage 5: letter to the editor and Matters Arising, after Alberto's reading`

### 2026-12-15 — Stage 5: drafts corrected; notice sent to the corresponding author
- Done: the three drafts checked by Claude against `data/raw/`, `output/tables/` and the published
  review. `notes/06_matters_arising.md`, Age paragraph rewritten (main text 1,113 words); letter to
  the editorial office, points 2 and 3; cover letter, contact with the authors. Alberto sent
  `correspondence/2026-12-15_notice_to_authors_SENT.md` to Han at 15:53 CET (links to the review
  and to PubPeer, letter and Matters Arising announced, six points); Log row in `contacts.md`,
  registry `authors_contacted`. The date of the notice is in the letter and in the cover letter.
  The letter to the editorial office is not sent; the Matters Arising is not submitted. Crossref
  on 2026-12-15: no volume, no article number, no correction.
- Decided (and why): the Age paragraph stays, corrected (Alberto): the first draft compared 2.47
  (stage 3, age effect fixed) with 1.68 (stage 4, with priors) as if only the age effect differed;
  it now gives 1.84 (0.98-3.27) and 1.68 (0.85-3.30), both in Table 10 of the review, names
  education as absent from the reconstruction, and no longer says that the association "holds for
  one value" of the age effect. In the letter, point 3 (deaths after year 4, `needs-data`) asks
  for an explanation and is not listed as an error; point 2 says that the 2010-2011 origin would
  allow the median. The authors are told before the editor (Alberto). The sentence of the data
  request on the full text before publication applied to a reply, and none came (Alberto). The
  offer to send the Matters Arising text was cut from the notice (Alberto). No competing interest
  to add; the AI declaration is true of this review (Alberto). The notice was handled in this
  conversation at his request (`CONVERSATIONS.md` has a unit of its own for it).
- Checklist I3: the site (2026-12-14); PubPeer (2026-12-14; in moderation on 2026-12-15; Alberto
  added Han's address to the post, as PubPeer asks); letter to the editorial office and Matters
  Arising: drafted, not sent.
- Promised in writing to Han: factual errors corrected; a reply published in full, with its date,
  on the page of the review.
- Later the same day: `review.qmd`, text under Table 10: the stage 3 value (1.84, 0.98-3.27) is
  now given before the stage 4 one, with a dated entry in a new section, Corrections (Alberto's
  decision); in the same paragraph "near 1.5 per decade" becomes "clearly below a doubling per
  decade", because at a fixed 1.75 the interval still excludes 1. No estimate or verdict changes.
  The primers compare the three priors with each other and stay as they are. PubPeer comment posted word for word as in
  `notes/05_pubpeer_comment.md` (Alberto). Journal policy: taken as for P001, same journal
  (Alberto); as there, the corresponding author now has the review.
- Open questions: PubPeer moderation, to record when known.
- `review.qmd` rendered by Alberto (16:09 CET) and checked by Claude: compared with the page
  published on 2026-12-14, only the edited paragraph, the Corrections section and the setup code
  differ.
- Next step: done the same day, see the next entry.

### 2026-12-15 (16:14) — Stage 5: correction live; letter sent to the editorial office
- Done: `d5ccfde` pushed by Alberto; at 16:14 CET the live review carries the Corrections section
  and has the size of the local file (402,974 bytes). Alberto sent the letter to the editorial
  office at 16:14 CET: `correspondence/2026-12-15_letter_to_editor_SENT.md` (local; drafted as
  `2026-12-14_letter_to_editor_DRAFT.md`, renamed to the day it went out). Log row in
  `contacts.md`. Cover letter: date of the letter and signature filled in.
- Decided (and why): nothing new.
- Checklist I3: the site (2026-12-14, corrected 2026-12-15); PubPeer (2026-12-14, in moderation on
  2026-12-15); letter to the editorial office (sent 2026-12-15); Matters Arising: not submitted.
- Open questions: PubPeer moderation, to record when known. No date is set by us or by the
  journal; the letter says "in the coming days" for the submission.
- Next step: Alberto reads `notes/06_matters_arising.md` and
  `correspondence/2026-12-14_cover_letter_matters_arising_DRAFT.md` for the last time. Claude
  gives the commands for three files in `correspondence/attachments/` (local), as for P001: the
  manuscript and the cover letter in `.docx`, and the correspondence with the authors (the
  messages of 2026-11-20 and 2026-12-15) as one PDF. `{submission_date}` in the cover letter and
  `{author_email}` in the manuscript are filled in then; "in moderation" is cut if the comment is
  public. Alberto submits online. Done when the manuscript number is in the Log and in I3. A reply
  from Han or from the editorial office comes first: it opens a correspondence conversation, and
  the contact paragraph of the cover letter (and of the manuscript, for Han) is rewritten.
- Open the next conversation with: `P002 stage 5: Matters Arising, submission`

### 2026-12-15 (evening) — Stage 5: Matters Arising ready, submission from 2026-12-29
- Done: the manuscript's numbers checked by Claude against `data/raw/` and `output/tables/`, its
  quotations against the full text. Two additions to `notes/06_matters_arising.md` approved by
  Alberto: the specificities of "age 65 or over" and of MMSE < 24 (84 % and 95 %), and the notice
  of 2026-12-15 in the contact sentence. Main text 1,131 words, count updated in the cover letter.
  `correspondence/attachments/build_submission.sh` written by Claude (local): it makes the two
  `.docx`, the PDF of the two messages to Han and `SHA256SUMS`, and fills in the date and the
  address. Tried with a dummy address in the scratchpad only; the real files are not built.
  Journal's policy page read again: format and absence of a charge as recorded for P001. Crossref:
  no volume, no article number, no correction.
- Decided (and why): submission from 2026-12-29 (Alberto). The policy asks that the comments
  ideally reach the authors first and gives no response after two weeks as its example of a failed
  contact; Han has had the review since 2026-12-15.
- Checklist I3: unchanged; Matters Arising not submitted.
- Open questions, for Alberto: (1) the comparison of the age rule with the test is incomplete in
  the published pages. The rule flags 17 % of the calibrated population, the test 5 %
  (`stage3_e3_screening.csv`), and its predictive value is slightly lower (6.6 % against 7.5 %).
  `primer.qmd` ("A birthday does better than the test") and `primer_it.qmd` ("La data di nascita
  fa meglio del test") give the sensitivities only. `review.qmd` has all three measures in Table
  12, but the text under it gives the sensitivities only, and its last sentence says "on the
  published numbers" of a result that comes from the reconstruction. Proposed: a dated correction
  before 2026-12-29, because the manuscript cites the review. (2) PubPeer moderation (the site
  refuses scripts: Alberto looks in the browser).
- Next step: first the correction of (1), if Alberto agrees. Then, on or after 2026-12-29:
  `tools/fetch_email.py --dry-run` on the threads of the notice and of the letter to the editor;
  if there is no reply, `AUTHOR_EMAIL=<address> build_submission.sh YYYY-MM-DD` in the nix shell,
  the two `.docx` opened and read, "in moderation" cut from the cover letter if the comment is
  public (before the build), submission online by Alberto. Done when the manuscript number is in
  the Log and in I3. A reply comes first: correspondence conversation, contact paragraphs rewritten.
- Open the next conversation with: `P002 stage 5: correction of the age rule comparison`; from
  2026-12-29, `P002 stage 5: Matters Arising, submission`

### 2026-12-16 — Stage 5: age rule comparison and one verdict sentence corrected
- Done: `review.qmd`, text under Table 12 (E3): the rule "age ≥ 65" finds more future strokes than
  MMSE < 24 because it flags more people (17 % against 5 %); specificity (84 % against 95 %) and
  predictive value (6.6 [4.3, 9.4] against 7.5 [4.3, 11.8] per 100 flagged) now in the text, with the
  value under P1 (39 % instead of 53 %); the last sentence no longer attributes the comparison to
  "the published numbers". Share flagged added to the table of "What the estimates mean".
  `primer.qmd` and `primer_it.qmd`: the point "A birthday does better than the test" rewritten with
  both sides, table row completed, dated note at the foot. Summary: "place most events in the last
  ten weeks" becomes "most deaths". Two entries of 2026-12-16 in Corrections. Edited on the evening
  of 2026-12-15, dated to the day of publication. Rendered by Claude at Alberto's request (23:46
  CET); text compared with the live pages: only the edited passages, the setup code and the embedded
  source differ. No estimate changes; registry unchanged.
- Decided (and why): the table does not show that one rule is better than the other, and the pages
  say so; what speaks against the test is the small gain over age and sex (c-index +0.002, on the
  reconstruction) and the 66 of 81 strokes it misses (the paper's counts). "Most deaths" (Alberto):
  the numbers at risk force at least 50 of 86 deaths after year 4 but only 4 of 81 ischaemic strokes,
  and the uniform reconstruction puts 37 of 81 strokes there. The manuscript, the notice to Han, the
  letter to the editor and the PubPeer comment speak of deaths only on this point and do not change.
- Checklist I3: the site (2026-12-14, corrected 2026-12-15 and 2026-12-16); the rest unchanged.
- Open questions: PubPeer moderation, to record when known.
- Next step: Alberto looks at the local pages, commits and pushes; done when the GitHub Action is
  green and the three live pages carry the corrections. Then, on or after 2026-12-29, the
  submission, as written in the entry of 2026-12-15 (evening).
- Open the next conversation with: `P002 stage 5: Matters Arising, submission` (from 2026-12-29);
  a reply first opens `P002 correspondence: reply received`

### 2026-12-17 — Correspondence: PubPeer comment resubmitted with four images
- Done: a PubPeer moderator asked for the figure and tables discussed to be included in the
  comment. Claude cropped Figure 2, Tables 1 and 2 (PDF) and Table S1 (supplement) at 300 dpi and
  placed them in the text under points 1 and 4, with credit lines
  (`correspondence/attachments/pubpeer/`, local). Alberto resubmitted the same day, text unchanged.
  `notes/05_pubpeer_comment.md` and the Log of `contacts.md` updated.
- Decided (and why): whole, unmodified crops with attribution, because the paper is CC BY-NC-ND
  4.0; each image once, at the first point that needs it.
- Checklist I3: PubPeer (2026-12-14, resubmitted 2026-12-17, in moderation); the rest unchanged.
- Open questions: the outcome of the moderation, to record when known.
- Next step: unchanged, the submission on or after 2026-12-29 as written in the entry of 2026-12-15
  (evening); "in moderation" is cut from the cover letter before the build if the comment is public.
- Open the next conversation with: `P002 stage 5: Matters Arising, submission` (from 2026-12-29);
  a reply first opens `P002 correspondence: reply received`

### 2026-12-18 — Correspondence: PubPeer comment accepted
- Done: the comment resubmitted on 2026-12-17 with four images was accepted by the moderators
  (Alberto, 2026-12-18). Recorded in `notes/05_pubpeer_comment.md` and in the Log of `contacts.md`.
  A row in `protocol/proposals.md`: images of the figures and tables discussed, prepared with the
  first draft of every PubPeer comment.
- Decided (and why): nothing new.
- Checklist I3: PubPeer (2026-12-14, accepted 2026-12-18); the rest unchanged.
- Open questions: none on PubPeer. The cover letter of the Matters Arising still says "in
  moderation" of the comment (local draft): to cut before the build.
- Next step: unchanged, the submission on or after 2026-12-29 as written in the entry of 2026-12-15
  (evening).
- Open the next conversation with: `P002 stage 5: Matters Arising, submission` (from 2026-12-29);
  a reply first opens `P002 correspondence: reply received`

### 2026-12-27 — Correspondence: the journal answers the letter of 2026-12-15
- Done: Alberto ran the fetch on the thread of the letter to the editorial office (2026-12-27,
  23:27 CET). Two messages filed, both local: `correspondence/2026-12-15_reply_reports_RECEIVED.md`
  (automatic acknowledgement, ticket number 64669782) and
  `correspondence/2026-12-22_reply_bollen_RECEIVED.md` (a Senior Editor of Scientific Reports:
  the journal is going to look into the matter and will write once a resolution has been
  reached). Checked by reading: no address and no telephone number left in either file (the one
  `@` is the publisher's public handle in the signature block); no attachment. Log rows rewritten
  in `contacts.md`, in date order.
- The reply gives no date, asks nothing, and does not mention the Matters Arising that the letter
  announced. Nothing from the authors: the registry column `reply_received` stays empty (it holds
  the authors' replies; the journal's messages are in the Log).
- Decided (and why): Alberto, 2026-12-27: the Matters Arising is submitted as planned, on or
  after 2026-12-29. The reply does not ask to wait, the letter announced the submission, and the
  journal's own inquiry and a Matters Arising are separate routes.
- Checklist I3: letter to the editorial office answered on 2026-12-22 (the journal is looking into
  it); Matters Arising not submitted; PubPeer unchanged.
- Dates in force: none set by the journal. The submission of the Matters Arising is possible
  from 2026-12-29, as before.
- Open questions: whether a short acknowledgement is sent to the editor (not decided). For the
  submission, the cover letter (local draft) quotes the ticket number and the editor's reply of
  2026-12-22, and loses "in moderation".
- Next step: unchanged, the submission as written in the entry of 2026-12-15 (evening), with the
  two changes to the cover letter named above.
- Open the next conversation with: `P002 stage 5: Matters Arising, submission` (from 2026-12-29);
  a further message from the journal opens `P002 correspondence: message from Scientific Reports`

### 2026-12-31 — Correspondence: first reply from the corresponding author; answer sent
- Done: The corresponding author's reply of 2026-12-31 (03:55 CET) filed by Alberto, with one attachment
  (`first message of 2026-12-31`;
  `data/raw/authors/2026-12-31_Response_to_Reviewer.docx`, hashed in `RECEIVED_LOG.md`; both local).
  It came in the thread of the notice of 2026-12-15. No address or telephone number is left in the
  filed message; the attachment holds no individual data. The authors take up five of
  the six points. Answer sent by Alberto at 11:29 CET
  (`correspondence/2026-12-31_answer_SENT.md`, local). Two Log rows, registry `reply_received` and
  `authors_contacted`, a `.gitignore` block for `data/raw/authors/`. Point-by-point reading and
  hand checks in `correspondence/2026-12-31_reply_brief.md` (local).
- Decided (and why), by Alberto: the Matters Arising is not submitted as it stands; it is first
  revised in the light of the reply (this replaces the decision of 2026-12-27). Help is offered for
  the individual data: reduced file, encrypted transfer, draft data sharing agreement; his privacy
  consultant is asked in a call.
- The content of the reply stays out of the committed files, because the repository is public
  and the answer promises to publish nothing received until the corresponding author says what may be published.
- Promised in writing to the corresponding author: the above; the address left out; the statement on the sample of
  Model 2 corrected if it proves mistaken; a reply published in full, with its date (2026-12-15).
- Checklist I2: the authors have replied, after publication. I3: Matters Arising on hold, not
  submitted; the rest unchanged. No concern, tag or number of the review changes here.
- Dates in force: none; the answer sets no date.
- Open questions, for Alberto: (1) whether the review page says now, in one dated line, that a
  reply arrived on 2026-12-31 (Right of reply; the callout and both primers mention the missing
  reply); (2) whether to write to the editor (ticket 64669782), whose letter of 2026-12-15 says that
  no reply had come and that a submission would follow, and to ask how the article will be
  corrected; (3) whether the article page already shows a corrected version; (4) the consultant's
  answer on the form of the agreement; (5) the cover letter and the manuscript say that no reply
  was received: both to be rewritten.
- Next step: Alberto decides (1) and (2). For (1), a stage 5 conversation: `review.qmd`, Right of
  reply, one dated line; render, render-check, push. The Matters Arising waits for the corresponding author's answer or
  for Alberto's decision to go on without it.
- Open the next conversation with: `P002 correspondence: reply from the corresponding author` if one arrives; otherwise
  `P002 stage 5: right of reply, dated line` or `P002 correspondence: send message to the editor`

### 2026-12-31 (11:41) — Stage 5: dated line on the reply; update sent to the editor
- Done: `review.qmd` (opening callout; Right of reply), `primer.qmd` and `primer_it.qmd` (opening
  callout) say that the corresponding author replied on 2026-12-31 and that the text they agree to
  publish will be added. The three pages rendered by name by Alberto (11:36-11:37 CET) and compared
  by Claude with the committed freeze: only the edited passages differ. Alberto sent an update to
  the Senior Editor of Scientific Reports at 11:41 CET
  (`correspondence/2026-12-31_update_to_editor_SENT.md`, local); Log row in `contacts.md`.
- Decided (and why), by Alberto: open questions (1) and (2) of the entry above are answered yes:
  readers and the editor are told of the reply, because the page and the letter of 2026-12-15 spoke
  only of its absence. The content of the reply is not on the site. Both units were handled in the
  conversation of the reply, at his request.
- Checklist I2: reply received on 2026-12-31, text to publish awaited from the corresponding author. I3: editor updated
  on 2026-12-31; Matters Arising on hold, not submitted.
- Dates in force: none, from us, from the corresponding author or from the journal.
- Open questions: (3), (4) and (5) of the entry above stand.
- Next step: none until the corresponding author or the journal writes, or Alberto decides to revise
  `notes/06_matters_arising.md` without waiting. A text that the corresponding author agrees to publish goes into the Right
  of reply section, with its date and without the address.
- Open the next conversation with: `P002 correspondence: reply from the corresponding author` or `P002 correspondence:
  message from Scientific Reports`; otherwise `P002 stage 5: Matters Arising, revision`

### 2026-12-31 (evening) — Correspondence: second message from the corresponding author
- Done: message of 17:22 CET filed by Alberto (18:10) with three archives
  (`second message of 2026-12-31`, `data/raw/authors/`; all local), and
  the journal's automatic acknowledgement of the update of 11:41 (ticket 64959648). Checked by
  Claude: no address or telephone number left in the messages; sizes and hashes of the archives as
  logged. The message answers the five questions and the point on age, sends the files asked for,
  and says what may be published. Reading, hand checks and open points:
  `correspondence/2026-12-31_reply_2_brief.md` (local). Two Log rows, registry `reply_received`.
- `.gitignore`: `*_RECEIVED.md` did not cover a second message of the same day and sender
  (`_RECEIVED_2.md`); pattern `*_RECEIVED_*.md` added before any commit.
- Decided, by Alberto: the answer to this message is parked, no date set; the corresponding
  author's name is left out of the records of the correspondence (Log, `RECEIVED_LOG.md`, registry,
  STATUS from this date), in line with their request for the published response; what the cover
  messages say is no longer summarised there.
- No concern, tag or number of the review changes here; the message bears on
  the concerns on the time origin, Figure 2, the sample of Model 2, the age effect and loss to
  follow-up, to be re-verified in a stage conversation.
- Dates in force: none.
- Open questions, for Alberto: the six listed at the end of the brief; first, the conditions of use
  of the third archive, which is not analysed until they are confirmed in writing.
- Next step, when Alberto resumes it: answer to the corresponding author (thanks, the conditions of use, the text to
  publish, the remaining questions). Then stage 2 on the files received.
- Open the next conversation with: `P002 correspondence: send answer to the second message`; after
  the confirmation, `P002 stage 2: reproduce on the authors' data`

### 2026-12-31 (18:19) — Correspondence: question on the conditions of use sent
- Done: short message sent by Alberto to the corresponding author at 18:19 CET
  (`correspondence/2026-12-31_data_authorization_SENT.md`, local). It asks for confirmation of the
  conditions of use of the files before any analysis, and says that the other points will be
  answered separately. Log row, registry `authors_contacted`.
- Decided (and why), by Alberto: this question goes out alone, because the use of the third archive
  depends on it; the full answer to the second message stays parked.
- Promised in writing: until the answer arrives, the third archive is not analysed or passed on.
- Checklist: I2 and I3 unchanged; Matters Arising on hold, not submitted.
- Dates in force: none.
- Open questions: those of the entry above; the privacy consultant's view, from the call.
- Next step: wait for the answer. Meanwhile the concerns on the sample of Model 2 and on the age
  effect can be re-read against the message and the corrected tables, in a stage conversation;
  nothing from them goes on the site before it is clear which text may be published.
- Open the next conversation with: `P002 correspondence: reply from the corresponding author`; to
  resume the parked answer, `P002 correspondence: send answer to the second message`; after the
  confirmation, `P002 stage 2: reproduce on the authors' data`

### 2027-01-02 — Correspondence: third message from the corresponding author; answer on the terms of use sent
- Done: message of 04:11 CET filed by Alberto, no attachment; no address or telephone number left
  in it. Reading in `correspondence/2027-01-02_reply_3_brief.md` (local). Answer sent by Alberto at
  11:39 CET (`correspondence/2027-01-02_terms_of_use_SENT.md`, local). Two Log rows, registry
  `reply_received` and `authors_contacted`, a note in `RECEIVED_LOG.md`.
- Decided (and why), by Alberto: the terms on access, storage and deletion are accepted. Whether
  aggregate results may go on the review page and on PubPeer is asked before the file is opened,
  because the review is public and its readers should see whether the data change it. The institution's
  authorisation is not asked about again: the answer received is taken as sufficient. Publication
  of the point-by-point response is asked for when the revision of the review is complete.
- Promised in writing: the third archive is not analysed before the answer; if the answer is no, it
  is deleted without analysis and the work goes on with the aggregate numbers; otherwise it is
  deleted, with any backup copy, after the verification and the Matters Arising process. The
  Matters Arising states which points have been corrected, and may describe the article as published
  while that version is unchanged. Messages and corrected tables and figures stay unpublished.
- **Rule for every later conversation: Claude never opens the third archive or anything extracted
  from it, and is shown no individual record.** Claude writes the scripts from the variable names;
  Alberto runs them and checks that an output is aggregate before Claude reads it. Any
  individual-level file derived from the archive falls under the same rule and the same deletion.
- No concern, tag or number of the review changes here. Checklist I2: text to publish awaited, to
  be asked for after the revision. I3: Matters Arising on hold, not submitted.
- Dates in force: none.
- Open questions: the confirmation asked for; `tools/backup_local.sh` packs the third archive with
  the other local files, so each backup made while it is here must be deleted or remade later; the
  remaining questions on the second message stay parked.
- Next step: wait for the answer. If yes, stage 2 on the authors' data under the rule above, with
  the aggregate-output check written into the scripts. If no, Alberto deletes the archive and any backup that holds it,
  and the deletion is dated in `RECEIVED_LOG.md`.
- Open the next conversation with: `P002 correspondence: reply from the corresponding author`; after
  a yes, `P002 stage 2: reproduce on the authors' data`
