# <Journal> — <Short title> (<FirstAuthor> <Year>)

Article-specific context for Claude Code. Repo-wide rules are in the root `CLAUDE.md`.

## Paper

- Citation: 
- DOI: 
- Version reviewed (preprint / accepted manuscript / version of record): 
- Access and licence (`protocol/copyright.md`): class A (licence) | B (subscription; access route; assistant: full text under §2.3, model training checked off on YYYY-MM-DD) | data: class C (licence, record)
- Reading route (`protocol/selection.md`): `assistant` | `preprint` (version read) | `reviewer`; chosen on YYYY-MM-DD
- Track: `systematic` | `selected` — source: 
- Field: psychiatry | ethology | other
- Registry id: P0xx — protocol version: 0.5
- Data availability as stated: 
- What the paper claims (two sentences, in the authors' terms): 

## Design in one paragraph

(Units, conditions, n, outcomes, primary analysis as described by the authors.)

## Files

- `paper/` — PDF(s), supplementary material, authors' code if any. Read-only.
- `notes/01_reading_notes.md` — section-by-section notes with page references.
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

### YYYY-MM-DD — <unit of work, as in the opening line>
- Done:
- Decided (and why):
- Open questions:
- Next step: <files, the command Alberto runs, the check that defines done>
- Open the next conversation with: `P00x stage N: ...`
