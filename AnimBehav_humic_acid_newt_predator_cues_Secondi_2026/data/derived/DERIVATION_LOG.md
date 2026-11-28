# Derivation log — Secondi et al. 2026 (P003)

| file | written by | from | content |
|---|---|---|---|
| `sequences.csv` | `R/01_prepare_data.R` | `data/raw/authors/2026-11-25_zenodo_18200380_dataset.xlsx` (Zenodo 10.5281/zenodo.18200379, CC BY 4.0, Secondi, Blanchet, Xu, Arzel; unchanged) | 1,166 rows, one per newt and time slot (53 × 22) |

Columns of `sequences.csv`: `newt`, `site`, `arena`, `test_date`, `colour` (clear, medium, dark),
`fish` (fish, no fish), `slot` (1–22), `hour` (the paper's name of the slot: `1500` is
15:30–16:00), `distance`, `feeder`, `moving` (the authors' `D.tot`, `DF.mean`, `Mov.cum`, values
untouched), `tracked` (distance not missing), `zero_distance` (distance equal to 0), and two
copies of time moving made for the reproduction:

| column | rule | missing |
|---|---|---|
| `moving` | as supplied | 110 |
| `moving_zeros_restored` | 0 where the newt was tracked and travelled 0 (72 sequences); otherwise as supplied | 38 |
| `moving_all_missing_0` | 0 wherever `moving` is missing (the 72 above and the 38 untracked sequences) | 0 |

No row is dropped, no value of the authors is changed, nothing is simulated or digitised. The
script stops if the counts above (38, 36, 110 missing; 72 zeros) are not found. The two copies
exist because the authors' script reads a second data file, "NAs converted to 0", that is not
supplied; `notes/05_reproduction_log.md` says which copy reproduces what.
