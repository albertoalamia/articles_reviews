# Sci Rep — HRV, eye temperature and blink rate as measures of emotion in working donkeys (Bukhari 2026)

Article-specific context for Claude Code. Repo-wide rules are in the root `CLAUDE.md`.

## Paper

- Citation: Bukhari S.S.U.H., McElligott A.G., Steagall P.V., Parkes R.S.V. (2026). Heart rate
  variability, eye temperature, and spontaneous blink rates as measures of emotions in working
  donkeys. *Scientific Reports*. Received 16 Dec 2025, accepted 14 Jul 2026, online 22 Jul 2026.
- DOI: 10.1038/s41598-026-62753-3
- Version reviewed: unedited accepted manuscript ("Article in Press"), CC BY-NC-ND 4.0.
  Check later whether the version of record and Transparent Peer Review reports are out.
- Track: `selected` — source: own interest (Alberto works on donkey-assisted therapy).
- Field: ethology
- Registry id: P001 — protocol version: 0.3 (stages run under 0.1; 0.2 of 2026-11-21 adds G7 and the
  H2 quality table and H3 estimates table; 0.3 of 2026-11-22 adds H4, the models written out;
  both applied before publication)
- Data availability as stated: "on request".
- What the paper claims: three physiological measures (RMSSD, eye temperature, spontaneous blink
  rate) discriminate positive and negative emotional states induced in working donkeys, and the
  blink rate is proposed as a simple field indicator of valence.

## Design in one paragraph

Within-subject crossover, n = 34 working donkeys, three conditions in one session: control,
positive (lucerne in a bucket), negative (clipper). 3-min windows, 1-h washout, order as a fixed
effect. Outcomes: SBR (count), eye temperature (IR thermography), RMSSD (ultra-short HRV).
Analysis as described: linear mixed models on condition means; "change" scores defined as
control minus treatment; regressions of ΔRMSSD on ΔSBR and ΔET. Power analysis based on a
correlation with ρ = 0.5.

## Files

See `_template/CLAUDE.md` for the folder convention. Specific to this paper:

- `notes/00_first_pass_claude_ai_2026-10-25.md` — Alberto's first-pass critique produced in a
  claude.ai conversation, plus notes on publication status and on the metascience landscape.
  Source of the initial concerns list; every item still has to be re-verified against the PDF.
- `paper/Bukhari_2026_SciRep_s41598-026-62753-3_accepted_manuscript.pdf`
- `notes/04_analysis_plan.md` — the stage 3–4 specification (v1.1). §7 logs every deviation
  from the plan with its reason; §8 is the execution schedule S1–S10 with the exact commands.
- `run_all.sh` — the 660 stage 4 CmdStan runs (resumable, `--dry-run`, `--reruns-only`);
  `run_model.sh <model> <data.json> [switches]` for one run. Draws live under
  `$FITS_DIR/SciRep_emotions_in_working_donkeys_Bukhari_2026/<model>/`, never in this tree.
- `R/03_postprocess.R` — stage 4 post-processing: `--prior`, `--example`, `--collect`, main
  pass (side-by-side table, PPC, LOO), `--e5`.

## STATUS

### 2026-10-25
- Done: repo pushed to GitHub and site live at albertoalamia.github.io/articles_reviews/ (this review is a blank draft page there); folder scaffolded from template; paper and first-pass critique filed; registry row P001
  created (status `reading`); `notes/03_concerns.md` seeded from the first pass.
- Decided: first author is Bukhari (Syed is a given name), folder renamed accordingly.
- Open questions: is the version of record out, with reviewer reports? Can the per-condition
  numbers in Table 2 / Figs 2–4 be extracted precisely enough for a re-analysis on summary data?
- Next step: Phase 1 — read the PDF in full, fill `notes/01_reading_notes.md` and
  `notes/02_methods_inventory.md`, re-verify each seeded concern, extract Table 2 into
  `data/raw/` with an extraction log, and run `R/02_consistency_checks.R`.

