# Reproduction log — stage 2 (Kong et al. 2026, P004)

**Status of the numbers.** Drafted by Claude on 2026-12-18 from a scratch run of the three
scripts (R 4.4.3, Python 3.12, nix shell). Alberto ran the three scripts the same day in the
nix shell: the four files in `data/derived/` and the eight `output/tables/reproduction_*.csv`
are identical, byte for byte (sha256), to those of the scratch run, so no number below changed.

**Verdict.** What can be run again agrees with the paper. Fig. 3 and Table 4 describe the same
data to the third decimal. The single-region part of the cross-validation (Table 5, first row
of Table 6, the fold counts of "Stability") is reproduced from the order of the participants
alone. The models that combine regions or use age, and everything voxel-wise, cannot be run
without the individual data.

## What was run

| script | does | writes |
|---|---|---|
| `tools/digitise_roc.py` of the repository (settings: `data/raw/figures/fig3_roc_p9.json`; in this folder until 2026-12-19, outputs identical byte for byte) | the six ROC staircases of Fig. 3, as paths on the 36 × 55 lattice constrained by Table 4 | `data/derived/fig3_roc_*.csv`, `fig3_roc_report.json` |
| `R/01_prepare_data.R` | values for the 91 ranks of each region under two assumed spacings | `data/derived/region_values_reconstructed.csv` |
| `R/04_reproduce_authors.R` | blocks A to E below | `output/tables/reproduction_*.csv` |

How the data were rebuilt, and their limits: `data/derived/DERIVATION_LOG.md`. In short: for
each region the order of the 91 participants with their group is exact; the values are assumed;
a participant cannot be followed from one region to another.

## The authors' analyses, one by one

| analysis | where | what it needs | status |
|---|---|---|---|
| Sex, age, head motion by group | Table 1 | group summaries | recomputed at stage 1 (block A): consistent |
| Voxel-wise ANCOVA of ALFF and ReHo, GRF correction | Table 2, Figs 1–2 | individual maps, covariates | cannot be run |
| Partial correlations with the scales | Table 3 | individual values and scores | P from r recomputed at stage 1 (block B); the coefficients cannot be run |
| ROC curve of each region | Table 4, Fig. 3 | order of the participants by group | **rebuilt here (A)** |
| AUC against 0.5 | Table 5, AUC-p | AUC, group sizes | recomputed at stage 1 (block C) and here (A) |
| Leave-one-out AUC of each region | Table 5 | values of one region | **run here on assumed values (C)** |
| Age alone, age plus one region | Table 5 | age of each participant | cannot be run |
| Logistic model of the six regions, fixed set | Methods (no result printed) | the six values of each participant | cannot be run |
| Nested: best single region | Table 6, row 1 | values of one region | **run here on assumed values (D)** |
| Nested: top-2, top-3, six regions, six regions plus age | Table 6, rows 2–5 | the six values and age of each participant | cannot be run |
| DeLong intervals, bootstrap and DeLong tests of AUC differences, repeated 10-fold | Table 6 note, Results | held-out predictions of the multi-region models | cannot be run |
| Regions selected in each fold | Results, "Stability" | values of one region at a time | **run here on assumed values (E)** |
| Group differences at 16–18 years and without high motion | Tables 7, 8 | group summaries | t and P recomputed at stage 1 (block E): consistent; who is in each subsample cannot be checked |
| Age with regional values, group by age, age-adjusted differences | Results | individual values and age | cannot be run (one P recomputed from its r at stage 1) |

## What reproduces

