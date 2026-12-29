# Analysis plan — stages 3 (frequentist) and 4 (Bayesian), Kong et al. 2026 (P004)

**Version 1.0 — 2026-12-29.** Written before any model of stages 3–4 is fitted and before any
data or reply from the authors was received (reply window open to 2027-01-07). One specification,
two inference engines: every row of section 3 maps one-to-one onto a Stan program in `stan/`.
Any later change is logged in section 7 and bumps the version; the version in force is quoted in
`review.qmd`. Protocol v0.4.

**Two routes, both fixed here.** Route A is followed if the individual records of the 91
participants arrive; Route B if they do not. If data arrive after Route B has been run, Route A
is run as written here and both are reported.

**Decided by Alberto on 2026-12-29:** the plan is committed before the window closes; the
simulation on the selection of clusters belongs to stage 3; `mirt` and `ordinal` are added to
the nix shell; the age model is one stratum per year of age on all 91 participants. A spline of
age was proposed and set aside: with about four controls under 16 no curve of age can support an
adjusted comparison there, and an ageing effect "simply cannot be estimated from a
cross-sectional study" (Fitzmaurice, Laird & Ware 2011, §1.2).

Why re-analyse: the paper compares groups that differ by 1.3 SD in age through a linear covariate
(C2), prints no adjusted difference and no interval (C4), measures symptoms in everyone and uses
them in patients only (C5), and calls "nested" a validation whose clusters were chosen on all 91
participants (C1).

## 1. Estimands

**The outcome is always the value of one participant in one region**, with group as a covariate. No
difference, change or ratio is computed before a model is fitted: the differences below are
coefficients of the models, and the standardised measures are derived from them after the fit. In
Route B, where only printed group means exist, the model is written on the two means.

Regions $r = 1, \dots, 6$, in the order of Table 2. All differences are **patients minus
controls**. The regional value is the cluster mean of a within-participant z-score: it says how
high the region stands relative to the rest of that person's brain, not how large the signal is
(C8). Every estimate compares different people; none is a change with age.

**All estimates on the six clusters are conditional on clusters chosen, on the same participants,
because they differ between the groups.** They are expected to be too large, and neither engine
corrects this. E6 shows what the selection does.

### Route A

**E1. Group difference at the same year of age**, $\delta_r$ (defined in 3b.2). Reads as: two
adolescents of the same year of age and the same sex, one with the disorder and one without,
differ on average by $\delta_r$ in region $r$; 0 means no average difference.

**E2. The same difference in SDs, and as an overlap of the two groups:**

$$ d_r = \frac{\delta_r}{\sigma_r}, \qquad A_r = \Phi\!\left(\frac{d_r}{\sqrt{2}}\right) $$

where

- $d_r$: standardised difference of region $r$, in residual SDs, no unit;
- $\delta_r$: the group difference of E1, in within-participant z units;
- $\sigma_r$: residual SD of region $r$ among people of the same group, year of age and sex, in
  z units;
- $A_r$: probability that a randomly chosen patient has a higher value than a randomly chosen
  control of the same year of age and sex, from 0 to 1;
- $\Phi$: the standard normal distribution function.

Reads as: $A_r = 0.5$ is no separation. It is the age-matched counterpart of the AUC of Table 4.

**E3. Association with symptoms within group**, $\lambda_r$ (defined in 3b.2, model A2). Reads as:
two people of the same group, year of age and sex who are one SD (of the patients) apart in
latent social anxiety differ on average by $\lambda_r$ in region $r$.

### Route B

**E4. Unadjusted group difference** in the 49 participants aged 16–18 (Table 7) and in the 88
with low head motion (Table 8), $\Delta_r$, with $\Delta_r/\sigma_r$. Reads as: the average
difference between the two groups as sampled, **not** at equal age. The two sets of participants
overlap: their estimates are not independent and are not pooled.

**E5. Separation of the groups from the order of the 91 participants** (Fig. 3), $\eta_r$ and
$\Phi(\eta_r/\sqrt 2)$ (model B2). Reads as: the probability that a randomly chosen patient has a
higher value than a randomly chosen control, whatever their ages.

**E5b. Age bound:** how large a shift a linear age slope, equal in the two groups, could produce
in an unadjusted difference (3b.2, B3). A bound on the kind of adjustment the authors used, not
an adjusted estimate.

