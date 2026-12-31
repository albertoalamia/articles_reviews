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
- `notes/05_reproduction_log.md` — stage 2: which of the authors' analyses can be run again,
  what reproduces; the repository's `tools/digitise_roc.py`, with the settings in `data/raw/figures/fig3_roc_p9.json`, rebuilds the ROC curves of Fig. 3 for it (article-local until 2026-12-19).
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

### 2026-12-31 (correspondence) — Check for replies: none, window still open
- Done: Alberto ran the fetch script as a dry run on both sent messages (2026-12-17 and
  2026-12-18) at about 10:25 CET. In each thread only our own message was found; nothing was
  filed. The dry run covers those two threads only: a look at the spam folder was not recorded.
- Nothing sent, no date moved; `contacts.md` and the registry are unchanged.
- Dates in force: reply window closes 2027-01-07; without a reply, publication from 2027-01-08.
  The check is repeated then, spam folder included, before "no reply" is written.
- Next step: that of the entry of 2026-12-29 below, unchanged.
- Open the next conversation with: `P004 stage 3: fit, step 2 (selection simulation)`; a reply
  first, `P004 correspondence: reply from <name>`; on 2027-01-08 without a reply,
  `P004 correspondence: window closed`.

### 2026-12-29 — Stage 3: analysis plan v1.0 written, before the data and before the window closes
- Done: `notes/04_analysis_plan.md` v1.0 (template replaced), written by Claude after Alberto's
  comments on a draft. Route A (the 91 records arrive): A1, six regions jointly normal, one mean
  per year of age, one group difference per region, sex; A2, graded response model of the scale
  items joined to the regions; A3, totals only. Route B (no data): B1, printed means and SDs;
  B2, order of the 91 from Fig. 3; B3, bound on what a linear age slope can explain. Both: E6,
  simulation of the selection of clusters. `mirt` and `ordinal` added to the root `shell.nix`
  (own commit). Checks by Claude, on invented data only: the weights of $\hat\delta_r$ agree with
  `lm`; `clm` converges with 91 single-person ranks; both packages load in the pinned shell with
  the same R and CmdStan. No model was fitted to data of the paper.
- Decided (and why), by Alberto: the plan is committed before 2027-01-07, so that it is on record
  before any data; the simulation is in stage 3; the packages are added now; age enters as strata
  by year on all 91, 16–18 only as a sensitivity analysis. The spline of age named in C2 and in the
  "Next step" of 2026-12-18 is dropped: about four controls under 16 cannot support a curve.
- Changed from the draft by Claude: the bound B3 also uses the upper limit of the correlation
  (0.57 SD, not only 0.31 SD), because a non-significant correlation is not a small one; hand
  calculation, to be redone by the script. `ltm` not added: `mirt` covers it, with groups.
- Added on 2026-12-30 at Alberto's request, before the commit: the outcome is stated to be the
  individual regional value (§1); the reason for coding sex ±1/2 (§3b.2); S8, the original scale, if
  the whole-brain means and SDs arrive (§4.1). The dagitty block of §3b.4 did not parse (comments
  with `//`): now plain code, with the sources of the edges in a table.
  §3b.5 lists the nodes of the five planned model graphs; the drawings are previews in the
  scratchpad, to be redrawn from the programs at stage 4 (`dagify`).
- Open questions: (1) the priors, bootstrap sizes and simulation settings of §4 and §5 are
  Claude's proposals, for Alberto to read; (2) the six largest clusters are kept in the
  simulation whatever their size, a departure from the authors' threshold; (3) (1) to (9) of
  2026-12-18 stand, (10) is closed by A2 and A3.
- Dates in force: reply window closes 2027-01-07; without a reply, publication from 2027-01-08.
- Next step: step 2 of plan §8, which needs no data: `R/07_selection_simulation.R`, pilot of 20
  replicates, then the full run by Alberto. Done when the mean AUC of validation (b) is near 0.5
  and the results do not depend on the number of workers. Step 1 (Route B) from 2027-01-08.
- Open the next conversation with: `P004 stage 3: fit, step 2 (selection simulation)`; a reply
  first, `P004 correspondence: reply from <name>`; on 2027-01-08 without a reply,
  `P004 correspondence: window closed`.

### 2026-12-18 (correspondence) — Addition to the data request sent: item responses of the three scales
- Done: a second message sent by Alberto to Li on 2026-12-18 at 18:19 CET
  (`correspondence/2026-12-18_data_request_addition_SENT.md`, local; Gmail id in its last line).
  It adds to item 1 of the request the response of each participant to each item of the SASC,
  SCARED and SADS, with version, language and item numbering. Log row and notes in
  `correspondence/contacts.md`; `authors_contacted` in the registry. Nothing else changed; the
  stage 2 entry below, of the same day, is another conversation's and is not touched.
- Decided (and why), by Alberto: the item responses are asked for now, not after a reply, for a
  Bayesian item response model of the scales (Levy & Mislevy) in stage 4; the letter of
  2026-12-17 asked for totals and subscales only, and a table prepared on that basis would have
  to be extracted twice. No new date: the window stays 2027-01-07.
