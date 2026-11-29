# 02_consistency_checks.R — Secondi et al. 2026, Animal Behaviour (P003)
#
# Restyled copy of R/02_consistency_checks.R (R style of the root CLAUDE.md, 2026-11-29): the same
# computations and the same output tables, written one statement per line with named objects.
#
# Stage 1 checks: what the paper prints against (i) itself and (ii) the public dataset the
# paper cites (Zenodo 10.5281/zenodo.18200379, CC BY 4.0). No model is fitted here: refitting
# the authors' models is stage 2.
# Inputs : data/raw/table1_lrt.csv, data/raw/text_numbers.csv, data/raw/pairwise_significant.csv
#          (transcribed from the PDF, see data/raw/EXTRACTION_LOG.md);
#          data/raw/tableS2_S3_contrasts.csv (block I; local, not in the repository: a complete
#          copy of two supplementary tables, written by R/00_parse_supplement.R from the
#          supplement);
#          data/raw/authors/2026-11-25_zenodo_18200380_dataset.xlsx (unchanged, see RECEIVED_LOG.md)
# Outputs: output/tables/consistency_*.csv (one file per block) and
#          output/tables/consistency_summary.csv (one row per check, read by review.qmd)
# Run    : from the nix shell, any working directory inside the repo:
#          Rscript AnimBehav_humic_acid_newt_predator_cues_Secondi_2026/R/restyled/02_consistency_checks.R

library(dplyr)
library(tidyr)
library(readr)
library(readxl)

# Paths and helpers ----

article_dir <- here::here("AnimBehav_humic_acid_newt_predator_cues_Secondi_2026")

# Scratch runs redirect the output folder with the environment variable.
tables_dir <- Sys.getenv("P003_TABLES", file.path(article_dir, "output/tables"))

# Read a CSV of the article folder.
read_raw <- function(relative_path) {
  read_csv(file.path(article_dir, relative_path), show_col_types = FALSE, progress = FALSE)
}

# Write a table to the output folder.
write_table <- function(table_to_write, file_name) {
  write_csv(table_to_write, file.path(tables_dir, file_name))
}

# Add one row to the summary of checks.
check_rows <- list()
add_check <- function(block, check, result, detail) {
  check_row <- tibble(block = block, check = check, result = result, detail = detail)
  check_rows[[length(check_rows) + 1]] <<- check_row
}

# Numbers transcribed from the paper ----

table1_tests <- read_raw("data/raw/table1_lrt.csv")
text_numbers <- read_raw("data/raw/text_numbers.csv")
reported_pairwise <- read_raw("data/raw/pairwise_significant.csv")

# Value of one quantity transcribed from the text, as a number.
text_number <- function(quantity_name) {
  as.numeric(text_numbers$value[text_numbers$quantity == quantity_name])
}

# The authors' dataset ----

dataset_path <- file.path(article_dir, "data/raw/authors/2026-11-25_zenodo_18200380_dataset.xlsx")
sequences <- read_excel(dataset_path, sheet = 1, na = "NA")
names(sequences) <- trimws(names(sequences))
sequences <- sequences %>%
  mutate(
    across(where(is.character), trimws),
    Capture_date = as.Date(Capture_date),
    Date_Test = as.Date(Date_Test),
    colour = sub("^[0-9]\\.", "", Color_Treatment),
    fish = Fish_Treatment
  )
dictionary <- read_excel(dataset_path, sheet = 2, col_names = c("variable", "description"))

# One row per newt.
newts <- sequences %>%
  distinct(NewtID, SiteID, Capture_date, Date_Test, Trial_Day, Arena, colour, fish)
stopifnot(nrow(newts) == n_distinct(sequences$NewtID))

n_newts <- n_distinct(sequences$NewtID)
n_slots <- n_distinct(sequences$Trial)

# A. Table 1: P from the likelihood ratio statistic and its df ----

table1_check <- table1_tests %>%
  mutate(
    p_recomputed = pchisq(lrt, df, lower.tail = FALSE),
    p_rounded = round(p_recomputed, 3),
    consistent = abs(p_rounded - p_reported) <= 0.0011
  )
