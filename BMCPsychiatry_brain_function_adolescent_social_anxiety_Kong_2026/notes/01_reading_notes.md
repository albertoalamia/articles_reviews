# Reading notes — Kong et al. 2026 (P004)

Section by section. References are line numbers of `paper/Kong_2026_fulltext.txt` (ll.) and PDF
pages (p.). Quotations are exact, typographical slips included. Notes by Claude Code,
2026-12-12, for Alberto's review; a remark of ours is marked "Note:".

## Abstract (ll. 14–67, pp. 1–2)

- Aim: "to investigate regional brain functional abnormalities in adolescents with SAD using
  ALFF and ReHo analyses of rs-fMRI data".
- Sample: 55 patients, 36 controls "recruited from the community". The age difference between
  the groups is not in the Abstract.
- Results: one cluster with lower ALFF in patients (right cerebellar lobule VI), three with
  higher ALFF (left superior occipital, left middle occipital, right superior parietal), two
  with higher ReHo (bilateral middle occipital). AUCs 0.854, 0.813, 0.807, 0.733, 0.673; the
  cerebellum 0.342, "indicating discrimination in the inverse direction rather than an absence
  of discriminative information".
- Nested cross-validation: "discriminative performance was similar (AUC = 0.839), and the same
  six regions were selected in all 91 folds, indicating that region identification was highly
  reproducible; when age was added to the model, the AUC increased to 0.947."
- "No significant correlations were observed between any of the functional brain metrics and
  scores on the SASC, SCARED, or SADS (all P > 0.05)."
- Conclusions: "These findings suggest increased amplitude and local synchrony of spontaneous
  low-frequency BOLD fluctuations in occipital and parietal regions in adolescents with SAD.
  Although several regional measures showed moderate-to-good discriminative performance, no
  single region and no combination of regions was sufficient for individual-level
  classification." The findings "should be interpreted as hypothesis-generating".
- Note: the Abstract prints P = 0.006 for the parietal AUC (Table 4), the Results text 0.002
  (Table 5).

## Introduction (hypotheses as stated) (ll. 74–131, pp. 2–3)

- Rationale: adult studies report altered ALFF in visual regions (Qiu et al., ref. 10) and
  meta-analyses "altered activation and functional connectivity in occipital, parietal, and
  fronto-parietal regions" (refs 12, 13); adolescents little studied.
- ALFF chosen over fALFF to allow "direct comparison with the existing adult SAD literature".
- Aims (ll. 120–124): (1) regional abnormalities with ALFF and ReHo; (2) associations with
  symptom severity (SASC, SCARED, SADS); (3) discriminative value.
- Hypotheses (ll. 125–129): "(1) compared with healthy controls, adolescents with SAD would
  show altered ALFF and ReHo in brain regions implicated in visual-spatial attention and social
  cue processing, particularly in occipital and parietal regions; (2) these regional measures
  would be associated with the severity of social anxiety symptoms; and (3) these measures
  would show discriminative value in differentiating adolescents with SAD from healthy
  controls."
- "Beyond these hypothesis-driven expectations, the whole-brain analyses were exploratory in
  nature. The ROC analyses were conducted to characterize in-sample discrimination and were not
  intended to establish diagnostic accuracy." (ll. 129–131)
- Note: no registration is mentioned anywhere. Hypothesis 1 names no direction ("altered") and
  the two lobes where five of the six clusters were found.

## Methods (ll. 134–340, pp. 3–7)

### Subjects and setting (ll. 136–168)

- Patients: outpatients of the Department of Psychiatry and Mental Health, First Hospital of
  Shanxi Medical University, "between July 2023 and April 2026". Inclusion: 12–18 years, DSM-5
  SAD, at least primary education, right-handed. Exclusion: "Current or prior diagnosis of any
  mental disorder other than SAD", severe physical illness, MRI contraindication "or any other
  condition deemed by the investigators to interfere with study participation".