### Both routes

**E6. What the validation returns when nothing is there:** with no group difference anywhere in
the brain, the AUC and the number of folds in which each cluster is "selected", for the paper's
procedure and for one that repeats the voxel-wise step inside each fold (section 4.3).

### What cannot be estimated

- Without the data: any difference at equal age, the group × age interaction, any association
  with symptoms beyond the coefficients of Table 3.
- With the data: a group difference in years of age where only one group is present, and the
  effect of ageing.

## 2. Data

### Route A: the records of the 91 participants

- **Source:** the authors, as requested on 2026-12-17 and 2026-12-18
  (`correspondence/contacts.md`). Class C: kept local unless they allow otherwise.
- **Unit:** the participant, one row each (55 patients, 36 controls); six regional values per row.
- **Outcomes:** six cluster means, continuous, unbounded.
- **Covariates:** group; age in completed years (12 to 18), as strata; sex; mean FD in
  sensitivity analyses only.
- **Scales:** items of the SASC (10 items, scored 0 to 2) for the main symptom model. The SADS is
  used only when its form and scoring are known (C13). The SCARED is analysed as the same model
  on its social phobia items, not on its total, which covers other kinds of anxiety.
- **Exclusions:** none beyond those of the authors. An item left blank is skipped in the
  likelihood. A participant missing a regional value or a covariate is left out of that analysis
  and counted.
- **Before any model:** Tables 1, 7 and 8 are recomputed from the records; the age range of the
  "16–18" subsample is established (C3); a table of patients and controls by year of age is
  written. A mismatch goes to the authors before the fit.
- **Item responses missing, totals present:** model A3 replaces A2.

### Route B: the printed numbers

- **Tables 7 and 8** (`data/raw/table7_age_overlap.csv`, `table8_motion.csv`): n, mean and SD by
  group and region.
- **Order of the participants by region** (`data/derived/fig3_roc_sequences.csv`): exact order
  and group, no values (`data/derived/DERIVATION_LOG.md`). The assumed values of stage 2 are not
  used. Participants cannot be followed across regions, so regions are analysed one at a time.
- **Table 1 and Results ll. 608–612:** ages, and the reported correlations of age with the
  regions.

## 3. Model, shared by both stages

| element | specification | stage 3 | stage 4 (Stan) |
|---|---|---|---|
| **A1** outcome | six regional values, multivariate normal, identity link | `lm`, one per region | `mvn_age_strata.stan` |
| A1 mean | one mean per year of age, group, sex | `region ~ 0 + age_year + group + sex` | the same design matrix, passed as data |
| A1 covariance | unstructured 6 × 6, common to the groups | residual cross-products | Cholesky factor of the correlation, SDs |
| A1 estimands | $\delta_r$, $d_r$, $A_r$ | coefficients; bootstrap for $d_r$, $A_r$ | generated quantities |
| **A2** measurement | graded response model, items equal in the two groups | `mirt::multipleGroup` | `grm_region.stan`, joint |
| A2 structural | A1 plus $\lambda_r$ times the latent level centred in its group | two steps: expected scores, then `lm` | the same program |
| **A3** totals only | patients only, reliability fixed at 0.7, 0.8, 0.9 | corrected slope | `total_score_region.stan` |
| **B1** outcome | printed means and SDs as normal and chi-square statistics | Student interval | `two_group_summary.stan` |
| **B2** outcome | order of the 91, latent normal | `ordinal::clm`, probit | `rank_normal.stan` |
| **B3** bound | arithmetic on printed numbers | yes | none |
| **E6** | simulation | yes | none |

Least squares per region is also the joint maximum likelihood estimate of A1, because the six
regions share the same covariates. The covariance matters for joint statements across regions.

## 3b. The models in notation (protocol H4; draft of the review section "The models, written out")

### 3b.1 What the paper fits

"Voxel-level between-group differences in ALFF and ReHo were assessed using analysis of
covariance (ANCOVA), with age, sex, and mean FD included as covariates" (Methods). In notation:

$$ y_{iv} = \beta_{0v} + \beta_{1v}\, g_i + \beta_{2v}\, \mathrm{age}_i + \beta_{3v}\, \mathrm{sex}_i
 + \beta_{4v}\, \mathrm{FD}_i + e_{iv}, \qquad e_{iv} \sim \mathrm{N}(0, \omega_v^2) $$

