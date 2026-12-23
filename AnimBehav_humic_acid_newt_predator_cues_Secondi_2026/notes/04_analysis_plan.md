# Analysis plan — stages 3 (frequentist) and 4 (Bayesian), Secondi et al. 2026 (P003)

**Version 1.10 — 2026-12-23** (1.0 committed on 2026-11-29 as `04fd1ff`; 1.1 and 1.2 add, under
each equation, "where" and the description of every symbol; 1.3 records three points met while
preparing S1; 1.4 the points left open by section 4 and fixed while preparing S2, before its
results were read; 1.5 the points left open by section 5 and fixed while writing the Stan
programs of S3, and E4 and E5 in symbols; 1.6 the priors of the spline coefficients, changed
after the prior predictive check of S3; 1.7 a second prior sensitivity run; 1.8 the points left open by sections 5 and 6 and fixed
while writing the scripts of S4; 1.9 longer chains for the 12 runs outside the sampler
thresholds; section 7). Any change after review is logged in
section 7 and bumps the version; the version in force is quoted in `review.qmd`. Execution
follows the step schedule in section 8: Claude prepares one step, Alberto reviews and runs it,
the output is checked against the step's criteria, the step is committed before the next is
prepared. Protocol v0.4.

Written before any model of stages 3–4 is fitted. One specification, two inference engines:
every row of section 3 maps one-to-one onto a Stan program in `stan/`, except the hidden Markov
model, which is fitted in Stan only (Alberto, 2026-11-28).

**What was seen before this plan was written.** The plan is not blind to the data. Stage 1
tabulated raw medians by cell and block of hours; stage 2 refitted the authors' models and
described the response (block Q of `notes/05_reproduction_log.md`: 72 zeros, two kinds of
sequence within most cells, residual SD falling with the fitted value, lag-1 residual
autocorrelation 0.39, a large difference in dark water in slots 1–6). The choice of a two-part
family and of a two-state model was made after those descriptions, and the review says so. What
is fixed here without a further look: the time structure and its knots (from the light regime of
the Methods), the windows of the estimands, the nested mean structures, the scoring rules, the
conditions under which the hidden Markov model carries the conclusion, and their thresholds.

Why re-analyse, given stage 2: the distance analysis reproduces, so the question is not whether
Table 1 follows from the data but what the data support. The paper's model has 132 cell means
and one 42-df test, no estimate of any effect in the article, and a claim about timing read off
the position of asterisks. Stages 3–4 estimate, with intervals, (i) how large the cue effect is
in each water colour, on the scale of distance; (ii) whether it differs between colours; (iii)
whether its time course differs between colours, which is the claim of the title.

## 1. Estimands

The quantity every estimand is built from, and that every step of section 3 can produce:

$$m_{cf}(t) = \mathrm E\big[d \mid c, f, t\big], \qquad
\bar m_{cf}(W) = \frac{1}{|W|} \sum_{t \in W} m_{cf}(t),$$

where