- Diagnosis "established independently by two trained psychiatrists" with the SCID-5-RV, with
  information from a parent or guardian. Agreement between the two is not reported.
- "All the patients were medication-naive at the time of the MRI scan."
- Controls: "recruited via posters and flyers displayed in public venues (e.g., schools,
  community centers) in Taiyuan"; 12–18 years, no current or prior psychiatric diagnosis, same
  interview by "the same trained psychiatrists". Recruitment period of the controls: not stated.
- No matching on age or sex is described. No sample size calculation.
- Ethics: First Hospital of Shanxi Medical University, approval KYLL-2023276; consent of
  participants and parents.
- Note: how many were approached, assessed and scanned before the 115 with usable scans (71
  patients, 44 controls: 55 + 16 and 36 + 8) is not given. There is no flow diagram.

### Design and procedure

- Cross-sectional, two groups, one scanner, one session. Eyes closed (l. 221); no check of
  wakefulness is described.

### Measures (ll. 170–263)

- SASC: 10 items, 0–2, total 0–20, cut-off 8 (ll. 179–186). SCARED-41: 41 items, 0–2, total
  0–82, cut-off 23 (ll. 190–197). SADS: 28 items, described as rated "on a 5-point scale",
  total 0–112, "No empirically validated clinical cutoff score has been established" (ll.
  201–213).
- Reliability and validity are quoted from other samples (alpha 0.81, 0.89, 0.94); none is
  computed in this sample.
- "The severity of social anxiety symptoms in all participants was assessed" (l. 173). Note: no
  mean, SD or range of any scale is reported, for patients or controls. Table 1 has sex, age and
  head movement only.
- Note (to verify on the sources, Alberto): the alpha of 0.94 is attributed to Watson and
  Friend (1969). As far as Claude knows, their scale has 28 true/false items (total 0–28), not
  five response levels. If so, the description, the range 0–112 and the reliability figure do
  not belong to the same instrument.
- MRI: "Siemens Magnetom Trio Tim 3.0 T"; EPI with TR 2000 ms, TE 30 ms, 64 × 64, "slice
  thickness = 3 mm, and slice spacing = 3.99 mm"; 212 volumes, "7 min 4 s". Number of slices not
  given. T1: "acquisition matrix = 240 mm * 256 mm" (a matrix in mm).
- Preprocessing (DPABI 7.0): first 10 volumes discarded; slice timing; realignment; "Participants
  with maximum translation > 2.5 mm or maximum rotation > 2.5°were excluded from further
  analyses (16 patients and 8 healthy controls, leaving 55 patients and 36 healthy controls for
  analysis)"; DARTEL normalisation, 3 mm voxels; detrending; Friston-24, white-matter and CSF
  signals regressed; "No volume censoring (scrubbing) was performed."
- ALFF: 6 mm smoothing, FFT, "mean square root of the power spectrum within the 0.01–0.08 Hz
  frequency band"; then "each voxel's ALFF value was converted to a z-score within each
  participant by subtracting the whole-brain mean ALFF and dividing by the whole-brain standard
  deviation".
- ReHo: band-pass 0.01–0.08 Hz, Kendall's coefficient over 27 voxels on unsmoothed images, then
  6 mm smoothing and the same within-participant z-score.
- Note: both outcomes are therefore relative measures: where a voxel stands within that
  participant's own brain, in units of that participant's whole-brain SD. The mask that defines
  "whole-brain" (grey matter only, or all brain voxels) is not described. How mean FD is
  computed (Jenkinson or Power) is not stated.

### Statistical analysis (verbatim where possible) (ll. 265–340)

- Software: "SPSS version 25.0 and DPABI version 7.0"; "Python 3.12 using scikit-learn version
  1.9.1 [28] and SciPy version 1.18.1 [29]" for the nested cross-validation. No code is shared.