write_table(table1_check, "consistency_A_table1_lrt.csv")

table1_verdict <- ifelse(all(table1_check$consistent), "consistent", "inconsistent")
table1_detail <- sprintf(
  "%d of %d rows reproduce to the third decimal",
  sum(table1_check$consistent),
  nrow(table1_check)
)
add_check("A", "Table 1 P values from the statistic and df", table1_verdict, table1_detail)

# Compare the statistic for total distance in the Results text with the one in Table 1.
statistic_text <- table1_check$lrt[table1_check$source == "Results text"]
is_table1_distance <- table1_check$source == "Table 1" & table1_check$response == "Total distance"
statistic_table <- table1_check$lrt[is_table1_distance]
statistic_verdict <- ifelse(
  isTRUE(all.equal(statistic_text, statistic_table)),
  "consistent",
  "inconsistent"
)
statistic_detail <- sprintf(
  "text %.3f, Table 1 %.3f; same df and P",
  statistic_text,
  statistic_table
)
add_check(
  "A",
  "Triple interaction statistic for total distance, text against Table 1",
  statistic_verdict,
  statistic_detail
)

# B. Sequences: counts, discards, missing values by variable ----

sequences_reported <- text_number("n_sequences_total")
per_newt_reported <- text_number("n_sequences_per_newt_text")
discarded_reported <- text_number("n_sequences_discarded")
pct_discarded_reported <- text_number("pct_sequences_discarded")

distance_missing <- sum(is.na(sequences$D.tot))
feeder_missing <- sum(is.na(sequences$DF.mean))
moving_missing <- sum(is.na(sequences$Mov.cum))
all_three_missing <- sum(
  is.na(sequences$D.tot) & is.na(sequences$DF.mean) & is.na(sequences$Mov.cum)
)
distance_zero <- sum(sequences$D.tot == 0, na.rm = TRUE)
moving_missing_at_zero <- sum(
  is.na(sequences$Mov.cum) & !is.na(sequences$D.tot) & sequences$D.tot == 0
)

sequence_counts <- tibble(
  quantity = c(
    "newts",
    "slots per newt (dataset)",
    "rows (dataset)",
    "sequences as reported",
    "sequences per newt as reported",
    "newts x reported sequences per newt",
    "discarded as reported",
    "percent discarded as reported",
    "distance missing (dataset)",
    "distance to feeder missing (dataset)",
    "time moving missing (dataset)",
    "all three missing (dataset)",
    "distance equal to zero (dataset)",
    "time moving missing where distance is zero"
  ),
  value = c(
    n_newts,
    n_slots,
    nrow(sequences),
    sequences_reported,
    per_newt_reported,
    n_newts * per_newt_reported,
    discarded_reported,
    pct_discarded_reported,
    distance_missing,
    feeder_missing,
    moving_missing,
    all_three_missing,
    distance_zero,
    moving_missing_at_zero
  )
)
write_table(sequence_counts, "consistency_B_sequences.csv")

# The text gives 20 sequences per newt and 1166 sequences in all.
count_verdict <- ifelse(
  n_newts * per_newt_reported == sequences_reported,
  "consistent",
  "inconsistent"
)
count_detail <- sprintf(
  "53 x 20 = %d; 53 x %d = %d, the 1166 of the text and of the dataset",
  n_newts * per_newt_reported,
  n_slots,
  n_newts * n_slots
)
add_check(
  "B",
  "Number of sequences: 53 x 20 as printed against 1166",
  count_verdict,
  count_detail
)

# The text gives 39 discarded sequences; the dataset has other numbers of missing values.
discard_verdict <- ifelse(
  distance_missing == discarded_reported & moving_missing == discarded_reported,
  "consistent",
  "inconsistent"
)
discard_detail <- sprintf(
  "missing: distance %d, distance to feeder %d, time moving %d (%.1f %% of 1166)",
  distance_missing,
  feeder_missing,
  moving_missing,
  100 * moving_missing / nrow(sequences)
)
add_check(
  "B",
  "Discarded sequences: 39 (3.3 %) against missing values in the dataset",
  discard_verdict,
  discard_detail
)

