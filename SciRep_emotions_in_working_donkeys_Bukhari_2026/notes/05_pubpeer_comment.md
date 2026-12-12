# PubPeer comment — posted on 2026-12-12, signed; pending moderation

https://pubpeer.com/publications/EF1A166CA29ABC1181A9F787F418D7

The numbers were checked against `output/tables/` (`consistency_deltas.csv`,
`consistency_contrasts.csv`, `consistency_contrasts_ordering.csv`, `contrasts_exact.csv`) before
the posting. The text between the two rules is the comment as posted (there with unwrapped lines).

Paper: Bukhari S.S.U.H., McElligott A.G., Steagall P.V., Parkes R.S.V. (2026). Heart rate
variability, eye temperature, and spontaneous blink rates as measures of emotions in working
donkeys. *Scientific Reports* 16, 34181. https://doi.org/10.1038/s41598-026-62753-3

Every number below is copied from the rendered review of 2026-12-12 (`review.qmd`, Tables 3 and
5 and the section "Text against results"), where it is produced by `R/02_consistency_checks.R`
from `data/raw/`. Quotations were checked against the version of record on 2026-12-12. To post:
signed, under Alberto's name. The text between the two rules is the comment.

---

**Four points on the reported numbers, each checkable from the article itself**

I have written a methodological review of this article. The four points below need nothing but
the article's own Table 2, Figure 2 and text. Page numbers are not given because the points hold
in both the accepted manuscript and the version of record (16:34181).

**1. The change scores are printed without sign, and five of six do not match the condition means.**
The changes are defined as "control minus positive and control minus negative treatment". With
34 complete pairs, the mean change must equal the difference of the two condition means, to
within rounding.

| Outcome | Treatment | Control mean | Treatment mean | Change as defined | Change printed |
|---|---|---|---|---|---|
| Blink rate (per min) | positive | 18.94 | 37.94 | −19.00 | 19.0 |
| Blink rate (per min) | negative | 18.94 | 12.20 | 6.74 | 6.79 |
| Eye temperature (°C) | positive | 34.55 | 35.33 | −0.78 | 0.81 |
| Eye temperature (°C) | negative | 34.55 | 35.75 | −1.20 | 1.22 |
| RMSSD (ms) | positive | 47.26 | 80.23 | −32.97 | 37.73 |
| RMSSD (ms) | negative | 47.26 | 57.35 | −10.09 | 10.73 |

Five of the six printed changes have the sign opposite to the definition, and five of the six
magnitudes lie outside what rounding of the means allows (the largest gap: 37.73 printed against
32.97). All five lie above the implied value. One explanation that fits every cell is that the
printed values are means of unsigned per-donkey changes, |control − treatment|; this is my
inference and only the per-animal data can settle it. If so, the regressions of Tables 3 and 4
were run on changes that carry no direction.

**2. The two exact p-values do not agree with the summaries.**
The article gives p = 0.002 for blink rate under the positive treatment and p = 0.005 for RMSSD
under the positive treatment; the other four contrasts are given as p < 0.001 (three in the text,
one on the bracket of Figure 2C only). From the printed
change and its SD with n = 34, the paired t statistics are 16.7 for blink rate (19.00 ± 6.62)
and 13.8 for RMSSD (37.73 ± 15.95). A p of 0.002 corresponds to t of about 3.4, and 0.005 to
about 3.0. If the printed changes are unsigned (point 1), the statistic for RMSSD is smaller,
7.8 in my reconstruction from Figures 3 and 4, and still far from 3.0. For both outcomes, the
contrast with the larger t statistic carries the larger p-value
(blink rate: t 16.7 with p = 0.002 for positive, t 12.5 with p < 0.001 for negative).

**3. One sentence of the Discussion states the opposite of the Results.**
"We found an increase in RMSSD in response to positive treatment and a reduction in HRV in
response to negative treatment (stressful situation), which is consistent with previous studies
in horses". Table 2 gives RMSSD 47.26 ms in the control condition and 57.35 ms under the
negative treatment, an increase, and Figure 2C shows the same.

**4. The positive and the negative treatment are never compared with each other.**
Each treatment is compared with the control only. Eye temperature rises under both treatments
and RMSSD rises under both. For these two measures the treatments differ, if at all, in the size
of a change in the same direction. The proposal that "change in ET is the measure of positive
and negative emotions in donkeys" needs a comparison between the two treatments, with an
estimate and an interval, which the article does not report. Only the blink rate moves in
opposite directions under the two treatments.

**What would resolve these points:** the per-animal values for the three outcomes in the three
conditions, the signed changes, and the model output behind the six p-values (estimates,
standard errors, degrees of freedom).

The full review, with the code that recomputes every number above from the article's tables and
a re-analysis on data reconstructed from the article's figures, is at
https://reviews.telepsichiatria.org/SciRep_emotions_in_working_donkeys_Bukhari_2026/review.html
(code: https://github.com/albertoalamia/articles_reviews). I asked the corresponding authors for
the data on 25 October 2026 and sent them the full review on 19 November 2026.

Alberto Alamia

---

## Notes (not posted)

- Only `confirmed` points are used, plus one inference labelled as such (the unsigned means).
  Left out on purpose: GRIM (inferred), the manipulation check and the design concerns (argument,
  not arithmetic), ARRIVE, the re-analysis estimates. They are in the review, which is linked.
- PubPeer's own rules could not be read by script on 2026-12-12 (the site refuses automated
  requests). Before posting, Alberto reads the FAQ in the browser: what a comment must contain,
  how a signed comment is posted, whether tables in Markdown are rendered (if not, the table
  becomes six lines of text or an image of Table 3 of the review).
- After posting: the URL goes into `registry/papers.csv` (`pubpeer_url`) and into the STATUS;
  checklist I3.