- Table 1 tests: chi-square (sex), Mann-Whitney (mean FD), t test (age, from the table note).
- Primary analysis: "Voxel-level between-group differences in ALFF and ReHo were assessed using
  analysis of covariance (ANCOVA), with age, sex, and mean FD included as covariates." "Multiple
  comparison correction was performed using the Gaussian random field (GRF) method (voxel-level
  P < 0.001, cluster-level P < 0.05)." One- or two-tailed, the smoothness estimate and the
  minimum cluster size are not given. No correction across the two measures.
- "Effect sizes were interpreted according to Cohen's conventions for the t-tests (d < 0.3 =
  small, d = 0.3–0.5 = moderate, d > 0.5 = large)". Note: Cohen's benchmarks are 0.2, 0.5, 0.8.
- Cluster values: "Mean ALFF and ReHo values were extracted from the regions showing
  significant between-group differences."
- Correlations: "Within the SAD group (n = 55), partial correlation analyses controlling for age
  and sex were performed"; "false discovery rate (FDR) correction was applied across the 18
  correlation tests". Scale totals only.
- ROC: "The regions inclued in these analyses were the clusters identified by the whole-brain
  voxel-wise comparison described above. These ROC analyses were descriptive and performed post
  hoc; they were not used for region selection." "A multivariable logistic model combining all
  six regional measures was then fitted". Bonferroni 0.05/6.
- "Because the regions were selected on the basis of significant between-group differences in
  the same sample, these analyses were exploratory, and the reported indices reflect in-sample
  discrimination rather than validated diagnostic accuracy." (ll. 289–291)
- Nested cross-validation (ll. 294–308): "To obtain an estimate of discriminative performance
  that was not optimistically biased by the sample-specific selection of regions, a nested
  cross-validation was performed. In this procedure, region-level selection, normalization,
  model fitting, and cut-off selection were repeated within the training data of each fold. For
  each held-out participant, the following steps used only the remaining participants: (1) a
  two-sample t test comparing SAD and HC was performed for each of the six candidate regions;
  (2) regions reaching P < 0.05 in the training subset were retainedselected; (3) the
  selectedretained regional values were standardized using the mean and standard deviation of
  the training set; (4) a logistic regression model was fitted on the training set; and (5) the
  model was applied to the held-out participant to obtain a predicted probability. The held-out
  participant therefore contributed to neither the region-level selection, the normalization,
  nor the model fitting."
- Note: the "six candidate regions" are the six clusters of the voxel-wise comparison on all 91
  participants. The step that is repeated in each fold is a t test on the six cluster means; the
  step that chose the voxels (whole-brain ANCOVA, GRF) is not repeated. Each held-out
  participant has already contributed to the definition of the six clusters and to the values
  extracted from them.
- Leave-one-out (91 folds) and repeated stratified 10-fold (200 repetitions); age "added as an
  additional predictor within the same nested procedure"; AUC differences by "paired bootstrap
  (10,000 resamples) on the held-out predictions, with paired DeLong tests [31] as a secondary
  check".
- Note: "retainedselected" and "selectedretained" (l. 299) read as two wordings of a revision
  left side by side; also "SADS No correlation analyses" (l. 279, a parenthesis not closed),
  "inclued" (l. 285).

## Results (ll. 343–626, pp. 7–12)

### Table-by-table

- **Table 1** (p. 7). Female 40 (72.7%) vs 29 (80.6%), P = 0.394. Age 14.890 (1.802) vs 16.970
  (1.028), t = −6.286, d = 1.330. Mean head movement, median 0.060 (0.050–0.080) in both groups,
  U = 847, P = 0.238. Text: "adolescents with SAD were significantly younger than those in the
  HC group (P < 0.001)" (l. 349). Note: a difference of 2.08 years, 1.3 pooled SDs.
- **Table 2** (p. 7). Six clusters, 30 to 113 voxels, peak t from −4.18 to 6.76. The peaks of
  ALFF Occipital_Mid_L (−27, −66, 21) and ReHo Occipital_Mid_L (−27, −66, 24) are one voxel
  apart; ReHo Occipital_Mid_R (30, −66, 24) is the mirror position. Only peak t values: no
  adjusted group means, no adjusted differences, no intervals for the full sample.
