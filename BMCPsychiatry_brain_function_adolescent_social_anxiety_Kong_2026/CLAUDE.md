# BMC Psychiatry — Regional brain function in adolescents with social anxiety disorder (Kong 2026)

Article-specific context for Claude Code. Repo-wide rules are in the root `CLAUDE.md`.

## Paper

- Citation: Kong Q., Duan Y., Niu Y., Qiao D., Huang W., Yang L., Cao X., Li G. (2026). Regional
  brain functional abnormalities in adolescents with social anxiety disorder: a resting-state
  fMRI study. *BMC Psychiatry*. Received 21 Jul 2026, accepted 23 Oct 2026, online 30 Oct 2026
  (Article in Press). Shanxi Medical University and its First Hospital, Taiyuan. Kong, Duan and
  Niu are co-first authors. Corresponding author Gaizhi Li (full text, lines 937–946; the address
  goes into `correspondence/addresses.local`, never into a committed file of ours).
- DOI: 10.1186/s12888-026-08817-0
- Version reviewed: Article in Press, the typeset accepted manuscript (18 pages, PDF dated
  2026-10-30, sha256 37250325…9e89). The version of record will replace it.
- Access and licence (`protocol/copyright.md`): class A (CC BY-NC-ND 4.0; PDF and full text
  committed unmodified, attribution in `paper/README.md`) | data: class C, none public
  ("available ... upon reasonable request"), so nothing is held.
- Track: `systematic` — source: batch B03 (selection v0.3; BMC Psychiatry drawn with seed
  20261209 among the 9 psychiatry journals left in the cycle; October 2026, field journal, no
  subfield filter; frame of 118; rank 1 a study protocol, not eligible; rank 2 of 118, eligible
  on title and abstract).
- Field: psychiatry
- Registry id: P004 — protocol version: 0.4
- Data availability as stated: "The raw fMRI and clinical data supporting the findings of this
  study are available from the corresponding author upon reasonable request. These data are not
  publicly available due to privacy and ethical restrictions." No code is mentioned. No
  supplement. Software named: DPABI 7.0, SPSS 25.0, Python 3.12 with scikit-learn 1.9.1 and
  SciPy 1.18.1.
