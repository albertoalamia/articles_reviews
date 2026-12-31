# CLAUDE.md — articles_reviews

Guidance for Claude Code in this repository. Article-specific context lives in each article's
own `CLAUDE.md`; read its STATUS section first when working on a paper.

## What this is

A programme of methodological appraisal of published research in psychiatry and ethology, run by
Alberto Alamia (psychiatrist, biostatistician). Premise: a large share of published studies has
serious methodological problems. The programme builds a repeatable appraisal protocol, applies it
paper after paper, makes every numerical check reproducible, and accumulates evidence on
recurring failure modes. Outputs: a Quarto website, *After Peer Review*, at
https://reviews.telepsichiatria.org, and
for the strongest findings PubPeer comments or Matters Arising.

Two tracks, never pooled: `systematic` (papers chosen by the sampling rule in
`protocol/selection.md`, to test the premise) and `selected` (papers chosen for interest or
suggested by colleagues, to comment).

## Layout

```
CLAUDE.md, README.md          this file; index of reviews + Alberto's setup checklist
CONVERSATIONS.md              how work is cut into conversations: units, opening lines, closing checklist
shell.nix, .envrc             pinned nix environment (R, Quarto, CmdStan, TeX). Always work inside it.
_quarto.yml, theme.scss, CNAME   the website: configuration (navigation bar), style, custom domain
index.qmd                     home page: what a review contains, table of published reviews (review, guides, PubPeer link, from the registry), table across reviews; has R chunks, render it by name
reviews.qmd                   "All reviews": the list with summaries and categories, and the RSS feed (reviews.xml)
editorials.qmd, editorials/   "Editorials": the list, with its own feed (editorials.xml), and one .qmd per editorial (general questions of method, now and then the programme itself; numbers from R chunks, so each has a freeze folder; draft: true until Alberto publishes)
protocol.qmd, about.qmd       the checklist and selection rule (included from protocol/); the author, the tracks, right of reply
reproduce.qmd                 how to run a review again: three levels, nix setup, Windows and macOS routes (not tested), worked example P001
ai.qmd                        "Use of AI": what Claude Code does, what Alberto does
protocol/                     checklist.md (versioned), taxonomy.csv (issue codes), selection.md, copyright.md (what may be copied, quoted, committed; how a subscription paper is read), local_zone.txt (paths of subscription papers that stay local), pubpeer.md (how a comment is prepared; what moderators asked), proposals.md (parked changes)
registry/                     papers.csv (one row per paper), issues.csv (one row per issue)
lib/consistency.R, lib/quality_table.R, lib/model_dag.R   shared R functions: recomputation checks (t from summaries: paired, Welch, Student with its rounding range; GRIM; deltas; P values); quality and programme tables from the registry; DAGs of the Bayesian models; tests in lib/tests/
_template/                    skeleton copied for each new article
_outreach/                    material for posts about the programme, not part of the site: linkedin_card/ (card.html and the two PNG captured from it; the rules for a post are in protocol/proposals.md, 2026-12-23); linkedin_P001/ (make_card.R and the PNG of the post on P001, 2026-12-30); linkedin_new_year_2027/ (card.html and its PNG, for the post on the new year editorial)
tools/                        send_email.py, fetch_email.py (Gmail, credentials outside the repo), journal_draw.py and sample_frame.py (systematic batches), deadlines.py (the dates that bind, from the registry), readme_table.py (the Reviews table of README.md, from the registry), digitise_scatter.py (points of a scatter plot), digitise_roc.py (ROC curves of a figure as the order of the participants; settings file per figure), stan_to_dag.R (model-graph skeleton from a Stan file), quote_audit.py (verbatim words of a paper in the committed files), quote_check.py (each quotation verbatim, with its page), publish_status.sh (last push and last site build), backup_local.sh (encrypted copy of the local-only files), pdf-divs.lua (PDF rendering of tagged divs and of links between pages)
.claude/skills/               procedures Claude follows: session-start, session-end (every conversation), dagify (H4e model graphs), render-check (after quarto render, before a commit), new-review (stage 1 scaffolding, data request), correspondence (a reply, a message to send, a window that closes)
<Journal>_<shorttitle>_<FirstAuthor>_<Year>/   one folder per paper (see _template/CLAUDE.md)
.github/workflows/publish.yml renders the site from _freeze/ and deploys to GitHub Pages
```