- $d$: the distance travelled in one 30-min sequence, in cm, zeros included.
- $c$: water colour (clear, medium, dark); $f$: cue (fish: perch water; no fish: aged water).
- $t = k - 1$, with $k = 1..22$ the slot: hours from the start of the first sequence (15:30).
  The cue was poured 30 min before, so $t$ is at once time of day, time since handling and time
  since the cue: no estimand separates them (concern "Time of day cannot be separated from time
  since exposure"), and every sentence below says "hours of the run", not "time of day".
- $m_{cf}(t)$: the expected distance of a new newt of colour $c$ and cue $f$ in the sequence
  at hour $t$, averaged over the distribution of newts (not the value for a newt with its
  random effect at zero).
- $W$: a window of slots, fixed from the light regime (night from 23:30 to 04:30):
  **evening**, slots 1–8 (15:30–23:30, light); **night**, slots 9–13; **morning**, slots 14–22
  (04:30–13:00, light); or the whole run. $|W|$: the number of slots in $W$.
- $\bar m_{cf}(W)$: the mean of $m_{cf}(t)$ over the slots of $W$.

- **E1 — size of the cue effect, by colour and window.**

  $$R_c(W) = \frac{\bar m_{c,\text{fish}}(W)}{\bar m_{c,\text{no fish}}(W)},$$

  where

  - $R_c(W)$: the ratio of mean distance with cue to mean distance without, in colour $c$,
    over the window $W$;
  - $\bar m_{c,\text{fish}}(W)$, $\bar m_{c,\text{no fish}}(W)$: the window means defined above,
    for the two cue groups of colour $c$.

  Computed for the three colours, the three windows and the whole run (12 numbers), with the
  absolute means beside them. Headline: the evening window.
  — *Reads as:* 0.5 means that with perch cue a newt in that water covers half the distance it
  covers without, over those hours; 1 means no difference. A ratio of means of distance, so it
  is carried mostly by the active bouts, not by a typical sequence.
- **E2 — does the cue effect differ between colours.**

  $$Q_c(W) = \frac{R_c(W)}{R_{\text{clear}}(W)}, \qquad c \in \{\text{medium}, \text{dark}\},$$

  where

  - $Q_c(W)$: the cue effect in colour $c$ relative to the cue effect in clear water, over
    the window $W$;
  - $R_c(W)$, $R_{\text{clear}}(W)$: the ratios of E1 for colour $c$ and for clear water.

  Evening window as headline, the others reported. — *Reads as:* 1 means the same proportional
  reduction in both waters; 0.25 means the reduction is four times as strong in colour $c$ as
  in clear water. This is the cue by colour interaction as one number with an interval, in
  place of a 42-df test.
- **E3 — does the time course of the cue effect differ between colours** (the claim "earlier in
  the dark water group").
  - E3a:

    $$F_c = \log R_c(W_{\text{late}}) - \log R_c(W_{\text{evening}}), \qquad
    G_c = F_c - F_{\text{clear}}, \quad c \in \{\text{medium}, \text{dark}\},$$

    where

    - $W_{\text{evening}}$: slots 1–8; $W_{\text{late}}$: night and morning together, slots
      9–22;
    - $R_c(\cdot)$: the ratio of E1 over that window; $\log$: natural logarithm;
    - $F_c$: the change of the cue effect in colour $c$ from the first eight hours to the rest
      of the run, on the log scale;
    - $G_c$: how that change in colour $c$ differs from the change in clear water.

    — *Reads as:* $F_c > 0$: the reduction is stronger in the first eight hours than afterwards
    (it fades); $F_c < 0$: it is stronger later; $G_c = 0$: the same time course as in clear
    water. The paper's reading (early in dark water, later in clear water) needs
    $F_{\text{dark}} > 0 > F_{\text{clear}}$; "a large early effect in dark water and little
    anywhere in clear water" gives $F_{\text{dark}} > 0$ and $F_{\text{clear}}$ near 0 with
    $R_{\text{clear}}$ near 1 throughout.
  - E3b:

    $$R_c(t) = \frac{m_{c,\text{fish}}(t)}{m_{c,\text{no fish}}(t)}, \qquad
    t^*_c = \arg\min_{t \in \{0, \dots, 21\}} R_c(t),$$

    where

    - $R_c(t)$: the ratio of E1 for the single hour $t$, drawn as a curve with a pointwise
      band (figure);
    - $t^*_c$: the hour of the run at which that ratio is lowest in colour $c$, that is, at
      which the reduction is deepest; reported with its interval, and at stage 4 with
      $\Pr(t^*_{\text{dark}} < t^*_{\text{clear}})$.

    — *Reads as:* when the reduction is deepest. With a linear spline $t^*_c$ falls at the
    start, at a knot or at the end; where $R_c(t)$ is near 1 throughout it is not defined in
    any useful sense, and the interval will say so.
- **E4 — what the reduction is made of** (two-part and hidden Markov models only): the cue
  effect on the probability of a still sequence (two-part: distance 0; hidden Markov: low
  state), as a difference in probability by colour and window, and on the distance when not
  still, as a ratio. — *Reads as:* whether newts with the cue move less often, less far when
  they move, or both. The two models cut "still" differently (exact zero against a latent low
  state), so the two decompositions are not the same quantity and are not put on one row.
- **E5 — dependence within a newt**: AR(1) correlation per hour and the newt SD (steps B, C);
  persistence of the state and the expected length of an active bout (step D). — *Reads as:*
  how much of a newt's next hour is already told by its current one; what the authors' random
  intercept leaves out.
- **E6 — what the interaction is worth in prediction** (point (c) of 2026-11-27): the
  difference in the score for left-out newts between the nested mean structures M1, M2, M3 of
  section 3, with AIC and BIC (stage 3) and WAIC and PSIS-LOO (stage 4) beside it. — *Reads
  as:* whether letting the cue effect differ by colour in size (M2), and then in time course
  (M3), predicts newts the model has not seen better than one cue effect for all colours (M1).

E1–E3 are estimated from M3 in every step, whatever E6 says: no estimate is taken from a model
selected on the same data. No P value is attached to E1–E3; intervals are reported, 95 %.

Not estimands: time spent moving and distance to the feeder. Time moving is undefined in the
paper, sits near its ceiling, and the copy the authors analysed is known only by inference
(concerns "What 'time spent moving' measures", "Sequences with zero distance…"); the feeder
response carries no claim. Both stay at stage 2. If the authors supply the second file and the
EthoVision thresholds, time moving enters through section 7. One description owed since stage 1
is done in S1, with no model: the joint distribution of time moving and distance.

## 2. Data

- **Source**: the authors' public dataset (Zenodo 10.5281/zenodo.18200379, CC BY 4.0),
  `data/derived/sequences.csv` from `R/01_prepare_data.R`, documented in
  `data/derived/DERIVATION_LOG.md`. Nothing reconstructed, digitised or simulated.
- **Unit**: the newt (53), each in one cell (8 or 9 per cell), 22 sequences per newt, 1,166
  rows. Analysed: the 1,128 sequences with a distance; 72 of them are exactly 0; the smallest
  non-zero value is 1.5.
- **Outcome**: `distance`, cm per 30-min sequence (cm from the dataset's dictionary; the paper
  says mm), non-negative with a point mass at 0.
- **Covariates**: `colour` (reference clear), `fish` (reference no fish), $t$ in hours. Spline
  basis $b(t) = (1,\ t,\ (t-8)_+,\ (t-13)_+)$: a linear spline with knots at lights off (23:30,
  $t = 8$) and lights on (04:30, $t = 13$), fixed from the Methods, not searched (Fitzmaurice,
  Laird and Ware, §6.3 and the case studies of §8.8).
- **Missing**: 38 untracked sequences (32 with cue; three newts hold 23). They are left missing:
  the mixed models use the observed entries of each newt's series, the hidden Markov model runs
  the state through an untracked hour with no emission. This assumes that, given the newt's
  other hours and its cell, being untracked says nothing more about the distance. Sensitivity:
  the 38 set to 0 (a bound, as at stage 2).
- **Folds**: the 53 newts are split once into 10 folds, stratified by cell (seed 20261129),
  written by `R/01_prepare_data.R` to `data/derived/folds.csv`. Both stages use these folds.
- **Not used in the main models**: site (5 levels, 2 to 18 newts), arena (variance estimated at
  0 at stage 2), test day (8 sessions, also the cue batch), days since capture. Allocation is
  balanced within site and within day (stage 1), so none confounds the treatments; they enter a
  sensitivity analysis (section 4).

## 3. Model, shared by both stages

Four steps. A is the authors' model (stage 2, done; only its estimands on the cm scale are
added). B changes the mean structure and the dependence and keeps the authors' response. C
changes the treatment of the zeros. D changes the description of the response to two states.
Each step changes one thing, so a difference between two columns of the final table has one
cause.

**Mean structure, the same linear predictor in B, C and D.** For newt $i$ in colour $c$ with
cue indicator $f_i$:

$$\eta_{it} = b(t)^\top \big[\alpha_c + f_i\,(\gamma + \delta_c)\big], \qquad \delta_{\text{clear}} = 0 .$$

where

- $i$: the newt; $c = c(i)$: its water colour (clear, medium, dark); $t = 0..21$: hours from
  the start of the first sequence (15:30).
- $\eta_{it}$: the linear predictor of newt $i$ at hour $t$, before any random term. Its scale
  depends on the step: the mean of $\log_{10}(d+1)$ in B; the mean of $\ln d$ of a sequence
  with $d > 0$ in C; the logit of the probability of being active at $t$ after a low hour in D.
- $b(t) = (1,\ t,\ (t-8)_+,\ (t-13)_+)$: the four spline terms, with $(x)_+ = x$ if $x > 0$
  and 0 otherwise. $b(t)^\top a$ for a vector $a = (a_0, a_1, a_2, a_3)$ is the broken line
  $a_0 + a_1 t + a_2 (t-8)_+ + a_3 (t-13)_+$: value $a_0$ at 15:30, slope $a_1$ per hour in
  the evening, $a_1 + a_2$ in the night, $a_1 + a_2 + a_3$ in the morning.
- $\alpha_c = (\alpha_{c0}, \alpha_{c1}, \alpha_{c2}, \alpha_{c3})$, one vector per colour:
  the time curve of newts **without cue** in colour $c$. $\alpha_{c0}$ its level at 15:30,
  $\alpha_{c1}$ its slope per hour until lights off, $\alpha_{c2}$ the change of slope at
  lights off, $\alpha_{c3}$ the change of slope at lights on.
- $f_i$: 1 if newt $i$ received perch water, 0 if aged water.
- $\gamma = (\gamma_0, \gamma_1, \gamma_2, \gamma_3)$: the **cue effect in clear water**, as a
  broken line over the run: $b(t)^\top \gamma$ is the difference in $\eta$ between a newt with
  cue and one without, in clear water, at hour $t$. $\gamma_0$ is that difference at 15:30;
  $\gamma_1$ how fast it changes per hour in the evening; $\gamma_2$, $\gamma_3$ the changes of
  that rate at lights off and at lights on. Under M1 and M2 its time course is that of all
  three colours.
- $\delta_c = (\delta_{c0}, \delta_{c1}, \delta_{c2}, \delta_{c3})$ for medium and for dark
  water, zero for clear: **how the cue effect in colour $c$ differs from the cue effect in
  clear water**. $\delta_{c0}$: the difference at 15:30 (under M2 the only free element, so a
  constant difference over the whole run); $\delta_{c1}$, $\delta_{c2}$, $\delta_{c3}$: the
  differences in the three slope terms, that is in the time course. These eight numbers are
  the cue by colour interaction.
- Hence the cue effect in colour $c$ at hour $t$, on the scale of $\eta$, is
  $b(t)^\top(\gamma + \delta_c)$; on the scale of distance it is $R_c(t)$ of section 1, which
  also depends on the other parameters of the step (section 3b.2).

| structure | cue effect | fixed parameters |
|---|---|---|
| M0 | none ($\gamma = \delta = 0$): a time curve per colour | 12 |
| M1 | varies over the run, the same in the three colours ($\delta = 0$) | 16 |
| M2 | M1 plus a constant shift per colour (only the first element of $\delta_c$ free): colours differ in the size of the cue effect, not in its time course | 18 |
| M3 | free per colour: size and time course differ | 24 |

| element | A (authors) | B (intermediate) | C (two-part) | D (two states) |
|---|---|---|---|---|
| response | $\log_{10}(d+1)$, 1,128 rows | $\log_{10}(d+1)$, 1,128 rows | $z = 1[d = 0]$, 1,128 rows; $\ln d$ for the 1,056 with $d > 0$ | $d$, 1,128 rows, through a latent state per sequence |
| family | normal | normal | Bernoulli (logit); normal on $\ln d$ | state 1: 0 with probability $\pi_0$, otherwise log-normal; state 2: log-normal |
| fixed part | 132 cell means | $\eta_{it}$ | zero part: colour + cue + $t$ (5 parameters); positive part: $\eta_{it}$ | $\eta_{it}$ on the logit of the probability of the active state; colour × cue on the mean of the active state |
| random part | intercepts: arena, site, newt | newt intercept; AR(1) within newt; residual | zero part: newt intercept; positive part: as B | newt intercept in $\eta$; first-order Markov chain for the state |
| stage 3 | glmmTMB (stage 2 refit) | `glmmTMB(y ~ 0 + X + (1 \| newt) + ar1(0 + slot_f \| newt))`, gaussian, ML | two glmmTMB fits: `binomial` with `(1 \| newt)`; gaussian on $\ln d$ as B | — |
| stage 4 | — | `stan/normal_spline_ar1.stan` | `stan/twopart_lognormal_spline_ar1.stan` | `stan/hmm2_spline_transitions.stan` |
| estimands | E1–E3 | E1–E3, E5 | E1–E6 | E1–E6 |

Choices inside the table, each for Alberto to overrule before S1:

1. **B keeps the authors' response**, so that A against B shows what the 132 cell means and the
   missing serial correlation do, with the family untouched.
2. **C is a two-part log-normal model, fitted in glmmTMB as two models**, not through a hurdle
   family. The two parts share no parameter, so the likelihood factorises and two fits are the
   hurdle model exactly. glmmTMB's own `lognormal` family holds the SD constant on the data
   scale (its variance function is $\phi^2$; checked in glmmTMB 1.1.10), which is not the
   log-normal of the Stan program; a normal model on $\ln d$ is, and it is the linear mixed
   model of Fitzmaurice, Laird and Ware with the covariance of §7.4 and §8. Log-normal and not
   gamma because the positive part then has a multivariate normal marginal for each newt:
   stage 4 integrates the newt effect and the AR(1) path analytically, and the density of a
   left-out newt is exact. Gamma is a sensitivity analysis (section 4).
3. **Random part**: newt intercept, AR(1), residual, as the planned structure. Random spline
   slopes per newt (point (g) of 2026-11-27) are tried at stage 3 and compared with it
   (Alberto, 2026-11-29, who does not expect them to do well); the comparison and the rule that
   decides which structure goes on are in section 4. Claude's reservation, recorded: with 22
   hours per newt and an AR(1) term the slopes are weakly separated from the serial
   correlation, and variances at the boundary are likely.
4. **Zero part of C is small on purpose**: 72 zeros in 26 newts do not carry a spline by cell.
   Additive colour, cue and linear time; the newt intercepts of the two parts are independent.
5. **D puts the covariates on the transitions** (Alberto, 2026-11-28) through one linear
   predictor and one persistence parameter, not one predictor per transition:
   $\operatorname{logit}\Pr(S_{it} = 2 \mid S_{i,t-1} = s) = \eta_{it} + u_i + \kappa\,1[s = 2]$.
   The mean of the active state depends on the cell and not on time; the low state is common to
   all cells.

For A, B and C the estimands are closed forms of the parameters, section 3b.2; for D they come
from the forward recursion of the state probabilities.

## 3b. The models in notation (draft of the public section "The models, written out")

### 3b.1 What the paper fits

From the Methods: mixed models with a triple interaction of water colour, cue and time
sequence, the last "coded as a factor"; arena and newt nested in site as random factors; normal
errors for distance after a log(x + 1) transformation. From the script, the base of the
logarithm is 10. In notation, for newt $i$ at slot $k$:

$$y_{ik} = \log_{10}(d_{ik} + 1) = \mu_{c(i),f(i),k} + a_{\text{arena}(i)} + s_{\text{site}(i)} + b_i + \varepsilon_{ik},$$

where

- $i$: the newt; $k = 1..22$: the slot, a label with no order in this model; $c(i)$, $f(i)$:
  the colour and the cue of newt $i$.
- $d_{ik}$: the distance (cm) of newt $i$ in slot $k$; $y_{ik}$: the response as analysed.
- $\mu_{cfk}$: the mean of $y$ for colour $c$, cue $f$ and slot $k$, for a newt with all random
  terms at zero; 3 × 2 × 22 = 132 of them, written by the authors as main effects, two-way
  terms and 42 three-way terms.
- $a_{\text{arena}(i)}$: the deviation shared by the newts tested in the same arena position;
  $s_{\text{site}(i)}$: by the newts caught in the same pond; $b_i$: the deviation of newt $i$
  over its whole run. Each normal with mean 0 and its own SD.
- $\varepsilon_{ik}$: what is left for the sequence, normal with mean 0 and one SD, independent
  between the slots of the same newt.

The four SDs were estimated at stage 2 as 0.000 (arena), 0.212 (site), 0.380 (newt), 0.750
(residual). Reported: nothing of this. Table 1 gives the likelihood ratio test of the 42 three-way
parameters; Table S2 gives $\hat\mu_{c,\text{fish},k} - \hat\mu_{c,\text{no fish},k}$ and the
colour differences, slot by slot.

What $\mu_{cfk}$ is: the mean of $\log_{10}(d + 1)$ in one cell at one hour, for a newt with all
random effects at zero; 132 of them, estimated from 8 or 9 newts each. A difference of two is the
log of a ratio of shifted geometric means, $(\tilde d_1 + 1)/(\tilde d_0 + 1)$; it is not a
ratio of mean distances, and the "+ 1" matters where distances are small. What the paper reads
them as: "reduced" or not, by slot, from $P < 0.05$. What they hide: $\varepsilon_{ik}$ is taken
as independent between consecutive hours of one newt (stage 2: lag-1 correlation 0.39); one SD
for all sequences (stage 2: 0.81 to 0.44 across fitted values); the 72 exact zeros; and time has
no order, so no parameter or function of parameters in the model means "earlier".

| where | $H_0$ in symbols | was $H_0$ the question? | what the number hides |
|---|---|---|---|
| Table 1, three-way term, 42 df | $\mu_{cfk} = \mu + \text{(all main effects and two-way terms)}$: the 132 means are additive up to two-way interactions | no: the question is how the cue effect differs between colours and when; "not additive in some way" is not an answer to it | which of the 42 directions departs, by how much; the independence the test assumes (P = 0.0013; 0.019 with an AR(1) term, stage 2) |
| Results, fish against no fish, 66 per response | $\mu_{c,\text{fish},k} = \mu_{c,\text{no fish},k}$, one slot and colour at a time | no: a slot is not a hypothesis; the claim is about the pattern over slots | the estimate behind each asterisk (in Table S2 only); no adjustment over the 66; "significant here, not there" is not a test of a difference in timing |
| Results, colour pairs, 132 per response | $\mu_{cfk} = \mu_{c'fk}$ | no | as above; adjusted over three pairs within a slot only |
| Methods, DHARMa tests | residuals uniform; dispersion 1 | a model check, fine in itself | pooled over all sequences, it does not see the zeros or the SD that changes with the fitted value (stage 2: P = 0.26) |

### 3b.2 What this review fits

**B.** $y_{it} = \log_{10}(d_{it} + 1) = \eta_{it} + u_i + w_{it} + \varepsilon_{it}$, with
$u_i \sim \mathrm N(0, \tau^2)$; $w_{i\cdot}$ a stationary AR(1) process with SD $\omega$ and
correlation $\rho$ per hour, so $\operatorname{cor}(w_{it}, w_{it'}) = \rho^{|t - t'|}$ across
untracked hours too; $\varepsilon_{it} \sim \mathrm N(0, \sigma^2)$,

where

- $y_{it}$: the authors' response, $d_{it}$ being the distance (cm) of newt $i$ in the
  sequence at hour $t$; $\eta_{it}$: the mean structure of section 3.
- $u_i$: how far newt $i$ is, over its whole run, above or below the curve of its cell;
  $\tau$: the SD of that between newts.
- $w_{it}$: a deviation of newt $i$ that carries over from one hour to the next; $\omega$: its
  SD; $\rho$: the correlation between its values one hour apart ($\rho^2$ two hours apart).
- $\varepsilon_{it}$: what is left, independent from hour to hour; $\sigma$: its SD.
- $J$: a matrix of ones; $R(\rho)$: the matrix with $\rho^{|t-t'|}$ in row $t$, column $t'$;
  $I$: the identity. $v^2$: the total variance of a sequence around $\eta$.

Marginally the observed
hours of a newt are multivariate normal with mean $\eta_i$ and covariance
$\tau^2 J + \omega^2 R(\rho) + \sigma^2 I$. With $v^2 = \tau^2 + \omega^2 + \sigma^2$,

$$m_{cf}(t) = 10^{\eta_{cf}(t)}\, \exp\!\big(\tfrac12 (\ln 10)^2 v^2\big) - 1 .$$

The same formula with $\mu_{cfk}$ and the four variances of 3b.1 gives the estimands of A.

**C.** Zero part: $\operatorname{logit}\Pr(d_{it} = 0) = \zeta_0 + \zeta_{c} + \zeta_f f_i +
\zeta_t\, t/10 + q_i$, $q_i \sim \mathrm N(0, \tau_z^2)$. Positive part, for $d_{it} > 0$:
$\ln d_{it} = \eta_{it} + u_i + w_{it} + \varepsilon_{it}$ as in B. Then

$$m_{cf}(t) = \big(1 - \pi_{cf}(t)\big)\, \exp\!\big(\eta_{cf}(t) + \tfrac12 v^2\big), \qquad
\pi_{cf}(t) = \int \operatorname{logit}^{-1}(\zeta^\top x_{cf}(t) + q)\, \mathrm N(q \mid 0, \tau_z^2)\, dq ,$$

the integral by Gauss–Hermite quadrature (21 nodes) in both stages,

where

- $\operatorname{logit}(p) = \ln\frac{p}{1-p}$: the log odds of a probability $p$;
  $\operatorname{logit}^{-1}(x) = \frac{1}{1 + e^{-x}}$: its inverse, which turns a value $x$ on
  the log-odds scale (any real number) back into a probability between 0 and 1.
- $\zeta_0$: the logit of the probability of a zero for a newt in clear water, without cue, at
  15:30, with $q_i = 0$; $\zeta_c$: the shift for medium and for dark water (0 for clear);
  $\zeta_f$: the shift with the cue; $\zeta_t$: the change over ten hours of the run.
  $\zeta^\top x_{cf}(t)$ is their sum for cell $(c, f)$ at hour $t$.
- $q_i$: the propensity of newt $i$ to stay still for a whole sequence; $\tau_z$: its SD
  between newts. Independent of $u_i$.
- $\eta_{it}$, $u_i$, $w_{it}$, $\varepsilon_{it}$, $\tau$, $\omega$, $\rho$, $\sigma$, $v^2$: as
  in B, now for $\ln d$ of the sequences with $d > 0$.
- $\pi_{cf}(t)$: the probability of a zero for a new newt of cell $(c, f)$ at hour $t$,
  averaged over newts; $\exp(\eta_{cf}(t) + v^2/2)$: the mean distance of a sequence that is
  not a zero.

**D.** States $S_{it} \in \{1 \text{ (low)}, 2 \text{ (active)}\}$.

$$\Pr(S_{i1} = 2) = \operatorname{logit}^{-1}(\eta_{i1} + u_i + \kappa_0), \qquad
\Pr(S_{it} = 2 \mid S_{i,t-1} = s) = \operatorname{logit}^{-1}(\eta_{it} + u_i + \kappa\, 1[s = 2]),$$

$u_i \sim \mathrm N(0, \tau^2)$. Emissions: in state 1, $d = 0$ with probability $\pi_0$,
otherwise $\ln d \sim \mathrm N(\mu_1, \sigma_1^2)$; in state 2, $\ln d \sim \mathrm N(\mu_1 +
g_{cf}, \sigma_2^2)$ with $g_{cf} > 0$ for the six cells, which orders the states and fixes the
labels; a zero has probability 0 in state 2; an untracked sequence has emission 1 in both
states. Under M0 $g$ depends on colour only, under M1 on colour and cue additively (on the log
of $g$), under M2 and M3 on the six cells. The likelihood of a newt is the forward algorithm
with a transition matrix per hour, written by hand in the Stan program: `hmm_marginal` of Stan
2.36 takes one transition matrix for the whole series (checked in the pinned CmdStan). With
$p_t(u)$ the probability of the active state at $t$ for a newt with effect $u$,

$$p_1 = \operatorname{logit}^{-1}(\eta_1 + u + \kappa_0), \quad
p_t = (1 - p_{t-1}) \operatorname{logit}^{-1}(\eta_t + u) + p_{t-1} \operatorname{logit}^{-1}(\eta_t + u + \kappa),$$

$$m_{cf}(t) = \int \Big[(1 - p_t(u))(1 - \pi_0)\, e^{\mu_1 + \sigma_1^2/2} + p_t(u)\, e^{\mu_1 + g_{cf} + \sigma_2^2/2}\Big] \mathrm N(u \mid 0, \tau^2)\, du ,$$

by the same quadrature. The time-varying cue effect $R_c(t)$ is therefore a derived quantity. In the three equations,

where

- $S_{it}$: the state of newt $i$ in the sequence at hour $t$, not observed: 1 low (still or
  nearly so), 2 active. $s$: the state at the hour before, 1 or 2.
- $\operatorname{logit}^{-1}(x) = \frac{1}{1 + e^{-x}}$: the inverse logit, as in C. What is
  inside the brackets is on the log-odds scale; the function turns it into the probability of
  the active state. $x = 0$ gives 0.5, $x = 2$ gives 0.88, $x = -2$ gives 0.12.
- $1[s = 2]$: the indicator, 1 when the newt was active the hour before and 0 when it was low,
  so that $\kappa$ is added only after an active hour.
- $\eta_{it}$: the mean structure of section 3, here the logit of the probability that a newt
  with $u_i = 0$ is active at $t$ when it was low the hour before.
- $u_i$: the propensity of newt $i$ to be active, over its whole run; $\tau$: its SD between
  newts.
- $\kappa$: persistence. How much higher the logit of being active at $t$ is when the newt was
  active the hour before than when it was low; 0 means the previous hour tells nothing.
- $\kappa_0$: the same kind of shift for the first sequence, which has no previous hour.
- $\pi_0$: the probability that a low sequence has a distance of exactly 0.
- $\mu_1$, $\sigma_1$: mean and SD of $\ln d$ in a low sequence that is not 0.
- $g_{cf}$: how far the mean of $\ln d$ of an active sequence is above that of a low one, in
  cell $(c, f)$; $e^{g_{cf}}$ is the ratio of the two medians. $\sigma_2$: the SD of $\ln d$ in
  an active sequence.
- $p_t(u)$: the probability that a newt with effect $u$ is active at hour $t$, whatever it did
  before; the recursion carries it forward one hour at a time.
- $m_{cf}(t)$: mean distance of a low sequence times the probability of being low, plus mean
  distance of an active sequence times the probability of being active, averaged over newts.
E4 in D: $1 - \int p_t(u)\,\mathrm N(u)\,du$ by cell, and $e^{g_{c,\text{fish}} -
g_{c,\text{no fish}}}$. E5 in D: $\kappa$, and the expected length of an active bout at the
mean of $\eta$.

**E4 and E5 as the programs compute them** (v1.5; the quantities are those of section 1, written
out when the generated quantities were coded). In C:

$$\Delta^{0}_c(W) = \bar\pi_{c,\text{fish}}(W) - \bar\pi_{c,\text{no fish}}(W), \qquad
R^{+}_c(W) = \frac{\bar m^{+}_{c,\text{fish}}(W)}{\bar m^{+}_{c,\text{no fish}}(W)}, \qquad
m^{+}_{cf}(t) = \exp\!\big(\eta_{cf}(t) + \tfrac12 v^2\big),$$

where

- $c$, $f$, $t$, $W$: colour, cue, hour of the run and window, as in section 1; a bar with
  $(W)$ is the mean over the slots of $W$, as for $\bar m_{cf}(W)$.
- $\pi_{cf}(t)$: the probability of a zero for a new newt of cell $(c, f)$ at hour $t$, as in C
  above; $\Delta^{0}_c(W)$: the cue effect on that probability in colour $c$, a difference of
  probabilities (`zero_difference` in the program).
- $m^{+}_{cf}(t)$: the mean distance (cm) of a sequence that is not a zero; $\eta_{cf}(t)$ and
  $v^2$ as in C above (`m_positive`).
- $R^{+}_c(W)$: the cue effect on the distance of the sequences that are not zeros, a ratio of
  window means (`R_positive`).

In D:

$$\Delta^{\text{low}}_c(W) = \bar p_{c,\text{no fish}}(W) - \bar p_{c,\text{fish}}(W), \qquad
R^{\text{act}}_c = e^{\,g_{c,\text{fish}} - g_{c,\text{no fish}}}, \qquad
L = \frac{1}{1 - \operatorname{logit}^{-1}(\bar\eta + \kappa)},$$

where

- $p_{cf}(t) = \int p_t(u)\,\mathrm N(u \mid 0, \tau^2)\,du$: the probability of the active
  state for a new newt of cell $(c, f)$ at hour $t$, with $p_t(u)$ the recursion of D above
  (`p_active`); $\bar p_{cf}(W)$ its mean over the slots of $W$.
- $\Delta^{\text{low}}_c(W)$: the cue effect on the probability of the low state in colour
  $c$, with cue minus without, a difference of probabilities (`low_difference`).
- $g_{cf}$: as in D above; $R^{\text{act}}_c$: the ratio of the median distance of an active
  sequence with cue to that without, in colour $c$ (`R_active`).
- $\operatorname{logit}^{-1}$, $\kappa$: as in D above; $\bar\eta$: the mean of $\eta_{cf}(t)$
  over the 132 cells and hours.
- $L$: the expected number of consecutive active sequences (hours) once a newt is active, for
  a newt with $u = 0$ at the mean of $\eta$ (`bout_length`); $L = 1$ means no persistence
  beyond one sequence.

Limitations, stated in advance. All steps: $t$ is clock time and time since the cue at once;
knots at the light changes may not be where the response changes, and one line over the first
eight hours is a coarse description of a fading effect (sensitivity: more knots, section 4);
8 or 9 newts per cell; untracked hours assumed uninformative. B: the "+ 1" and the single SD of
the authors' model remain. C: the 485 low non-zero sequences stay in the positive part, whose
log is bimodal within cells (block Q), so $v^2$ is inflated and the absolute means
$m_{cf}(t)$, which carry $e^{v^2/2}$, are fragile; the ratios E1–E3 are less so, the factor
being common to both arms. D: two states are a description, not a finding; the active state's
mean does not vary over the run; dependence beyond the previous hour goes through $u_i$ only;
the priors on the two emission locations were written after block Q.

### 3b.3 Parameters side by side (feeds the H3 table)

| symbol | the paper | this review | read as |
|---|---|---|---|
| $\mu_{cfk}$, 132 | not reported | replaced by $\eta_{cf}(t)$: 24 parameters under M3 | the time curve of each cell, on the scale of the step |
| three-way term | LR 75.113 (text), 75.209 (Table 1), 42 df | $\delta_c$: 8 parameters; summarised by E2 and E3a | how the cue effect differs between colours, in size and in time course |
| $\mu_{c,\text{fish},k} - \mu_{c,\text{no fish},k}$ | Table S2, 66 slot-wise values, log10 scale, read by asterisk | $R_c(W)$, $R_c(t)$ (E1, E3b) | ratio of mean distance with and without cue, per window and as a curve |
| timing | none; position of asterisks | $F_c$ and its contrasts (E3a); $t^*_c$ (E3b) | whether the reduction fades or builds over the run, and whether colours differ in that |
| SDs of arena, site, newt, residual | not reported (stage 2: 0.000, 0.212, 0.380, 0.750) | $\tau$, $\omega$, $\rho$, $\sigma$ (B, C); $\tau$, $\kappa$ (D) | between-newt spread; how far one hour tells the next |
| zeros | inside $\log_{10}(0 + 1) = 0$ | $\pi_{cf}(t)$ (C); $\pi_0$ and the low state (D) | how often a newt does not move at all |
| — | not in the model | $g_{cf}$, $\mu_1$, $\sigma_1$, $\sigma_2$ (D) | distance in a low and in an active half hour |

### 3b.4 Causal structure of the question (computed in `review.qmd`, not drawn)

Every edge carries its source: **P** stated by the paper, **D** standard for the design, **A**
assumed here. The diagram is a statement about the structure of the problem, not about what the
authors believe.

```r
dag {
  Colour   [exposure]   # humic acid concentration, randomised
  Cue      [exposure]   # perch water or aged water, randomised
  Activity [outcome]    # distance in a sequence
  Light                 # light reaching the newt in the water; not measured
  Chem                  # chemical action of humic substances; not measured
  Detect   [latent]     # cue perceived by the newt
  Time                  # hours of the run: clock, time since handling, time since the cue
  Diel                  # phase of the daily rhythm and of the light regime
  Handling              # recovery from handling
  CueConc               # cue left in the water
  Batch                 # test day and its cue water
  Newt                  # site, body size, experience with fish
  Tracked  [adjusted]   # sequence tracked; the analysis keeps Tracked = 1
  Colour -> Light     Colour -> Chem
  Light -> Activity   Chem -> Detect      Chem -> Activity
  Cue -> Detect       Detect -> Activity
  Time -> Diel        Time -> Handling    Time -> CueConc
  Diel -> Activity    Handling -> Activity  CueConc -> Detect
  Batch -> Detect     Batch -> Activity   Newt -> Activity
  Activity -> Tracked Colour -> Tracked
}
```

| edge | source | note |
|---|---|---|
| Colour → Light, Light → Activity | P | the paper's reading: darker water, lower visibility |
| Colour → Chem, Chem → Detect | P / A | the Discussion cites impaired olfaction with dissolved organic carbon; that it acts here is assumed |
| Chem → Activity | A | a direct effect of humic substances on the animal |
| Cue → Detect → Activity | the hypothesis | the response to perceived risk |
| Time → Diel, Handling, CueConc | D | three functions of one variable: every run starts at 15:30 |
| CueConc → Detect | P | cue half-lives quoted in the Methods |
| Batch → Detect, Batch → Activity | A | one cue tank; each day's arenas share a batch |
| Activity → Tracked, Colour → Tracked | A | a still or hidden newt is harder to track; tracking in dark water was not validated |

What the structure says, to be confirmed by dagitty in the review chunk: Colour and Cue are
randomised, so their total effects on Activity need no adjustment; Light and Chem are both
unmeasured mediators of Colour, so "visual" against "chemical" is not identified by any
analysis of these data; conditioning on Tracked, a descendant of Activity and a child of
Colour, can bias both contrasts (with Tracked adjusted dagitty returns no valid adjustment
set for either exposure, checked 2026-11-29; 32 of the 38 untracked sequences are with cue, so
the edge Cue → Tracked may be needed too, and the review computes both versions). What a graph cannot
show: Diel, Handling and CueConc are deterministic functions of Time, so the time course of the
cue effect cannot be assigned to any one of them; that the interaction of Colour and Cue is the
estimand, which a graph has no notation for.

### 3b.5 DAGs of the stage 4 programs

One graph per program with `lib/model_dag.R` (skill `dagify`, convention of Levy and Mislevy),
drawn in `review.qmd` (chunk `fig-model-dags-p003`) from the programs written at S3. The design
matrix is data (`X`, the 132 cells, built in R for M0–M3), so one program serves the four mean
structures. Nodes, each a line of the file; D is drawn in two panels.

| program | prior constants | parameters | covariates | derived | data |
|---|---|---|---|---|---|
| `normal_spline_ar1.stan` | of `beta` by kind of column; of the three SDs; of `rho` | `beta`, `tau`, `omega`, `sigma`, `rho` | `X` | `eta`, `covariance` (Σ), `v2`, `m`, `R` and `Q`, `F` and `G` | `y` |
| `twopart_lognormal_spline_ar1.stan` | as B; of `zeta`; of `tau_z`; of `z_q` | as B; `zeta`, `tau_z`, `z_q` | `X`, `Z` | as B; `logit_zero`, `q`, `pi_zero` | `y` (ln d, d > 0), `is_zero` |
| `hmm2_spline_transitions.stan`, likelihood | of `beta`; of `kappa` and `kappa_0`; of `tau`; of `z_u`; of `pi_0`; of `mu_1`; of `sigma_1` and `sigma_2`; of `lambda` | `beta`, `kappa_0`, `kappa`, `tau`, `z_u`, `pi_0`, `mu_1`, `sigma_1`, `sigma_2`, `lambda` | `X`, `X_g` | `eta`, `u`, `g` | `distance` |
| the same, estimands | — | `kappa_0`, `kappa`, `tau`, `pi_0`, `mu_1`, `sigma_1`, `sigma_2` | — | `eta`, `g`, `p_active`, `m`, `R` and `Q`, `F` and `G` | — |

Left out of the graphs: sizes and switches, the fold of a newt, the quadrature nodes, `m_window`,
`R_hour`, `t_star`, the E4 and E5 quantities, `log_lik`, the simulated series.

## 4. Stage 3 specifics (frequentist)

- R 4.4.3, glmmTMB 1.1.10, maximum likelihood (not REML: mean structures are compared;
  Fitzmaurice, Laird and Ware, §7.5). Steps B and C under M0–M3; A from the stage 2 refit.
- Intervals: Wald for coefficients. Estimands: 10,000 draws from the multivariate normal of all
  parameters, variance parameters included (`vcov(fit, full = TRUE)`, seed 20261129), each draw
  pushed through the formulas of 3b.2; percentile intervals. The two parts of C are drawn
  independently.
- Comparison of mean structures (E6): log-likelihood, number of parameters, AIC, BIC with
  $n = 53$ newts and with $n$ = rows both stated, and the 10-fold score below.
- **Scores for left-out newts**, the 10 folds of section 2, both stages:
  - *log score*, within a response scale only: the joint density of the left-out newt's series,
    random effects integrated out. A against B (both $\log_{10}(d+1)$); C against D (both
    distance with a point mass at 0).
  - *CRPS*, across all four steps: the continuous ranked probability score of each left-out
    sequence against the model's predictive distribution for a new newt, on the
    $\log_{10}(d+1)$ scale (and on the cm scale beside it), from 2,000 simulated series per
    fold. It is a proper score for a distribution with a point mass, which the log score is
    not across A–B and C–D (point (e) of 2026-11-27: likelihoods on different scales are not
    compared as they are).
  - RMSE of the predicted mean on the $\log_{10}(d+1)$ scale, for continuity with stage 2.
- **Random structures compared**, under M3, for B and for the positive part of C, before the
  mean structures are compared (Fitzmaurice, Laird and Ware, ch. 8 and §7.5; maximum
  likelihood, the mean structure being the same in the four):

  | structure | random part | covariance parameters |
  |---|---|---|
  | R0 | newt intercept, residual (the authors' kind of random part, on the spline mean) | 2 |
  | R1 (planned) | newt intercept, AR(1), residual | 4 |
  | R2 | newt intercept and random slopes on $t$, $(t-8)_+$, $(t-13)_+$, unstructured 4 × 4; residual | 11 |
  | R3 | R2 plus AR(1) | 13 |

  Reported for each: convergence, variances at the boundary, log-likelihood, AIC, the 10-fold
  log score and CRPS; BIC is printed and not used (§7.5). If R2 or R3 does not converge or has
  a Hessian that is not positive definite, it is refitted once with a diagonal covariance of
  the random effects (5 and 7 parameters) and reported as such. **Rule:** R1 goes on to
  everything else in both stages unless R2 or R3 converges with a positive-definite Hessian
  and has a 10-fold log score above R1's by at least twice the standard error of the
  difference (paired over newts), in B and in C alike; in that case the better of the two
  replaces R1 in the frequentist fits and in the two Stan programs (the newt's series stays
  multivariate normal, with $Z D Z^\top$ added to the covariance, and $v^2$ in the formulas of
  3b.2 becomes a function of $t$), and section 7 records it. The hidden Markov model is not
  affected. R0 is the reference of the comparison and cannot replace R1: it shows what the
  serial correlation and the slopes each add to a plain random intercept (stage 2, on the
  authors' mean structure: likelihood ratio 215.9 on 2 df for the AR(1) term); if R1 does not
  beat R0 here, that is reported as it is and Alberto decides. E1 and E2 for the evening
  window and E3a are reported under the four structures whatever the rule gives.
- Diagnostics: residuals decorrelated by the fitted covariance (Cholesky), against fitted
  values in the five bands of block Q and against $t$; their autocorrelation within newt;
  Q-Q plot. Adequacy of the spline: M3 against the same model with 132 cell means, by AIC and
  the 10-fold scores.
- Sensitivity, on C under M3 unless said: (a) the 38 untracked sequences as zeros; (b) knots at
  $t$ = 4, 8, 13, 17 (the two eight-hour segments halved), and a natural cubic spline with the
  planned knots; (c) random intercepts for site and test day, days since capture as a
  covariate; (d) positive part as a gamma model with log link, same structure; (e) zero part
  with the cue by colour term. Each reports E1 and E2 for the evening window and E3a, nothing
  else.
- Parallel runs for the folds: worker processes, `P003_CORES`, as in `R/05`.

## 5. Stage 4 specifics (Bayesian)

- Priors, on the natural-log scale of C; B uses the same divided by $\ln 10$. Written before
  any fit; the locations of the intercepts use what block Q showed and say so. Since v1.6 the
  priors of the spline coefficients are set on the values of each broken line at four hours of
  the run, not on its level and slope terms (section 7 says why and what the first version
  was):

  $$\nu_a(s) = b(s)^\top a, \qquad s \in \{0, 8, 13, 21\}, \qquad
  a \in \{\alpha_{\text{clear}}, \alpha_{\text{medium}}, \alpha_{\text{dark}}, \gamma,
  \delta_{\text{medium}}, \delta_{\text{dark}}\},$$

  where

  - $a$: one of the six vectors of four coefficients of section 3 (the curve without cue of a
    colour, the cue effect in clear water, the difference of the cue effect in medium or dark
    water);
  - $b(s)$: the spline basis of section 3 at hour $s$; $s$: the start of the run (15:30), the
    two knots (lights off, lights on) and the last sequence;
  - $\nu_a(s)$: the value of the broken line $a$ at hour $s$, on the scale of $\eta$. The
    four values and the four coefficients of a line determine each other (a linear change of
    variables, so the prior on the values is a prior on the coefficients with no correction
    term). Between two of the four hours the line is the straight segment between its values.
    Under M2 a $\delta_c$ has its level alone, which is its value at every hour.

  | parameter | prior | scale it implies |
  |---|---|---|
  | $\nu_{\alpha_c}(s)$, each of the four hours (B, C) | N(ln 100, 2), independent | 100 cm, a factor 7 either way at 1 SD, at every hour; a slope of the evening has SD 0.35 per hour |
  | $\nu_\gamma(s)$, $\nu_{\delta_c}(s)$, each of the four hours | N(0, 1.5), independent | a cue ratio between 1/20 and 20 at 2 SD, at every hour; a slope of the evening has SD 0.27 per hour |
  | $\tau$, $\omega$, $\sigma$, $\tau_z$, $\sigma_1$, $\sigma_2$ | half-N(0, 1.5) | |
  | $\rho$ | Uniform(−1, 1) | |
  | $\zeta_0$ | N(−3, 1.5) | 5 % zeros at the centre |
  | $\zeta_c$, $\zeta_f$, $\zeta_t$ | N(0, 1) | |
  | D: $\nu_{\alpha_c}(s)$, each of the four hours | N(0, 1.5), independent | probability of becoming active from 5 % to 95 % at 2 SD, at every hour |
  | D: $\nu_\gamma(s)$, $\nu_{\delta_c}(s)$ | as above, on the logit scale | |
  | D: $\kappa$, $\kappa_0$ | N(0, 2) | persistence not assumed |
  | D: $\tau$ | half-N(0, 1.5) | |
  | D: $\pi_0$ | Beta(1, 4) | |
  | D: $\mu_1$ | N(ln 50, 1) | low sequences of tens of cm (block Q) |
  | D: $g_{cf}$ | LogNormal(ln 3, 0.5) | active 20 times low at the median; 3 to 3,500 times at 2 SD |

  Prior predictive check before any posterior (S3): $m_{cf}(t)$ mostly between 1 and 10,000 cm
  (the largest observed distance is 4,889), $R_c(W)$ between 0.01 and 100, share of zeros and
  of sequences above 100 cm not concentrated at 0 or 1. A prior that fails is changed before
  the posterior runs and logged in section 7.
- Sampler: 4 chains, 1,000 warmup, 1,000 sampling, `adapt_delta` 0.95, seed 20261129 plus a run
  index, via `run_model.sh` (switches for the data file, the fold and `--prior-only`).
  B and C: newt effect and AR(1) path of the normal part integrated analytically
  (multivariate normal per newt); $q_i$ and, in D, $u_i$ sampled, non-centred.
- Runs: full data, B under M3, C and D under M0–M3 (9); the same on each of the 10 folds (90).
- Left-out newts: in generated quantities, the joint density of each left-out newt's series
  with its effect integrated out (analytically for the normal part, 21-node quadrature for
  $q_i$ and $u_i$), and a simulated series for the CRPS. WAIC and PSIS-LOO from the full fits,
  one term per newt on the same integrated likelihood, with the Pareto $k$ values, beside the
  10-fold score (point (e)).
- **The three conditions under which D is the primary model** (Alberto, 2026-11-28), as
  thresholds, all on M3:
  1. *Sampling.* In the full fit and in each of the 10 fold fits: no divergent transition; if
     any appears, one rerun at `adapt_delta` 0.99 is allowed and logged, and a divergence at
     0.99 fails the condition. R-hat below 1.01 and bulk and tail ESS above 400 for every
     parameter and every estimand; E-BFMI above 0.3; fewer than 1 % of iterations at the
     maximum tree depth.
  2. *Prediction.* The 10-fold log score of D minus that of C, summed over the 53 newts, is
     positive and at least twice its standard error (paired over newts).
  3. *Posterior predictive.* On 1,000 replicated datasets from the full fit (same newts, same
     untracked hours): the observed value lies inside the central 95 % of the replicates for
     both T1, the bimodality coefficient $(g_1^2 + 1)/(g_2 + 3(n-1)^2/((n-2)(n-3)))$ of the
     non-zero $\log_{10}$ distances ($g_1$ skewness, $g_2$ excess kurtosis), and T2, the lag-1
     autocorrelation of $\log_{10}(d+1)$ within newt (centred on the newt's mean, pooled over
     consecutive tracked pairs). The observed T1 and T2 are computed in S1, before any fit.

  If the three hold, the review's conclusions rest on D, with C in both engines beside it. If
  any fails, they rest on C with the spline, in both engines, and the review reports which
  condition failed and D's results as they are. The same three are computed for C and
  reported; they decide nothing for C. Also reported, deciding nothing: share of zeros, share
  of sequences above 100 cm by cell and window, SD within cell against the share above 100 cm.
- Sensitivity: cue-term priors with twice and with four times the SD (C and D, M3; since
  v1.7, section 7); D with a common active-state mean ($g$ not by cell).

## 6. Comparison table planned for `review.qmd`

Rows: E1 (evening, by colour), E2 (evening), E3a (three $F_c$ and two contrasts). Columns: the
paper (no value: none is reported; its reading, quoted), A on the cm scale (stage 2 model),
stage 3 B, stage 4 B, stage 3 C, stage 4 C, stage 4 D, and the H3 reading sentence; the model
that carries the conclusion is marked. A second table: the scores (AIC, BIC, WAIC, PSIS-LOO,
10-fold log score, CRPS) by step and mean structure. A third: the three conditions with their
observed values.

Expected, so that a surprise is recognised: stage 3 and stage 4 agree closely for B and for C
(1,128 rows against weak priors; the cue-term prior N(0, 1.5) can pull a dark-water evening
ratio near 0.1 towards 1 by a few percent, and the wide-prior run measures it). A difference
between stage 3 C and stage 4 C beyond that is a coding difference and is resolved before
anything is read. A against B: wider intervals in B (serial correlation). C against D: similar
ratios, different absolute means. A difference between C and D is a difference of model, not
of engine, both being read in Stan.

## 7. Deviations from this plan
| date | what changed | why |
|---|---|---|
| 2026-11-29 (v1.1, before any fit) | Every displayed equation is followed by "where" and a list describing each symbol: the estimands of section 1 (now displayed; the contrasts of E2 and E3a named $Q_c$ and $G_c$), the mean structure of section 3, the paper's model in 3b.1, B, C and D in 3b.2. No model, estimand, prior, threshold or rule changed | Alberto, reading the render of v1.0: an equation is followed at once by the description of each of its elements |
| 2026-11-29 (v1.2, before any fit) | The lists under C and D in 3b.2 now define $\operatorname{logit}$, $\operatorname{logit}^{-1}$, the indicator $1[s = 2]$ and $s$. Nothing else changed | Alberto, reading D: the inverse logit was used without a description |
| 2026-11-30 (v1.3, S1, before any fit of B, C, D) | **Folds.** The check of S1 "every cell in each fold" cannot be met: the cells hold 8 or 9 newts and there are 10 folds. Kept: 10 folds, stratified by cell, seed 20261129. The check becomes: folds of 5 or 6 newts, at most one newt of a cell in a fold (so a fold lacks at most one cell, and every training set holds at least 7 newts of each cell). Three folds hold the six cells, seven hold five | An error of the plan (Claude), found when the folds were built. The alternative, 8 folds with every cell in each, changes decision (7) of 2026-11-29 and is Alberto's to choose |
| 2026-11-30 (v1.3, S1) | **Draws of the parameters (section 4).** A random-effect SD estimated below 0.001 is held at its estimate and its parameter is not drawn; the other parameters are drawn from their block of `vcov(fit, full = TRUE)`. In A this is the arena SD (0.00004; standard error of its log about 2,000); 135 of 136 parameters are drawn. The same rule will apply to any variance at the boundary in S2 | A normal draw of a log SD with that standard error gives infinite variances; the likelihood does not depend on the parameter there |
| 2026-11-30 (v1.3, S1) | **T1 and T2 made exact (section 5, condition 3).** T1: $g_1$ and $g_2$ are the sample skewness and excess kurtosis with the small-sample correction (the form that goes with the term $3(n-1)^2/((n-2)(n-3))$). T2: the Pearson correlation over the pooled pairs of consecutive tracked hours, as in block O of stage 2. The functions are in `R/01_prepare_data.R`; stage 4 uses the same two | The plan named the statistics and left these two details open; fixed before any replicate exists |
| 2026-12-02 (v1.4, S2, written with the script, before Alberto's run) | **Section 4 made exact**, eight points. (1) *Left-out newt under A*: its series is scored as that of a new newt from a new site and a new arena (the three random-intercept variances in the covariance); stage 2, block P, used the fitted site and arena intercepts and a density per sequence, so the two numbers differ. (2) *Zero part of C*: the same five-parameter model under M0–M3 and R0–R3; only the positive part changes. (3) *Rule for R2 and R3*: the structure as finally fitted (unstructured, or diagonal after a failed unstructured fit) is the one compared with R1; a fold fit is scored where the optimiser stopped, and the number of fold fits not converged is reported. (4) *Information criteria of C*: the likelihood is that of the distance with its point mass (zero part + positive part − sum of ln d), the parameters of the two parts added. (5) *RMSE*: predicted mean of log10(d + 1) from the linear predictor in A and B, from the mean of the 2,000 simulated series in C; on the cm scale a simulated value of A or B is 10^y − 1 and can fall below 0. (6) *Sensitivity*: (a) and (e) change the zero part only, (b) and (d) the positive part only; (c) adds site, test day and days since capture to the positive part only, under R1, and the cell means are those of a newt at the mean number of days. (7) *Seeds*: draws of the normal part 20261129, of the zero part 20261130; simulated series 20261129 + 1,000 × fold + the number of the model. (8) The functions are in `R/06_functions.R`, sourced by the script and by its worker processes | Section 4 left these open; fixed in the code before any result of S2 was read by Alberto. Claude saw the results of its scratch run while debugging, after the choices were coded; none was changed afterwards |
| 2026-12-02 (v1.5, S3, written with the programs, before Alberto's runs) | **Section 5 made exact**, nine points. (1) *Data*: one JSON file per program and mean structure (`data/derived/stan_data/`, 10 files: B M3; C and D M0–M3; D with one $g$); the design is that of the 132 cells and a newt reads the rows of its cell; the fold, the prior-only run and the scale of the cue-term priors are switches that `run_model.sh` writes into a copy of the file. (2) *Priors of the spline coefficients*: assigned in the program by the kind of each column (level or slope term, colour curve or cue term), the values being those of section 5; the multiplier of the sensitivity analysis acts on the cue terms (levels and slope terms of $\gamma$ and $\delta_c$) only. (3) *$g$ under M1*: $\ln g$ is a level per colour, each N(ln 3, 0.5), plus one shift with the cue, N(0, 0.5); section 5 gave no prior for the shift. (4) *Seeds*: 20261129 + 1,000 × program (B 1, C 2, D 3) + 100 × structure (0–3) + fold (0 for the full data); a prior-only or sensitivity run has the seed of the run it goes with. (5) *Replicated datasets* (condition 3): an effect that is sampled is kept (the newt intercept $q_i$ of the zero part of C, $u_i$ of D), an effect that is integrated out is drawn again (newt intercept and AR(1) path of the normal part of B and C); states and distances of D are drawn again. B simulates $\log_{10}(d+1)$, C and D the distance. (6) *E4 and E5* are written in symbols in 3b.2; the bout length is taken at $u = 0$ and at the mean of $\eta$ over the 132 cells. (7) *The check of S3* "within 1e-4": the absolute difference between Stan and R divided by the larger of 1 and the size of the value; every draw for the cell means and the estimands, the first 100 draws for the density of each newt's series; the draws are written with 9 significant figures. The forward algorithm is checked on the first six slots of the 53 newts, at 5 draws. (8) *Prior predictive*: "mostly" is read as more than half of the values inside the range, by window; "not concentrated at 0 or 1" as more than half of the draws with a share strictly between 0 and 1 among the 132 sequences of one simulated new newt per cell. (9) *$t^*_c$*: the first minimum of $R_c(t)$, as `which.min` at stage 3 | Section 5 left these open. Claude, while writing the programs; each for Alberto to overrule before S4. Point (8) is a reading of the plan's words, not a threshold the plan gave. To test the code Claude ran, in scratch, the prior-only runs and one run of each program on the full data under M3, and saw those posteriors; the nine points were coded before those runs and none was changed after them |
| 2026-12-02 (v1.5, S3) | **A defect found by the check of S3 and corrected before any run by Alberto.** The first version of the three programs took $t^*_c$ from `sort_indices_asc` applied to a row of a matrix; in CmdStan 2.36 that call returned 0 or 1 whatever the row, and the R recomputation disagreed in 82 % of the prior draws of D. The programs now find the first minimum with a loop written in the file; Stan and R agree in every draw | Recorded because it is what the check is for; no other generated quantity was affected (largest difference 8e-05 in B, 8e-08 in C, 6e-08 in D, scratch run) |
| 2026-12-03 (v1.6, S3, after the prior predictive check, before any run of S4) | **Priors of the spline coefficients (section 5).** First version: level of a colour curve N(ln 100, 2), each slope term N(0, 0.25), level of a cue term N(0, 1.5), slope terms of a cue term N(0, 0.25) (D: N(0, 1.5) for the level of a curve, on the logit scale). Now: the value of each broken line at $t$ = 0, 8, 13 and 21 has the prior that its level had (N(ln 100, 2) for a colour curve, N(0, 1.5) for a cue term; D: N(0, 1.5) for both), independently; the multiplier of the sensitivity analysis acts on the values of the cue terms. The programs carry `knot_design` (data) and `knot_value`; the kinds of `term` are two. The SDs, $\rho$, the zero part and the other parameters of D are unchanged. Point (2) of v1.5 is replaced by this row | The check of section 5 failed for B and C under the first version: share of the prior cell means between 1 and 10,000 cm 0.64, 0.55, 0.42 (B) and 0.67, 0.58, 0.44 (C) in the evening, night and morning windows; share of $R_c(W)$ between 0.01 and 100: 0.94, 0.75, 0.52 and 0.95, 0.77, 0.53. Three slope terms of SD 0.25 add up over 21 hours. Decided by Alberto on 2026-12-02, on Claude's proposal. **Not blind:** before proposing it Claude had run, in scratch, each program once on the full data under M3 to test the likelihoods, and had seen that the first priors also pulled the estimates (evening $R$ in dark water 0.18 in B and 0.24 in C against 0.10 and 0.15 at stage 3; stage 3 changes of slope up to −1.04 against a prior SD of 0.25); Alberto was told with the proposal. D passed the check under the first version (0.76 to 0.79; 0.92 to 0.93) and is changed with B and C so that the three programs put the same kind of prior on the same linear predictor: Claude's extension of the decision, confirmed by Alberto on 2026-12-03. Under the new priors, scratch runs: B 0.69, 0.69, 0.68 and 1.00, 0.99, 0.99; C 0.71, 0.72, 0.71 and 1.00, 1.00, 1.00; D 0.76, 0.75, 0.76 and 0.94, 0.94, 0.94 |
| 2026-12-03 (v1.7, after S3, before any run of S4) | **Sensitivity to the cue-term priors (section 5):** two runs in place of one, with the SDs of the cue-term priors multiplied by 2 and by 4 (C and D, M3) | Alberto, 2026-12-03: the more sensitivity analyses, the better. Asked by Claude after a scratch run of C with the SDs multiplied by 4 had shown that the prior N(0, 1.5) on the cue terms moves the estimates (STATUS of 2026-12-03); so the choice of 4 is not blind |
| 2026-12-03 (v1.8, S4, written with the scripts, before Alberto's runs) | **Sections 5 and 6 made exact**, ten points. (1) *Runs*: 104 (9 on the full data, 90 on the folds, 5 of sensitivity: C and D under M3 with the cue-term prior SDs × 2 and × 4, D under M3 with one active-state mean), by `run_all.sh`. The rule of condition 1 on divergences is applied to every run, not to the 22 runs of the condition alone: a run that ends with a divergent transition at `adapt_delta` 0.95 is run once more at 0.99 with the same seed; the diagnose file of the first attempt is kept, its draws are not. (2) *Point estimate at stage 4*: the posterior median, with the central 95 % interval; at stage 3 it is the maximum-likelihood value. (3) *Log score of a left-out newt at stage 4*: the log of the posterior mean of the density of its series (effects integrated out, as the programs write it), where stage 3 uses the density at the maximum-likelihood estimate. The two are not the same quantity; condition 2 sets D against C, both from stage 4. (4) *CRPS*: against the simulated new newt of the same cell, one simulated value per draw (4,000) in place of the 2,000 series per fold of stage 3; *RMSE*: the predicted mean of $\log_{10}(d+1)$ is the posterior mean of the linear predictor in B and the mean of the simulated values in C and D. (5) *WAIC and PSIS-LOO*: package loo, one term per newt, relative efficiency by chain; the newts with a Pareto $k$ above 0.7 are counted and reported. (6) *Condition 1, "every parameter and every estimand"*: the parameters of each program, the newt intercepts in their standardised form included; E1–E3 as generated (window means, $R$, $Q$, $F$, $G$, $R_c(t)$, $t^*_c$), E4 and E5 (the bout length). The 132 cell means $m_{cf}(t)$ are not in the list: the window means and the 66 hourly ratios are. A quantity that does not vary over the draws (a ratio that is 1 by construction under M0) has no R-hat and is not read. $t^*_c$ takes at most four values, and its tail effective sample size does not exist when its 5 % or 95 % quantile is its lowest or highest value: R-hat and bulk ESS are read for it, the tail ESS where it exists. E-BFMI as CmdStan's `diagnose` computes it, by chain; maximum tree depth 10. (7) *Condition 3*: the 1,000 replicated datasets are 1,000 of the 4,000 draws, at equal steps from the first to the last; "inside the central 95 %" is between the 2.5 % and 97.5 % quantiles of the replicates, limits included. (8) *Reported, deciding nothing*: shares of zeros and of sequences above 100 cm in the 6 cells by 3 windows; SD of $\log_{10}(d+1)$ within each of the 132 cells, averaged by five bands of the cell's share above 100 cm (the bands of block Q of stage 2); each for the data against the replicates. (9) *Stage 3 against stage 4 (section 6)*: for the ten numbers of the comparison table, the gap is $\ln$(stage 4 / stage 3) for $R$ and $Q$ and the difference for $F$ and $G$; no number is put on "a few percent", the gaps are reported under the planned prior and under the two wider ones. (10) The functions of T1 and T2 moved, unchanged, from `R/01_prepare_data.R` to `R/01_functions.R`, which both scripts source (the 17 output files of `01_prepare_data.R` are identical, sha256) | Sections 5 and 6 left these open. Claude, while writing `run_all.sh` and the main block of `R/03_postprocess.R` (`R/03_posterior.R`); each for Alberto to overrule. To test the code Claude ran the 104 runs in scratch with short chains (300 warmup and 250 sampling iterations, draws in the scratchpad) and saw those results; the ten points were coded before those runs, except the reading of the tail ESS of $t^*_c$ in point (6), which the scratch runs showed to be undefined |
| 2026-12-03 (v1.9, S4, after the runs and after their results were read) | **Longer chains for the 12 runs outside the sampler thresholds**, decided by Alberto. Section 5 allows one rerun, at adapt_delta 0.99, for divergent transitions only; no run had any. Of the 104 runs, 12 were outside the thresholds for R-hat (below 1.01) or tail ESS (above 400): six of D (R-hat of tau or of one spline coefficient, 1.010 to 1.016) and six of C (tail ESS of sigma or tau, 32 to 387; C under M3 with the cue-term SDs times 2 also R-hat 1.034). The 12 are listed in `rerun_longer.sh` and are run again with 2,000 warmup and 4,000 sampling iterations per chain (first run: 1,000 and 1,000), same seeds, same adapt_delta, 4 chains; the diagnose file of the first run is kept (`_diagnose_w1000.txt`), its draws are overwritten. The thresholds are not changed, and the 92 other runs are not touched. Not blind: the results of the first runs had been read (STATUS of 2026-12-03, night), including that none of the three conditions for D was met; condition 1 for D had failed on one fold run (R-hat 1.0102), which is among the 12, so condition 1 may change, while conditions 2 and 3 are recomputed from the new draws of the fold runs concerned. The tables of the first run are in the commit that precedes the rerun. |
| 2026-12-23 (v1.10, after stage 4; written with the script, after Claude's scratch run and before Alberto's run) | **A check on one row, in place of a repetition of the 104 runs.** The second file of the authors (stage 2, block U; received 2026-12-17, not public) has no distance for the sequence of newt s11 at slot 5 (hour of the run 4; clear water, cue), which is 0 in the public dataset; every other value present in both files is identical. Stages 3 and 4 stay on the public dataset, which is the copy a reader can obtain. The check: step C under M3 with that sequence untracked, in both stages. Stage 3: the positive part does not read a distance of 0 and is the same fit; the zero part is fitted with and without the row; same number of draws and seeds as section 4. Stage 4: one run of `twopart_lognormal_spline_ar1` on a data file without the row (`M3_s11`; same program, priors, seed, chains and iterations as the planned run under M3). `R/01_prepare_data.R` writes the data file; `R/07_check_row_s11.R` writes `output/tables/check_s11_summary.csv` and `check_s11_estimands.csv`. Compared: the headline rows of section 6 ($R$ and $Q$ over the evening window, $F$, $G$), estimate and both limits, as changes on the log scale. **Rule:** the 104 runs are not repeated if (1) at stage 3 no headline number changes by more than 0.05 on the log scale; (2) at stage 4 no headline number changes by more than 3 times the Monte Carlo SE of the change; (3) no headline interval changes side with respect to no effect; (4) the run without the row is within the sampler thresholds of section 5. If any fails, the runs of C and D are repeated on the data without the row and the review reports both. B and D are not part of the check: the conclusions rest on C (section 5, conditions) | Alberto, 2026-12-23: a check on the row, not the 104 runs (open since 2026-12-17). Why this row: the zero is followed by three untracked sequences of the same newt, and the authors' final file treats it as untracked. **Not blind:** the rule was proposed by Claude after it had run the check in scratch and seen its result; before that run the only rule said to Alberto was "if the estimands move beyond the digits shown", which does not allow for the Monte Carlo error of stage 4. The thresholds are Claude's and are for Alberto to confirm or change before he reads his own run |

## 8. Execution schedule

| step | conversation | Claude prepares | Alberto runs | check before committing |
|---|---|---|---|---|
| S1 | `P003 stage 3: fit` | `R/01_prepare_data.R`: $t$, the basis, the design matrices of M0–M3, `folds.csv`, observed T1 and T2, the joint table of time moving and distance; `R/06_fit_frequentist.R`, first block: estimands of A on the cm scale | `Rscript <art>/R/01_prepare_data.R`; `Rscript <art>/R/06_fit_frequentist.R` | `sequences.csv` unchanged; folds of 5 or 6 newts with every cell in each; A's $R_c$ on the evening window against the raw ratio of means by cell |
| S2 | same, after S1 is committed | `R/06_fit_frequentist.R`: the random structures R0–R3 under M3 and the rule of section 4, then B and C under M0–M3, estimands, diagnostics, the 10-fold scores, sensitivity (a)–(e); tables `output/tables/stage3_*.csv`, figures | the same script (`P003_CORES`) | all fits converge with a positive-definite Hessian; M3 against cell means; C's fitted share of zeros and cell means against the observed |
| S3 | `P003 stage 4: programs and prior predictive` | the three Stan programs, JSON data per run, `run_model.sh` switches, prior-predictive block of `R/03_postprocess.R`, DAGs (`dagify`) | prior-only runs; `Rscript <art>/R/03_postprocess.R --prior` | programs compile; generated quantities recomputed in R from the draws within 1e-4; the forward algorithm against a brute-force sum over state paths on a short series; prior predictive as in section 5 |
| S4 | `P003 stage 4: runs and post-processing` | `run_all.sh` (9 full and 90 fold runs, resumable), main block of `R/03_postprocess.R`: diagnostics, the three conditions, estimands, scores, the tables of section 6 | `./<art>/run_all.sh`; `Rscript <art>/R/03_postprocess.R` | section 5 thresholds; stage 3 against stage 4 as section 6 expects |
| S5 | `P003 stage 5: write-up` | the re-analysis sections, "The models, written out", H3 table | render | — |
