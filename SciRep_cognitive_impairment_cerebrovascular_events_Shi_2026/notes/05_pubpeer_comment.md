# PubPeer comment — posted on 2026-12-14, resubmitted with images on 2026-12-17, accepted on 2026-12-18, signed

https://pubpeer.com/publications/140B7054C367E3A4E9AA1058AACE1B

The text between the two rules was posted word for word (confirmed by Alberto, 2026-12-15).
A moderator then asked for the figure and tables discussed to be included in the comment;
resubmitted by Alberto on 2026-12-17 with the text unchanged and four images added (see "Images"
in the notes). Accepted by the moderators on 2026-12-18 (Alberto).

Paper: Shi Z., Wang A., Meng X., Tian X., Sun Y., Li J., Zhang X., Han X. (2026). Baseline
cognitive impairment predicts cerebrovascular events in stroke-free chinese adults. *Scientific
Reports* (Article in Press, online 29 October 2026). https://doi.org/10.1038/s41598-026-78298-4

Every number below was read by Claude on 2026-12-14 from `data/raw/` (`table1_baseline.csv`,
`table2_cox.csv`, `suppl_table_s1.csv`, `fig2_at_risk.csv`, `fig2_curve_features.csv`) and
`output/tables/` (`consistency_summary.csv`, `consistency_E_fig2_at_risk.csv`,
`consistency_F_timeline.csv`, `consistency_G_screening_epv.csv`), where
`R/02_consistency_checks.R` produces it; the numbers are copied by hand, not produced by chunks.
Quotations were checked against `paper/Shi_2026_fulltext.txt` (the Article in Press of
2026-10-29). Crossref on 2026-12-14: no volume or article number, no correction or update, so
the Article in Press is still the only version. To post: signed, under Alberto's name. The text
between the two rules is the comment.

---

**Five points on the reported numbers, each checkable from the article itself**

I have written a methodological review of this article. The five points below need nothing but
the article's own Table 1, Table 2, Figure 2, Supplementary Table S1 and text. They refer to the
Article in Press of 29 October 2026. NCI and CI are the article's labels for the groups without
and with cognitive impairment (MMSE < 24).

**1. The curves of Figure 2 do not agree with Table 2 or with the numbers at risk printed under them.**
In each of the three panels the curve of the CI group rises in four equal steps of 0.25 and
reaches 1.0, the top of an axis labelled "Cumulative incidence (%)" with ticks at 0 and 1. That is
the shape of a Kaplan–Meier estimate for four participants who all have the event. Table 2
reports 15 events among 192 participants (7.8 %) for each outcome, and the numbers at risk under
the panels show 181, 181 and 186 of the 192 still at risk at year 4.

| Panel | Outcome | CI group, Table 2 | CI curve, end value | NCI group, Table 2 | NCI curve, end value |
|---|---|---|---|---|---|
| A | Ischemic stroke | 15 / 192 (7.8 %) | 1.00 | 66 / 3683 (1.8 %) | about 0.58 |
| B | Any stroke | 15 / 192 (7.8 %) | 1.00 | 75 / 3683 (2.0 %) | about 0.70 |
| C | All-cause mortality | 15 / 192 (7.8 %) | 1.00 | 71 / 3683 (1.9 %) | about 0.45 |

The end values of the NCI curves are too small to be percentages and too large to be proportions.
The log-rank p-value is "< 0.0001" inside the panels and "P < 0.01 for each" in the text. The
unadjusted hazard ratios of Table 2 are coherent with the event counts (their confidence
intervals are those expected from 15 and 66, 75 or 71 events), so the discrepancy concerns the
figure: which data were the curves drawn from?

**2. The follow-up dates and the median follow-up cannot all hold.**
The MMSE was administered "in the first follow-up examination from 2012 to 2013", and
participants were observed "until December 31, 2015, the occurrence of a predefined final event,
or death". Counted from the MMSE visit, follow-up is at most 4.0 years (1 January 2012 to 31
December 2015) and at least 2.0 years. The article reports "a median follow-up of 4.1 years", and
Figure 2 shows 3653 of 3683 (99.2 %) and 186 of 192 (96.9 %) still at risk at 4 years in the
mortality panel. Both are possible only if time is counted from the 2010–2011 examination. In
that case the exposure was measured about two years after time zero, and every analysed
participant was alive and free of stroke for those two years by design; yet panel C shows deaths
in the NCI group within the first year. What is the time origin of the Cox models and of
Figure 2?

**3. The numbers at risk leave most deaths to the last part of the time axis.**
A participant leaves the risk set by an event or by censoring, so the deaths before year 4 cannot
exceed the removals by year 4.

| Group | At risk at 0 | At risk at year 4 | Removed by year 4 | Deaths in Table 2 | Deaths after year 4, at least |
|---|---|---|---|---|---|
| NCI | 3683 | 3653 | 30 | 71 | 41 (58 %) |
| CI | 192 | 186 | 6 | 15 | 9 (60 %) |

