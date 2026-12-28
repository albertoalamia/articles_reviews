---
name: new-review
description: Set up a new paper for appraisal (stage 1 scaffolding) - batch draw or selected pick, article folder from _template, registry row, contacts, data-request letter with the right-of-reply notice and the three-week clock. Use when Alberto adds a paper, says "next paper", "new review" or "draw the next batch".
---

# new-review — from a DOI to a scaffolded stage 1

Rules that frame everything below: root `CLAUDE.md` (instructions first, evidence tags, phrasing,
right of reply), `protocol/checklist.md` (version recorded in the review's `params`),
`protocol/selection.md` (tracks). Claude writes files and gives commands; Alberto downloads the
paper, runs scripts, sends mail, commits.

## 1. Which paper

- **Track `systematic`** (to test the premise): one paper per batch, drawn blind.
  Alberto runs, inside the shell, from the repo root:
  ```
  python3 tools/journal_draw.py --field <psychiatry|ethology> --seed YYYYMMDD
  python3 tools/sample_frame.py --batch B0x --field <psychiatry|ethology> --issn <ISSN-L> --from YYYY-MM-01 --to YYYY-MM-DD [--subfields <ids>] --seed YYYYMMDD
  ```
  The first draws the journal of the batch among those not yet used in the cycle (selection
  v0.3) and prints the second command; `--subfields` only for a multidisciplinary journal. A
  paywalled paper is not skipped: the full text is obtained by library, authors or purchase.
  It writes `registry/batches/B0x_frame.csv|json|order.csv`. He screens `B0x_order.csv` in
  order with the eligibility screen of `selection.md`, filling `eligible` and `reason` until the
  first `yes`. Before the `yes` is final, the publisher's terms on AI tools give the reading route
  (`selection.md`, Reading route); if only `reviewer` is open, Alberto decides on feasibility before
  the text is opened, and a paper left out gets `no` with a reason beginning `not feasible:`. Then a row in `registry/batches.csv` (columns: batch, track, field, journal,
  issn, window, subfields, frame_size, seed, date_drawn, n_screened, picked_doi, paper_id,
  notes). The rule is not changed inside a batch. The `selected` share stays under the cap in
  `selection.md`.
- **Track `selected`** (interest, a colleague's suggestion or request; a request is disclosed in
  the review's opening callout, see `selection.md`): record the source in the registry
  `source` column and in the article `CLAUDE.md`.

## 2. Folder and registry

1. Name: `<Journal>_<short_title>_<FirstAuthor>_<Year>` (e.g.
   `SciRep_cognitive_impairment_cerebrovascular_events_Shi_2026`). Copy the skeleton:
   `cp -r _template <dir>` (Alberto), then delete `<dir>/shell.nix` unless the paper needs
   extra packages. The three scripts in `<dir>/R/` are skeletons in the R style of the root
   `CLAUDE.md`: in each, replace `<ARTICLE_DIR>` with the folder name, `P0xx` with the registry
   id (it names the environment variables `P0xx_TABLES`, `P0xx_DERIVED` that redirect a scratch
   run) and the `<FirstAuthor> et al. <Year>, <Journal>` of the header; the example lines
   (`#   `) are replaced when the script is written at its stage.
2. `registry/papers.csv`: next `P0xx`; columns id, dir, track, source, doi, journal, year,
   first_author, field, version_reviewed, protocol_version, status, date_added,
   date_review_published, verdict, authors_contacted, reply_received, pubpeer_url, short_title
   (the subject in a few words, lower case), first_contact and date_in_force (both empty until
   the letter is sent; then the send date and the date written in the letter), scope (`full`;
   `analysis` for a paper outside psychiatry and ethology without an adviser from the field),
   reading_route (`assistant`, `preprint`, `reviewer`).
   The column order is that of the header of the file. Status
   vocabulary in use: `reading` → `inventory` → `authors-contacted` → `reanalysis` →
   `published` (only `published` reaches the site index through `lib/quality_table.R`).
3. `<dir>/CLAUDE.md`: fill the Paper block (citation, DOI, version reviewed, track and source,
   field, registry id, protocol version, data availability statement verbatim, the claim in the
   authors' terms), the design paragraph, and a first STATUS entry dated today.
4. `<dir>/review.qmd` front matter: title, description, date, categories, `draft: true`,
   `params$protocol_version` and `params$track`; `quality_table("P0xx")` in the summary chunk.
   The site lists `*/review.qmd` automatically; nothing to add in `_quarto.yml`.

## 3. The paper itself (Alberto files, Claude reads)

- **Classify first** (`protocol/copyright.md` §1): from the copyright line of the PDF, class A
  (open licence: CC BY, CC BY-NC-ND, ...) or class B (subscription, all rights reserved, usually
  with "including those for text and data mining, AI training, and similar technologies"); the
  authors' data are class C with their own licence. Write the "Access and licence" line of
  `<dir>/CLAUDE.md` and fill `<dir>/paper/README.md` (template copied with the folder). For
  class B, add to the root `.gitignore` the block
  `/<dir>/paper/*`, `!/<dir>/paper/.gitkeep`, `!/<dir>/paper/README.md`, `/<dir>/notes/01_reading_notes.md`
  **before** anything is saved there, and log the access route (library and date, purchase, the
  authors) in `data/raw/EXTRACTION_LOG.md`. Also for class B (`copyright.md` §2.3 and §5):
  the same paths go into `protocol/local_zone.txt`; Alberto checks that model training is off
  in the account's privacy settings and the date is written on the "Access and licence" line;
  for the first paper of a publisher its terms on AI tools are read and a row is added to the
  table of §2.3 before the text is opened. If the terms bar AI tools (`copyright.md` §2.4), the
  next two steps apply to the open version only: the publisher's files are not saved in the
  repository folder and Claude never opens them.
- Alberto saves the PDF and supplements into `<dir>/paper/` (read-only). Claude extracts
  `paper/<First>_<Year>_fulltext.txt` with `pdftotext -layout` and records sha256 of each file
  in `data/raw/EXTRACTION_LOG.md` together with the version (preprint, accepted manuscript,
  version of record) and the access date. Class B files are never sent to anyone and never
  leave the folder.
- Figures that carry numbers: native rasters into `data/raw/figures/` with hashes (for a
  class B paper they stay in `paper/figures/`, local); `tools/digitise_scatter.py` for points.
  An ROC figure is worth saving even when the table prints the AUC: with the group sizes it
  gives back the order of the participants by group (`tools/digitise_roc.py`, settings in a
  JSON file beside the raster; first use P004, Fig. 3).

## 4. Stage 1 proper (separate conversation if long)

`notes/01_reading_notes.md` (section by section, verbatim quotes with page; for a class B paper
this file is local, gitignored, and the concerns file carries the quotations the criticism needs),
`notes/02_methods_inventory.md` (checklist A–H), every reported number into `data/raw/*.csv` with
the extraction log (facts, transcribed; a complete table of a class B supplement is parsed by a
committed script and the output stays local, `copyright.md` §3),
`R/02_consistency_checks.R` (Alberto runs; outputs to `output/tables/`), `notes/03_concerns.md`
(one entry per concern, tag `confirmed` / `inferred` / `needs-data`, severity minor / major /
critical) mirrored in `registry/issues.csv` (paper_id, issue_code from `protocol/taxonomy.csv`,
severity, evidence, location, note; quote the paper in `note`, notes with commas in quotes).

## 5. Contacts and the data request

1. Addresses never go into committed files (the repo is public). Write them in
   `<dir>/correspondence/addresses.local` (gitignored; lines `key = address`) and refer to them
   by key: `To: {key}` in drafts, "key `x` in `addresses.local`" in the contacts table.
   The fetch script replaces addresses in filed replies with `[address]`.
   `<dir>/correspondence/contacts.md` (skeleton copied with the folder): a table of authors (role, name, address key, affiliation) from
   the paper's author block, with the line of the full text it came from; the data availability
   statement verbatim; a "Log" table (Date, Direction, To/From, Channel, Summary, File) as the
   **last table in the file** (`tools/fetch_email.py` appends to it).
2. Draft `<dir>/correspondence/YYYY-MM-DD_data_request_DRAFT.md` (skeleton copied with the
   folder; rename it with the date) in the format of
   `tools/send_email.py`: a title line, `To:` / `Subject:` header, `---`, body, `---`, notes for
   sending. The body, in this order and in plain prose:
   - who Alberto is and why the question matters to him clinically (one paragraph, specific);
   - the request: data underlying the paper as the data availability statement provides;
   - the aim stated openly: a methodological re-analysis (which models), **to be published as a
     commentary**; the authors receive the full text before publication and their response is
     published with it;
   - the specific elements that could not be reconciled, each as "I could not reconcile X with
     Y", with the admission that a misunderstanding on the reader's side is possible, never a
     judgement of intent;
   - a numbered list of what would be ideal (per-participant records and dates, covariates,
     events, the analysis code or output listings, the figure datasets, excluded participants);
   - what the authors get: the full analysis, code, processed data and instructions in a pinned
     environment before anyone else;
   - **the clock**: no reply within three weeks, or data not shareable, and the commentary on
     the reported numbers proceeds and is published without further notice, with all code
     public so that it can be checked and challenged, by the authors first of all;
   - thanks, signature with role and site.
   Look at the two existing `*_data_request_SENT.md` files for tone and length.
3. Alberto sends it. He runs the send script himself (give him the command in a code block:
   `python3 tools/send_email.py <dir>/correspondence/<file>_DRAFT.md`, `--dry-run` first).
   The script stops when the body still holds a placeholder (the date of the clock paragraph
   written as `<DD Month YYYY ...>`, a `{key}`, a marker between `@@` pairs): the dry run shows
   which line. `{sender_email}` in a signature is filled by the script.
   The script renames the file to `_SENT.md` and appends the `Sent:` line. Claude then adds
   the Log row in `contacts.md` with the reply deadline (send date + 21 days), fills
   `authors_contacted` in the registry, sets status `authors-contacted`, and writes the deadline
   in the STATUS entry.
4. Replies, later messages and the closing of the window are a conversation of their own,
   `P00x correspondence: ...`, under the skill `correspondence`. Record every message sent and
   received.

Privacy: never put Alberto's email address or name in a request to an external service; the
credentials live in `~/.config/gmail_sender/`, outside the repo. The sandbox plugin refuses
Bash commands that contain the address or name `tools/send_email.py` / `tools/fetch_email.py`:
write those commands for Alberto, do not run them.

## 6. End of the session

STATUS entry in `<dir>/CLAUDE.md` (done / decided and why / open questions / next step / open the
next conversation with), registry status, the Reviews table of the root `README.md` rewritten from the
registry (`python3 tools/readme_table.py`), for a class B paper `python3 tools/quote_audit.py <dir>`
passing, and the commit command (skill `session-end`).