- Open questions: (1) the plan of stages 3 and 4 (`notes/04_analysis_plan.md`, not yet written)
  has to say what replaces the item response model if only totals arrive, and to give stage 3
  the frequentist counterpart of the same structure; (2) with 91 participants (55 and 36) and
  10, 41 and 28 items, how far the item parameters rest on the priors is a point for the prior
  sensitivity of that plan; (3) chapter and sections of Levy & Mislevy to be cited from
  Alberto's copy when the plan is written; (4) closed: no bounce for
  either message, inbox and spam folder looked at by Alberto on 2026-12-18 at about 23:10 CET.
- Dates in force: reply window closes 2027-01-07; without a reply, publication from 2027-01-08.
- Next step: that of the stage 2 entry below, closed later on the same day.
- Open the next conversation with: the line of the stage 2 entry below; a reply first,
  `P004 correspondence: reply from <name>`.
- Note added by the stage 2 conversation, 2026-12-18: stage 2 closed the same day; the two
  lines above are superseded by the "Next step" of the entry below (`P004 stage 3: analysis
  plan`).

### 2026-12-18 — Stage 2 closed: what can be run again without the data agrees with the paper
- Runs: Alberto ran the four scripts on 2026-12-18 in the nix shell (the digitiser,
  `R/01_prepare_data.R`, `R/04_reproduce_authors.R`, `R/02_consistency_checks.R`). The four
  files in `data/derived/`, the eight `reproduction_*.csv` and the consistency tables are
  identical, byte for byte, to Claude's scratch runs, from which the two logs were written.
- Done: `tools/digitise_roc.py` (article-local): the six ROC staircases of Fig. 3 as paths on
  the 36 × 55 lattice, constrained by the AUC, the 95% interval and the operating point of
  Table 4, by each curve's own colour and by the rule that every inked edge belongs to a curve;
  one solution, so the order of the 91 participants by group is known for each region.
  `R/01_prepare_data.R` (template replaced): two assumed spacings of values for that order.
  `R/04_reproduce_authors.R`, blocks A to E. `data/derived/DERIVATION_LOG.md`,
  `notes/05_reproduction_log.md` (which analyses can be run, which cannot, what reproduces).
  Results: Table 4 reproduced (6 AUCs, 6 intervals, 6 operating points; P and AUC-p);
  leave-one-out AUCs of Table 5 within 0.012; first row of Table 6 reproduced (0.843; 42 of 55,
  30 of 36); regions selected in all 91 folds at the three thresholds 6, 5, 4 as printed. Not
  runnable without the data: the voxel-wise analysis, every model with two or more regions or
  with age, the correlations. A row in `protocol/proposals.md` (the digitiser as a shared tool;
  a template for the reproduction log).
- Decided (and why), by Claude, for Alberto to confirm: the digitiser stays in the article
  folder (a shared tool is a repository change); the values are built from Table 8 (88
  participants), no table giving the 91; the overlay of the rebuilt curves on the figure is not
  kept (licence without adaptations); stage 2 changes no concern and no tag: block E
  illustrates C1.
- Revision of C2 and C15 in the same conversation (Alberto's second reading of the concerns,
  his decision to draft it here and commit it with stage 2): the item on the voxel-wise ANCOVA
  moved from C15 (minor) to C2 (major), with the point that equal slopes were tested only on
  the six selected clusters; the item on head motion rewritten: the Mann-Whitney test chosen
  by a Shapiro-Wilk pretest, on a scale other than the one on which FD enters the model, and a
  result that does not show equal motion ("adequate as a test" withdrawn). One check added to
  block I of `R/02_consistency_checks.R` (33 checks; new table
  `consistency_I_head_movement_size.csv`). After Alberto's run: 19 consistent, 13 notes, 1
  inconsistent; the 20 earlier tables unchanged but the summary, which has one more row. Changed: `notes/03_concerns.md`,
  `notes/02_methods_inventory.md` (D3), rows DES-CONF and MOD-ASSUMP of `registry/issues.csv`.
  Counts unchanged: 5 major, 10 minor; 12 confirmed, 2 inferred, 1 needs-data. The wording of
  the two entries is Claude's draft, for Alberto to read.
- Open questions: (1) to (4) of 2026-12-17 stand; (5) whether the review cites block E under
  C1 and the three standard errors under C7; (6) scikit-learn 1.9.1's default penalty not
  checked (nothing depends on it); (7) the wording of the revised C2 and C15 was read and
  accepted by Alberto on 2026-12-18; the tags inside the new paragraph of C2 remain Claude's
  proposals; (8) Rochon, Gondan & Kieser (2012) and Miller & Chapman (2001): authors, title,
  journal, volume and pages confirmed on 2026-12-18 against the Crossref records (DOIs
  10.1186/1471-2288-12-81 and 10.1037/0021-843X.110.1.40); what each paper says is still
  Claude's recollection, to be read against the sources before the review cites them; (9) `review.qmd` not rendered with the 33 checks; (10) the item response model asked
  for in the correspondence entry above has to enter the plan.