where

- $i$: participant, 1 to 91; $v$: voxel;
- $y_{iv}$: ALFF or ReHo of participant $i$ at voxel $v$, as a z-score within that participant;
- $g_i$: group, 1 for a patient and 0 for a control;
- $\mathrm{age}_i$: age in years; $\mathrm{sex}_i$: sex, 0 or 1 (coding not stated);
  $\mathrm{FD}_i$: mean framewise displacement, in mm;
- $\beta_{0v}$: mean of a control with every covariate at zero, z units;
- $\beta_{1v}$: group difference at equal values of the covariates, z units. The paper reads it as
  an "abnormality" of the patients. It hides that, for most patient ages, it rests on a straight
  line drawn through very few controls;
- $\beta_{2v}$: difference between people one year apart in age, z units per year, taken as equal
  in the two groups and at every age;
- $\beta_{3v}$: difference between the sexes, z units; $\beta_{4v}$: difference per mm of FD;
- $e_{iv}$: residual, z units; $\omega_v^2$: its variance, equal in the two groups.

The six clusters are the voxels where the test of $\beta_{1v} = 0$ passes the threshold. Tables 7
and 8 then compare the means of those clusters by a Student t test, without covariates:

$$ t_r = \frac{\bar y_{1r} - \bar y_{0r}}{s_r \sqrt{1/n_1 + 1/n_0}} $$

where

- $t_r$: the printed statistic of region $r$, no unit;
- $\bar y_{1r}, \bar y_{0r}$: means of the cluster value in patients and controls, z units;
- $s_r$: pooled SD of the two groups, z units;
- $n_1, n_0$: numbers of patients and controls in the table.

| where | $H_0$ in symbols | was $H_0$ the question? | what the number hides |
|---|---|---|---|
| Table 2, voxel maps | $\beta_{1v} = 0$ | yes, for the maps | the size of the difference; the linear age term |
| Tables 4 and 5 | $\Pr(y_\text{patient} > y_\text{control}) = 0.5$ | no: the cluster was chosen for being different | selection; age |
| Table 7 | equal means at 16–18 | in part | selection; 38 of 55 patients are not in it |
| Table 8 | equal means with low FD | no: it does not test an effect of motion | selection; age |
| Table 3 | partial correlation = 0 in patients | yes, for linear association in patients | the interval; the reliability of the scales |
| interaction, "all P > 0.05" | equal age slopes | yes | the estimate, and how little 36 controls can show |
| age in the subsample, P = 0.130 | equal mean ages | no | the difference: 0.36 years |

### 3b.2 What this review fits

**A1. Regional values, age strata.**

$$ \mathbf y_i \sim \mathrm{N}_6(\boldsymbol\mu_i, \boldsymbol\Sigma), \qquad
 \mu_{ir} = \alpha_{r a(i)} + \delta_r\, g_i + \gamma_r\, f_i, \qquad
 \Sigma_{rs} = \rho_{rs}\, \sigma_r\, \sigma_s $$

where

- $\mathbf y_i$: the six regional values $y_{i1}, \dots, y_{i6}$ of participant $i$, z units;
- $\mathrm{N}_6$: the multivariate normal distribution of dimension 6;
- $\boldsymbol\mu_i$: their six expected values, $\mu_{ir}$ for region $r$;
- $a(i)$: age of participant $i$ in completed years, 12 to 18;
- $\alpha_{ra}$: mean of region $r$ in controls aged $a$, averaged over the two sexes, z units; one
  free value per year, with no shape assumed. In a year without controls it is the patients' mean
  minus $\delta_r$, not an observation;
- $\delta_r$: group difference in region $r$ at equal year of age and sex (E1), z units;
- $g_i$: 1 for a patient, 0 for a control;
- $\gamma_r$: female minus male difference, z units; $f_i$: sex, $+1/2$ female, $-1/2$ male.
  With this coding neither sex is the reference: $\alpha_{ra}$ is the average of the two, and both
  sexes get the same prior width. With 0/1 coding $\delta_r$, $\gamma_r$ and $\sigma_r$ would be the
  same, and $\alpha_{ra}$ would describe one sex only (7 of the 36 controls are boys);