### 2026-10-31 — Phase 1 complete (commits a601ecc … 77a2059)
- Done: full reading notes (6 sections, verbatim quotes, 590 lines); methods inventory A–H;
  27 concerns re-verified with evidence tags, 31 rows in `registry/issues.csv` (6 critical, 15
  major, 10 minor); all reported numbers transcribed to `data/raw/*.csv` with
  `EXTRACTION_LOG.md`; native figure rasters saved with hashes; `R/02_consistency_checks.R`
  written and run from nvim, outputs in `output/tables/consistency_*.csv`.
- Key findings, all reproduced by the script: (1) all six Δ printed positive although defined as
  control − treatment, five magnitudes outside the rounding range of the means (RMSSD positive
  37.73 vs 32.97) — everything fits Δ = |control − treatment|, inferred; (2) the two exact
  p-values (0.002, 0.005) inconsistent with paired t of 16.7 and 13.8, and the larger t has the
  larger p; (3) Discussion says RMSSD fell under the clipper, Results show +10.7 ms, p < 0.001;
  (4) positive vs negative never tested for any outcome; (5) no manipulation check and the
  positive stimulus is eating; (6) SBR is an integer count (Fig. 1) and the mean 12.20 is
  unattainable with n = 34; age 6.05 unattainable at whole- or half-year resolution.
- Decided: n = 34 assumed in every check and stated in an `assumption` column; power
  derivation identified (point-biserial correlation, one-sided) so DES-POWER is about relevance,
  not reproducibility; Figs 3–4 contain all 68 Δ points per figure, digitisation postponed to
  stage 2; taxonomy codes used in the inventory/concerns/registry, ad hoc codes in the reading
  notes mapped there; provisional verdict "conclusions not supported" for the HRV/ET valence
  claims, "major concerns" overall, Alberto to decide after stages 2–4.
- Open questions: authors' reply (data request sent 2026-10-25, follow-up due 2026-11-15); n per
  cell and exclusions; how the eye was imaged during feeding; signed per-donkey Δ; version of
  record and reviewer reports; whether to digitise Figs 3–4 before or after 2026-11-15; apply
  the 5-stage workflow text and the right-of-reply amendment to the root `CLAUDE.md` (pending
  Alberto's decision).
- Next step: Stage 2 — reproduce the authors' analysis. (a) If data arrive: `R/01_prepare_data.R`
  → JSON, refit the six condition LMMs and Tables 3–4 as described. (b) Otherwise: digitise
  Figs 3–4 (68 points each, match by ΔRMSSD and colour) into `data/derived/` with a log,
  refit Tables 3–4 on the digitised Δ, test the absolute-value hypothesis; simulate paired
  condition data from Table 2 means/SDs and the implied correlations (0.62–0.94) for the
  condition contrasts. Then write `notes/04_analysis_plan.md` for stages 3–4 (GLMM for SBR,
  log-normal/Gamma for RMSSD, three-level condition factor, positive − negative contrast,
  order; identical structure in Stan).

### 2026-11-04 — Stage 2 complete (commits 29ea1b9 … 7a211d4)
- Done: Figures 3–4 digitised with `tools/digitise_scatter.py` (transparency-based counting of
  overlapping points) and `tools/resolve_stacks.py` (stacks under the fitted line resolved by the
  cross-figure and Table 2 constraints); all 68 + 68 change scores recovered,
  `data/derived/deltas_*.csv`, log in `DIGITISATION_LOG.md`. `R/04_reconcile_digitised.R`: every
  Table 2 Δ mean and SD reproduced to the printed digit, Table 3 to the second decimal by OLS,
  Table 4 within plotting rounding. `R/05_gof_authors_models.R`: goodness of fit of the Tables
  3–4 models. `R/06_condition_contrasts.R` + `R/lib_simulate_conditions.R`: exact
  signed-difference results for the six contrasts, enumeration of reversed-direction donkeys,
  positive-vs-negative bounds, and the described mixed model refitted on 1800 simulated complete
  datasets (3 outcomes × 3 pairing scenarios × 200), log in `SIMULATION_LOG.md`. `shell.nix`
  gained pillow/numpy/scipy and lme4/lmerTest/emmeans/glmmTMB. Concerns updated (29 entries: M15 pooled
  variance, M16 reading of the regression coefficients, added 2026-11-06), registry 33 rows,
  status `reanalysis`.
- Key findings: (1) Table 2 Δ rows are the means/SDs of the plotted unsigned values; the donkeys
  that moved against the group direction are pinned: none (SBR-pos), exactly one (SBR-neg), 2–4
  (RMSSD-pos), 1–6 (RMSSD-neg), 1–5 and 0–2 (ET). (2) With reversals accounted for, the paired t
  are 16.7 (SBR-pos) and 7.8 (RMSSD-pos) vs 3.4 and 3.0 needed for the reported p; the described
  mixed model never reproduces 0.002 or 0.005 and orders the RMSSD p-values the other way round
  (negative p 0.004–0.065 under it, not < 0.001). (3) The Tables 3–4 mean structure is adequate
  (within-treatment slopes 1.21/1.36 for ΔSBR) but the error model is not: residual SD 2.2–2.4×
  larger in the positive treatment, non-normal, negative fitted values in the ΔET model; GLS or
  Gamma better by 17–28 AICc with the same predictive error. 55 % of R² is the treatment dummy;
  the donkey random intercept is ≈ 0 (confirmed). (4) Positive vs negative differs for all three
  outcomes under any pairing (ET: p 0.009 to 0.059).
- Decided: reconstruction-based findings tagged `inferred` (assumption: n = 34 complete pairs, Δ
  per donkey on the same values as the condition means, plotting rounding of ΔRMSSD/ΔET); the
  absolute-value reading not upgraded to `confirmed` for the same reason. The RMSSD 0.005 matching
  the negative contrast under the described model is noted as an observation, not written up as a
  transposition (does not hold for SBR). Stage 3–4 outcome families: Gamma or log-normal for RMSSD
  with condition-specific dispersion; count model for SBR; Gaussian for ET; three-level condition
  factor, order, donkey intercept; positive − negative as a named contrast. The simulated example
  dataset is for developing code only; inference on the ensemble or the authors' data.
- Open questions: authors' data (request 2026-10-25, McElligott deferred to Parkes/Bukhari on
  2026-10-26, follow-up due 2026-11-15); whether the condition models were six two-level or three
  three-level fits; order as factor or numeric; version of record and reviewer reports;
  `contacts.md` summary cell for McElligott's reply still to fill by hand; whether to add Panzera
  & Statelli 2025 (PubPeer pointer filed) as a `selected` candidate.
