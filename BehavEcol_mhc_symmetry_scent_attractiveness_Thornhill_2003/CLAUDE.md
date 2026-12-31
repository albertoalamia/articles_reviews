# Behavioral Ecology — MHC genes, symmetry and scent attractiveness (Thornhill 2003)

Article-specific context for Claude Code. Repo-wide rules are in the root `CLAUDE.md`.

## Paper

- Citation: Thornhill R., Gangestad S. W., Miller R. D., Scheyd G. J., McCollough J. K., Franklin M. E. B.
  (2003). Major histocompatibility complex genes, symmetry, and body scent attractiveness in men and
  women. *Behavioral Ecology* 14(5): 668-678 (Crossref and OpenAlex, 2026-12-31).
- DOI: 10.1093/beheco/arg043
- Version reviewed: version of record. No text in place.
- Access and licence (`protocol/copyright.md`): class B (Oxford University Press, subscription), from
  the open records: closed in OpenAlex and Semantic Scholar, no licence in Crossref, no file in the
  repository of Nova Southeastern University. The copyright line of the PDF is still to be checked
  by Alberto. Access: library of Milano-Bicocca. OUP's terms bar AI tools (§2.3): PDF, passages and
  screenshots are not given to the assistant and not saved in this folder. Model training: to be
  checked before the request to OUP is sent | data: not known.
- Reading route (`protocol/selection.md`): `reviewer`, provisional, chosen on 2026-12-31: the only
  route open today; `assistant` if OUP gives written permission.
- Track: `selected` — source: own interest (Alberto's ethology course; link with human behaviour and
  psychiatry).
- Field: human behavioural ecology, provisional: human participants, so outside the two
  fields as `protocol/selection.md` defines them. Scope `analysis` without an adviser from the field.
- Registry id: P006 — protocol version: 0.5
- Data availability as stated: not known.
- What the paper claims (paraphrase of the abstract as held in OpenAlex, 2026-12-31): attraction to the
  scent of symmetry and to scent linked to MHC genes are independent systems; the earlier findings on
  symmetry are replicated, those on MHC dissimilarity only in men's ratings of women.

## Design in one paragraph

From the abstract only (OpenAlex); to be completed from Alberto's description of the methods. Men and
women rated the scent of t-shirts worn for two nights by people of the other sex. Predictors, of the
wearer: MHC dissimilarity, heterozygosity and allele frequency, fluctuating asymmetry, facial
attractiveness, and for women cycle phase; of the female raters: cycle phase. Not yet known: numbers
of wearers and raters, unit of analysis, models, number of tests.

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

### 2026-12-31 — Stage 1: scaffold; request sent to OUP, waiting for the answer
- Done: licence evaluated from open records and OUP's terms; folder from `_template` (by Claude, at
  Alberto's request), `shell.nix` removed; ignore rules, local zone, registry row P006 (status
  `reading`), root `README.md`, row OUP in `copyright.md` §2.3; request to OUP sent by
  Alberto on 2026-12-31 (`correspondence/2026-12-31_oup_permission_SENT.md`, local). The article was not opened by the assistant.
  The abstract was read from OpenAlex (open metadata, `copyright.md` §2.5), not from OUP; Semantic
  Scholar marks it as withheld by the publisher.
- Scope checked on the abstract: empirical study with data on human participants, eligible for the
  `selected` track, which is open to any field.
- Decided (and why): paper taken on the `selected` track, own interest (Alberto, 2026-12-31).
  Permission is asked of OUP because its terms bar AI tools unless the subscriber agreement or an
  open licence permits them.
- Open questions, for Alberto: (1) field and scope, provisional: an adviser from the field would
  allow `full`; (2) our own cut-off date for OUP's answer (proposed: 2027-01-29), then whether the
  route `reviewer` is worth the work; silence is not permission; (3) the copyright line printed on
  the PDF; (4) whether the CRUI-OUP agreement, due to end on 2026-12-31, was renewed, and what it
  says on AI tools (text not found).
- Dates in force: none.
- Next step: wait for OUP's answer. When it arrives it is filed and logged, and the route is decided:
  granted, `assistant`, with the "Access and licence" line and the row OUP of `copyright.md` §2.3
  updated; refused, or no answer by the cut-off date, Alberto decides on the route `reviewer`. Done
  when the answer and the route are recorded.
- Open the next conversation with: `P006 correspondence: answer from OUP`