- $\boldsymbol\Sigma$: 6 × 6 residual covariance matrix, with entries $\Sigma_{rs}$ for regions
  $r$ and $s$;
- $\sigma_r$: residual SD of region $r$, z units; $\rho_{rs}$: residual correlation of regions $r$
  and $s$ within a person, with $\rho_{rr} = 1$.

People are independent given their covariates (Levy & Mislevy 2016, §6.2) and exchangeable within
group and year of age (§9.7.2).

**Who informs the group difference.** Leaving sex aside, the estimate of $\delta_r$ is

$$ \hat\delta_r = \frac{\sum_a w_a\,(\bar y_{1ar} - \bar y_{0ar})}{\sum_a w_a}, \qquad
 w_a = \frac{n_{1a}\, n_{0a}}{n_{1a} + n_{0a}} $$

where

- $\hat\delta_r$: least squares estimate of $\delta_r$, z units;
- $a$: year of age, 12 to 18;
- $\bar y_{1ar}, \bar y_{0ar}$: means of region $r$ in patients and controls aged $a$, z units; a
  year with one group only has weight zero and its missing mean is not needed;
- $n_{1a}, n_{0a}$: patients and controls aged $a$;
- $w_a$: weight of year $a$, no unit.

Years without a control have $w_a = 0$. The patients in them stay in the model and inform
$\boldsymbol\Sigma$, $\gamma_r$ and the means of their own years. The weights are printed beside
the result.

**A2. Symptoms, item responses available.** Measurement part, a graded response model (Levy &
Mislevy 2016, §11.3–11.4), fitted to one scale at a time:

$$ \Pr(x_{ij} \ge k \mid \theta_i) = \operatorname{logit}^{-1}(a_j \theta_i + b_{jk}), \qquad
 \theta_i \sim \mathrm{N}\big(\kappa\,(1 - g_i),\ \phi_i^2\big), \qquad
 \phi_i = g_i + (1 - g_i)\,\phi_0 $$

where

- $x_{ij}$: response of participant $i$ to item $j$; for the SASC 0, 1 or 2;
- $k$: a response category above the lowest; for the SASC 1 or 2;
- $\theta_i$: latent social anxiety of participant $i$, in SDs of the patients;
- $a_j$: discrimination of item $j$, positive, logits per SD of $\theta$;
- $b_{jk}$: location of category $k$ of item $j$, logits, decreasing in $k$ ($b_{j1} > b_{j2}$);
- $g_i$: as in A1;
- $\kappa$: mean of the controls on the latent scale; the mean of the patients is fixed at 0;
- $\phi_i$: SD of $\theta$ in the group of participant $i$: 1 for the patients (fixed, it sets the
  scale) and $\phi_0$ for the controls (estimated).

Items are assumed to work alike in the two groups. With 36 controls this can hardly be tested and
is stated as a limitation. Structural part:

$$ \mu_{ir} = \alpha_{r a(i)} + \delta_r\, g_i + \gamma_r\, f_i
 + \lambda_r\,\big(\theta_i - \kappa\,(1 - g_i)\big) $$

where

- $\mu_{ir}$, $\alpha_{ra}$, $\delta_r$, $g_i$, $\gamma_r$, $f_i$: as in A1;
- $\theta_i$, $\kappa$: as in the measurement part; the bracket is the person's distance from the
  mean of their own group, so that $\delta_r$ keeps the meaning it has in A1;
- $\lambda_r$: difference in region $r$ per patient SD of latent social anxiety, within group,
  z units (E3); taken as equal in the two groups.

**A3. Symptoms, totals only (patients, n = 55).**

$$ T^*_i \sim \mathrm{N}(\sqrt{\varrho}\;\theta_i,\ 1 - \varrho), \qquad
 \theta_i \sim \mathrm{N}(0, 1), \qquad
 \mu_{ir} = \alpha_{r a(i)} + \gamma_r f_i + \lambda_r \theta_i $$

where

- $T^*_i$: total score of patient $i$, minus the patients' mean and divided by their SD;
- $\varrho$: reliability of the total among patients, fixed in turn at 0.7, 0.8 and 0.9; it
  cannot be estimated from totals;