- Dates in force: reply window closes 2027-01-07; without a reply, publication from 2027-01-08.
- Next step: `notes/04_analysis_plan.md` (still the template's), written before any fit: the
  contrast of C2 (group differences by age, age as a smooth term, the estimate at ages where
  both groups have data) and what replaces it if no individual data arrive, when only the
  order of the participants by region is known (`data/derived/region_values_reconstructed.csv`).
  It waits for the data or for the window to close. Done when the plan is committed and
  rendered to HTML in the scratchpad.
- Open the next conversation with: `P004 stage 3: analysis plan`; a reply or a bounce first,
  `P004 correspondence: reply from <name>`; on 2027-01-08 without a reply,
  `P004 correspondence: window closed`.

### 2026-12-17 — Stage 1 closed: data request sent; reply window to 2027-01-07
- Done: the data request and notice of commentary sent by Alberto to Li on 2026-12-17 at 23:27
  CET (`correspondence/2026-12-17_data_request_SENT.md`, local; Gmail id in its last line). Log
  row and dates in `correspondence/contacts.md`; registry status `inventory` →
  `authors-contacted`, `authors_contacted` filled; README row. No analysis was run or changed.
- Decided (and why): the point on the SADS stays in the letter (Alberto). It asks which form and
  scoring were used and asserts no error; it still rests on secondary sources, so C13 keeps the
  tag `inferred`.
- Open questions: (1) a bounce from the webmail address has not been checked for; if one comes, a
  second address for Li or Cao is looked for and the window restarts from the resend; (2) Watson
  and Friend (1969) not read (C13); (3) severity and codes of C1 to C15 are proposals except C4
  and C5; (4) `review.qmd` is still the scaffold, not rendered with the 15 issue rows.
- Dates in force: reply window closes 2027-01-07, the date written in the letter; without a
  reply, publication from 2027-01-08.
- Next step: stage 2 on the reported numbers, without waiting for the data: which of the
  authors' analyses can be refitted from the tables, what must be reconstructed (log in
  `data/derived/`) and what cannot be reproduced without the individual data; `R/01_prepare_data.R`
  is still the template's. Done when the reproduction log and its tables are committed. A reply
  or a bounce comes first, in its own conversation: `P004 correspondence: reply from <name>`;
  on 2027-01-08 without a reply: `P004 correspondence: window closed`.
- Open the next conversation with: `P004 stage 2: reproduce the authors' analysis`

### 2026-12-14 — Stage 1: reading, checks and concerns done; data request drafted, not sent
- Entry written by Claude on 2026-12-14 from the files in the working tree, on Alberto's
  request: the work was done on 2026-12-12 and 2026-12-13 in a conversation that closed without
  a STATUS entry and without a commit. What is not in a file is not here.
- Done: `notes/01_reading_notes.md` and `notes/02_methods_inventory.md` (protocol 0.4, A–H).
  Transcription in `data/raw/`: the eight tables, `text_numbers.csv`, `tests_inventory.csv`,
  three figure rasters with hashes (`EXTRACTION_LOG.md`; table pages read against the rendered
  pages). `R/02_consistency_checks.R`, blocks A to I, run by Alberto on 2026-12-13: 32 checks
  in `output/tables/consistency_summary.csv`, 19 consistent, 12 notes, 1 inconsistent (the age
  of the controls in Table 1 against the 16–18 subsample, C3). `notes/03_concerns.md`: C1 to
  C15, revised after Alberto's reading; 15 rows in `registry/issues.csv` (5 major, 10 minor;
  12 confirmed, 2 inferred, 1 needs-data). `correspondence/contacts.md` (one corresponding
  author, Li, one printed address, key `li`); `addresses.local` and
  `correspondence/2026-12-13_data_request_DRAFT.md` (local). A row in `protocol/proposals.md`
  (Student t from summaries and the half-way case of `grim_consistent` in `lib/consistency.R`).
  Registry status `reading` → `inventory`; README row.
- Decided (and why): the Article in Press is the version reviewed: no version of record on the
  publisher's page on 2026-12-13 (Alberto, in a browser). C4 and C5 raised to `major`
  (Alberto). C11 kept as a request for clarification, tag `needs-data`. Provisional verdict
  H1 `major concerns`, written in the inventory only: the `verdict` column of the registry
  stays empty until Alberto decides.
- Open questions: (1) the letter is not read and not sent; its point on the SADS rests on
  secondary sources (C13): keep or drop after reading Watson and Friend (1969); (2) a second
  address for Li or Cao, if the webmail one bounces, has not been looked for; (3) severity and
  codes of C1 to C15 are proposals except C4 and C5; (4) `review.qmd` is still the scaffold:
  no `render-check` has been run on it with the 15 issue rows in the registry.
- Dates in force: none; the three-week window starts when the letter is sent (send date + 21
  days, to be written in the letter's clock paragraph, in the Log and here).
- Next step: Alberto reads the draft, then dry run and send with `tools/send_email.py`
  (command in the notes at the foot of the draft); Log row in `contacts.md` with the deadline;
  `authors_contacted` and status `authors-contacted` in `registry/papers.csv`. Done when the
  letter is sent and logged.
- Open the next conversation with: `P004 correspondence: data request, read and send`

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