The axis ends shortly after year 4 (at about 4.2 years). The same arithmetic on panel A puts at
least 4 of the 15 ischemic strokes of the CI group after year 4 (192 at risk, 181 at year 4, 11
removed). I cannot tell from the article whether event dates were set to the end of follow-up
for events found through records, or whether the numbers at risk and Table 2 come from different
datasets; the event dates by source of ascertainment would settle it.

**4. In the "Manual worker" row of Table 1 the percentages and the p-value do not belong together.**
Table 1 prints 1907 (51.8 %) in the NCI group and 102 (53.1 %) in the CI group, with P = 0.0005.
These counts, out of 3683 and 192, give a chi-square of 0.13 and p = 0.72; a chi-square of about
12.1 is needed for p = 0.0005. Supplementary Table S1 prints the same 2009 manual workers as
73.3 % of the included participants, which implies a denominator of about 2,740 and not 3,875;
its own p-value for that row (0.3352) is reproduced exactly with denominators of 871 and 2,741,
and not with the group sizes. Occupation therefore appears to be missing for about 1,130 of the
3,875 analysed participants (29 %), which the article does not state. Occupation is a covariate
of Model 2. If the models use complete cases, Model 2 is fitted on at most about 2,740
participants; the article does not give the number of participants or of events in each model.
(The text reads the row as "more likely to be manual workers (51.8.% vs. 53.1%, P = 0.0005)",
with the two groups in reverse order.)

**5. The counts of Table 2 do not support the recommendation on screening.**
The article concludes "that cognitive screening could be valuable for identifying stroke-free
adults who are at a greater risk of experiencing cerebrovascular events in the future". By Table
2, 15 of the 81 ischemic strokes occurred in the group with MMSE < 24: a sensitivity of 18.5 %
(16.7 % for any stroke, 15 of 90). The other 66 ischemic strokes occurred in participants the
test would not have flagged. Of the 192 participants flagged, 15 (7.8 %) had an ischemic stroke.
A hazard ratio does not measure the performance of a screening test, and the article reports no
measure of discrimination, nor a comparison with age alone (the CI group is 11.5 years older at
the median, 62.8 against 51.3 years).

**What would resolve these points:** the dataset and program behind Figure 2; the time origin and
the distribution of follow-up time by group; the dates of the events with their source; the
number of participants and of events in each model; the number of participants with occupation
recorded.

The full review, with the code that recomputes every number above from the article's tables and
a re-analysis on data reconstructed from them, is at
https://reviews.telepsichiatria.org/SciRep_cognitive_impairment_cerebrovascular_events_Shi_2026/review.html
(code: https://github.com/albertoalamia/articles_reviews). I asked the corresponding author for
the data on 20 November 2026, with notice of the review; no reply had been received by 14
December 2026.

Alberto Alamia

---

## Notes (not posted)

- Points 1, 2, 4 and 5 are `confirmed` in `notes/03_concerns.md`. Point 3 is tagged `needs-data`
  there: its arithmetic is from the article's own numbers, its explanation is not known, and the
  comment says so. Alberto decides whether point 3 stays.
- Left out on purpose: everything `inferred` (the two "baselines", confounding by age and
  schooling, death as a competing event, the MMSE cut-off and schooling), the reporting items
  (loss to follow-up, STROBE, no code), the exclusion of the 1,512 without MMSE, the minor
  inconsistencies (LDL quartile, S1 education counts) and all re-analysis estimates. They are in
  the review, which is linked.
- Point 1, end values of the NCI curves: read from the raster of the figure with a precision of
  0.03 (`fig2_curve_features.csv`), hence "about".
- Point 3: the rates (at least 5.6 against at most 0.20 deaths per 100 person-years in the NCI
  group, after and before year 4) are not in the comment because they depend on the length of
  the axis after year 4, read from the figure as 4.2 with a precision of 0.05.
- Point 5: 62.8 and 51.3 are the medians of Table 1 as quoted in the Results; 11.5 is their
  difference.
- PubPeer: as for P001, Alberto reads the comment in the preview before posting (tables in
  Markdown were to be checked there on 2026-12-12; the outcome is not recorded in the P001
  files). If tables are not rendered, the two tables become lines of text.
- After the posting (2026-12-14): the URL is in `registry/papers.csv` (`pubpeer_url`) and the
  home page was rendered by name (`quarto render index.qmd`: its table reads the registry).
- Images (2026-12-17, asked for by the moderator): Figure 2 and Table 2 under the heading of point
  1, Table 1 and Supplementary Table S1 under the heading of point 4. Whole crops at 300 dpi,
  unmodified, from the PDF and the supplement in `paper/`, each prepared with the credit line
  "reproduced from Shi et al. 2026, Scientific Reports, https://doi.org/10.1038/s41598-026-78298-4,
  CC BY-NC-ND 4.0" (class A, `protocol/copyright.md` §3). The images and the text with their
  positions are in `correspondence/attachments/pubpeer/` (local).