- $\theta_i$: latent level of patient $i$, in SDs of the patients;
- $\mu_{ir}$, $\gamma_r$, $f_i$: as in A1; $\lambda_r$: as in A2;
- $\alpha_{ra}$: here the mean of region $r$ in patients aged $a$, z units.

**B1. Printed means and SDs.** For each region and each table:

$$ \bar y_{gr} \sim \mathrm{N}\!\left(m_{gr}, \frac{\sigma_r^2}{n_g}\right), \qquad
 \frac{(n_g - 1)\, s_{gr}^2}{\sigma_r^2} \sim \chi^2_{n_g - 1}, \qquad
 \Delta_r = m_{1r} - m_{0r} $$

where

- $g$: group, 1 patients and 0 controls;
- $\bar y_{gr}$, $s_{gr}$: printed mean and SD of region $r$ in group $g$, z units;
- $n_g$: number of participants of group $g$ in the table;
- $m_{gr}$: expected value of region $r$ in group $g$, z units;
- $\sigma_r$: SD of region $r$ within group, z units, equal in the two groups as in the paper's
  tests; it includes variation with age, so it is not the $\sigma_r$ of A1;
- $\chi^2_{n_g - 1}$: chi-square distribution with $n_g - 1$ degrees of freedom;
- $\Delta_r$: unadjusted group difference (E4), z units.

This is the likelihood of the individual values under normality: nothing is reconstructed.

**B2. Order of the participants.** For each region:

$$ u_{ir} \sim \mathrm{N}(\eta_r\, g_i,\ 1), \qquad
 u_{(1)r} < u_{(2)r} < \dots < u_{(91)r} $$

where

- $u_{ir}$: latent value of participant $i$ in region $r$, in within-group SDs; not observed;
- $\eta_r$: difference between the groups on that scale, in within-group SDs (E5);
- $g_i$: as in A1;
- $u_{(q)r}$: latent value of the participant ranked $q$ from the lowest in region $r$; the order
  is the data (the sequences of Fig. 3, reversed).

It assumes that some increasing transformation makes both groups normal with equal SD, and
nothing about which transformation.

**B3. Age bound.**

$$ B_r = \frac{\lvert\varphi_r\rvert\,(\bar A_0 - \bar A_1)}{S_1} $$

where

- $B_r$: largest shift of an unadjusted difference explained by a linear age slope common to the
  two groups, in SDs of the patients' regional values, no unit;
- $\varphi_r$: correlation of age with region $r$ in patients, no unit;
- $\bar A_0, \bar A_1$: mean ages of controls and patients, 16.97 and 14.89 years;
- $S_1$: SD of age in patients, 1.802 years.

For the five regions reported only as non-significant, $\varphi_r$ is not printed. Two values are
used: the largest $|r|$ with $P > 0.05$ at $n = 55$, and the upper 95% limit of the correlation
when that value is observed. First calculation (to be redone by the script): 0.266 gives 0.31 SD;
its upper limit 0.496 gives 0.57 SD. For the parietal region the paper prints $r = 0.395$: values
rise with age, patients are younger and higher, so a common slope would make the adjusted
difference **larger**, by about 0.46 SD. The standardised differences of Table 8 go from 0.60 to
1.34. Expected reading: a common linear slope cannot account for the largest differences; for the
cerebellum (0.63) it nearly could at the upper limit.

**Limitations of these models, stated in advance**

1. $\delta_r$ is one number for all ages. The data can contradict this only where both groups are
   present; for younger patients it is an assumption.
2. Within a year of age patients may still be younger than controls by some months (S6 below).
3. Pubertal stage was not measured; equal age is not equal maturation.
4. Patients and controls were recruited differently (C6); no model repairs this.
5. The clusters were selected on these participants (C1, C7).
6. A2: items assumed equal across groups; many item parameters for 91 people.
7. B1 and B2 say nothing about age.

### 3b.3 Parameters side by side (feeds the H3 table)

| symbol | the paper | this review | read as |
|---|---|---|---|
| $\beta_{1v}$ / $\delta_r$ | peak t only (Table 2) | A1 | difference at equal age: by a straight line (paper), within year of age (here) |
| $\Delta_r$ | Tables 7 and 8, t and P | B1, with interval | difference between the groups as sampled |
| $\Phi(\eta_r/\sqrt2)$ | AUC, Table 4 | B2 | separation, whatever the ages |
| $A_r$ | not reported | A1 | separation at equal year of age and sex |
| $\lambda_r$ | partial r, Table 3 | A2 or A3 | association with symptoms within group |

