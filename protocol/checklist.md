# Appraisal protocol — version 0.5 (2026-12-23)

Applied identically to every paper. Each item gets an answer and, where a concern arises, an
entry in `registry/issues.csv` with an evidence tag:

- **confirmed** — follows from the paper's own text, tables or figures; no external data needed.
- **inferred** — a reasonable reading of what the paper reports, but it depends on an assumption
  about what the authors did.
- **needs-data** — can only be settled with the raw data or the authors' code.

An item that does not apply to the paper is answered `n/a`. An item that applies but was not
examined is answered `not appraised`, with the reason; this answer does not say that no concern
exists. The scope of a review is `full` (every section appraised) or `analysis`: a review of a
paper outside psychiatry and ethology, without an adviser from its field
(`protocol/selection.md`, track `selected`, Fields), in which the items of B and C are answered
`not appraised`.

Record the protocol version in the article's `CLAUDE.md` and in `registry/papers.csv`, and the
scope in `registry/papers.csv` (column `scope`).
Changes to this file bump the version; old reviews are not re-run silently.

## A. Selection and provenance

- A1. Track: `systematic` (chosen by the sampling rule in `protocol/selection.md`) or `selected`
  (chosen for interest, or suggested by a colleague). Name the source.
- A2. Version reviewed: accepted manuscript, version of record, preprint. DOI, dates received /
  accepted / published.
- A3. Peer-review status and whether reviewer reports are public.
- A4. Data and code availability as stated, and as actually found.

## B. Design

- B1. Question and pre-registration: is the primary hypothesis stated, and was it registered?
- B2. Design type (RCT, crossover, cohort, case-control, within-subject experiment, observational).
- B3. Unit of analysis vs unit of randomisation / sampling (pseudoreplication, clustering,
  repeated measures).
- B4. Control condition: appropriate, and is the comparison the one the conclusion needs?
- B5. Confounding: are the manipulation and the outcome separable (e.g. a stimulus that also
  changes posture, feeding, time of day)?
- B6. Order, carryover and washout in crossover or repeated designs.
- B7. Sample size justification: does the power calculation match the primary contrast?
- B8. Blinding of participants, operators, raters, and of data extraction.
- B9. Manipulation check: evidence that the intended state or exposure actually occurred.

Observational designs (cohort, case-control, cross-sectional, registry), in addition to B1–B9.
B5 then reads: which common causes of exposure and outcome are measured, which are adjusted for,
which are not measured.

- B10. Time origin and exposure timing: when follow-up starts, when eligibility is assessed and
  when the exposure is measured; whether the three coincide (exposure measured after time zero,
  immortal time, prevalent rather than incident exposure).
- B11. Selection into the analysed sample: the flow from the source population to the analysis,
  with numbers and reasons; whether inclusion depends on the exposure, the outcome or their
  causes (exclusions for missing data, survivors, controls from a different source population).
- B12. Follow-up and attrition: length and completeness of follow-up by group, losses and their
  reasons, how losses are handled, whether outcomes are ascertained in the same way for everyone.
- B13. Temporal order: whether the design establishes that the exposure precedes the outcome.

## C. Measurement

- C1. Operationalisation: does the measured quantity map onto the construct claimed?
- C2. Reliability reported (inter-rater, test-retest, internal consistency) and adequate?
- C3. Validity evidence for the instrument in this population or species.
- C4. Scale type honoured: ordinal data not treated as interval without justification; counts
  modelled as counts.
- C5. Derived scores: change scores, ratios, composites — defined precisely, sign preserved,
  shared-baseline artefacts acknowledged.
- C6. Missing data: amount, mechanism, handling.
- C7. Measurement conditions and covariates recorded (environment, time, device settings).

## D. Model adequacy

- D1. Model matches the design (random effects for repeated measures, clustering, order).
- D2. Distributional family matches the outcome.
- D3. Assumption checks on the right object (residuals, not raw data; posterior predictive
  checks for Bayesian models).
- D4. Interactions tested where parallel slopes are assumed.
- D5. Covariates: pre-specified vs post hoc; measured confounders left out.
- D6. Multiplicity: number of outcomes and tests vs how inference is adjusted or framed.
- D7. Model selection and reporting: are alternative models reported, or only the winning one?
- D8. For Bayesian analyses: priors stated and justified, convergence diagnostics, sensitivity.

## E. Internal consistency

Recompute whatever can be recomputed from reported numbers (functions in `lib/consistency.R`).

- E1. Test statistics and p-values from means, SDs and n (statcheck logic).
- E2. GRIM / GRIMMER: are reported means and SDs arithmetically possible for the n and scale?
- E3. Derived quantities: do differences of means equal reported mean differences; do signs agree?
- E4. Figures vs tables vs text: same numbers, same direction, same significance markers.
- E5. Degrees of freedom and n consistent across sections.
- E6. Duplicated or contradictory sentences, which often signal late edits to results.

## F. Reporting guidelines

- F1. Guideline claimed (ARRIVE, CONSORT, STROBE, PRISMA, SPIRIT) and item-by-item check of the
  items that matter for the critique.
- F2. Effect sizes with uncertainty intervals, not only p-values.
- F3. Exact p-values, exact n per analysis.
- F4. Software, versions, and code.

## G. Inference and conclusions

