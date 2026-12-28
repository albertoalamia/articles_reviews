# Registry

Three flat tables, hand-edited, read by the site index and by any later cross-paper analysis.

- `papers.csv` — one row per paper. `track` is `systematic` or `selected` (see
  `protocol/selection.md`). `scope` is `full`, or `analysis` for a review outside psychiatry and
  ethology without an adviser from the field (design and measurement not appraised;
  `protocol/checklist.md`, opening and H2): `lib/quality_table.R` reads it and stops on any
  other value. `reading_route` is `assistant`, `preprint` or `reviewer` (`protocol/selection.md`,
  Reading route). `status` moves through `reading` → `inventory` → `reanalysis` →
  `draft` → `authors-contacted` → `published`; `excluded` is a paper left out after its row was
  written (`protocol/selection.md`, Feasibility). `verdict` uses the protocol H scale.
  `short_title` is the subject in a few words, lower case (the Reviews table of the root
  `README.md` is written from it by `tools/readme_table.py`). `first_contact` is the date of
  the first message to the authors; `date_in_force` is the latest date promised in writing
  that still binds (a reply window, information due, a publication date), empty when none:
  `tools/deadlines.py` reads both, and without a date in force counts 21 days from the first
  contact. Dates are `YYYY-MM-DD`.
- `issues.csv` — one row per flagged issue. `issue_code` from `protocol/taxonomy.csv`;
  `severity` in `critical | major | minor`; `evidence` in `confirmed | inferred | needs-data`;
  `location` is where in the paper (e.g. `Table 2`, `Fig 2C`, `Discussion para 3`).
- `batches.csv` — one row per systematic sampling batch (journal, window, subfields, frame
  size, seed, paper picked), with the frame and the screened order under `batches/`, written
  by `tools/sample_frame.py` as `protocol/selection.md` prescribes. The `selected` share is
  capped at one half of `papers.csv`.

Keep rows minimal. The argument lives in the review; the registry is for counting.