- Next step: Stage 3 — write `notes/04_analysis_plan.md` from the template (estimands, families,
  fixed/random structure, contrasts, one row per Stan program), then fit with lme4/glmmTMB on the
  simulated ensemble (or the authors' data) and report estimates with intervals; stage 4 mirrors
  it in `stan/`.

### 2026-11-19 — Stages 3 and 4 complete (commits d552249 … d561b97)
- Done: `notes/04_analysis_plan.md` v1.1 (estimands E1–E5, families, one shared model table
  mapping each row onto a Stan program, priors, schedule S1–S10, 15 deviations logged in §7).
  S1: reconstructed ensemble, three pairing scenarios (ρ_dd = −0.5, 0, 0.5) × 200 replicates,
  30 of them written as CmdStan JSON. Stage 3 (`R/02_fit_frequentist.R`, glmmTMB): planned
  models on the 600 replicates with Rubin pooling, DHARMa diagnostics, AICc comparison set,
  E4 slopes, parametric bootstrap and leave-one-donkey-out on the example; `output/tables/stage3_*`.
  Stage 4: seven Stan programs in `stan/` (`sbr_nb2`, `sbr_poisson`, `et_mvn`, `et_normal`,
  `rmssd_lognormal_mvn`, `rmssd_gamma`, `delta_slopes`), prior predictive check, mapping check
  against glmmTMB on the example replicate (89 of 91 quantities within 1 SE), `run_all.sh` over
  660 runs (22 per replicate × 30; 7.0 GB in `$FITS_DIR`, 63 min; three SBR runs rerun at 2000
  iterations), all 660 within the §5 thresholds (max R-hat 1.0096, min ESS 594, no divergences,
  E-BFMI ≥ 0.32); `R/03_postprocess.R`: pooled posteriors, `stage4_side_by_side.csv`, posterior
  predictive checks, LOO, E5 (`stage4_e5_auc.csv`).
- Key findings (ensemble, ρ_dd = 0; the other scenarios agree to the rounding shown unless
  stated; all `inferred`, reconstruction assumptions as in stage 2): (1) Condition differences,
  stage 3 and stage 4 identical to the second digit. SBR positive − control +18.5 [15.6, 21.5]
  blinks/min, negative − control −6.5 [−8.5, −4.5], positive − negative +25.1 [22.0, 28.2]
  (ratio 3.1). ET +0.76 [0.55, 0.98] and +1.17 [0.93, 1.41] °C, positive − negative −0.41
  [−0.72, −0.10]. RMSSD +34 [21, 47] and +10.3 [6.0, 14.8] ms, positive − negative +24 [10.5,
  37] ms (ratio 1.4). The Table 2 |Δ| means are reproduced; positive vs negative, never tested
  in the paper, differs for all three outcomes. (2) E4: the common Δ-on-Δ slopes of Tables 3–4
  do not hold within treatment. ΔRMSSD on ΔSBR is +1.64 [0.35, 2.94] in the positive and −1.26
  [−2.02, −0.51] in the negative treatment (difference 2.9 [1.4, 4.4]); on ΔET −16.8 [−31.5,
  −2.2] and −7.5 [−11.2, −3.8] (difference −9.3 [−24.4, 5.8]); residual SD 3.2 × larger in the
  positive treatment. (3) E3: SBR latent ICC 0.49 [0.32, 0.66]; ET within-donkey correlations
  0.59–0.80; RMSSD 0.92 between control and negative but 0.3 between control and positive.
  (4) Stage 3 vs stage 4: the 27 E1/E2 rows differ by at most 0.07 posterior SD and lie inside
  the prior ×2 / ×0.5 bracket; posterior intervals are 1.01–1.37 × the Wald widths; the largest
  difference over 234 rows is 0.84 SD, on the ET correlations (LKJ shrinkage). Prior scale,
  Poisson vs NB2, Gamma vs log-normal and pooled σ change no conclusion. (5) The PPC recovers
  every mean and mean |Δ| but not the SBR variances nor the RMSSD positive tail; read as a
  property of the Gaussian reconstruction (`needs-data`), consistent with stage 3 AICc (the
  raw-scale Gaussian MVN best in ≥ 98 % of replicates). glmmTMB could not identify the NB2 φ on
  the reconstructed counts (Poisson fallback in 50–100 % of replicates, DHARMa dispersion ratio
  0.76–0.83); the Bayesian NB2 samples under the half-normal prior on 1/√φ and agrees with it.
  LOO is reliable for the MVN programs and E4 only. (6) E5: one SBR reading from an unknown
  donkey separates positive from negative (AUC 0.99) and positive from control (0.94), control
  from negative only moderately (0.81; best cut-off ≥ 16 blinks/min, sensitivity 0.71,
  specificity 0.75).
- Decided: plan v1.1 (ET and RMSSD as MVN with an unstructured 3 × 3 donkey covariance;
  log-normal MVN as the RMSSD Bayesian program, Gamma with condition dispersion as sensitivity);
  the family question raised by the PPC is deferred to the authors' data, planned families kept;
  the candidate Poisson–log-normal MVN SBR program is not written unless the failure reappears on
  real data; E5 extended beyond the §3 definition (different-donkey and same-donkey AUC, Youden
  threshold), logged in §7; stage 4 on 10 replicates per scenario, compared with stage 3 both on
  the same 10 (Rubin) and on 200; no draws in the project tree.
- Open questions: authors' data (Parkes, 2026-11-09: will review the data and reply; the
  acknowledgement proposed end of November 2026, more time on request). If data arrive, S1–S9
  rerun unchanged on them and the PPC decides the family question. Version of record and
  reviewer reports; Panzera & Statelli 2025 as a `selected` candidate;
  `_freeze/.../review/execute-results/html.json` is modified locally and left out of commits
  until the stage 5 render.