# Time moving is coded as missing where the newt did not move.
smallest_nonzero_distance <- min(sequences$D.tot[sequences$D.tot > 0], na.rm = TRUE)
zero_verdict <- ifelse(
  moving_missing_at_zero == distance_zero,
  "confirmed in the dataset",
  "not confirmed"
)
zero_detail <- sprintf(
  paste0(
    "%d sequences with distance 0; time moving missing in %d of them; ",
    "smallest non-zero distance %.2f"
  ),
  distance_zero,
  moving_missing_at_zero,
  smallest_nonzero_distance
)
add_check(
  "B",
  "Time moving is missing, not zero, in every sequence with zero distance",
  zero_verdict,
  zero_detail
)

# Count missing and zero sequences by treatment cell.
missing_by_cell <- sequences %>%
  group_by(colour, fish) %>%
  summarise(
    newts = n_distinct(NewtID),
    sequences = n(),
    not_tracked = sum(is.na(D.tot)),
    zero_distance = sum(D.tot == 0, na.rm = TRUE),
    time_moving_missing = sum(is.na(Mov.cum)),
    pct_time_moving_missing = 100 * mean(is.na(Mov.cum)),
    median_distance = median(D.tot, na.rm = TRUE),
    mean_distance = mean(D.tot, na.rm = TRUE),
    median_time_moving = median(Mov.cum, na.rm = TRUE),
    mean_time_moving_as_analysed = mean(Mov.cum, na.rm = TRUE),
    mean_time_moving_zero_filled = mean(
      ifelse(is.na(Mov.cum) & !is.na(D.tot) & D.tot == 0, 0, Mov.cum),
      na.rm = TRUE
    ),
    .groups = "drop"
  ) %>%
  mutate(colour = factor(colour, c("Clear", "Medium", "Dark"))) %>%
  arrange(colour, fish)
write_table(missing_by_cell, "consistency_B_missing_by_cell.csv")

# Count them by fish treatment.
missing_by_fish <- sequences %>%
  group_by(fish) %>%
  summarise(
    sequences = n(),
    not_tracked = sum(is.na(D.tot)),
    zero_distance = sum(D.tot == 0, na.rm = TRUE),
    time_moving_missing = sum(is.na(Mov.cum)),
    .groups = "drop"
  )
write_table(missing_by_fish, "consistency_B_missing_by_fish.csv")