### 3b.4 Causal structure of the question

```
dag {
  Group [exposure]
  Region [outcome]
  Puberty [latent]
  Age -> Group
  Age -> Puberty
  Age -> Region
  Age -> Motion
  Puberty -> Group
  Puberty -> Region
  Sex -> Group
  Sex -> Puberty
  Sex -> Region
  Group -> Motion
  Motion -> Region
  Group -> Symptoms
  Symptoms -> Region
  Group -> Region
}
```

Source of each edge: P stated by the paper, D standard for the design, A assumed here.

| edge | source | note |
|---|---|---|
| Age → Group | D | the two groups were recruited at different ages |
| Age → Puberty | D | |
| Age → Region | P | "developmental stage" (Limitations) |
| Age → Motion | A | |
| Puberty → Group | A | onset of social anxiety around puberty |
| Puberty → Region | A | |
| Sex → Group | A | |
| Sex → Puberty | D | |
| Sex → Region | A | |
| Group → Motion | A | |
| Motion → Region | P | estimates "can be influenced by head motion" |
| Group → Symptoms | D | |
| Symptoms → Region | A | |
| Group → Region | P | the hypothesis |

Computed with dagitty on 2026-12-29, to be recomputed in the review:

- With puberty unmeasured there is **no** sufficient adjustment set for the total effect of group.
  After age and sex the path Group ← Puberty → Region stays open.
- If puberty did not influence group membership, {Age, Sex} would suffice. This is the assumption
  behind reading $\delta_r$ as more than a description.
- Motion and symptoms lie on paths from group to region. Adjusting for them removes part of the
  total difference: mean FD is therefore a sensitivity analysis, not in the main model.

A graph does not show the selection of the clusters, the different recruitment of the groups, or
the exclusion of 24 participants for motion.

### 3b.5 DAGs of the stage 4 programs

These are graphs of the Bayesian models (Levy & Mislevy 2016, ch. 11), not of causes: an arrow
means "enters the distribution or the formula of". Prior constants → parameters → derived
quantities → data, with `lib/model_dag.R`. The nodes below are those planned from 3b.2 and
section 5; at stage 4 the graphs are redrawn from the programs and this list is updated.

| program | parameters | derived | covariates | data |
|---|---|---|---|---|
| A1 `mvn_age_strata` | $\alpha_{ra}$, $\delta_r$, $\gamma_r$, $\sigma_r$, $\rho_{rs}$ | $\mu_{ir}$, $\boldsymbol\Sigma$, $d_r$, $A_r$ | $a(i)$, $g_i$, $f_i$ | $\mathbf y_i$ |
| A2 `grm_region` | those of A1, $\lambda_r$, $\theta_i$, $\kappa$, $\phi_0$, $a_j$, $b_{jk}$ | $\mu_{ir}$, $\boldsymbol\Sigma$ | $a(i)$, $g_i$, $f_i$ | $\mathbf y_i$, $x_{ij}$ |
| A3 `total_score_region` | $\alpha_{ra}$, $\gamma_r$, $\lambda_r$, $\theta_i$, $\sigma_r$, $\rho_{rs}$ | $\mu_{ir}$, $\boldsymbol\Sigma$ | $a(i)$, $f_i$; $\varrho$ fixed | $\mathbf y_i$, $T^*_i$ |
| B1 `two_group_summary` | $m_{0r}$, $\Delta_r$, $\sigma_r$ | $m_{1r}$ | $n_g$ | $\bar y_{gr}$, $s_{gr}$ |
| B2 `rank_normal` | $\eta_r$, $u_{ir}$ | AUC, $\Phi(\eta_r/\sqrt2)$ | $g_i$ | the order of the 91 |

## 4. Stage 3 specifics (frequentist)

### 4.1 Route A

- **A1:** `lm` per region, REML-type residual variance, 95% t intervals. $d_r$ and $A_r$:
  bootstrap of participants within group and year of age, 4,000 resamples, percentile intervals.