- **Table 3** (p. 8). 18 partial correlations within the patients, |r| from 0.012 to 0.218,
  smallest P 0.117. Hypothesis 2 is not supported.
- **Table 4** (p. 8). AUC, interval, Mann-Whitney P, cut-off, sensitivity, specificity for each
  cluster. Cerebellum: AUC 0.342, P = 0.011, sensitivity 10.9%, specificity 91.7%.
- **Table 5** (p. 10). In-sample AUC with "AUC-p" (Hanley and McNeil), leave-one-out AUC of each
  region alone (0.625 to 0.843), of age alone (0.789), of age plus the region (0.848 to 0.908).
  Note of the table: "The LOOCV columns are based on the fixed feature set and are not nested."
  And: "For Cerebellum_6_R (ALFF), the Mann-Whitney p value is 0.011 and the AUC-p value is
  0.008; the latter remains below the corrected threshold." Text: "After Bonferroni correction
  (α = 0.05/6 = 0.00833), all six univariate AUCs remained significant" (ll. 401–402).
- **Table 6** (p. 11). Nested leave-one-out: best single region 0.843 (76.4%, 83.3%, 79.1%);
  top two 0.824; top three 0.836; six regions 0.839 (70.9%, 77.8%, 73.6%); six regions plus age
  0.947 (90.9%, 80.6%, 86.8%). Intervals 0.756–0.922 and 0.906–0.988.
- Text (ll. 546–548): "Age alone yielded a cross-validated AUC of 0.789, and adding the regional
  measures provided incremental information beyond age (six regions plus age minus age alone:
  ΔAUC = + 0.158, 95% CI + 0.07 to + 0.25, P < 0.0001)."
- Stability (ll. 551–556): "Because the regions were re-identified within every training fold,
  their reproducibility could be quantified directly. At the threshold used in the original
  analyses (P < 0.05), all six regions were selected in every one of the 91 folds". Note: the
  threshold of the original analysis was voxel-level P < 0.001 with a cluster-level correction
  over the whole brain, not P < 0.05 on a cluster mean.
- **Table 7** (p. 11). Subsample "restricted to participants aged 16–18 years (SAD n = 17; HC
  n = 32), in which the groups no longer differed in age (16.77 ± 0.90 vs. 17.13 ± 0.71 years;
  t = -1.54, P = 0.130)". Unadjusted means and SDs of the six clusters, t tests; all six in the
  original direction, P from < 0.001 to 0.029. Note: 38 of the 55 patients and 4 of the 36
  controls are outside this subsample. "Because the age distributions of the two groups showed
  only partial overlap, conventional age matching or stratification would have substantially
  reduced the available sample size and statistical power." (ll. 557–559)
- Age and the regions (ll. 608–615): "Age was not significantly correlated with any regional
  measures in the HC group (all P > 0.05). Within the SAD group, age was significantly
  correlated only with ALFF in the right superior parietal gyrus (r = 0.395, P = 0.003)"; "No
  significant group * age interaction was observed for any regional measure (all P > 0.05).
  Moreover, all regional group differences remained significant after adiusting for age as a
  covariate (all P < 0.01)." No estimate is printed for any of these. "Residual confounding by
  age or developmental stage cannot be fully excluded."
- **Table 8** (p. 12). After excluding mean FD > 0.1 mm (2 patients, 1 control): 53 vs 35,
  unadjusted means and SDs, t from 2.756 to 6.109 in absolute value. "These findings suggest
  that the observed regional differences were unlikely to be driven by residual differences in
  head motion."
- Note: Tables 7 and 8 are the only places where the cluster values are printed by group; the
  means and SDs of the 91 are nowhere.

### Figure-by-figure