| item | printed | recomputed | verdict |
|---|---|---|---|
| A. Table 4: AUC of the six regions | 0.342, 0.733, 0.807, 0.673, 0.813, 0.854 | the same from the six staircases | reproduced (used to find the curves) |
| A. Table 4: 95% intervals | six intervals | the same to three decimals, nonparametric SE of Hanley and McNeil | reproduced (cerebellum: a prediction; the other five: used to find the curves) |
| A. Table 4: sensitivity and specificity at the cut-off | six pairs | the same; each is the only corner with the largest Youden index | reproduced (used to find the curves) |
| A. Table 4 P; Table 5 AUC-p | six and six | 6 of 6 as the Mann-Whitney test; 6 of 6 with the Hanley-McNeil SE from the AUC | reproduced |
| B. Table 4 cut-offs | −0.701, 0.451, −0.660, 1.710, −0.388, −0.240 | −0.699, 0.447, −0.650, 1.770, −0.368, −0.233 (mixture spacing) | within 0.10 group SD; a check of the assumed values, which did not use the cut-offs |
| C. Table 5: leave-one-out AUC | 0.625, 0.711, 0.789, 0.636, 0.793, 0.843 | 0.627, 0.713, 0.794, 0.647, 0.801, 0.843 (mixture spacing, penalised fit) | approximately reproduced: differences from 0.000 to 0.011; at most 0.012 over the four variants |
| D. Table 6: best single region | AUC 0.843; 76.4%, 83.3%, 79.1% | AUC 0.843 (0.842 to 0.844 over the variants); 76.4%, 83.3%, 79.1% in all four variants | reproduced (42 of 55, 30 of 36, 72 of 91) |
| E. Regions selected in 91 of 91 folds at P < 0.05, 0.01, 0.001 | 6, 5, 4 | 6, 5, 4 under both spacings | reproduced |
| E. Region with the smallest in-fold P | right middle occipital ReHo in all folds | its smallest in-fold \|t\| (6.60) exceeds the largest in-fold \|t\| of every other region (6.29) | reproduced |

Regions in the order of Table 4: Cerebellum_6_R, Occipital_Sup_L, Occipital_Mid_L,
Parietal_Sup_R (ALFF); Occipital_Mid_L, Occipital_Mid_R (ReHo).

The four variants of C and D: two spacings of the values (`value_mixture`,
`value_normal_score`) by two fits (maximum likelihood; ridge penalty of scikit-learn's default,
C = 1, on the predictor standardised in the training fold). The results do not tell the two
fits apart.

## What the reproduction shows

1. **Fig. 3 and Table 4 are one set of data.** One set of six staircases on the ink of the
   figure meets 6 AUCs, 6 intervals and 6 operating points to the printed decimals. Nothing in
   the ROC analysis is inconsistent with the reported data.
2. **Three standard errors for one AUC.** The interval of Table 4 uses the nonparametric SE from
   the curve, the P of Table 4 the Mann-Whitney null SE, the AUC-p of Table 5 the Hanley-McNeil
   SE from the AUC alone. Stage 1 had the last two (C7); the first is identified here.
3. **The fold counts follow from the full-sample tests (C1).** Leaving one participant out moves
   each region's t little: the in-fold \|t\| spans 11% to 21% of its value on the 91. Largest
   in-fold P: cerebellum 0.025, parietal 0.0047, the four occipital clusters below 0.00011.
   Hence 6, 5 and 4 regions in every fold at the three thresholds, and the same top region in
   every fold. These numbers come out of the order of the participants on clusters defined on
   all 91; the procedure returns them whether or not the selection of the clusters inflated the
   estimates. The tag of C1 (`confirmed`, from the paper's text) is unchanged; block E is the
   numerical illustration that C1 asked for under "How to check further".
4. **The best "nested" model is one region's leave-one-out curve.** Row 1 of Table 6 equals the
   leave-one-out result of the right middle occipital ReHo taken alone (Table 5, 0.843), as the
   paper's own two tables show and block D confirms with the operating point.

## Not settled, and unsure

- The values are assumed. C, D and E were run under two spacings and agree; the parietal ALFF
  has the largest difference in C (0.647 against 0.636), and it is the measure whose printed
  mean and SD (1.88, 1.10 in patients) suggest a skewed distribution that neither spacing has.
- Unsure: that scikit-learn 1.9.1 still applies the ridge penalty by default (true of the
  versions Claude knows; not checked for 1.9.1). The paper does not say whether the logistic
  model was penalised. Nothing here depends on it.
- The "top region in all folds" check compares the weakest fold of one region with the strongest
  fold of the others, because folds cannot be matched across regions; the margin (6.60 against
  6.29) is on assumed values.
- Whether the rebuilt order agrees with the authors' file can be settled only by the data.

## For stage 3

What the paper allows: the unadjusted standardised differences with intervals from Tables 7
and 8 (stage 1, block E), and the single-region discrimination above. The contrast the review
cares about (group difference at ages where both groups have data, C2) needs the cluster values
with age, sex and mean FD of the 91 participants, which were requested on 2026-12-17.