- What the paper claims (in the authors' terms): "Adolescents with SAD exhibited increased
  amplitude of spontaneous low-frequency BOLD fluctuations (ALFF) in the left superior occipital
  gyrus, left middle occipital gyrus, and right superior parietal gyrus, as well as enhanced
  local synchronization (ReHo) in the bilateral middle occipital gyri." On classification:
  "Although several regional measures showed moderate-to-good discriminative performance, no
  single region and no combination of regions was sufficient for individual-level
  classification." (Abstract, Conclusions.)

## Design in one paragraph

As the authors describe it (Methods, full text lines 134–340; nothing here is yet checked).
Cross-sectional comparison of two groups at one centre. Patients: adolescents aged 12–18 with
DSM-5 social anxiety disorder and no other mental disorder, medication-naive, right-handed, from
the outpatient clinic of the First Hospital of Shanxi Medical University, July 2023 to April
2026; diagnosis by two psychiatrists with the SCID-5-RV. Controls: aged 12–18, recruited by
posters and flyers in schools and community centres of Taiyuan, same interview. After exclusion
for head motion (translation > 2.5 mm or rotation > 2.5°: 16 patients and 8 controls), 55
patients and 36 controls are analysed. Table 1 gives sex, age (14.890, SD 1.802, against 16.970,
SD 1.028) and mean head movement by group. Scales: SASC, SCARED, SADS. Imaging: resting-state
fMRI on a 3.0 T Siemens scanner, 212 volumes, preprocessed with DPABI 7.0; two voxel-wise
measures, ALFF and ReHo, each converted to a z-score within participant. Primary analysis:
voxel-wise ANCOVA between groups with age, sex and mean framewise displacement as covariates,
Gaussian random field correction (voxel-level P < 0.001, cluster-level P < 0.05); six clusters
are reported (Table 2). Secondary analyses on the mean values of those six clusters: partial
correlations with the three scale totals within the patient group (18 tests, FDR); ROC curves
for each cluster and a logistic model of all six (Bonferroni over six); nested leave-one-out
(91 folds) and repeated 10-fold cross-validation with region selection inside each fold, with
and without age as a predictor; AUC differences by paired bootstrap and DeLong tests.

## Files

- `paper/` — PDF(s), supplementary material, authors' code if any. Read-only.
- `notes/01_reading_notes.md` — section-by-section notes with page references.
- `notes/02_methods_inventory.md` — protocol checklist A–H filled in.
- `notes/03_concerns.md` — one entry per concern, tagged confirmed / inferred / needs-data,
  mirrored as rows in `registry/issues.csv`.
- `notes/04_analysis_plan.md` — the shared specification for stages 3 (frequentist) and 4
  (Bayesian): estimands, family, structure, contrasts, priors; written before fitting.
- `correspondence/` — every message sent (`tools/send_email.py`) and received
  (`tools/fetch_email.py`), kept local (gitignored), plus `contacts.md` with the log table,
  which is committed (skill `correspondence`).
- `data/raw/` — numbers as extracted from tables/figures (one CSV per table, with an
  `EXTRACTION_LOG.md` saying where each came from) or data received from the authors.
- `data/derived/` — tidy data and `*.json` for CmdStan, produced by `R/01_prepare_data.R`.
- `stan/` — `.stan` models, one per file, named by structure (`nb_crossover_order.stan`).
- `run_model.sh` — compiles with CmdStan and samples; draws go to `$FITS_DIR/<this dir>/<model>/`.
- `R/0x_*.R` — numbered scripts: prepare, consistency checks, post-process, figures.
- `output/figures`, `output/tables` — small artefacts only.
- `review.qmd` — the public review. `draft: true` until authors have been contacted.

## STATUS

<!-- Update at the end of every session. Newest entry first. -->

### 2026-12-09 — Stage 1: batch B03 draw and scaffold
- Done: batch B03 of the `systematic` track. Journal drawn by Alberto with
  `tools/journal_draw.py` (psychiatry, seed 20261209: BMC Psychiatry); frame of 118 articles of
  October 2026 from OpenAlex with `tools/sample_frame.py` (`registry/batches/B03_*`, retrieved
  2026-12-09 18:31). Screen by Alberto: rank 1 a study protocol, `no`; rank 2 this paper, `yes`
  (the two rows of `B03_order.csv` written by Claude from his decisions in the conversation).
  Row B03 in `registry/batches.csv`; row P004 in `registry/papers.csv` (status `reading`).
  Folder copied from `_template` by Alberto, `shell.nix` removed; PDF downloaded by him, renamed
  by Claude to the template's pattern (hash unchanged); full text extracted; `paper/README.md`,
  `data/raw/EXTRACTION_LOG.md`, the Paper block and the design paragraph above, the front matter
  of `review.qmd`, the placeholders of the three R scripts and of `run_model.sh`; P004 row in
  the root `README.md`.
- Decided (and why): window October 2026, not November: `selection.md` asks for a month at
  least three weeks in the past, and November ended nine days before the draw (Claude's reading
  of the rule, taken by Alberto). Class A: the PDF carries CC BY-NC-ND 4.0. No per-article
  `shell.nix`: nothing beyond the root shell is known to be needed.
- Open questions: whether the version of record has replaced the Article in Press since
  2026-10-30 (the publisher's page; if so, which version is reviewed is decided before the
  reading starts). `correspondence/contacts.md`, `addresses.local` and the letter skeleton are
  still the template's: they belong to the next conversation. The design paragraph is a
  description from the Methods, not yet read against the Results.
- Dates in force: none; the three-week window starts when the letter is sent.
- Next step: stage 1 proper. `notes/01_reading_notes.md`, `notes/02_methods_inventory.md`
  (protocol 0.4, A–H), every reported number into `data/raw/*.csv` with the extraction log,
  figure rasters with hashes, `R/02_consistency_checks.R` (Alberto runs:
  `Rscript BMCPsychiatry_brain_function_adolescent_social_anxiety_Kong_2026/R/02_consistency_checks.R`), `notes/03_concerns.md` with tags, rows in
  `registry/issues.csv`, contacts and the data-request letter. Done when the letter is sent and
  logged and the registry status is `authors-contacted`.
- Open the next conversation with: `P004 stage 1: reading, checks, concerns, letter`
