# Methods inventory — protocol v0.4

Kong et al. 2026 (P004). Filled by Claude Code on 2026-12-12 for Alberto's review. Line numbers
(ll.) refer to `paper/Kong_2026_fulltext.txt`. Recomputed numbers are those of
`R/02_consistency_checks.R` (`output/tables/consistency_summary.csv`, blocks A–I). An item that
raises a concern points to its entry in `notes/03_concerns.md` (C1–C15).

## A. Selection and provenance
- A1 Track / source: `systematic`, batch B03 (selection v0.3), BMC Psychiatry, October 2026,
  rank 2 of 118.
- A2 Version, DOI, dates: Article in Press (typeset accepted manuscript), 10.1186/s12888-026-08817-0;
  received 21 July 2026, accepted 23 October 2026, online 30 October 2026. Still the version on
  the publisher's page on 2026-12-13 (looked at by Alberto in a browser): no version of record
  yet, so the Article in Press is the version reviewed.
- A3 Peer-review status: peer reviewed. No peer-review reports on the publisher's page on
  2026-12-13 (Alberto).
- A4 Data and code availability: data "available from the corresponding author upon reasonable
  request"; no code; no supplement (none on the publisher's page on 2026-12-13 either, as far
  as Alberto could see). As found: nothing public. → C12

## B. Design
- B1 Question / pre-registration: three aims and three hypotheses stated (ll. 120–129). No
  registration. Hypothesis 1 has no direction and names the two lobes where five of the six
  clusters lie; the whole-brain analysis is called exploratory. → C9
- B2 Design type: cross-sectional comparison of two groups (case-control sampling), one centre.
- B3 Unit of analysis vs sampling unit: the participant in both; one scan each. No clustering
  issue. The six cluster means are not six independent outcomes (two pairs share a location).
- B4 Control condition: community volunteers recruited by posters, against clinic outpatients.
  Not matched on age: 16.97 against 14.89 years. The comparison the conclusion needs is patients
  against adolescents of the same age and pubertal stage. → C2
- B5 Confounding (observational reading): common causes of group membership and of regional
  ALFF or ReHo. Measured and adjusted: age (linear term), sex, mean FD. Measured, not used:
  scale scores in the controls. Not measured: pubertal stage (acknowledged), wakefulness in an
  eyes-closed scan, time of day, schooling, recruitment period of the controls. Age is the main
  one: 38 of 55 patients and 4 of 36 controls are outside the 16–18 range, so below 16 the
  adjustment rests on four controls and on linearity. → C2
- B6 Order / carryover / washout: n/a (one session).
- B7 Sample size justification: none. → C10
- B8 Blinding: diagnosis precedes the scan; preprocessing is automated; whether the analyst knew
  the groups is immaterial for a voxel-wise group contrast. Not a concern here.
- B9 Manipulation check: n/a. The corresponding item, evidence that the groups differ in social
  anxiety as measured by the three scales, is missing: no scale score is reported. → C5
- B10 Time origin and exposure timing: n/a (cross-sectional).
- B11 Selection into the analysed sample: 115 scanned (71 patients, 44 controls); 24 excluded for
  head motion (22.5% and 18.2%), 91 analysed. Numbers approached and assessed before the scan:
  not given. Patients with any other current or past diagnosis excluded. Controls from a
  different source than the patients. Recruitment period stated for patients only. → C6
- B12 Follow-up and attrition: n/a.
- B13 Temporal order: not established and not claimed; the authors call the findings
  cross-sectional and hypothesis-generating.

## C. Measurement
- C1 Operationalisation: ALFF and ReHo as "spontaneous brain activity"; both entered as z-scores
  within participant, so the outcome is the standing of a region relative to the rest of the same
  brain. The authors read it as "increased amplitude". → C8. Cluster labels come from an atlas
  (AAL names); in Figs 1C and 2 the middle occipital clusters appear on white matter of the
  template. → C11
- C2 Reliability: internal consistency quoted from other studies; none from this sample. Agreement
  between the two diagnosing psychiatrists not reported. Test-retest reliability of ALFF and ReHo
  not discussed. → C13
- C3 Validity: Chinese norms cited for SASC and SCARED; SADS described with a response format
  that may not be that of the cited source (to verify). → C13
- C4 Scale type: scale totals used in partial correlations (Pearson, by the look of the P
  values); acceptable. AUCs are rank-based.
- C5 Derived scores: within-participant z-scores of ALFF and ReHo (above); cluster means of
  those z-scores. → C8
- C6 Missing data: not mentioned for scales or covariates. All analyses are printed with the full
  n (55, 36, 91), which implies no missing value, never stated.
