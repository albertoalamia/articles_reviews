# Data from the authors — Secondi et al. 2026

Public deposit first; files received by email are in the second table. The paper's Data Availability statement points to a
public deposit, downloaded by Claude Code on 2026-11-25 with `curl` from the Zenodo API.

| file here | source | licence | size | md5 (as published by Zenodo) | sha256 |
|---|---|---|---|---|---|
| `2026-11-25_zenodo_18200380_dataset.xlsx` | Zenodo record 18200380 (concept DOI 10.5281/zenodo.18200379, the DOI the paper cites), "Influence of water colour and predation risk on newt activity", Secondi, Blanchet, Xu, Arzel, published 2026-01-09; original file name `Dataset-Influence of water colour and predation risk on newt activity.xlsx` | CC BY 4.0 | 113,238 bytes | 806ca2405c2704ca0dd43a8a87d4ebc7 (matches) | c38ea62193075d4ee7efb686aad93c93a35a15e12b70bc54198efa480e8e775d |

Content: sheet `Feuil1`, 1,166 rows (53 newts × 22 sequences) and 16 columns; sheet `Feuil2`, the
variable dictionary (16 rows). The file is kept unchanged; `R/02_consistency_checks.R` reads it
with `readxl`. The licence allows redistribution with attribution, so the file is committed.

Not yet obtained: the Supplementary Material of the article (Table S1 site water colour, Tables
S2–S3 and Fig. S1–S2 on time spent moving and untransformed distances, and the R script the Data
Availability statement mentions). It is on the journal page, behind the subscription; Alberto
downloads it into `paper/` (not committed).

## Received by email

Unchanged as received; sha256 recorded at filing. No licence was stated and no condition attached:
the files stay local (gitignored), used as the authors allow (`protocol/copyright.md`, class C).

| Date | From | Stored as | Original name | Bytes | sha256 | Gmail id |
|---|---|---|---|---|---|---|
| 2026-12-16 | Jean SECONDI | 2026-12-16_Contrasts for Time spent moving from script.xlsx | Contrasts for Time spent moving from script.xlsx | 26012 | 943ef1ceab73686357790c847956da5e882d302ad450a5a488b010beb990c6ae | 1a27dd4b0918572d |
| 2026-12-16 | Jean SECONDI | 2026-12-16_First letter 301126.docx | First letter 301126.docx | 19369 | 5b307b574eeb74277cb92152829ffb289a792a6474016be208e7f68a31a6de3b | 1a27dd4b0918572d |
| 2026-12-17 | Jean SECONDI | 2026-12-17_VideotrackingData-reprise-time_moving.xlsx | VideotrackingData-reprise-time_moving.xlsx | 210022 | b52e09e771935af90ebe9a3f73f03b93817d120e2185222234dae2e13f1e28ca | 1a282fa88068240f |

- The spreadsheet has two sheets of contrasts, `Contrasts-TS` (66 rows, fish against no fish) and
  `Contrasts-TS-nf` (132 rows, colour pairs). Only its structure was looked at (2026-12-16); the
  comparison with the stage 2 refits is for stage 2.
- The Word file is our letter of 2026-11-28 with the answers written into it.
- The data file announced in the Word file of 2026-12-16 came on 2026-12-17: sheet `Corrected`,
  1,166 rows, 24 columns, the second file the authors' script reads. Compared with the Zenodo
  copy on 2026-12-17 (same newts and sequences; counts only, no model): time spent moving is
  missing in 39 sequences (Zenodo 110) and 0 in 71 (Zenodo none); distance is missing in 39 (38)
  and 0 in 71 (72); distance to the feeder is missing in 39 (36). Every value present in both
  copies is identical. The one distance that differs is newt s11, sequence 5 (clear water, fish
  cue): 0 on Zenodo, missing here.
- Conditions: none stated. The author will upload the corrected dataset to Zenodo; until then
  this file and the contrasts are not shared (our letter of 2026-12-16).