- Next step: Stage 5 — `review.qmd` following the template sections, with the side-by-side
  table from `stage4_side_by_side.csv`, `stage4_forest_e1_e2.png`, the PPC figures and the E5
  table; every number from the output tables, none typed. Keep `draft: true`: the authors
  engaged on 2026-11-09, so they receive the full review before publication.

### 2026-11-20 — Stage 5 draft written and sent to the authors (commits 5044f8f …)
- Done: `review.qmd` (technical review, 13 pages as PDF) and `primer.qmd` (plain-language
  companion, 2 pages) written from the stage 1–4 outputs, every number read from
  `output/tables/`; HTML and PDF formats (XeLaTeX, TeX Gyre Pagella, `fig-pos: H`,
  `tools/pdf-divs.lua` for the evidence tags); both `draft: true`. Full text sent to all four
  authors on 2026-11-19 22:36 (`correspondence/2026-11-19_full_text_SENT.md`): PDFs attached,
  five-point summary, publication proposed on or after 2026-12-11, reply published in full, more
  time on request. Registry status `authors-contacted`.
- Decided (and why): verdict kept as "conclusions not supported" for the HRV/ET valence claims
  and "major concerns" overall, pending Alberto's reading pass; publication date three weeks
  from sending, mirroring the data-request rule; figures placed in text in the PDF because a
  float deferred past a longtable was lost.