- C7 Measurement conditions / covariates: scanner and sequence reported (number of slices
  missing; "slice spacing = 3.99 mm" with 3 mm slices and a matrix given in mm are probably
  slips); eyes closed; head-motion threshold 2.5 mm or 2.5°, no scrubbing, FD definition not
  given; mean FD as covariate. Median FD 0.06 mm in both groups. Smoothness and mask for the GRF
  correction not reported. → C6 (motion), C4 (reporting)

## D. Model adequacy
- D1 Model vs design: voxel-wise linear model, group plus age, sex, mean FD; appropriate in form
  for one observation per participant. The secondary analyses on cluster means (ROC, Tables 7
  and 8, cross-validation) drop the covariates: Tables 7 and 8 reproduce as unadjusted Student t
  tests (block E), although the text says mean FD "was included as a covariate in all
  group-level analyses" (ll. 618–619).
- D2 Distributional family: normal errors for z-scored ALFF and ReHo; not checked, plausible.
  Logistic regression for group membership.
- D3 Assumption checks: Shapiro-Wilk on mean FD by group (raw data, for a two-group comparison:
  the right object there), used to choose the Mann-Whitney test: a choice by pretest, on a
  scale other than the one on which FD enters the model (C15, revised 2026-12-18). None
  reported for the voxel-wise model (equal slopes, linearity in age, overlap of the covariate,
  residuals; → C2 since 2026-12-18). Age compared by Student t with SDs of 1.80 and 1.03
  (Welch t = −7.00 against −6.28: immaterial). Tests on descriptives read as evidence of
  comparability. → C15
- D4 Interactions: group by age "not significant" for every cluster mean, "all P > 0.05", no
  estimates; tested on the selected clusters, with four controls under 16. Linearity of age not
  examined. → C2, C4
- D5 Covariates: age, sex, mean FD, not registered; reasonable choices. Pubertal stage absent.
  Global ALFF or ReHo level not examined (relevant for C8).
- D6 Multiplicity: 76 tests besides the two maps (block H): 24 under a correction (FDR over 18
  correlations, Bonferroni over 6 AUCs), 52 at 0.05; 40 compare the groups on clusters selected
  for that difference. Two maps without correction across them; one- or two-tailed not stated.
  Two P values per AUC, the smaller one used for the Bonferroni claim. → C7
- D7 Model selection / reporting: an in-sample six-region logistic model is announced in the
  Methods and its result is not printed; the "fixed-feature estimate" it is compared with is
  absent. → C7. Top-2 and top-3 models appear in the Results without being in the Methods.
- D8 Bayesian specifics: n/a.

## E. Internal consistency
- E1 Test statistics vs descriptives: Table 1 (chi-square, V, t for age, P and r from U), the 18
  P values of Table 3, the P values of Tables 4 and 5 from the AUCs, the 12 t and P of Tables 7
  and 8, the age test of the subsample: all reproduce (blocks A, B, C, E, F). d for age: 1.330
  printed, 1.347 from the pooled SD, 1.333 as 2t/√df.
- E2 GRIM / GRIMMER: sensitivities and specificities are whole counts out of 55 and 36 (Tables 4
  and 6) and the accuracies follow. Mean ages: three of four are possible as means of whole
  years; 16.77 for 17 patients is not (16.76 or 16.82), which matters only if age was recorded
  in whole years. → C3
- E3 Derived quantities: increments over age in Table 5 and the two ΔAUC of the text equal the
  differences of the printed AUCs.
- E4 Text vs figures vs tables: the age of the 36 controls in Table 1 (16.97, SD 1.028) is not
  compatible with 32 of them aged 16–18 with mean 17.13 and SD 0.71 and the other four younger
  than 16. → C3. Parietal AUC: P = 0.006 in the Abstract, 0.002 in the Results (two tests).
  Fig. 3 agrees in shape with Table 4 (cerebellum below the diagonal).
- E5 df and n: 55 and 36 throughout; df 89 for age, 51 for the partial correlations (from the
  P values), 47 and 86 in Tables 7 and 8. Consistent.
- E6 Duplicated / contradictory text: "retainedselected" and "selectedretained" (l. 299);
  unclosed parenthesis (l. 279); "selection-related did not materially inflate" (l. 681, a word
  missing); several misspellings ("inclued", "esulting", "adiusting"). Marks of late editing in
  the passages on the nested cross-validation and the sensitivity analyses. The Table 5 note
  argues for one of two P values of the same quantity. Recorded here; part of C7 only where a
  number is concerned.