- **Fig. 1** (p. 9; `data/raw/figures/fig1_alff_clusters_p9.png`). Four panels, one per ALFF
  cluster, three orthogonal slices each, colour bar about −4.2 to 5.6. No coordinates on the
  slices. Note (Claude's reading of the picture, for Alberto to judge): in panel C the cluster
  labelled Occipital_Mid_L lies beside the posterior horn of the lateral ventricle, on what the
  template shows as white matter.
- **Fig. 2** (p. 10; `fig2_reho_clusters_p10.png`). Two panels showing the same two bilateral
  clusters, colour bar 3.5 to about 6.8. Note (same caveat): both clusters sit deep to the
  cortex, lateral to the ventricles, on white matter of the template, in mirror positions.
- **Fig. 3** (p. 9; `fig3_roc_p9.png`). Six empirical ROC curves, SPSS chart. The cerebellum
  curve runs below the diagonal throughout.

## Discussion (claims, in order) (ll. 629–746, pp. 12–15)

1. "This study identified regionally specific functional abnormalities across multiple brain
   areas in adolescents with SAD, implicating altered function within the visual processing
   system and the dorsal attention network." (ll. 641–642)
2. The occipital findings "may be associated with altered processing of socially relevant visual
   information in adolescents with SAD and could potentially reflect heightened sensitivity or
   attention to social cues. However, this interpretation remains hypothesis-generating"
   (ll. 652–655).
3. Parietal: "may be related to the exaggerated allocation of spatial attention to potential
   threatening social cues"; "this interpretation remains speculative" (ll. 661–664).
4. The cerebellar cluster is reported but not discussed.
5. ROC: "they describe group-level separation within the present sample and do not constitute a
   classification or diagnostic procedure"; "no single region, and no combination of regions,
   was sufficient for individual-level classification" (ll. 673–677).
6. "The nested estimate (AUC = 0.839) was numerically identical to the fixed-feature estimate,
   because the same regions were selected in every fold, indicating that selection-related did
   not materially inflate the discriminative estimate in the present dataset." (ll. 680–682)
   Note: no fixed-feature estimate of the six-region model is printed anywhere in the paper.
7. Age: the gain from adding age "does not by itself indicate that the regional measures are
   proxies for age, because the regional measures provided a significant incremental gain
   beyond age"; "age alone yielded a substantial AUC (0.789) and is far easier to obtain than
   neuroimaging measures" (ll. 684–693).
8. No correlation with symptoms: "the study may have had limited statistical power to detect
   modest brain-symptom associations" (ll. 697–701).
9. Limitations (ll. 705–722): small sample; pubertal stage not assessed; the age-overlap
   analysis "cannot be regarded as an independent or definitive test of the contribution of
   age"; single centre; ROC exploratory; "Region selection, normalization, model fitting and
   cut-off selection were nested within each training folds, and the resulting estimates were
   numerically identical to the fixed-feature estimate"; fALFF not examined.
10. Conclusions (ll. 727–746): "Nested cross-validation confirmed that the discriminative
    estimates were not materially inflated by the sample-specific selection of regions, and that
    region identification was highly reproducible across folds"; "these findings indicate
    altered amplitude and local synchrony of spontaneous low-frequency BOLD fluctuations within
    occipital and parietal regions of the visual-spatial attention circuitry in adolescents with
    SAD"; "these measures should not yet be considered diagnostic biomarkers".

## Declarations (data, code, ethics, funding, guideline compliance) (ll. 779–822, p. 16)

- Data: "The raw fMRI and clinical data supporting the findings of this study are available from
  the corresponding author upon reasonable request. These data are not publicly available due to
  privacy and ethical restrictions." Code: not mentioned.
- Ethics: approval KYLL-2023276; consent and assent.
- Funding: National Natural Science Foundation of China (82371551, 82001802) and six provincial
  or institutional grants. Competing interests: none declared.
- Reporting guideline: none claimed (no STROBE statement). "Clinical trial number Not
  applicable." Peer-review reports: none on the publisher's page on 2026-12-13, where the
  article is still the Article in Press of 30 October 2026 and no additional file is listed
  (looked at by Alberto; the page cannot be fetched from the session).
- One corresponding author (ll. 941–942).