- Open questions: authors' reply and data (if data arrive before publication, S1–S9 rerun and
  the text recomputed); version of record and reviewer reports; whether to translate the primer.
- Next step: wait for the reply window; on reply, fill the Right of reply section (TODO comment),
  re-render, set `draft: false` on both pages, push; then `verdict` and
  `date_review_published` in the registry.

### 2026-11-21 — Protocol v0.2 applied before publication
- Done: `review.qmd` gains the quality table (H2, from `registry/issues.csv` via
  `lib/quality_table.R`, after the verdict) and the section "What the estimates mean" (H3, 12 rows:
  six condition changes, three positive-vs-negative contrasts, the two Δ-on-Δ slopes, SBR as a
  single-reading indicator; left half from `data/raw/`, right half from `output/tables/`); params
  protocol_version 0.2; registry 0.2; inventory G7 and H1–H3 filled. The primer already carries the
  interpretation in words ("What our re-analysis shows"); unchanged.
- Decided (and why): no override of the rule-based domain ratings; v0.2 applied although the
  stages ran under v0.1, because the new items change how the review reports, not what counts as
  a flaw (protocol Changes section).
- Open questions: as in the 2026-11-20 entry (authors' reply window to 2026-12-11).
- Next step: Alberto re-renders `review.qmd` (HTML and PDF) and checks the two new tables in the
  PDF (a 5-column pipe table with long cells; if it overflows, `\footnotesize` via the longtable
  hook already applies, otherwise shorten the cells); then as before.

### 2026-11-22 — Protocol v0.3 applied: the models written out
- Done: `notes/04_analysis_plan.md` section 3b (the paper's six condition models, change scores
  and change regressions in notation with the three readings the paper gives $b$ and $d$ and the
  shared-control covariance written out; the p-value table; the NB2 and MVN models of stages 3–4
  with the paper's model as their special case; the parameter table); `review.qmd` gains "The
  models, written out" before "What the estimates mean" (equations, p-value table, re-analysis
  models, parameter table; the causal diagram and the plate diagrams of the four Stan programs
  follow once the P002 diagram is reviewed); params and registry 0.3. The review is with the
  authors since 2026-11-19: the Right of reply note planned for the H2/H3 tables will cover this
  section too.
- Later the same day: two diagrams added to the review section ("The design as a diagram":
  condition → outcomes with E latent, Eat, Coder, Order, Amb, Donkey; the change-score graph with
  the shared control values), with the adjustment set, the three directed paths and the
  d-connection of the two changes computed in the chunks; plan section 3b.4 records the edges and
  their sources.
- Later again (Alberto: "these DAGs do not look relative to the Bayesian models"): the DAG the
  protocol wants is the graph of the Bayesian model in the Levy–Mislevy convention (as in the
  Metilfenidato manuscript): the four Stan programs are now drawn that way in "What this review
  fits" with `lib/model_dag.R`; the two causal graphs are no longer drawn, their chunks keep
  computing the adjustment set, the paths and the d-connection quoted in the text.
- Next step: render; Italian primer after the authors' reply.

### 2026-12-12 — Correspondence: window closed; stage 5: published
- Done: the date given to the authors with the full text (publication on or after 2026-12-11,
  `correspondence/2026-11-19_full_text_SENT.md`) has passed. Alberto ran the fetch on the three
  `*_SENT.md` files and looked at the spam folder on 2026-12-12 (before 17:58 CET): no message,
  no data. No second notice sent. `review.qmd`: Right of reply closed (no reply to the full text
  by 2026-12-12; a later reply published in full with its date; the additions made after the
  sending listed), opening note updated, `date: 2026-12-12`, `draft: false`. `primer.qmd` and
  `primer_it.qmd`: the two sentences on the authors' reply, the date, `draft: false`. Registry:
  status `published`, `date_review_published` 2026-12-12, `verdict` `conclusions not supported`.
  Root `README.md` row.
- Decided (and why): the four points below were proposed by Claude and applied as recommended;
  Alberto reads them in the render before the push. (1) Verdict as in the text since 2026-11-20:
  "conclusions not supported" for the valence claims on HRV and eye temperature, "major
  concerns" for the study as a whole; the registry takes the first, the stronger of the two,
  with 6 critical issues among the 33 of P001. (2) The text changed after the authors read it
  (quality table, "The models, written out", "What the estimates mean", a section of the
  primer, the Italian primer): said in Right of reply, with the commit of the version sent
  (`5044f8f`). Checked on `git diff 5044f8f HEAD`: in `review.qmd` the only lines removed are
  the protocol version, one line of Right of reply and the TODO; `primer.qmd` has additions
  only; the P001 rows of `registry/issues.csv` and the folders `output/`, `data/`, `R/`, `stan/`
  are unchanged. (3) The sentence quoted from the corresponding author's message of 2026-11-09
  is now in our own words: the exchange with authors is private (2026-12-02) and only a reply
  to the full text is published. (4) The date of the three pages is the publication date.
- Open questions: the Log of `correspondence/contacts.md` still quotes that message (proposal of
  2026-12-02, point 2, open). The version of record and the reviewer reports of the paper, if
  published since, are not looked at. If data arrive: stages 2 to 4 rerun on them and an
  addendum, dated.
- Dates in force: none.
- Next step: nothing, unless a message arrives.
- Open the next conversation with: `P001 correspondence: reply from <name>` (an addendum to the
  published review).

### 2026-12-12 (later) — Stage 5: PubPeer comment and letter to the editor drafted
- Done: three drafts by Claude, none posted, submitted or sent, none yet read by Alberto.
  `notes/05_pubpeer_comment.md` (four confirmed points and one inference labelled as such, link
  to the review). `notes/06_matters_arising.md` (Scientific Reports format, read on the
  journal's policy page on 2026-12-12: main text ideally within 1,200 words, an abstract
  paragraph, one or two small tables or figures, up to 15 references; the draft has one table
  and two references). `correspondence/2026-12-12_letter_to_editor_DRAFT.md` (local: the errors
  in the record and the enquiry about a Matters Arising, with the contact with the authors).
  Numbers copied by hand from the rendered review of 2026-12-12 (Tables 3 and 5, "Text against
  results", and the 7.8 of the re-analysis), not produced by chunks.
- Found on the way: the version of record is out (Sci Rep 16, 34181; typeset PDF of 12 pages,
  modified 2026-10-26, the day after the accepted manuscript was downloaded). Claude downloaded
  it to the scratchpad and compared the body text with `paper/Bukhari_2026_fulltext.txt`: the
  numbers are the same but for spacing, minus signs and reference marks; Table 2, the two exact
  p-values and every sentence the drafts quote are unchanged. Of 185 differences in wording the
  first 70 were read (all typesetting), the rest not. Crossref lists no correction or update.
  The published review says it reviewed the accepted manuscript, which is true.
- Decided (and why): nothing yet.
- Open questions, for Alberto: (1) file the version of record in `paper/` and say in the
  review's opening note that it was compared, with the date; (2) the review's opening note
  links the English primer only, the Italian one is reached from the English one, and the home
  page lists reviews only: Alberto asked that the primers be published too, and both are live
  since 2026-12-12; (3) the Matters Arising draft in `notes/` becomes public when committed:
  commit it, or keep it local until submitted; (4) the four decisions in the notes of the
  letter (PubPeer clause, competing interests, the correspondence as an attachment, the order
  of the two); (5) PubPeer's rules, to read in the browser (the site refuses scripts); (6) the
  journal's AI policy and the declaration it asks for; (7) the link to the review and the
  signature block are missing from the letter draft, for Alberto to add.
- Dates in force: none.
- Next step: Alberto reads the three drafts and answers the points above; then the corrections,
  the posting and the sending, each recorded (registry `pubpeer_url`, Log row with the
  editorial office, checklist I3).
- Open the next conversation with: `P001 stage 5: PubPeer comment and letter to the editor, after Alberto's reading`

### 2026-12-12 (evening) — Stage 5: PubPeer comment posted; letter to the editorial office sent
- Done: Alberto read the drafts and had Claude's recommendations applied. The numbers of the
  three drafts, copied by hand in the afternoon, were checked by Claude against `output/tables/`
  (`consistency_deltas.csv`, `consistency_contrasts.csv`, `consistency_contrasts_ordering.csv`,
  `contrasts_exact.csv`): all agree. Corrections: the four p < 0.001 are three in the text and
  one on the bracket of Figure 2C only (PubPeer, Matters Arising); "within each outcome" became
  "for blink rate and for RMSSD" (Matters Arising, letter); the clause that eating "by itself
  changes" the measures was cut (Matters Arising); competing interests drafted (no financial
  interest; donkey-assisted therapy and the authorship of the public review disclosed); the
  PubPeer clause of the letter kept. The PubPeer comment was posted by Alberto, signed, on
  2026-12-12 and is pending moderation:
  https://pubpeer.com/publications/EF1A166CA29ABC1181A9F787F418D7 (registry `pubpeer_url`).
  A row in `protocol/proposals.md` parks the primers on the home page.
- Decided (and why): PubPeer first, then the letter to the editorial office (only the journal
  can correct the record, and its announcements page asks for contact before a Matters Arising;
  the letter says openly that the review and the comment are public). The correspondence with
  the authors is offered to the editor and sent only if asked for at submission.
  `notes/06_matters_arising.md` stays local (untracked) until the editor answers.
- Checklist I3: blog (2026-12-12); PubPeer (2026-12-12, pending moderation); letter to the
  editorial office (sent 2026-12-12 19:40 CET, Log row in `contacts.md`,
  `correspondence/2026-12-12_letter_to_editor_SENT.md`, local); Matters Arising: announced in
  the letter, not yet submitted.
- The letter, as sent: completed with the link to the review, the PubPeer URL ("in moderation
  at the time of writing"), the signature block and one sentence on the AI assistant. A first
  send stopped on the missing address key. Alberto then pasted the journal's Matters Arising
  page: errors in the record go by email to the editorial office, a Matters Arising goes
  through the online submission service with no enquiry first, and the correspondence with the
  authors "should accompany the submission as an attachment". The letter therefore announces
  the submission instead of asking whether it would be considered. Both routes are followed
  (decided by Alberto on Claude's recommendation: a correction does not touch the conclusion
  on valence, and a Matters Arising alone leaves the errors waiting for peer review).
- Open questions: (1) the Matters Arising before submission: Alberto's full reading; the AI
  declaration confirmed clause by clause; the line on his role in the competing interests; a
  file in the format the portal accepts; the correspondence compiled as one attachment, which
  hands the authors' two messages to the journal (his decision; the earlier "only if asked"
  no longer fits the policy); (2) the version of record is not filed in `paper/`, 115 of 185
  wording differences are unread, and the review's opening note does not mention it; the same
  re-render could add a line with the PubPeer link; (3) whether PubPeer's moderation accepts
  the comment as posted.
- Dates in force: none.
- Next step: the Matters Arising submission, in a conversation of its own, or the editor's
  reply if it comes first. Done when the submission is recorded in the Log and in I3.
- Open the next conversation with: `P001 stage 5: Matters Arising, submission` (or
  `P001 correspondence: reply from the editorial office`; `P001 stage 5: version of record`).

### 2026-12-14 — Stage 5: Matters Arising submitted
- Entry written by Claude on 2026-12-14 from Alberto's message ("just submitted Matters Arising
  article through the official web interface") and from the files; what the portal showed is
  not in a file and is not here.
- Done: on 2026-12-13 the manuscript was prepared for the portal (`notes/06_matters_arising.md`,
  notes at its foot: author line, competing interests, AI declaration, the journal's checklist
  for initial submissions, no article processing charge for a Matters Arising) and three files
  were made in `correspondence/attachments/` (local): `2026-12-13_matters_arising.docx`,
  `2026-12-13_cover_letter.docx`, `Correspondence_with_the_Scientific_Reports_authors.pdf`.
  On 2026-12-14 Alberto submitted through the journal's online service: manuscript number
  SREP-26-00958 (given by him the same day). Log row in `contacts.md`.
- Checklist I3: blog (2026-12-12); PubPeer (2026-12-12; moderation outcome not recorded);
  letter to the editorial office (sent 2026-12-12, no reply recorded); Matters Arising
  (submitted 2026-12-14).
- Decided (and why): the correspondence with the authors goes to the journal as an attachment,
  as its policy asks (Alberto; this replaces "only if asked" of 2026-12-12).
- Open questions: (1) the confirmation message of the portal is not filed; (2) PubPeer
  moderation; (3) the version of record is not filed in `paper/` and 115 of 185 wording
  differences are unread.
- Confirmed by Alberto on 2026-12-14: the three files in `attachments/` are exactly those
  uploaded; their hashes are in `attachments/SHA256SUMS` (local). `notes/06_matters_arising.md`
  stays local while the journal considers the text (his decision): a line in `.gitignore`, and
  its header now says it was submitted.
- Dates in force: none set by us; the journal gives no time for its answer.
- Next step: wait for the journal. On a message from it: fetch, file, Log row, decision.
- Open the next conversation with: `P001 correspondence: message from Scientific Reports` (or
  `P001 stage 5: version of record`).

### 2026-12-19 — Correspondence: PubPeer comment online
- Done: Alberto reported on 2026-12-19 that the comment posted on 2026-12-12 passed the
  moderation and is online (address in the registry, `pubpeer_url`). The day it was accepted
  is not recorded. Log row in `contacts.md`; point 3 of the row of 2026-12-18 in
  `protocol/proposals.md` closed.
- Checklist I3: PubPeer (2026-12-12, online by 2026-12-19); the rest as in the entry of
  2026-12-14.
- Open questions: those of 2026-12-14 without the moderation: the confirmation message of the
  portal is not filed; the version of record is not filed in `paper/` and 115 of 185 wording
  differences are unread.
- Dates in force: none.
- Next step and opening line: unchanged from the entry of 2026-12-14.

### 2026-12-30 — Outreach: LinkedIn post on the review
- Done: a post in English on the published review, text and image drafted by Claude, published on
  2026-12-30 by Claude in Alberto's browser at his request:
  https://www.linkedin.com/feed/update/urn:li:activity:7543817762876350465/ . The first comment
  links the primer, the review, the paper and the code. Image:
  `_outreach/linkedin_P001/donkeys_card_1080x1350.png`, drawn by `make_card.R` in the same
  folder from `data/raw/table2_conditions.csv`; alternative text added on LinkedIn.
- Decided (and why): the rules for a post of 2026-12-23 (`protocol/proposals.md`) hold for the
  text: no verdict, no names or tags of authors or journal. Unlike the programme post it reports
  findings on one paper, which the links and the DOI on the image identify. Points used: blink
  rate against the other two measures, no comparison between the treatments, the RMSSD sentence
  of the Discussion (all `confirmed`), eating as the positive stimulus (`inferred`, written
  "may"). The Matters Arising is not mentioned, since the journal is considering it.
- Open questions: those of 2026-12-19.
- Dates in force: none.
- Next step and opening line: unchanged from the entry of 2026-12-14.