# List the newts that have any.
missing_by_newt <- sequences %>%
  group_by(NewtID, colour, fish) %>%
  summarise(
    not_tracked = sum(is.na(D.tot)),
    zero_distance = sum(D.tot == 0, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  filter(not_tracked > 0 | zero_distance > 0) %>%
  arrange(desc(not_tracked + zero_distance))
write_table(missing_by_newt, "consistency_B_missing_by_newt.csv")

untracked_by_fish <- sprintf(
  "%s: %d of %d",
  missing_by_fish$fish,
  missing_by_fish$not_tracked,
  missing_by_fish$sequences
)
untracked_detail <- paste(untracked_by_fish, collapse = "; ")
add_check("B", "Untracked sequences by fish treatment", "descriptive", untracked_detail)

dropped_by_fish <- sprintf(
  "%s: %d of %d",
  missing_by_fish$fish,
  missing_by_fish$time_moving_missing,
  missing_by_fish$sequences
)
dropped_detail <- paste(dropped_by_fish, collapse = "; ")
add_check(
  "B",
  "Sequences dropped from the time-moving analysis by fish treatment",
  "descriptive",
  dropped_detail
)

# C. Units and ranges ----

# Unit of a variable as the dictionary sheet gives it, between brackets.
unit_in_dictionary <- function(variable_name) {
  description <- dictionary$description[dictionary$variable == variable_name]
  sub(".*\\((.*)\\).*", "\\1", description)
}

arena_diagonal_cm <- sqrt(text_number("arena_length")^2 + text_number("arena_width")^2)
units_ranges <- tibble(
  variable = c("D.tot", "DF.mean", "Mov.cum"),
  unit_in_paper = c("mm", "mm", "s"),
  unit_in_dataset_dictionary = c(
    unit_in_dictionary("D.tot"),
    unit_in_dictionary("DF.mean"),
    unit_in_dictionary("Mov.cum")
  ),
  min = c(
    min(sequences$D.tot, na.rm = TRUE),
    min(sequences$DF.mean, na.rm = TRUE),
    min(sequences$Mov.cum, na.rm = TRUE)
  ),
  median = c(
    median(sequences$D.tot, na.rm = TRUE),
    median(sequences$DF.mean, na.rm = TRUE),
    median(sequences$Mov.cum, na.rm = TRUE)
  ),
  max = c(
    max(sequences$D.tot, na.rm = TRUE),
    max(sequences$DF.mean, na.rm = TRUE),
    max(sequences$Mov.cum, na.rm = TRUE)
  ),
  bound = c(NA, arena_diagonal_cm, 1800),
  bound_is = c(NA, "arena diagonal, cm (30 x 25 cm)", "sequence length, s")
)
write_table(units_ranges, "consistency_C_units_ranges.csv")

units_detail <- sprintf(
  paste0(
    "distance to feeder: median %.1f, max %.1f; the arena diagonal is %.1f cm, ",
    "so the values are on the cm scale of the arena"
  ),
  units_ranges$median[2],
  units_ranges$max[2],
  arena_diagonal_cm
)
add_check(
  "C",
  "Unit of the two distances: paper (mm) against dataset dictionary (cm)",
  "inconsistent",
  units_detail
)

# Time moving against distance: how much "moving" time goes with almost no displacement.
tracked_both <- sequences %>%
  filter(!is.na(D.tot), !is.na(Mov.cum))
median_moving <- median(tracked_both$Mov.cum)
n_short_distance <- sum(tracked_both$D.tot < 10)
n_short_but_moving <- sum(tracked_both$D.tot < 10 & tracked_both$Mov.cum > 600)
moving_vs_distance <- tibble(
  quantity = c(
    "sequences with both variables",
    "Spearman correlation, distance and time moving",
    "share of sequences with time moving above 90 % of the sequence",
    "median time moving, s",
    "sequences with distance below 10 units",
    "of which time moving above 600 s",
    "median time moving in those, s"
  ),
  value = c(
    nrow(tracked_both),
    cor(tracked_both$D.tot, tracked_both$Mov.cum, method = "spearman"),
    mean(tracked_both$Mov.cum > 0.9 * 1800),
    median_moving,
    n_short_distance,
    n_short_but_moving,
    median(tracked_both$Mov.cum[tracked_both$D.tot < 10])
  )
)
write_table(moving_vs_distance, "consistency_C_time_moving_vs_distance.csv")

moving_detail <- sprintf(
  paste0(
    "median time moving %.0f s of 1800; %d sequences travel less than 10 distance units, ",
    "%d of them with more than 600 s 'moving'"
  ),
  median_moving,
  n_short_distance,
  n_short_but_moving
)
add_check("C", "Time spent moving against distance travelled", "descriptive", moving_detail)

# D. Dates: capture, test, interval, day labels ----

newt_intervals <- newts %>%
  mutate(days_capture_to_test = as.numeric(Date_Test - Capture_date))

capture_dates <- tibble(
  quantity = c(
    "first capture date (dataset)",
    "last capture date (dataset)",
    "first capture date (paper)",
    "last capture date (paper)"
  ),
  value = c(
    format(min(newts$Capture_date)),
    format(max(newts$Capture_date)),
    text_numbers$value[text_numbers$quantity == "capture_first"],
    text_numbers$value[text_numbers$quantity == "capture_last"]
  )
)
write_table(capture_dates, "consistency_D_dates.csv")

# Days from capture to test: the paper, one value per newt, one value per sequence.
days_per_sequence <- as.numeric(sequences$Date_Test - sequences$Capture_date)
interval_summary <- tibble(
  source = c("paper", "dataset, one value per newt", "dataset, one value per sequence"),
  mean = c(
    text_number("capture_to_test_mean"),
    mean(newt_intervals$days_capture_to_test),
    mean(days_per_sequence)
  ),
  sd = c(
    text_number("capture_to_test_sd"),
    sd(newt_intervals$days_capture_to_test),
    sd(days_per_sequence)
  ),
  min = c(
    text_number("capture_to_test_min"),
    min(newt_intervals$days_capture_to_test),
    NA
  ),
  max = c(
    text_number("capture_to_test_max"),
    max(newt_intervals$days_capture_to_test),
    NA
  )
)
write_table(interval_summary, "consistency_D_capture_to_test.csv")

mean_differs_by <- abs(interval_summary$mean[2] - interval_summary$mean[1])
sd_differs_by <- abs(interval_summary$sd[2] - interval_summary$sd[1])
interval_verdict <- ifelse(
  mean_differs_by < 0.005 & sd_differs_by < 0.005,
  "consistent",
  "inconsistent"
)
interval_detail <- sprintf(
  "dataset, per newt: %.2f +/- %.2f (range %d-%d)",
  interval_summary$mean[2],
  interval_summary$sd[2],
  interval_summary$min[2],
  interval_summary$max[2]
)
add_check(
  "D",
  "Days between capture and test: 4.89 +/- 1.83 against the dataset",
  interval_verdict,
  interval_detail
)

# Test days: does the label (Day1, Day2, ...) follow the order of the dates?
test_days <- newts %>%
  count(Date_Test, Trial_Day, name = "newts") %>%
  arrange(Date_Test) %>%
  mutate(
    rank_by_date = row_number(),
    label_number = as.integer(sub("Day", "", Trial_Day)),
    label_follows_date = rank_by_date == label_number,
    gap_days_from_previous = as.numeric(Date_Test - lag(Date_Test))
  )
write_table(test_days, "consistency_D_test_days.csv")

days_verdict <- ifelse(all(test_days$label_follows_date), "consistent", "inconsistent")
days_listed <- sprintf(
  "%s %s (%d)",
  format(test_days$Date_Test, "%d %b"),
  test_days$Trial_Day,
  test_days$newts
)
days_detail <- paste(days_listed, collapse = "; ")
add_check("D", "Test-day labels against test dates", days_verdict, days_detail)

# E. The design as the dataset shows it ----

newts_per_cell <- newts %>%
  count(colour, fish, name = "newts") %>%
  mutate(colour = factor(colour, c("Clear", "Medium", "Dark"))) %>%
  arrange(colour, fish)
write_table(newts_per_cell, "consistency_E_newts_per_cell.csv")

# Cross the treatment cells with site, test day and arena.
newts_site_by_cell <- newts %>%
  count(SiteID, colour, fish, name = "newts") %>%
  pivot_wider(names_from = c(colour, fish), values_from = newts, values_fill = 0)
write_table(newts_site_by_cell, "consistency_E_newts_site_by_cell.csv")

newts_day_by_cell <- newts %>%
  count(Date_Test, Trial_Day, colour, fish, name = "newts") %>%
  pivot_wider(names_from = c(colour, fish), values_from = newts, values_fill = 0)
write_table(newts_day_by_cell, "consistency_E_newts_day_by_cell.csv")

newts_arena_by_cell <- newts %>%
  count(Arena, colour, fish, name = "newts") %>%
  pivot_wider(names_from = c(colour, fish), values_from = newts, values_fill = 0)
write_table(newts_arena_by_cell, "consistency_E_newts_arena_by_cell.csv")

newts_per_site <- newts %>%
  count(SiteID, name = "newts")
write_table(newts_per_site, "consistency_E_newts_per_site.csv")

n_cell_means <- nrow(newts_per_cell) * n_slots
design_detail <- sprintf(
  paste0(
    "%d to %d newts in each of the %d colour x fish cells; the full model has %d ",
    "cell-by-slot means (%d fixed-effect parameters) for %d newts"
  ),
  min(newts_per_cell$newts),
  max(newts_per_cell$newts),
  nrow(newts_per_cell),
  n_cell_means,
  n_cell_means,
  n_newts
)
add_check("E", "Newts per treatment cell", "descriptive", design_detail)

# F. Number of pairwise tests behind the asterisks ----

n_colours <- n_distinct(sequences$colour)
n_fish_levels <- n_distinct(sequences$fish)
n_cue_tests <- n_colours * n_slots
n_pair_tests <- choose(n_colours, 2) * n_fish_levels * n_slots
pairwise_tests <- tibble(
  family = c(
    "fish vs no fish, within colour and slot",
    "colour pairs, within fish treatment and slot",
    "both families, one response",
    "both families, two responses"
  ),
  tests = c(
    n_cue_tests,
    n_pair_tests,
    n_cue_tests + n_pair_tests,
    2 * (n_cue_tests + n_pair_tests)
  ),
  expected_false_positives_at_0.05 = tests * 0.05
)
write_table(pairwise_tests, "consistency_F_pairwise_tests.csv")

# Count the comparisons the Results report as significant.
pairwise_reported <- reported_pairwise %>%
  filter(!is.na(slot)) %>%
  mutate(family = ifelse(comparison == "fish vs no fish", "fish vs no fish", "colour pairs")) %>%
  count(response, family, name = "reported_significant")
write_table(pairwise_reported, "consistency_F_pairwise_reported.csv")

pairwise_detail <- sprintf(
  paste0(
    "%d slot-wise comparisons per response (%d + %d), %d for the two responses; ",
    "%d reported as significant at P < 0.05; %.0f expected at that level per response ",
    "if no difference existed and tests were unadjusted across slots"
  ),
  pairwise_tests$tests[3],
  pairwise_tests$tests[1],
  pairwise_tests$tests[2],
  pairwise_tests$tests[4],
  sum(pairwise_reported$reported_significant),
  pairwise_tests$expected_false_positives_at_0.05[3]
)
add_check("F", "Pairwise comparisons by time slot", "descriptive", pairwise_detail)

# G. Hours of reduced activity quoted in the Discussion ----

hours_in_discussion <- tibble(
  within = c("clear", "dark"),
  hours_in_discussion = c(
    text_number("hours_reduced_clear"),
    text_number("hours_reduced_dark")
  )
)
hours_reduced <- reported_pairwise %>%
  filter(response == "distance", comparison == "fish vs no fish") %>%
  count(within, name = "significant_slots") %>%
  left_join(hours_in_discussion, by = "within")
write_table(hours_reduced, "consistency_G_hours_reduced.csv")

hours_listed <- sprintf(
  "%s: %d significant slots",
  hours_reduced$within,
  hours_reduced$significant_slots
)
hours_detail <- paste(hours_listed, collapse = "; ")
add_check(
  "G",
  "Discussion: reduced over 6 h in dark water and 3 h in clear water",
  "consistent with the count of significant slots",
  hours_detail
)

# H. Raw cell-by-slot medians, for the review's first look at the data (no model) ----

cell_by_slot <- sequences %>%
  group_by(colour, fish, Trial, Trial_Time) %>%
  summarise(
    n = sum(!is.na(D.tot)),
    median_distance = median(D.tot, na.rm = TRUE),
    mean_log10_distance_plus1 = mean(log10(D.tot + 1), na.rm = TRUE),
    zero_distance = sum(D.tot == 0, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  arrange(colour, fish, Trial)
write_table(cell_by_slot, "consistency_H_cell_by_slot.csv")

# Median distance in the first six slots and in the rest, fish and no fish side by side.
block_labels <- c("slots 1-6 (15:30 to 21:00)", "slots 7-22")
first_six_slots <- sequences %>%
  mutate(block = cut(Trial, c(0, 6, 22), labels = block_labels)) %>%
  group_by(colour, fish, block) %>%
  summarise(median_distance = median(D.tot, na.rm = TRUE), .groups = "drop") %>%
  pivot_wider(names_from = fish, values_from = median_distance)
write_table(first_six_slots, "consistency_H_first_six_slots.csv")

# I. Supplementary Tables S2 and S3 (contrasts by slot) ----

# S2 is captioned as distance travelled, S3 as proportion of time spent moving. Parsed from the
# supplement by R/00_parse_supplement.R (data/raw/tableS2_S3_contrasts.csv, local; see
# EXTRACTION_LOG.md); z and P as printed. The outputs of this block are summaries and the rows
# the concerns cite, never the two tables whole (protocol/copyright.md §3).
contrasts_path <- file.path(article_dir, "data/raw/tableS2_S3_contrasts.csv")
if (!file.exists(contrasts_path)) {
  stop(
    "data/raw/tableS2_S3_contrasts.csv is missing: run R/00_parse_supplement.R first ",
    "(it needs the supplement in paper/)"
  )
}
contrasts <- read_raw("data/raw/tableS2_S3_contrasts.csv") %>%
  mutate(family = ifelse(contrast == "fish - no fish", "fish vs no fish", "colour pairs"))

# Each table must hold the 132 colour-pair rows and the 66 cue rows counted in block F.
rows_by_family <- count(contrasts, table, family)
rows_expected <- rep(c(pairwise_tests$tests[2], pairwise_tests$tests[1]), 2)
stopifnot(
  nrow(contrasts) == 2 * pairwise_tests$tests[3],
  all(rows_by_family$n == rows_expected)
)

# Put the two tables side by side, contrast by contrast.
s2_s3_pairs <- contrasts %>%
  select(table, family, contrast, within, hour, slot, estimate, se, p_value) %>%
  pivot_wider(names_from = table, values_from = c(estimate, se, p_value)) %>%
  mutate(abs_diff_estimate = abs(estimate_S2 - estimate_S3))

s2_s3_agreement <- tibble(
  rows = nrow(s2_s3_pairs),
  within_0.005 = sum(s2_s3_pairs$abs_diff_estimate <= 0.0051),
  within_0.02 = sum(s2_s3_pairs$abs_diff_estimate <= 0.02),
  max_abs_diff = max(s2_s3_pairs$abs_diff_estimate),
  correlation = cor(s2_s3_pairs$estimate_S2, s2_s3_pairs$estimate_S3)
)
write_table(s2_s3_agreement, "consistency_I_S2_against_S3_summary.csv")

s2_s3_differing <- s2_s3_pairs %>%
  filter(abs_diff_estimate > 0.02) %>%
  arrange(desc(abs_diff_estimate))
write_table(s2_s3_differing, "consistency_I_S2_against_S3_differing.csv")

agreement_detail <- sprintf(
  paste0(
    "%d of %d estimates agree within 0.02 (%d within 0.005), correlation %.3f, ",
    "largest difference %.2f; two different responses on two different scales would not agree"
  ),
  s2_s3_agreement$within_0.02,
  s2_s3_agreement$rows,
  s2_s3_agreement$within_0.005,
  s2_s3_agreement$correlation,
  s2_s3_agreement$max_abs_diff
)
add_check(
  "I",
  "Table S3 (captioned time spent moving) against Table S2 (distance travelled)",
  "inconsistent",
  agreement_detail
)

# Which slots each table marks at P < 0.05, against the Results text (pairwise_significant.csv).
slot_of_hhmm <- function(hhmm) {
  match(as.integer(hhmm) %/% 100, c(15:23, 0:12))
}
text_slots <- reported_pairwise %>%
  filter(comparison == "fish vs no fish", !is.na(slot)) %>%
  mutate(slot_number = slot_of_hhmm(slot)) %>%
  group_by(response, within) %>%
  summarise(text_slots = paste(sort(slot_number), collapse = ","), .groups = "drop")
table_slots <- contrasts %>%
  filter(family == "fish vs no fish", p_value < 0.05) %>%
  group_by(table, within) %>%
  summarise(slots = paste(sort(slot), collapse = ","), .groups = "drop") %>%
  pivot_wider(names_from = table, values_from = slots, names_prefix = "table_")
significant_slots <- text_slots %>%
  pivot_wider(names_from = response, values_from = text_slots, names_prefix = "text_") %>%
  left_join(table_slots, by = "within")
names(significant_slots) <- gsub(" ", "_", names(significant_slots))
write_table(significant_slots, "consistency_I_significant_slots.csv")

s2_matches_text <- all(significant_slots$text_distance == significant_slots$table_S2)
s3_matches_text <- all(significant_slots$text_time_moving == significant_slots$table_S3)
slots_verdict <- ifelse(
  s2_matches_text && !s3_matches_text,
  "S2 matches the text for distance; S3 does not match the text for time moving",
  "see detail"
)
slots_listed <- sprintf(
  "%s: text distance %s, S2 %s; text time moving %s, S3 %s",
  significant_slots$within,
  significant_slots$text_distance,
  significant_slots$table_S2,
  significant_slots$text_time_moving,
  significant_slots$table_S3
)
slots_detail <- paste(slots_listed, collapse = " | ")
add_check(
  "I",
  "Fish vs no fish, slots at P < 0.05: Results text against Tables S2 and S3",
  slots_verdict,
  slots_detail
)

# Adjustment actually applied: P as printed against the unadjusted two-sided normal P of the
# printed z.
adjustment <- contrasts %>%
  mutate(p_unadjusted = 2 * pnorm(-abs(z_ratio))) %>%
  group_by(table, family) %>%
  summarise(
    tests = n(),
    max_abs_diff_printed_vs_unadjusted = max(abs(p_value - p_unadjusted)),
    significant_printed = sum(p_value < 0.05),
    significant_unadjusted = sum(p_unadjusted < 0.05),
    significant_holm_over_slots = sum(p.adjust(p_unadjusted, "holm") < 0.05),
    .groups = "drop"
  )
write_table(adjustment, "consistency_I_adjustment.csv")

# The fish against no fish contrasts printed below 0.05 in either table, with their
# Holm-adjusted P.
significant_contrasts <- contrasts %>%
  filter(family == "fish vs no fish") %>%
  group_by(table) %>%
  mutate(
    p_unadjusted = 2 * pnorm(-abs(z_ratio)),
    p_holm_over_slots = p.adjust(p_unadjusted, "holm")
  ) %>%
  ungroup() %>%
  filter(p_value < 0.05) %>%
  select(table, within, hour, slot, estimate, se, z_ratio, p_value, p_holm_over_slots) %>%
  arrange(table, within, slot)
write_table(significant_contrasts, "consistency_I_significant_contrasts.csv")

# Table S2, fish against no fish: what is left after a Holm adjustment over the 66 slots.
s2_cue_adjustment <- adjustment %>%
  filter(table == "S2", family == "fish vs no fish")
s2_holm_significant <- contrasts %>%
  filter(table == "S2", family == "fish vs no fish") %>%
  mutate(p_holm = p.adjust(2 * pnorm(-abs(z_ratio)), "holm")) %>%
  filter(p_holm < 0.05)
holm_listed <- sprintf("%s %02d00", s2_holm_significant$within, s2_holm_significant$hour)
adjustment_detail <- sprintf(
  paste0(
    "Table S2: the %d printed P values equal the unadjusted normal P of the printed z ",
    "(largest difference %.3f, rounding of z); %d below 0.05 as printed; ",
    "%d after a Holm adjustment over the %d slot-wise tests, from the rounded z (%s)"
  ),
  s2_cue_adjustment$tests,
  s2_cue_adjustment$max_abs_diff_printed_vs_unadjusted,
  s2_cue_adjustment$significant_printed,
  s2_cue_adjustment$significant_holm_over_slots,
  s2_cue_adjustment$tests,
  paste(holm_listed, collapse = ", ")
)
add_check(
  "I",
  "Fish vs no fish comparisons: are the printed P values adjusted?",
  "not adjusted",
  adjustment_detail
)

# Summary of the checks ----

check_summary <- bind_rows(check_rows)
write_table(check_summary, "consistency_summary.csv")

# Print the summary and the main tables to the console.
print(as.data.frame(check_summary), right = FALSE)
cat("\n")
print(as.data.frame(missing_by_cell), digits = 4)
cat("\n")
print(as.data.frame(test_days))
cat("\n")
print(as.data.frame(table1_check), digits = 4)
cat("\n")
print(as.data.frame(first_six_slots), digits = 4)
cat("\n")
print(as.data.frame(units_ranges), digits = 4)
cat("\n")
print(as.data.frame(moving_vs_distance), digits = 4)