- **Sensitivity,** each reported beside the main fit:
  - S1 ages 16–18 only;
  - S2 covariance by group (heteroscedasticity-consistent intervals here, two matrices in Stan);
  - S3 mean FD added, linear, centred;
  - S4 $\delta_r$ free in each year that has both groups;
  - S5 no age term, all 91 (the unadjusted difference);
  - S6 half-year strata, if ages have decimals;
  - S7 the authors' linear ANCOVA on the cluster means, only to reproduce "all P < 0.01";
  - S8 the original scale, if the whole-brain means and SDs arrive (below).
- **S8, original scale (C8).** The regional value is itself a derived measure. The z-score is
  undone for each participant:

  $$ R_{ir} = M_{i m(r)} + S_{i m(r)}\; y_{ir} $$

  where

  - $R_{ir}$: value of region $r$ in participant $i$ before the z-transformation, in the units of
    the ALFF or ReHo map;
  - $m(r)$: measure of region $r$, ALFF (regions 1 to 4) or ReHo (5 and 6);
  - $M_{i m(r)}$, $S_{i m(r)}$: whole-brain mean and SD of that measure in participant $i$, in the
    same units (item 2 of the request of 2026-12-17);
  - $y_{ir}$: the regional value as in A1, no unit.

  Model A1 is fitted with $R_{ir}$ as outcome, and again with the four whole-brain quantities (mean
  and SD, ALFF and ReHo) as outcomes. Reads as: whether the groups differ in the region, in the
  whole brain, or in both. ALFF before standardisation depends on the intensity scale of the
  scan, so S8 stands beside the main result and does not replace it.
- **A2:** `mirt::multipleGroup`, graded model, item parameters equal across groups, patients as
  reference. Expected latent scores then enter `lm`; intervals from a bootstrap of both steps
  (1,000 resamples). Reported as the approximation it is: the scores ignore age, sex and region.
- **A3:** slope on $T^*$ divided by $\sqrt\varrho$, for the three values of $\varrho$.
- **Diagnostics:** residuals against age and by group, normal quantile plots, leverage, the
  estimate without each participant in turn; for A2 item fit and the responses used per category.

### 4.2 Route B

- **B1:** difference with Student 95% interval; $\Delta_r/\sigma_r$ with noncentral t interval;
  Welch as sensitivity. Rounding of the printed means and SDs propagated as a range.
- **B2:** `ordinal::clm`, probit link, one category per participant, profile interval for
  $\eta_r$. Check: $\Phi(\hat\eta_r/\sqrt2)$ against the AUC of Table 4. A gap says that the
  equal-SD assumption does not hold, not that the paper's AUC is inconsistent.
- **B3:** the arithmetic of 3b.2, for the six regions.

### 4.3 Simulation on the selection of clusters (E6)

- **World:** 55 patients and 36 controls; ages drawn by group with the means and SDs of Table 1,
  limited to 12–18; smooth Gaussian maps with **no** group difference and no age effect.
- **Volume:** a box of 40 × 40 × 40 voxels of 3 mm. Smoothness is not printed (C4), so three
  values are used: FWHM 8, 10 and 12 mm.
- **Step 1, as in the paper:** voxel-wise ANCOVA on all 91, threshold P < 0.001, two-sided; the
  six largest clusters are kept. Under the null few clusters would pass the authors' cluster
  threshold, so keeping the six largest is a departure, stated with the result.
- **Step 2, two validations of the same data:** (a) the paper's, with clusters fixed and only the
  t tests repeated in each fold; (b) the voxel-wise step and the clusters redone in each training
  fold. Ten folds for both, and leave-one-out for (a), as in the paper.
- **Reported:** distribution of the AUC under (a) and (b), true value 0.5; share of folds in
  which each cluster passes P < 0.05, 0.01 and 0.001.
- **Secondary scenario:** a true difference of 0.5 SD in six spheres, to show by how much the
  estimated difference exceeds the true one after selection.
- **Size:** a pilot of 20 replicates gives time and Monte Carlo error; then the number that brings
  the standard error of the mean AUC below 0.005, at most 1,000 per scenario. Worker processes
  (`P004_CORES`), fixed seeds, results independent of the number of workers.
- **What it can show:** whether the procedure can return a high AUC and full fold counts when
  there is no difference. It does not show that the paper's differences are absent.

