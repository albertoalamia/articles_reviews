# Extraction log — Kong et al. 2026 (Article in Press)

Source PDF: `paper/Kong_2026_BMCPsychiatry_s12888-026-08817-0.pdf`
(sha256 372503252118eaa74d7b7d575b866aa1aa6495d5bf6a9cfc36cb7443a0e39e89; 18 pages, 1,512,693 bytes,
created 2026-10-30; downloaded from the publisher's site by Alberto on 2026-12-09 as
`s12888-026-08817-0_reference.pdf`, renamed the same day, content unchanged).
Text extraction: `paper/Kong_2026_fulltext.txt` (`pdftotext -layout`, 952 lines;
sha256 f8e890e4c6d81fb359f9364adca06cafdda46f97395c145a4eb072f14bf886d9), by Claude Code on 2026-12-09.
Version: "Article in Press", the typeset accepted manuscript (received 21 July 2026, accepted
23 October 2026); the first page says the final edited version will replace it. Licence:
CC BY-NC-ND 4.0, class A of `protocol/copyright.md`. No supplement.

Line numbers refer to the full-text file. Values are transcribed exactly as printed, including
inconsistencies, and each is checked against the rendered page, not only against the text
extraction.

| file | content | PDF page | checked against |
|---|---|---|---|
| `table1_demographics.csv` | Table 1, all cells; `sad_spread` / `hc_spread` hold the percent, the SD or the quartiles according to `summary_type` | 7 | page image and text |
| `table2_clusters.csv` | Table 2, all cells | 7 | page image and text |
| `table3_correlations.csv` | Table 3, the 18 partial correlations, one row per region and scale | 8 | page image and text |
| `table4_roc.csv` | Table 4, all cells | 8 | page image and text |
| `table5_fixed_feature.csv` | Table 5, all cells | 10 | page image and text |
| `table6_nested.csv` | Table 6, all cells of the body; the numbers of its note are in `text_numbers.csv` | 11 | page image and text |
| `table7_age_overlap.csv` | Table 7, all cells; group sizes from the column headers | 11 | page image and text |
| `table8_motion.csv` | Table 8, all cells; group sizes from the column headers | 12 | page image and text |
| `text_numbers.csv` | sample sizes, exclusions, acquisition, thresholds, the numbers of the nested cross-validation, of the age-overlap subsample and of the motion subsample that are printed in the text or in table notes | 1–12 | text |
| `tests_inventory.csv` | the tests the paper reports, one row per family, counted by hand from the text (added 2026-12-13): number of tests, what they are on, whether on the selected clusters, the correction stated | 7–12 | text |
| `figures/fig1_alff_clusters_p9.png` | embedded raster, native 1401 × 1633, RGB | 9 | `pdfimages -png` |
| `figures/fig2_reho_clusters_p10.png` | embedded raster, native 1488 × 904, RGB | 10 | `pdfimages -png` |
| `figures/fig3_roc_p9.png` | embedded raster, native 1488 × 988, RGB | 9 | `pdfimages -png` |

sha256 of the rasters:
```
5d9b506cd1f2b92fbb44687730298ff15b9f832ebbdf640eb6314e3900087c82  fig1_alff_clusters_p9.png
5cca1c3be7ebb1c25053991e38c7c3abfa8f9125aca85abac252830ae0494553  fig2_reho_clusters_p10.png
572daf74149e62cde4a35a00f318185dbb0a4bd58616d21675fe0765945ae94a  fig3_roc_p9.png
```

Transcribed by Claude Code on 2026-12-12 from the full-text file; the five table pages (7, 8, 10,
11, 12) were then read against the rendered pages (`pdftoppm -r 120`) by eye, cell by cell. The
rasters are stored in the PDF as JPEG; `pdfimages -png` re-encodes them without changing the
pixels.

Notes
- `p_type`: `less_than` for a printed "< 0.001" (the bound is in `p_reported`), `exact` otherwise.
- Table 1 prints the two mean ages and their SDs with three decimals ending in 0 (14.890, 16.970),
  the head-movement quartiles likewise (0.060, 0.050–0.080) and d as 1.330; the text prints the
  same head-movement values with two decimals. The checks treat the means as two-decimal values.
- Table 4, last row: the AUC and its interval are printed on two lines in the PDF (0.854 above,
  0.775–0.933 below); one row here.
- Table 4, specificity of Parietal_Sup_R is printed "75%", without a decimal.
- Table 5 and Table 4 print two different P values for the same AUC (Mann-Whitney in Table 4,
  "AUC-p" in Table 5); both are transcribed, each in its file.
- Table 6: the row "Six regions plus age" has no selection rule under its label.
- Fig. 3 (ROC curves) is an SPSS chart; nothing is read from it at stage 1. Its steps (1/36 on
  the x axis, 1/55 on the y axis) can be digitised at stage 2 to rebuild the six ROC curves.
- Figs. 1 and 2 give no slice coordinates; only the colour-bar ranges are read (Fig. 1 about
  −4.2 to 5.6; Fig. 2 from 3.5 to about 6.8).
- The paper prints no descriptive statistics of the three clinical scales, for either group.