- G1. Do the conclusions follow from the results as reported?
- G2. Does the discussion contradict any result?
- G3. Generalisation beyond the sample, population, species or setting.
- G4. Causal language in non-causal designs.
- G5. Claims about mechanism (e.g. neurotransmitters) labelled as speculation or not.
- G6. Comparative claims (vs other groups or species) made without the comparison in the data.
- G7. Interpretation of the estimates: does the sentence the authors attach to each headline
  quantity match the quantity they estimated? Check the scale (relative or absolute; hazard, odds
  or risk; difference or ratio), the population (conditional on covariates or marginal; complete
  cases or the whole cohort; a typical unit or the average over units), the role (association,
  prediction or effect) and the reference (what a value of 0 or 1 means). State what the number
  does say.

## H. Verdict and summary

- H1. Verdict, one of: `sound`, `minor concerns`, `major concerns`, `conclusions not supported`.
  Written with the phrasing rule: describe inconsistencies with the reported data, never intent.
  When the scope is `analysis`, the verdict is stated as limited to the analysis and the reported
  numbers, in the review and wherever the verdict is shown; a table across reviews writes it as
  the verdict followed by "(analysis only)".
- H2. Quality table at the head of the review: one row per protocol domain (design, measurement,
  model adequacy, internal consistency, reporting, inference) with the issue counts by severity
  and by evidence tag and a rule-based rating: any critical issue → *conclusions at risk*; any
  major → *major concerns*; only minor → *minor concerns*; none → *no concern found*. Generated
  from `registry/issues.csv` by `lib/quality_table.R`; an override is a stated decision with its
  reason, never an edit of the table. When the scope is `analysis`, the rows of design and
  measurement are rated *not appraised*, never *no concern found*, and no issue is filed under
  them.
- H3. Estimates table: for each headline quantity, the authors' estimate and their interpretation
  of it (quoted) beside the estimand, estimate and interpretation from the re-analysis (stages 3
  and 4 side by side); where no re-analysis was done, the correct reading of the authors' own
  quantity (G7). The plain-language primer carries the same table in words.
- H4. The models, written out: (a) the model(s) the paper fitted, in mathematical notation as
  the Methods describe them, with each parameter named and three things said about it: what it
  is, what the paper reads it as, what it hides; (b) a table of the paper's p-values with, for
  each, the null hypothesis in symbols, whether that hypothesis was the question, and the estimate
  it stands in front of; (c) the causal structure of the question as dagitty code in the plan,
  every edge labelled by its source (stated by the paper, standard for the design, assumed
  here), with the adjustment sets and paths computed in the review, as text; (d) the model(s) of
  the re-analysis in the same notation, with their own limitations listed; (e) the DAG of each
  Bayesian model, one node per quantity of the Stan program (prior constants, parameters, derived
  quantities, covariates, data), drawn with `lib/model_dag.R` in the convention of Levy and
  Mislevy, *Bayesian Psychometric Modeling*; (f) a parameter table pairing each symbol with the
  paper's value, the re-analysis value and the sentence that reads it, which feeds H3. Drafted in
  `notes/04_analysis_plan.md` section 3b before fitting, so that the code is checked against the
  equations; published in `review.qmd` as "The models, written out". The emphasis is on what each
  parameter means and on what a p-value does and does not answer. None of it goes into the
  plain-language primer, which carries the readings in words only.

## I. Right of reply

- I1. Authors contacted (date, channel, what was sent) before public posting.
- I2. Reply received and incorporated; disagreements stated fairly.
- I3. Post-publication route taken (blog only, PubPeer, Matters Arising, letter to editor).

## Changes

- **0.5 (2026-12-23).** The answer `not appraised` and the scope of a review (`full`,
  `analysis`) added to the opening; H1 states the verdict of a review of scope `analysis` as
  limited to the analysis and the reported numbers; H2 rates the design and measurement rows of
  such a review *not appraised*. Reason: `protocol/selection.md` v0.4 opened the `selected` track
  to papers outside psychiatry and ethology, where design and measurement are appraised only with
  an adviser from the field; under 0.4 a domain without issues was rated *no concern found*, which
  would have described two domains that were never examined. No item is added and nothing changes
  in what counts as a flaw. The four papers in the registry are in the two fields, with scope
  `full`: their tables are unchanged, and each keeps the version recorded for it.
- **0.4 (2026-11-23).** B10–B13 added for observational designs (time origin and exposure timing,
  selection into the analysed sample, follow-up and attrition, temporal order), with four codes in
  the taxonomy: `DES-ORIGIN`, `DES-SELECT`, `DES-ATTRIT`, `DES-TEMPORAL`. Reason: the design codes
  of 0.1 described experiments only, so the design problems of a cohort were filed under other
  domains and the Design row of its quality table (H2) stayed empty. Applied to P002, unpublished
  at the time: three issues already in the registry are recoded, with severity and evidence tag
  unchanged, so the change moves issues between domains and does not alter what counts as a
  flaw. P001 is an experiment and is not affected. The header of this file had stayed at 0.2
  through 0.3; corrected here.
- **0.3 (2026-11-22).** H4 added (the models written out: notation, p-value table, causal
  structure with computed adjustment sets, DAG of each Bayesian model, parameter table). Applied
  to P001 and P002, both unpublished at the time; as with 0.2, the item changes how a review
  explains, not what counts as a flaw.
- **0.2 (2026-11-21).** G7 added (interpretation of the estimates); H split into H1 verdict, H2
  quality table, H3 estimates table. Applied to P001 and P002, both unpublished at the time; the
  new items change how a review reports, not what counts as a flaw, so no earlier judgement was
  revisited.
- **0.1 (2026-10-25).** Initial version.