## 5. Stage 4 specifics (Bayesian)

Regional values are centred on their mean and divided by their SD over the participants analysed
(B1: by the printed pooled SD), so that priors are on one scale; results are converted back.

| parameter | prior (standardised scale) | reason |
|---|---|---|
| $\delta_r$, $\Delta_r$, $\eta_r$ | N(0, 1) | 95% within about 2 SD either way; no direction favoured |
| $\alpha_{ra}$ | N(0, 2) | wide around the sample mean |
| $m_{0r}$ (B1) | N(0, 5) | practically flat; $m_{1r} = m_{0r} + \Delta_r$ |
| $\gamma_r$, $\lambda_r$ | N(0, 0.5) | differences above 1 SD unlikely |
| $\sigma_r$ | half-N(0, 1); B1 half-N(0, 2) | the standardised SD is near 1 |
| correlations $\rho_{rs}$ | LKJ(2) on the matrix | mild pull towards zero |
| $a_j$ | N(1, 1), positive | truncated normal, Levy & Mislevy §11.4.2 |
| $b_{jk}$ | N(0, 2.5), ordered | the same section |
| $\kappa$; $\phi_0$ | N(0, 2); half-N(0, 1) | controls expected lower, not imposed |

- **Prior predictive check** before any run on data: simulated regional differences and item
  totals must cover the possible range without piling up at its ends.
- **Sampler:** 4 chains, 1,000 warm-up and 1,000 sampling, seed 20261025 (`run_model.sh`).
- **Diagnostics:** R-hat below 1.01, bulk and tail ESS above 400, no divergences, E-BFMI above 0.3.
- **Posterior predictive checks:** A1 group means and SDs by year of age, correlations between
  regions; A2 distribution of totals by group, item category counts; B1 printed SD ratio; B2 AUC.
- **Prior sensitivity:** $\delta$, $\Delta$ and $\eta$ with SD 0.5 and 2; $\lambda$ with SD 0.25
  and 1; LKJ(1); $a_j$ with SD 0.5 and 2, because 91 people inform the item parameters weakly.
- S1 to S6 and S8 are run in the same program: S2 by a switch, S8 by changing the outcome, the
  others by changing the design matrix or the rows.

## 6. Comparison table planned for `review.qmd`

Rows: E1, E2 (or E4, E5) for the six regions; E3 for the scales analysed. Columns: the paper's
value, stage 2 reproduction, stage 3 estimate (95% interval), stage 4 median (95% interval).

- **A1, B1:** same likelihood. A difference between stages is the prior: a pull of $\delta$
  towards 0, largest where few controls inform it.
- **B2:** `clm` estimates the 90 cut-points, the Stan program integrates over them; a small
  difference may come from this as well as from the prior.
- **A2:** two steps against one joint model; the difference is the method and the prior together,
  and is reported as such.

No P values are given for the six clusters (C7). The number of regions whose interval excludes
zero is not used as a result.

## 7. Deviations from this plan

| date | what changed | why |
|---|---|---|

## 8. Execution schedule

Each step is prepared by Claude, reviewed and run by Alberto, checked, then committed.

| step | route | files | check before committing |
|---|---|---|---|
| Step 1 | B | `R/05_fit_summaries.R` (B1, B3), `R/06_fit_ranks.R` (B2) | B1 reproduces the t of Tables 7 and 8 within rounding; B2 beside the AUCs of Table 4 |
| Step 2 | both | `R/07_selection_simulation.R`: pilot, then the full run | (b) has a mean AUC near 0.5; same results with 1 and more workers |
| Step 3 | A | `R/01_prepare_data.R` (new block), `R/08_fit_age_strata.R` (A1, S1 to S8) | Tables 1, 7, 8 recomputed; table of ages; weights $w_a$ |
| Step 4 | A | `R/09_fit_symptoms.R` (A2 or A3) | item model converges; Table 3 reproduced from the totals |
| Step 5 | stage 4 | Stan programs, JSON, prior predictive | programs compile; section 5 criteria |
| Step 6 | stage 4 | runs, `R/03_postprocess.R`, side-by-side table | diagnostics of section 5 |

Steps 1 and 2 need no data from the authors. Step 1 starts after the window closes (from
2027-01-08) or when a refusal arrives; step 2 can start at any time.