## F. Reporting
- F1 Guideline: none claimed. Against STROBE for a case-control comparison: no flow of
  participants before the scan, no sample-size rationale, no description of the clinical
  measures in the sample, no estimates with intervals for the main contrast.
- F2 Effect sizes with uncertainty: the primary result is a peak t per cluster. No adjusted
  difference, no interval, no group means for the 91. Intervals are given for AUCs. → C4
- F3 Exact p and n: exact P in Tables 1, 3, 4, 5, 7, 8; "all P > 0.05" and "all P < 0.01" for the
  age interaction and the age-adjusted differences. → C4
- F4 Software / code: versions given (DPABI 7.0, SPSS 25.0, Python 3.12, scikit-learn 1.9.1,
  SciPy 1.18.1); no code. → C12

## G. Inference
- G1 Conclusions follow: the group difference in six clusters follows from the voxel-wise test as
  reported, conditional on the age adjustment (C2). The statement that nested cross-validation
  "confirmed that the discriminative estimates were not materially inflated by the
  sample-specific selection of regions" does not follow: the selection that matters was made
  once, on all participants. → C1
- G2 Discussion vs results: hypothesis 2 (association with severity) is not supported by Table 3
  and is reported as such. The cerebellar cluster is in the Results and absent from the
  interpretation. No contradiction found.
- G3 Generalisation: outpatients of one hospital with social anxiety disorder and no other
  lifetime diagnosis, never medicated; the title and conclusions speak of "adolescents with
  SAD". Single-centre limit acknowledged. Minor; folded into C6.
- G4 Causal language: mostly avoided ("associated with", "hypothesis-generating"). The title's
  "abnormalities" and "alterations" presuppose that the control values are the norm for the
  patients' age.
- G5 Mechanism: attention to social cues and the "visual-spatial attention circuitry", from
  resting-state measures with no task and no correlation with symptoms; labelled speculative in
  the Discussion, stated without the label in the Conclusions. → C14
- G6 Comparisons without comparator: comparison with adult findings (Qiu et al.) is by citation
  only; not a claim of the paper. No concern.
- G7 Interpretation of the estimates (scale, population, role, reference; what the number does
  say):
  - Peak t (Table 2): the largest of the voxel statistics in a cluster chosen because its
    voxels passed a threshold. It says a cluster exists under the model; it is not the size of
    the group difference, and any effect size computed in the cluster is selected upwards.
  - Cluster mean (Tables 7, 8): a z-score within participant. "−0.524 against −0.682" says the
    region is about half an SD below the patient's own whole-brain mean and about two thirds of
    an SD below the control's own. It does not say that the amplitude is higher in absolute
    terms. → C8
  - AUC 0.854 (in-sample) and 0.843 ("nested"): the probability that a random patient has a
    higher value than a random control, in clusters chosen for separating these same 91 people.
    Role: description of the selected contrast, not prediction. Reference: age alone gives 0.789.
    → C1
  - AUC 0.342 for the cerebellum: the same quantity read in the direction "higher means
    patient"; its Youden cut-off (sensitivity 10.9%) is not an operating point anyone would use.
  - ΔAUC +0.158 beyond age: the gain of six selected clusters plus age over age alone in
    leave-one-out prediction; it shows that the clusters separate the groups given age in this
    sample, which is how they were selected (the ANCOVA had age as covariate).
  - "The same six regions were selected in all 91 folds": the probability that a cluster found
    at voxel P < 0.001 on 91 people has a cluster mean with P < 0.05 on 90 of them. Close to 1 by
    construction; not a measure of reproducibility. → C1
  - r in Table 3: partial correlation within patients, conditional on age and sex; with df = 51
    the intervals reach about ±0.46, so the data do not exclude moderate associations.

## H. Verdict (provisional) and summary
- H1 Verdict: `major concerns` (provisional; Alberto decides). The existence of group differences
  in the six clusters is not contradicted by anything printed, and the recomputable numbers
  reproduce with one exception (C3). What is at risk is their reading: as a correlate of the
  disorder rather than of age (C2), as validated by the nested procedure (C1), and as "increased
  amplitude" in visual attention regions (C8, C11, C14).
- H2 Quality table: generated in `review.qmd`; overrides and reasons, if any: none proposed.
- H3 Estimates table: headline quantities to include: the six cluster contrasts (peak t; the
  unadjusted differences of Tables 7 and 8 with intervals, from block E); AUC of the best region,
  in-sample and "nested"; AUC of age alone; ΔAUC beyond age; the proportion of folds selecting
  the six regions; the largest partial correlation with its interval.
