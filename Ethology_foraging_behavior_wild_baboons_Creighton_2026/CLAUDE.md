# Ethology — Social conditions, climate and foraging in wild baboons (Creighton 2026)


Article-specific context for Claude Code. Repo-wide rules are in the root `CLAUDE.md`.

## Paper

- Citation: Creighton M. J. A., Fan O., Warutere J. K., Tung J., Archie E. A., Alberts S. C. (2026).
  Group social conditions and environment predict foraging behavior in wild baboons. *Ethology*,
  eth.70126 (Early View; no volume or issue in Crossref on 2026-12-27). Duke University (Creighton,
  Fan, Tung, Alberts), Amboseli Baboon Research Project (Warutere), University of Notre Dame
  (Archie). Received 21 Nov 2025, accepted 2 Nov 2026, published 18 Nov 2026 (Crossref).
- DOI: 10.1111/eth.70126
- Version reviewed: bioRxiv preprint 10.1101/2025.11.20.689548, version 1, 2025-11-21, CC BY-ND
  (bioRxiv API, 2026-12-27), each point checked by Alberto against the version of record (Early
  View). Decided on 2026-12-28; may change if Wiley grants the permission. Neither text is in place.
- Access and licence (`protocol/copyright.md`): preprint class A (CC BY-ND, committed unmodified with
  attribution). Version of record class B (Wiley, subscription): read by Alberto only; its PDF,
  supplement, passages and screenshots are not given to the assistant and not saved in this folder.
  Model training checked off on 2026-12-27 | data: class C, not yet known.
- Track: `systematic` — source: batch B04 (selection v0.5; Ethology drawn with
  `tools/journal_draw.py`, seed 20261227; November 2026, field journal, no subfield filter; frame of
  5; rank 1 a reply to a commentary, not eligible; rank 2 eligible on title and abstract).
- Field: ethology
- Registry id: P005 — protocol version: 0.5
- Data availability as stated: to be copied from the PDF.
- What the paper claims (paraphrase of the abstract): rainfall and temperature together predict how
  adult females spend their foraging time and what they eat, and females in denser social networks
  feed less. A preliminary causal analysis is read as support for foraging acting on network
  density, not the reverse.

## Design in one paragraph

From the abstract only; to be completed from the Methods when the PDF is in place. Observational,
long-term data on adult female wild baboons in Amboseli, Kenya. Predictors at group level: group
size, density of the social network, rainfall, temperature. Outcomes: foraging-related time budgets
(time feeding, time walking without feeding) and diet composition (feeding time on grass corms, a
fallback food, against high-energy foods). Reported: an interaction of rainfall and temperature on
several outcomes; more walking without feeding in groups of intermediate size; a negative
association of network density with feeding time and with time on corms, followed by the causal
analysis. Not yet known: numbers of females, groups and years, unit of analysis, models.

## Files

- `paper/` — PDF(s), supplementary material, authors' code if any. Read-only.
- `notes/01_reading_notes.md` — section-by-section notes with page references. Local, gitignored
  (class B paper).
- `notes/02_methods_inventory.md` — protocol checklist A–H filled in.
- `notes/03_concerns.md` — one entry per concern, tagged confirmed / inferred / needs-data,
  mirrored as rows in `registry/issues.csv`.
- `notes/04_analysis_plan.md` — the shared specification for stages 3 (frequentist) and 4
  (Bayesian): estimands, family, structure, contrasts, priors; written before fitting.
- `notes/05_reproduction_log.md` — stage 2: what was run again, on which data, what reproduces
  and what does not.
- `correspondence/` — every message sent (`tools/send_email.py`) and received
  (`tools/fetch_email.py`), kept local (gitignored), plus `contacts.md` with the log table,
  which is committed (skill `correspondence`).
- `data/raw/` — numbers as extracted from tables/figures (one CSV per table, with an
  `EXTRACTION_LOG.md` saying where each came from) or data received from the authors.
  `data/raw/figures/` — native rasters of the figures that carry data, with hashes: scatter
  plots (`tools/digitise_scatter.py`) and ROC curves (`tools/digitise_roc.py`, with a settings
  file beside the raster), which give back points or the order of the participants.
- `data/derived/` — tidy data and `*.json` for CmdStan, produced by `R/01_prepare_data.R`.
- `stan/` — `.stan` models, one per file, named by structure (`nb_crossover_order.stan`).
- `run_model.sh` — compiles with CmdStan and samples; draws go to `$FITS_DIR/<this dir>/<model>/`.
- `R/0x_*.R` — numbered scripts: prepare, consistency checks, post-process, figures.
- `output/figures`, `output/tables` — small artefacts only.
- `review.qmd` — the public review. `draft: true` until authors have been contacted.

## STATUS

<!-- Update at the end of every session. Newest entry first. -->

### 2026-12-28 — Stage 1: scaffold; preprint route, waiting for Wiley's answer to 2027-01-25
- Done: folder copied from `_template` by Alberto, `shell.nix` removed; ignore rules, local zone,
  registry row P005 (status `reading`), root `README.md`; article files filled in from the open
  records and the abstract; request to Wiley sent by Alberto on
  2026-12-28 (`correspondence/2026-12-28_wiley_permission_SENT.md`, local). No text of the paper was read.
- Decided (and why), all by Alberto:
  - 2026-12-27: class B under `copyright.md` §2.3. Replaced on 2026-12-28 by the preprint route, after
    reading the clause: Wiley's general terms, section 1, bar using AI tools to analyse or process its
    content, and no Wiley term found allows our use.
  - 2026-12-28: permission is asked of Wiley's permissions department, not of the editor. **The
    reading does not start before the answer.** The review will state the request and its outcome in
    our own words.
- How the preprint route works: the review is written from the preprint, with a list of every number,
  method and claim it relies on. Alberto compares each item with the version of record and marks it
  `same`, `changed` or `absent`, and looks for added analyses. Changes are reported in his own words or
  as numbers. A concern that does not hold for the version of record is dropped. Methods and main
  tables are compared first: if the models or main results changed substantially, the preprint cannot
  support the review.
- Open questions: (1) none on the wait: without an answer by 2027-01-25 the preprint route starts
  (Alberto, 2026-12-28; silence is not permission);
  (2) the Wiley Online Library terms and the CRUI contract 2024-2027, not opened;
  (3) an accepted manuscript in PubMed Central (NIH funding): none on 2026-12-28, look again before
  the reading starts, and check its reuse terms.
- Dates in force: none; the three-week window starts when the letter to the authors is sent.
- Wiley's automatic reply (2026-12-28) is neither permission nor refusal: the inbox is not monitored
  until 2027-01-04, and a request its options do not resolve is to be sent again with ASSISTANCE NEEDED
  in the subject. Estimated response 7-14 working days, so by about 2027-01-22 if sent on 2027-01-04.
- Next step: on 2027-01-04 Alberto sends
  `correspondence/2027-01-04_wiley_permission_assistance_DRAFT.md` (local) and it is logged. When the answer arrives: granted, choose the version to read and update the "Version
  reviewed" and "Access and licence" lines and the row Wiley of `copyright.md` §2.3; refused, or
  no answer by 2027-01-25, the preprint route starts. Done when the answer and the route are recorded.
- Open the next conversation with: `P005 correspondence: send the second message to Wiley`; then
  `P005 stage 1: reading, checks, concerns, letter`
