# Derivation log — Kong et al. 2026 (P004)

Stage 2. No data of the authors are held (requested on 2026-12-17). Everything here is rebuilt
from the paper by code and is our reconstruction, not the authors' data.

| file | written by | from | content |
|---|---|---|---|
| `fig3_roc_steps.csv` | `tools/digitise_roc.py` | `data/raw/figures/fig3_roc_p9.png`, `data/raw/table4_roc.csv` | 216 rows, one per curve and control: `control_rank` (1 = highest value), `patients_above` (patients ranked above that control), `seen_in_own_colour` |
| `fig3_roc_sequences.csv` | `tools/digitise_roc.py` | the same | 546 rows, one per curve and participant: `rank_from_highest` (1–91), `group` (SAD, HC) |
| `fig3_roc_report.json` | `tools/digitise_roc.py` | the same | calibration, inked edges, number of candidate paths after each constraint, number of solutions |
| `region_values_reconstructed.csv` | `R/01_prepare_data.R` | `fig3_roc_sequences.csv`, `data/raw/table8_motion.csv` | 546 rows: the sequences with two assumed values per participant, `value_mixture` and `value_normal_score` |

Run, in this order, from the nix shell (Python 3.12 with Pillow 11.2 and NumPy 2.2; R 4.4.3):

```
python3 tools/digitise_roc.py BMCPsychiatry_brain_function_adolescent_social_anxiety_Kong_2026/data/raw/figures/fig3_roc_p9.json
Rscript BMCPsychiatry_brain_function_adolescent_social_anxiety_Kong_2026/R/01_prepare_data.R
Rscript BMCPsychiatry_brain_function_adolescent_social_anxiety_Kong_2026/R/04_reproduce_authors.R
```

Nothing is edited by hand and nothing is random: a second run gives the same files.

## 1. The order of the participants, from Fig. 3 (exact)

An empirical ROC curve of 55 patients and 36 controls is a staircase on a lattice of 36 steps to
the right and 55 steps up. Read from the origin it lists the participants from the highest
regional value to the lowest, with their group only. The script recovers the six staircases.

Calibration: gridlines found at columns 272.5, 441.5, 611.0, 780.0 and rows 206.0, 375.5,
544.5, 714.0 (values 0.2 to 0.8); largest residual of the straight-line fit 0.15 px. One step is
23.5 px to the right and 15.4 px up. Of the 4,051 lattice edges 436 carry colour (169 horizontal,
267 vertical); 7 have an intermediate share of coloured pixels, the rest are clearly inked or
clearly empty.

The six curves cross and run over one another, and where they overlap the colours mix, so a
curve cannot be followed by its colour alone. Each curve is found as the path on inked edges
that meets Table 4. Number of candidate paths after each constraint:

| curve | on ink, AUC of Table 4 | and the printed sensitivity and specificity as the Youden optimum | and the printed 95% interval | and its own colour where seen | steps seen in own colour |
|---|---|---|---|---|---|
| Cerebellum_6_R (ALFF) | 1 | 1 | 1 | 1 | 36 of 36 |
| Occipital_Sup_L (ALFF) | 233 | 33 | 6 | 1 | 27 |
| Occipital_Mid_L (ALFF) | 22,022 | 4,904 | 741 | rule not used | 11 |
| Parietal_Sup_R (ALFF) | 23 | 23 | 5 | 1 | 29 |
| Occipital_Mid_L (ReHo) | 16,460 | 9,045 | 425 | 1 | 25 |
| Occipital_Mid_R (ReHo) | 164 | 164 | 12 | 1 | 28 |

Last constraint: every inked edge belongs to at least one curve. One set of six paths, and only
one, leaves no inked edge unexplained; it fixes the green curve (ALFF, Occipital_Mid_L) among
its 741 candidates. The script stops without writing if the number of solutions is not 1.

- The interval of Table 4 is AUC ± 1.96 SE with the nonparametric standard error of Hanley and
  McNeil (1982), computed from the curve. The formula was identified on the cerebellum curve,
  which is alone on the figure and fixed by the ink and the AUC: it gives 0.228 to 0.455, as
  printed. For the other five curves the interval is a constraint.
- Own-colour rule: at the middle of each step, the level at which at least 15 pixels have the hue
  of the curve. It is not used for the green curve, because yellow drawn over teal reads as
  green along the top of the figure: with the rule, none of the 741 green candidates is left.
- Checked by eye by Claude on an overlay of the rebuilt curves on the raster
  (`--overlay`, written to the scratchpad; the paper's licence, CC BY-NC-ND, allows no
  adaptations, so the overlay is not kept in the repository).

What the sequences are not: values (only the order), and a link between regions (the participant
ranked first on one region cannot be found on another). Two participants of different groups with
the same value would draw a diagonal segment; none is needed. Ties within a group leave no trace.

## 2. Values for the order (assumed)

Two spacings, so that every result of stage 2 is shown under both:

- `value_mixture`: the participant ranked r from the top gets the quantile (91 − r + 0.5) / 91
  of a mixture of two normal distributions, 55 parts with the mean and SD of the patients and 36
  parts with those of the controls, taken from Table 8. Table 8 describes 88 of the 91
  participants (mean FD above 0.1 mm excluded); no table gives the means of all 91.
- `value_normal_score`: the standard normal quantile of the same probability. It uses the order
  and nothing else.

An independent check of the mixture spacing: the cut-offs of Table 4 were not used, and the
rebuilt values on the two sides of each cut enclose a point within 0.10 group SD of the printed
cut-off (`output/tables/reproduction_B_cutoffs.csv`).

Use: the leave-one-out analyses of one region at a time (`notes/05_reproduction_log.md`). Not
fit for any analysis of two or more regions together, of age, sex, head motion or the scales.