## Commands

```bash
nix-shell                                   # enter the environment (or let direnv do it)
Rscript lib/tests/run_tests.R               # test the consistency toolkit
quarto preview                              # live preview of the site
quarto render                               # full render; writes _freeze/ (commit it)
./<article>/run_model.sh <model>            # compile + sample a Stan model with CmdStan
```

## Workflow for one paper

Five stages, each its own conversation, started from the repo root. Stages 3 and 4 share one
model so that their results can be compared in a single table.

1. **Methodology review.** Fill `notes/01_reading_notes.md` (section by section, verbatim quotes)
   and `notes/02_methods_inventory.md` (protocol A–H). Transcribe every reported number into
   `data/raw/` with an `EXTRACTION_LOG.md`; save native figure rasters with hashes. Write and run
   `R/02_consistency_checks.R` from the raw files, outputs in `output/tables/`. Re-verify
   `notes/03_concerns.md` with evidence tags; add rows to `registry/issues.csv`. Send the data
   request and log it in `correspondence/`.
2. **Reproduce the authors' analysis.** On their data if they share it, otherwise on data
   reconstructed from tables and figures (digitised points, simulated pairs from means, SDs and
   implied correlations), each with its own log in `data/derived/`. Refit exactly the models
   described and report what reproduces and what does not. `R/01_prepare_data.R` writes JSON for
   CmdStan.
3. **Frequentist alternative.** Write `notes/04_analysis_plan.md` first: outcome families, fixed
   and random structure, contrasts and estimands, stated so that each maps one-to-one onto a Stan
   program. Then fit it (lme4/glmmTMB or equivalent) and report estimates with intervals.
4. **Bayesian analysis.** The same likelihood, structure, contrasts and estimands as stage 3, as
   `.stan` files in `stan/`, run via `run_model.sh`, draws in `$FITS_DIR`, post-processing in
   `R/03_postprocess.R`. Priors, diagnostics and sensitivity reported. Stage 3 and stage 4 results
   go side by side in one table in `review.qmd`.
5. **Write-up.** `review.qmd` following the template sections. Keep `draft: true` until the
   right-of-reply rule below is satisfied. Freeze, render, check, then set `draft: false` and push.

End every session by updating the article `CLAUDE.md` STATUS (done / decided and why / open
questions / next step / open the next conversation with) and `registry/papers.csv` status.

## Conversations

`CONVERSATIONS.md` is the rule book; the skills `session-start` and `session-end` are its
checklists. In short: one conversation is one unit of work on one subject (a stage or a step of
one paper, one correspondence event, or one repository change) and ends in one commit; the first
message names the unit (`P00x stage N: ...`, `P00x correspondence: ...`, `repo: ...`); a need
that belongs to another unit is parked in `protocol/proposals.md` or the STATUS, never handled in
passing; the STATUS "Next step" is the handover, and numbers come from files, never from the chat.

## Statistical references

When a modelling choice needs a reference, these come first, with section numbers:
Levy & Mislevy, *Bayesian Psychometric Modeling* (CRC, 2016): Bayesian inference, model graphs
(the convention of `lib/model_dag.R`), measurement models, model checking. Fitzmaurice, Laird &
Ware, *Applied Longitudinal Analysis*, 2nd ed. (Wiley, 2011): longitudinal and spline models,
covariance patterns, GLMMs. Also at hand: Gelman et al., *Bayesian Data Analysis*, 3rd ed.; the
Stan Reference Manual 2.36. Alberto owns the books; his copies are outside the repository, and
only short passages are ever quoted.

## Rules

- **Instructions first.** Explain what to do and let Alberto do it; execute only when he explicitly asks.
- **Protocol is fixed per review.** Use `protocol/checklist.md` as is; record its version. Propose
  changes to the protocol separately, never mid-review.
- **Evidence tags on every concern:** `confirmed` (from the paper's own numbers), `inferred`
  (depends on an assumption), `needs-data`. Do not upgrade a tag without saying why.
- **Phrasing.** Criticise methods and numbers, never intent or integrity. Write "inconsistent with
  the reported data", not "wrong" or "manipulated". Italian defamation law applies to Alberto.
- **Right of reply.** The corresponding authors are contacted at the data-request stage, with
  notice that a methodological commentary will be published. If they engage, they receive the
  full review before publication and their reply is published with it. If no reply arrives
  within three weeks of the request, publication proceeds without a second notice, as the request
  itself states. Record every message, sent and received, in `correspondence/` (send with
  `tools/send_email.py`, fetch with `tools/fetch_email.py`). The messages themselves stay local
  (gitignored, 2026-12-02): the email exchange with authors is private. The Log in `contacts.md`
  is committed, in our own words, with short verbatim quotations only when not sensitive; the
  local messages are backed up, encrypted, with `tools/backup_local.sh`. A call with an author
  follows the skill `correspondence` §6b. Only a reply to the full text is published, with the review,
  as the letters promise.
- **Copyright and access.** `protocol/copyright.md`: a paper is classed at the scaffold (open
  licence, subscription, data licence); a subscription paper's PDF, full text, supplements and
  rasters stay local and are never shared; quotations are for criticism only, attributed, and a
  subscription paper's verbatim text in the committed files stays under 400 words
  (`tools/quote_audit.py` before every commit; `tools/quote_check.py` for the page of each
  quotation); numbers are transcribed as facts, tables are not copied whole; the programme
  stays non-commercial. A subscription paper is read with the assistant under the six
  conditions of `copyright.md` §2.3 (v1.1, 2026-12-19): model training off and checked, the
  text to no other tool or service, no rating of the session, the assumption stated on the
  protocol page; its local paths are listed in `protocol/local_zone.txt`. Where the publisher
  bars AI tools (`copyright.md` §2.4, v1.2, 2026-12-28), Claude never opens the publisher's text:
  the registry column `reading_route` says `preprint` or `reviewer`.
- **Separate judgment.** Claude drafts, recomputes, and proposes; Alberto decides what goes in
  the final review. Flag anything Claude is unsure of rather than smoothing it over.
- **Reproducibility.** Every number in a review comes from code in the article folder, run in
  the nix shell. No hand-typed results.

## Stan and storage

- Models are standalone `.stan` files compiled and sampled with **CmdStan from the shell**
  (`run_model.sh`). Never fit through rstan, brms or cmdstanr. R is for data preparation (JSON via
  jsonlite) and post-processing (`cmdstanr::read_cmdstan_csv` to read the draws, nothing else
  from cmdstanr; then posterior, bayesplot, loo).
- Draw CSVs go to `$FITS_DIR/<article>/<model>/` on the archive disk
  (`/media/alberto/Archive/bayesian/articles_reviews`). The project tree is on a small encrypted
  volume: only small summaries, figures and tables live here. Check the disk is mounted first.
- Compiled model binaries are gitignored; `.stan`, JSON data and run scripts are committed.

## R style

New R code (article scripts, `_template/R/`, chunks in `.qmd`) follows Alberto's own convention,
so that he can review it line by line. Code written before 2026-11-29 is left as it is, except
where a script is rewritten on purpose: the rewrite takes the old file's name and place only
after its outputs are shown identical, byte for byte, to the old ones, and the old file moves to
`R/legacy/` with a header note (P003, 2026-11-29). Legacy files are kept for reference, not run.

- One `library()` per line at the top. One statement per line, never two joined by `;`.
- `%>%` in article scripts, one verb per line, pipe at the end of the line, two-space continuation.
  `|>` only in `lib/`, which loads without the tidyverse.
- Calls with more than two or three arguments: one argument per line. Lines under about 100 characters.
- Every intermediate result is a named object with a descriptive name (`sequences`, `fit_distance`,
  `read_raw`, `add_check`); no one- or two-letter objects, no cryptic helpers. The verdict
  (`ifelse`) and the detail (`sprintf`) of a check are computed into variables before the
  summary-row call, not nested inside it.
- A short `# ` sentence above each block; `# Title ----` markers for the blocks of a script; the
  file header (purpose, inputs, outputs, run command) as in the existing scripts.
- `stopifnot()` with one condition per line. Base R where it is simpler.
- Repeated steps: a named function, written over several lines with a comment above it, applied
  with `lapply`; never an anonymous function of several statements on one line. A `for` loop
  where the step acts by side effect (figures, rows added to a summary of checks).
- Parallel runs, for long series of independent fits only: worker processes
  (`parallel::makeCluster`, `clusterEvalQ`, `clusterExport`, `parLapply`), never `mclapply`
  (forked glmmTMB fits hang in the nix shell). A step run on a worker returns its warnings with
  its result. The number of workers comes from an environment variable with a default
  (`P003_CORES`), and 1 means a serial run. Results must not depend on the number of workers.
- Output folders can be redirected with environment variables (`P003_TABLES`, `P003_FIGURES`,
  `P003_DERIVED`), so that a scratch run writes outside the tree.

## Site and publishing

- Quarto website, `execute: freeze: auto`. Analyses run locally; `_freeze/` is committed; the
  GitHub Action renders without R or Stan and deploys to GitHub Pages, served at
  reviews.telepsichiatria.org via CNAME. Comments via giscus (GitHub Discussions on this repo).
- With `freeze: auto` a full render executes a page again only when its own source changed:
  after a change of the registry, `index.qmd` and the pages that read it are rendered by name
  (skill `render-check` item 6). After every push, `tools/publish_status.sh` shows whether the
  site was built from that commit.
- A review is published by setting `draft: false` and pushing to `main`. While `draft: true`,
  `draft-mode: gone` keeps it out of listings, search and sitemap; its URL serves a blank page
  (verified 2026-10-25), so no draft text is ever public.
- The custom domain is live since 2026-12-04 (DNS record `reviews CNAME albertoalamia.github.io.`
  on dnsitalia; custom domain saved in the repository's Pages settings, HTTPS enforced). The
  first address, https://albertoalamia.github.io/articles_reviews/, redirects to it.
- The CI renders PDFs with TinyTeX, which has no babel language but English: the workflow step
  "Italian for LaTeX" installs `babel-italian` and `hyphen-italian` (2026-11-29). A PDF in
  another language needs its packages added there; a clean local render does not show the gap.
- Site chrome in English; individual reviews may be in Italian (`lang: it` in front matter).

## Language and tone of written output

Plain, specific, numbers in tables, one claim per sentence. Lead with the verdict. Quote the
paper exactly when a sentence is criticised.

## Mathematical notation

In plans, reviews and primers with formulas (decided 2026-11-29, from the P003 stage 3 plan), as
in statistical textbooks:

- Every displayed equation is followed at once by the word "where" and a list with one entry per
  symbol of the equation: indices, data, covariates, each parameter (a vector element by
  element), each derived quantity, with its scale and unit. No symbol is left to the running text
  or to a later section; a symbol already described under an earlier equation is pointed back to
  ("as in B"), not left out.
- A quantity that is estimated or compared has a symbol and a displayed definition (an estimand
  written only in words or inline gets one).
- The reading of a number ("Reads as:") comes after the list, not in place of it.
- After a plan or a notation section is drafted or changed, Claude renders it to a standalone
  HTML page in the scratchpad and gives the full path, without being asked:
  `quarto pandoc <file>.md -s --mathml --toc -o <scratchpad>/<name>.html` (plain `pandoc` is not
  on the PATH of the nix shell). Pandoc writes a named operator with a script
  (`\operatorname{logit}^{-1}`, `\log_{10}`, `\min_t`) as a three-child element that browsers do
  not draw as a script; repair the page before giving the path:
  `sed -i -E 's#(<m(sup|sub|under|over)><mi>[A-Za-z ]+</mi>)<mo>&\#8289;</mo>#\1#g' <name>.html`.
  The LaTeX source is correct and is left as it is (the site renders it with MathJax).
