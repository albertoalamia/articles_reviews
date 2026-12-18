# 02_consistency_checks.R — Kong et al. 2026, BMC Psychiatry (P004)
#
# Stage 1 checks: what the paper prints against itself. No data are public and no model is
# fitted here.
# Inputs : data/raw/text_numbers.csv (columns quantity, value), one CSV per table,
#          table1_demographics.csv to table8_motion.csv, and tests_inventory.csv (the tests the
#          paper reports, counted by hand from the text)
#          (transcribed from the paper, see data/raw/EXTRACTION_LOG.md)
# Outputs: output/tables/consistency_*.csv (one file per block) and
#          output/tables/consistency_summary.csv (one row per check, read by review.qmd)
# Run    : from the nix shell, any working directory inside the repo:
#          Rscript BMCPsychiatry_brain_function_adolescent_social_anxiety_Kong_2026/R/02_consistency_checks.R

library(dplyr)
library(readr)

# Recomputation functions shared by all reviews (tests in lib/tests/).
source(here::here("lib/consistency.R"))

# Paths and helpers ----

article_dir <- here::here("BMCPsychiatry_brain_function_adolescent_social_anxiety_Kong_2026")

# Scratch runs redirect the output folder with the environment variable.
tables_dir <- Sys.getenv("P004_TABLES", file.path(article_dir, "output/tables"))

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

# Verdict of a check from a logical vector: every element must hold.
verdict_of <- function(conditions) {
  ifelse(all(conditions), "consistent", "inconsistent")
}

# Student t for two independent groups from their means, SDs and sizes (pooled variance).
student_t_from_summary <- function(mean_1, sd_1, n_1, mean_2, sd_2, n_2) {
  df <- n_1 + n_2 - 2
  pooled_sd <- sqrt(((n_1 - 1) * sd_1^2 + (n_2 - 1) * sd_2^2) / df)
  se <- pooled_sd * sqrt(1 / n_1 + 1 / n_2)
  t <- (mean_1 - mean_2) / se
  data.frame(
    t = t,
    df = df,
    se = se,
    pooled_sd = pooled_sd,
    p_two_sided = 2 * pt(-abs(t), df)
  )
}

# Smallest and largest |t| compatible with means and SDs rounded to a number of decimals.
student_t_range <- function(mean_1, sd_1, n_1, mean_2, sd_2, n_2, decimals) {
  half_unit <- 0.5 * 10^(-decimals)
  difference <- abs(mean_1 - mean_2)
  smallest <- student_t_from_summary(
    mean_1 = pmax(difference - 2 * half_unit, 0),
    sd_1 = sd_1 + half_unit,
    n_1 = n_1,
    mean_2 = 0,
    sd_2 = sd_2 + half_unit,
    n_2 = n_2
  )
  largest <- student_t_from_summary(
    mean_1 = difference + 2 * half_unit,
    sd_1 = sd_1 - half_unit,
    n_1 = n_1,
    mean_2 = 0,
    sd_2 = sd_2 - half_unit,
    n_2 = n_2
  )
  data.frame(t_abs_low = smallest$t, t_abs_high = largest$t)
}

# Two-sided P of a correlation coefficient with a given number of residual degrees of freedom.
p_from_r <- function(r, df) {
  t <- r * sqrt(df / (1 - r^2))
  2 * pt(-abs(t), df)
}

# Does a percentage printed to one decimal correspond to a whole number of participants?
count_from_percent <- function(percent, n) {
  count <- round(percent / 100 * n)
  data.frame(
    count = count,
    percent_recomputed = 100 * count / n,
    possible = abs(100 * count / n - percent) < 0.05 + 1e-9
  )
}

# Standard error of an AUC by Hanley and McNeil (1982), used for the test against 0.5.
hanley_mcneil_se <- function(auc, n_positive, n_negative) {
  q_one <- auc / (2 - auc)
  q_two <- 2 * auc^2 / (1 + auc)
  variance <- (
    auc * (1 - auc) +
      (n_positive - 1) * (q_one - auc^2) +
      (n_negative - 1) * (q_two - auc^2)
  ) / (n_positive * n_negative)
  sqrt(variance)
}

# Largest sum of squares about their own mean of `count` values with a given mean, all between
# `lower` and `upper`: as many values as possible at the two ends, one value in between.
max_ss_bounded <- function(count, mean, lower, upper) {
  n_at_upper <- floor(count * (mean - lower) / (upper - lower) + 1e-9)
  n_at_upper <- min(n_at_upper, count - 1)
  n_at_lower <- count - n_at_upper - 1
  middle_value <- count * mean - n_at_upper * upper - n_at_lower * lower
  values <- c(rep(upper, n_at_upper), rep(lower, n_at_lower), middle_value)
  sum((values - mean)^2)
}

# Can a mean printed to `decimals` places be the mean of `n` whole numbers? As the GRIM test of
# lib/consistency.R, but a value that falls exactly on a rounding half counts as possible.
mean_possible_for_integers <- function(mean, n, decimals) {
  candidate_sums <- round(mean * n) + c(-1, 0, 1)
  distance <- abs(candidate_sums / n - mean)
  any(distance <= 0.5 * 10^(-decimals) + 1e-9)
}

# Numbers transcribed from the paper ----

text_numbers <- read_raw("data/raw/text_numbers.csv")
table1 <- read_raw("data/raw/table1_demographics.csv")
table3 <- read_raw("data/raw/table3_correlations.csv")
table4 <- read_raw("data/raw/table4_roc.csv")
table5 <- read_raw("data/raw/table5_fixed_feature.csv")
table6 <- read_raw("data/raw/table6_nested.csv")
table7 <- read_raw("data/raw/table7_age_overlap.csv")
table8 <- read_raw("data/raw/table8_motion.csv")

# Value of one quantity transcribed from the text, as a number.
text_number <- function(quantity_name) {
  value <- as.numeric(text_numbers$value[text_numbers$quantity == quantity_name])
  stopifnot(length(value) == 1)
  value
}

n_sad <- text_number("n_sad")
n_hc <- text_number("n_hc")
n_total <- n_sad + n_hc

# A. Table 1: sex, age and head movement ----

sex_row <- table1 %>%
  filter(item == "Sex (Female)")
age_row <- table1 %>%
  filter(item == "Age (years)")
motion_row <- table1 %>%
  filter(item == "Mean head movement (mm)")

# Sex: percentages, chi-square without continuity correction, Cramer's V.
female_sad <- as.numeric(sex_row$sad_value)
female_hc <- as.numeric(sex_row$hc_value)
sex_counts <- matrix(
  c(female_sad, n_sad - female_sad, female_hc, n_hc - female_hc),
  nrow = 2,
  byrow = TRUE
)
sex_test <- suppressWarnings(chisq.test(sex_counts, correct = FALSE))
sex_check <- tibble(
  pct_female_sad_reported = as.numeric(sex_row$sad_spread),
  pct_female_sad = 100 * female_sad / n_sad,
  pct_female_hc_reported = as.numeric(sex_row$hc_spread),
  pct_female_hc = 100 * female_hc / n_hc,
  chi_square_reported = sex_row$statistic,
  chi_square = unname(sex_test$statistic),
  p_reported = sex_row$p_reported,
  p_recomputed = sex_test$p.value,
  v_reported = sex_row$effect_size,
  v_recomputed = sqrt(unname(sex_test$statistic) / n_total)
)
write_table(sex_check, "consistency_A_sex.csv")

sex_verdict <- verdict_of(c(
  abs(sex_check$pct_female_sad - sex_check$pct_female_sad_reported) < 0.05,
  abs(sex_check$pct_female_hc - sex_check$pct_female_hc_reported) < 0.05,
  abs(sex_check$chi_square - sex_check$chi_square_reported) < 0.0006,
  abs(sex_check$p_recomputed - sex_check$p_reported) < 0.0006,
  abs(sex_check$v_recomputed - sex_check$v_reported) < 0.0006
))
sex_detail <- sprintf(
  "chi-square = %.3f, P = %.3f, V = %.3f recomputed; %.3f, %.3f, %.3f reported",
  sex_check$chi_square,
  sex_check$p_recomputed,
  sex_check$v_recomputed,
  sex_check$chi_square_reported,
  sex_check$p_reported,
  sex_check$v_reported
)
add_check("A", "Sex: percentages, chi-square, P and V from the counts", sex_verdict, sex_detail)

# Age: Student t (as the paper states, df = 89), Welch t for comparison, and the effect size.
age_mean_sad <- as.numeric(age_row$sad_value)
age_sd_sad <- as.numeric(age_row$sad_spread)
age_mean_hc <- as.numeric(age_row$hc_value)
age_sd_hc <- as.numeric(age_row$hc_spread)
age_student <- student_t_from_summary(age_mean_sad, age_sd_sad, n_sad, age_mean_hc, age_sd_hc, n_hc)
age_range <- student_t_range(
  age_mean_sad,
  age_sd_sad,
  n_sad,
  age_mean_hc,
  age_sd_hc,
  n_hc,
  decimals = 2
)
age_welch <- t_welch_from_summary(age_mean_sad, age_sd_sad, n_sad, age_mean_hc, age_sd_hc, n_hc)
age_check <- tibble(
  t_reported = age_row$statistic,
  t_student = age_student$t,
  t_abs_low = age_range$t_abs_low,
  t_abs_high = age_range$t_abs_high,
  df_student = age_student$df,
  t_welch = age_welch$t,
  df_welch = age_welch$df,
  sd_ratio = age_sd_sad / age_sd_hc,
  d_reported = age_row$effect_size,
  d_pooled_sd = abs(age_mean_sad - age_mean_hc) / age_student$pooled_sd,
  d_two_t_over_root_df = 2 * abs(age_row$statistic) / sqrt(age_row$df),
  mean_difference = age_mean_sad - age_mean_hc
)
write_table(age_check, "consistency_A_age.csv")

# The means look printed to two decimals with a padding zero, so the range uses two decimals.
age_t_verdict <- verdict_of(c(
  abs(age_check$t_reported) >= age_check$t_abs_low - 0.0005,
  abs(age_check$t_reported) <= age_check$t_abs_high + 0.0005
))
age_t_detail <- sprintf(
  paste0(
    "Student t(%d) = %.3f recomputed (|t| from %.3f to %.3f with rounding); %.3f reported; ",
    "Welch t(%.1f) = %.3f; SD ratio %.2f"
  ),
  age_check$df_student,
  age_check$t_student,
  age_check$t_abs_low,
  age_check$t_abs_high,
  age_check$t_reported,
  age_check$df_welch,
  age_check$t_welch,
  age_check$sd_ratio
)
add_check("A", "Age: t from the means, SDs and n", age_t_verdict, age_t_detail)

age_d_verdict <- ifelse(
  abs(age_check$d_two_t_over_root_df - age_check$d_reported) < 0.006,
  "consistent",
  "inconsistent"
)
age_d_detail <- sprintf(
  paste0(
    "d = %.3f reported; %.3f from the pooled SD; %.3f as 2t / sqrt(df), a formula for equal ",
    "group sizes"
  ),
  age_check$d_reported,
  age_check$d_pooled_sd,
  age_check$d_two_t_over_root_df
)
add_check("A", "Age: Cohen's d", age_d_verdict, age_d_detail)

# Head movement: z, P and r from U, by the normal approximation without a correction for ties.
u_reported <- motion_row$statistic
u_mean <- n_sad * n_hc / 2
u_sd <- sqrt(n_sad * n_hc * (n_total + 1) / 12)
motion_z <- (u_reported - u_mean) / u_sd
motion_check <- tibble(
  u_reported = u_reported,
  u_expected_under_null = u_mean,
  z_no_ties = motion_z,
  p_no_ties = 2 * pnorm(-abs(motion_z)),
  p_reported = motion_row$p_reported,
  r_no_ties = abs(motion_z) / sqrt(n_total),
  r_reported = motion_row$effect_size,
  auc_equivalent = u_reported / (n_sad * n_hc)
)
write_table(motion_check, "consistency_A_head_movement.csv")

# Ties make the reported P slightly smaller than this one; a tolerance of 0.02 allows for them.
motion_verdict <- verdict_of(c(
  abs(motion_check$p_no_ties - motion_check$p_reported) < 0.02,
  abs(motion_check$r_no_ties - motion_check$r_reported) < 0.005
))
motion_detail <- sprintf(
  paste0(
    "z = %.3f, P = %.3f, r = %.3f without tie correction; P = %.3f, r = %.3f reported; U / (n1 ",
    "n2) = %.3f"
  ),
  motion_check$z_no_ties,
  motion_check$p_no_ties,
  motion_check$r_no_ties,
  motion_check$p_reported,
  motion_check$r_reported,
  motion_check$auc_equivalent
)
add_check("A", "Head movement: P and r from U", motion_verdict, motion_detail)

# B. Table 3: P of each partial correlation from r and its degrees of freedom ----

# Partial correlation within the patients, controlling for age and sex.
correlation_df <- n_sad - 2 - text_number("n_partial_covariates")
r_half_unit <- 0.0005
table3_check <- table3 %>%
  mutate(
    df = correlation_df,
    p_recomputed = p_from_r(r, df),
    p_low = p_from_r(abs(r) + r_half_unit, df),
    p_high = p_from_r(pmax(abs(r) - r_half_unit, 0), df),
    consistent = p_reported >= p_low - 0.0005 & p_reported <= p_high + 0.0005,
    ci_low = tanh(atanh(r) - qnorm(0.975) / sqrt(df - 1)),
    ci_high = tanh(atanh(r) + qnorm(0.975) / sqrt(df - 1))
  )
write_table(table3_check, "consistency_B_table3_correlations.csv")

table3_verdict <- verdict_of(table3_check$consistent)
table3_detail <- sprintf(
  "%d of %d P values reproduce from r with df = %d; widest 95%% interval from %.2f to %.2f",
  sum(table3_check$consistent),
  nrow(table3_check),
  correlation_df,
  min(table3_check$ci_low),
  max(table3_check$ci_high)
)
add_check("B", "Table 3: P from r, n = 55, two covariates", table3_verdict, table3_detail)

# The correlation of age with the parietal ALFF within the patients (Results text).
age_r <- text_number("age_parietal_r_sad")
age_r_p_reported <- text_number("age_parietal_p_sad")
age_r_p <- p_from_r(age_r, n_sad - 2)
age_r_verdict <- ifelse(abs(age_r_p - age_r_p_reported) < 0.0006, "consistent", "inconsistent")
age_r_detail <- sprintf(
  "r = %.3f, df = %d: P = %.4f recomputed; %.3f reported",
  age_r,
  n_sad - 2,
  age_r_p,
  age_r_p_reported
)
add_check("B", "Age with parietal ALFF within the patients: P from r", age_r_verdict, age_r_detail)

# Smallest correlation that n = 55 with two covariates detects with 80% power at alpha 0.05.
detectable_z <- (qnorm(0.975) + qnorm(0.80)) / sqrt(correlation_df - 1)
detectable_r <- tanh(detectable_z)
power_detail <- sprintf(
  "df = %d: |r| of %.2f or more for 80%% power at two-sided 0.05, one test, no correction",
  correlation_df,
  detectable_r
)
add_check("B", "Table 3: smallest correlation detectable with 80% power", "note", power_detail)

# C. Tables 4 and 5: the ROC analyses of the six clusters ----

# Sensitivity is a count out of 55 patients, specificity a count out of 36 controls.
sensitivity_counts <- count_from_percent(table4$sensitivity_pct, n_sad)
specificity_counts <- count_from_percent(table4$specificity_pct, n_hc)

# The two tests of AUC = 0.5: Mann-Whitney (SE under the null) and Hanley-McNeil (SE at the AUC).
auc_null_se <- sqrt((n_total + 1) / (12 * n_sad * n_hc))
table4_check <- table4 %>%
  left_join(
    table5 %>%
      select(region, measure, auc_p_reported, auc_p_type),
    by = c("region", "measure")
  ) %>%
  mutate(
    true_positives = sensitivity_counts$count,
    sensitivity_possible = sensitivity_counts$possible,
    true_negatives = specificity_counts$count,
    specificity_possible = specificity_counts$possible,
    youden = (sensitivity_pct + specificity_pct) / 100 - 1,
    p_mann_whitney = 2 * pnorm(-abs(auc - 0.5) / auc_null_se),
    se_hanley_mcneil = hanley_mcneil_se(auc, n_sad, n_hc),
    p_hanley_mcneil = 2 * pnorm(-abs(auc - 0.5) / se_hanley_mcneil),
    se_from_ci = (ci_high - ci_low) / (2 * qnorm(0.975)),
    ci_centre = (ci_high + ci_low) / 2
  )

# Compare each recomputed P with the printed one, exact or as an upper bound.
table4_check <- table4_check %>%
  mutate(
    table4_p_consistent = ifelse(
      p_type == "exact",
      abs(p_mann_whitney - p_reported) < 0.0011,
      p_mann_whitney < p_reported
    ),
    table5_p_consistent = ifelse(
      auc_p_type == "exact",
      abs(p_hanley_mcneil - auc_p_reported) < 0.0011,
      p_hanley_mcneil < auc_p_reported
    )
  )
write_table(table4_check, "consistency_C_roc.csv")

counts_verdict <- verdict_of(c(
  table4_check$sensitivity_possible,
  table4_check$specificity_possible
))
counts_detail <- sprintf(
  "%d of %d sensitivities are a count out of %d; %d of %d specificities a count out of %d",
  sum(table4_check$sensitivity_possible),
  nrow(table4_check),
  n_sad,
  sum(table4_check$specificity_possible),
  nrow(table4_check),
  n_hc
)
add_check(
  "C",
  "Table 4: sensitivity and specificity as whole counts",
  counts_verdict,
  counts_detail
)

table4_p_verdict <- verdict_of(table4_check$table4_p_consistent)
table4_p_detail <- sprintf(
  "%d of %d reproduce as the Mann-Whitney test of the AUC (SE %.4f under the null)",
  sum(table4_check$table4_p_consistent),
  nrow(table4_check),
  auc_null_se
)
add_check("C", "Table 4: P from the AUC and the group sizes", table4_p_verdict, table4_p_detail)

table5_p_verdict <- verdict_of(table4_check$table5_p_consistent)
table5_p_detail <- sprintf(
  "%d of %d reproduce with the Hanley-McNeil SE",
  sum(table4_check$table5_p_consistent),
  nrow(table4_check)
)
add_check("C", "Table 5: AUC-p from the AUC and the group sizes", table5_p_verdict, table5_p_detail)

# The two P values test the same null hypothesis; count how many clear the Bonferroni level.
bonferroni_alpha <- text_number("bonferroni_alpha")
cerebellum <- table4_check %>%
  filter(region == "Cerebellum_6_R")
cerebellum_low <- 2 * pnorm(-abs(cerebellum$auc + 0.0005 - 0.5) /
  hanley_mcneil_se(cerebellum$auc + 0.0005, n_sad, n_hc))
cerebellum_high <- 2 * pnorm(-abs(cerebellum$auc - 0.0005 - 0.5) /
  hanley_mcneil_se(cerebellum$auc - 0.0005, n_sad, n_hc))
bonferroni_detail <- sprintf(
  paste0(
    "level %.5f: %d of 6 below it by the Mann-Whitney P (Table 4), %d of 6 by the ",
    "Hanley-McNeil P (Table 5); cerebellum %.4f and %.4f (%.4f to %.4f over the rounding of ",
    "the AUC)"
  ),
  bonferroni_alpha,
  sum(table4_check$p_mann_whitney < bonferroni_alpha),
  sum(table4_check$p_hanley_mcneil < bonferroni_alpha),
  cerebellum$p_mann_whitney,
  cerebellum$p_hanley_mcneil,
  min(cerebellum_low, cerebellum_high),
  max(cerebellum_low, cerebellum_high)
)
add_check(
  "C",
  "Bonferroni over six AUCs: two P values for one null hypothesis",
  "note",
  bonferroni_detail
)

# The cut-off printed for the cerebellum has a Youden index close to zero.
youden_detail <- sprintf(
  paste0(
    "cerebellum: sensitivity %.1f%%, specificity %.1f%%, Youden index %.3f; the other five ",
    "from %.3f to %.3f"
  ),
  cerebellum$sensitivity_pct,
  cerebellum$specificity_pct,
  cerebellum$youden,
  min(table4_check$youden[table4_check$region != "Cerebellum_6_R"]),
  max(table4_check$youden[table4_check$region != "Cerebellum_6_R"])
)
add_check("C", "Table 4: Youden index at the printed cut-offs", "note", youden_detail)

# D. Tables 5 and 6: cross-validated estimates ----

# Increment over age: the difference of two printed columns.
table5_check <- table5 %>%
  mutate(
    increment_recomputed = age_plus_roi_loocv_auc - age_only_loocv_auc,
    consistent = abs(increment_recomputed - loocv_increment_over_age) < 0.0011,
    auc_direction_free = pmax(auc, 1 - auc),
    loocv_minus_in_sample = loocv_auc - auc_direction_free
  )
write_table(table5_check, "consistency_D_table5.csv")

table5_verdict <- verdict_of(table5_check$consistent)
table5_detail <- sprintf(
  paste0(
    "%d of %d increments equal the difference of the two columns to within 0.001; ",
    "leave-one-out AUC minus in-sample AUC from %.3f to %.3f"
  ),
  sum(table5_check$consistent),
  nrow(table5_check),
  min(table5_check$loocv_minus_in_sample),
  max(table5_check$loocv_minus_in_sample)
)
add_check("D", "Table 5: increment over age", table5_verdict, table5_detail)

# Table 6: counts behind sensitivity and specificity, and the accuracy they give.
nested_sensitivity <- count_from_percent(table6$sensitivity_pct, n_sad)
nested_specificity <- count_from_percent(table6$specificity_pct, n_hc)
table6_check <- table6 %>%
  mutate(
    true_positives = nested_sensitivity$count,
    sensitivity_possible = nested_sensitivity$possible,
    true_negatives = nested_specificity$count,
    specificity_possible = nested_specificity$possible,
    accuracy_recomputed = 100 * (true_positives + true_negatives) / n_total,
    accuracy_consistent = abs(accuracy_recomputed - accuracy_pct) < 0.05 + 1e-9
  )
write_table(table6_check, "consistency_D_table6.csv")

table6_verdict <- verdict_of(c(
  table6_check$sensitivity_possible,
  table6_check$specificity_possible,
  table6_check$accuracy_consistent
))
table6_detail <- sprintf(
  "%d of %d rows: sensitivity and specificity are whole counts and give the printed accuracy",
  sum(
    table6_check$sensitivity_possible &
      table6_check$specificity_possible &
      table6_check$accuracy_consistent
  ),
  nrow(table6_check)
)
add_check("D", "Table 6: accuracy from sensitivity and specificity", table6_verdict, table6_detail)

# Differences of AUC quoted in the text against the table values.
auc_best <- table6$auc[table6$model == "Best single region"]
auc_six <- table6$auc[table6$model == "Six regions"]
auc_six_age <- table6$auc[table6$model == "Six regions plus age"]
auc_age_only <- text_number("age_only_cv_auc")
delta_six_reported <- text_number("delta_auc_six_minus_best")
delta_age_reported <- text_number("delta_auc_age_increment")
delta_verdict <- verdict_of(c(
  abs((auc_six - auc_best) - delta_six_reported) < 0.0011,
  abs((auc_six_age - auc_age_only) - delta_age_reported) < 0.0011
))
delta_detail <- sprintf(
  paste0(
    "six minus best %.3f (reported %.3f); six plus age minus age alone %.3f (reported %.3f); ",
    "best single region minus age alone %.3f"
  ),
  auc_six - auc_best,
  delta_six_reported,
  auc_six_age - auc_age_only,
  delta_age_reported,
  auc_best - auc_age_only
)
add_check("D", "Differences of AUC in the text against Table 6", delta_verdict, delta_detail)

# E. Tables 7 and 8: t and P from the means, SDs and n ----

# Recompute the Student t of each row, with the range that the rounding to three decimals allows.
check_subsample_table <- function(subsample_table) {
  recomputed <- student_t_from_summary(
    subsample_table$sad_mean,
    subsample_table$sad_sd,
    subsample_table$sad_n,
    subsample_table$hc_mean,
    subsample_table$hc_sd,
    subsample_table$hc_n
  )
  rounding_range <- student_t_range(
    subsample_table$sad_mean,
    subsample_table$sad_sd,
    subsample_table$sad_n,
    subsample_table$hc_mean,
    subsample_table$hc_sd,
    subsample_table$hc_n,
    decimals = 3
  )
  welch <- t_welch_from_summary(
    subsample_table$sad_mean,
    subsample_table$sad_sd,
    subsample_table$sad_n,
    subsample_table$hc_mean,
    subsample_table$hc_sd,
    subsample_table$hc_n
  )
  subsample_table %>%
    mutate(
      difference = sad_mean - hc_mean,
      pooled_sd = recomputed$pooled_sd,
      standardised_difference = difference / pooled_sd,
      ci_low = difference - qt(0.975, recomputed$df) * recomputed$se,
      ci_high = difference + qt(0.975, recomputed$df) * recomputed$se,
      t_student = recomputed$t,
      df = recomputed$df,
      t_abs_low = rounding_range$t_abs_low,
      t_abs_high = rounding_range$t_abs_high,
      t_welch = welch$t,
      t_consistent = abs(t_reported) >= t_abs_low - 0.0005 &
        abs(t_reported) <= t_abs_high + 0.0005,
      p_from_reported_t = 2 * pt(-abs(t_reported), df),
      p_consistent = ifelse(
        p_type == "exact",
        abs(p_from_reported_t - p_reported) < 0.0006,
        p_from_reported_t < p_reported
      ),
      auc_binormal = pnorm(difference / sqrt(sad_sd^2 + hc_sd^2))
    )
}

table7_check <- check_subsample_table(table7)
table8_check <- check_subsample_table(table8)
write_table(table7_check, "consistency_E_table7_age_overlap.csv")
write_table(table8_check, "consistency_E_table8_motion.csv")

table7_verdict <- verdict_of(c(table7_check$t_consistent, table7_check$p_consistent))
table7_detail <- sprintf(
  "%d of %d t and %d of %d P reproduce as unadjusted Student t tests, df = %d",
  sum(table7_check$t_consistent),
  nrow(table7_check),
  sum(table7_check$p_consistent),
  nrow(table7_check),
  table7_check$df[1]
)
add_check("E", "Table 7: t and P from the means, SDs and n", table7_verdict, table7_detail)

table8_verdict <- verdict_of(c(table8_check$t_consistent, table8_check$p_consistent))
table8_detail <- sprintf(
  "%d of %d t and %d of %d P reproduce as unadjusted Student t tests, df = %d",
  sum(table8_check$t_consistent),
  nrow(table8_check),
  sum(table8_check$p_consistent),
  nrow(table8_check),
  table8_check$df[1]
)
add_check("E", "Table 8: t and P from the means, SDs and n", table8_verdict, table8_detail)

# Group differences in the age-overlap subsample beside those in the motion subsample.
difference_comparison <- table8_check %>%
  select(
    region,
    measure,
    difference_n88 = difference,
    standardised_n88 = standardised_difference
  ) %>%
  left_join(
    table7_check %>%
      select(
        region,
        measure,
        difference_age_overlap = difference,
        standardised_age_overlap = standardised_difference
      ),
    by = c("region", "measure")
  ) %>%
  mutate(ratio = difference_age_overlap / difference_n88)
write_table(difference_comparison, "consistency_E_differences_compared.csv")

difference_detail <- sprintf(
  paste0(
    "difference at 16-18 years over difference in the 88: from %.2f to %.2f; standardised ",
    "differences in the 88 from %.2f to %.2f in absolute value"
  ),
  min(difference_comparison$ratio),
  max(difference_comparison$ratio),
  min(abs(difference_comparison$standardised_n88)),
  max(abs(difference_comparison$standardised_n88))
)
add_check("E", "Group differences: age-overlap subsample against the 88", "note", difference_detail)

# The AUC that two normal distributions with the means and SDs of Table 8 would give, beside
# the AUC of Table 4 (91 participants; an order-of-magnitude comparison, not an identity).
binormal_comparison <- table8_check %>%
  select(region, measure, auc_binormal) %>%
  left_join(
    table4 %>%
      select(region, measure, auc),
    by = c("region", "measure")
  ) %>%
  mutate(auc_difference = auc - auc_binormal)
write_table(binormal_comparison, "consistency_E_auc_from_table8.csv")

binormal_verdict <- ifelse(
  all(abs(binormal_comparison$auc_difference) < 0.05),
  "consistent",
  "inconsistent"
)
binormal_detail <- sprintf(
  paste0(
    "Table 4 AUC minus the AUC implied by the Table 8 means and SDs under normality: from %.3f ",
    "to %.3f"
  ),
  min(binormal_comparison$auc_difference),
  max(binormal_comparison$auc_difference)
)
add_check(
  "E",
  "Table 4 AUCs against the means and SDs of Table 8",
  binormal_verdict,
  binormal_detail
)

# F. Age: the 16-18 subsample against the whole groups of Table 1 ----

overlap_low <- text_number("overlap_age_low")
age_floor <- text_number("age_min_inclusion")

# The t test of age in the subsample.
overlap_age_test <- student_t_from_summary(
  text_number("overlap_age_mean_sad"),
  text_number("overlap_age_sd_sad"),
  text_number("overlap_n_sad"),
  text_number("overlap_age_mean_hc"),
  text_number("overlap_age_sd_hc"),
  text_number("overlap_n_hc")
)
overlap_age_range <- student_t_range(
  text_number("overlap_age_mean_sad"),
  text_number("overlap_age_sd_sad"),
  text_number("overlap_n_sad"),
  text_number("overlap_age_mean_hc"),
  text_number("overlap_age_sd_hc"),
  text_number("overlap_n_hc"),
  decimals = 2
)
overlap_t_reported <- text_number("overlap_age_t")
overlap_p_reported <- text_number("overlap_age_p")
overlap_test_verdict <- verdict_of(c(
  abs(overlap_t_reported) >= overlap_age_range$t_abs_low - 0.005,
  abs(overlap_t_reported) <= overlap_age_range$t_abs_high + 0.005,
  abs(2 * pt(-abs(overlap_t_reported), overlap_age_test$df) - overlap_p_reported) < 0.0011
))
overlap_test_detail <- sprintf(
  "t(%d) = %.3f, P = %.3f recomputed; t = %.2f, P = %.3f reported",
  overlap_age_test$df,
  overlap_age_test$t,
  overlap_age_test$p_two_sided,
  overlap_t_reported,
  overlap_p_reported
)
add_check("F", "Age in the 16-18 subsample: t and P", overlap_test_verdict, overlap_test_detail)

# What the participants left out of the subsample must look like, for one group. The mean and
# SD of the whole group and of the subsample fix the mean and the sum of squares of the rest;
# if the rest are all younger than 16 (and at least 12), that sum of squares has a maximum.
# The rounding of the four printed numbers is taken in the direction that favours consistency.
remainder_of_group <- function(group, n_all, mean_all, sd_all, n_sub, mean_sub, sd_sub) {
  n_rest <- n_all - n_sub
  mean_rest <- (n_all * mean_all - n_sub * mean_sub) / n_rest
  ss_all <- (n_all - 1) * sd_all^2
  ss_sub <- (n_sub - 1) * sd_sub^2
  ss_rest <- ss_all - ss_sub - n_sub * (mean_sub - mean_all)^2 - n_rest * (mean_rest - mean_all)^2
  # Most favourable rounding: whole-group SD at its lowest, subsample SD at its highest, and
  # the four corners of the two means.
  corners <- expand.grid(
    mean_all_shift = c(-0.005, 0.005),
    mean_sub_shift = c(-0.005, 0.005)
  )
  margin_at_corner <- function(corner_index) {
    corner_mean_all <- mean_all + corners$mean_all_shift[corner_index]
    corner_mean_sub <- mean_sub + corners$mean_sub_shift[corner_index]
    corner_mean_rest <- (n_all * corner_mean_all - n_sub * corner_mean_sub) / n_rest
    corner_ss_needed <- (n_all - 1) * (sd_all - 0.0005)^2 -
      (n_sub - 1) * (sd_sub + 0.005)^2 -
      n_sub * (corner_mean_sub - corner_mean_all)^2 -
      n_rest * (corner_mean_rest - corner_mean_all)^2
    corner_ss_possible <- max_ss_bounded(n_rest, corner_mean_rest, age_floor, overlap_low)
    corner_ss_possible - corner_ss_needed
  }
  margins <- vapply(seq_len(nrow(corners)), margin_at_corner, numeric(1))
  ss_possible <- max_ss_bounded(n_rest, mean_rest, age_floor, overlap_low)
  sd_all_at_most <- sqrt((ss_all - ss_rest + ss_possible) / (n_all - 1))
  tibble(
    group = group,
    n_all = n_all,
    n_subsample = n_sub,
    n_rest = n_rest,
    mean_rest = mean_rest,
    sd_rest_needed = sqrt(pmax(ss_rest, 0) / (n_rest - 1)),
    ss_rest_needed = ss_rest,
    ss_rest_possible = ss_possible,
    best_margin_over_rounding = max(margins),
    sd_all_reported = sd_all,
    sd_all_at_most = sd_all_at_most,
    possible = mean_rest < overlap_low & max(margins) >= 0
  )
}

remainder_sad <- remainder_of_group(
  group = "SAD",
  n_all = n_sad,
  mean_all = age_mean_sad,
  sd_all = age_sd_sad,
  n_sub = text_number("overlap_n_sad"),
  mean_sub = text_number("overlap_age_mean_sad"),
  sd_sub = text_number("overlap_age_sd_sad")
)
remainder_hc <- remainder_of_group(
  group = "HC",
  n_all = n_hc,
  mean_all = age_mean_hc,
  sd_all = age_sd_hc,
  n_sub = text_number("overlap_n_hc"),
  mean_sub = text_number("overlap_age_mean_hc"),
  sd_sub = text_number("overlap_age_sd_hc")
)
age_remainder <- bind_rows(remainder_sad, remainder_hc)
write_table(age_remainder, "consistency_F_age_remainder.csv")

remainder_sad_verdict <- ifelse(remainder_sad$possible, "consistent", "inconsistent")
remainder_sad_detail <- sprintf(
  paste0(
    "the %d patients outside the subsample need mean %.2f and SD %.2f; possible for ages from ",
    "%d to under %d"
  ),
  remainder_sad$n_rest,
  remainder_sad$mean_rest,
  remainder_sad$sd_rest_needed,
  age_floor,
  overlap_low
)
add_check(
  "F",
  "Patients: age of Table 1 against the 16-18 subsample",
  remainder_sad_verdict,
  remainder_sad_detail
)

remainder_hc_verdict <- ifelse(remainder_hc$possible, "consistent", "inconsistent")
remainder_hc_detail <- sprintf(
  paste0(
    "the %d controls outside the subsample need mean %.2f and SD %.2f; if all are under %d ",
    "their SD is at most %.2f and the SD of the 36 at most %.3f, against %.3f printed"
  ),
  remainder_hc$n_rest,
  remainder_hc$mean_rest,
  remainder_hc$sd_rest_needed,
  overlap_low,
  sqrt(remainder_hc$ss_rest_possible / (remainder_hc$n_rest - 1)),
  remainder_hc$sd_all_at_most,
  remainder_hc$sd_all_reported
)
add_check(
  "F",
  "Controls: age of Table 1 against the 16-18 subsample",
  remainder_hc_verdict,
  remainder_hc_detail
)

# GRIM on the four mean ages, in case ages were recorded in whole years.
age_grim <- tibble(
  group = c("SAD, all", "HC, all", "SAD, 16-18", "HC, 16-18"),
  n = c(n_sad, n_hc, text_number("overlap_n_sad"), text_number("overlap_n_hc")),
  mean_age = c(
    age_mean_sad,
    age_mean_hc,
    text_number("overlap_age_mean_sad"),
    text_number("overlap_age_mean_hc")
  )
)
age_grim$possible_whole_years <- mapply(
  mean_possible_for_integers,
  mean = age_grim$mean_age,
  n = age_grim$n,
  MoreArgs = list(decimals = 2)
)
write_table(age_grim, "consistency_F_age_grim.csv")

grim_detail <- sprintf(
  paste0(
    "possible as means of whole years: %s; applies only if age was recorded in whole years, ",
    "which the paper does not say"
  ),
  paste(sprintf("%s %s", age_grim$group, ifelse(age_grim$possible_whole_years, "yes", "no")),
    collapse = "; "
  )
)
add_check("F", "GRIM on the mean ages (two decimals)", "note", grim_detail)

# How the two groups divide at 16 years, and what age alone would classify at that cut.
below_sad <- remainder_sad$n_rest
below_hc <- remainder_hc$n_rest
age_split <- tibble(
  quantity = c(
    "patients outside the 16-18 subsample",
    "controls outside the 16-18 subsample",
    "percent of patients outside",
    "percent of controls outside",
    "rule 'outside the subsample = patient': sensitivity (%)",
    "rule 'outside the subsample = patient': specificity (%)",
    "rule 'outside the subsample = patient': accuracy (%)"
  ),
  value = c(
    below_sad,
    below_hc,
    100 * below_sad / n_sad,
    100 * below_hc / n_hc,
    100 * below_sad / n_sad,
    100 * (n_hc - below_hc) / n_hc,
    100 * (below_sad + n_hc - below_hc) / n_total
  )
)
write_table(age_split, "consistency_F_age_split.csv")

split_detail <- sprintf(
  paste0(
    "%d of %d patients and %d of %d controls are outside the 16-18 subsample; that split alone ",
    "gives sensitivity %.1f%%, specificity %.1f%%, accuracy %.1f%% (best single region, ",
    "nested: %.1f%%)"
  ),
  below_sad,
  n_sad,
  below_hc,
  n_hc,
  100 * below_sad / n_sad,
  100 * (n_hc - below_hc) / n_hc,
  100 * (below_sad + n_hc - below_hc) / n_total,
  table6$accuracy_pct[table6$model == "Best single region"]
)
add_check("F", "Overlap of the two age distributions", "note", split_detail)

# G. Design arithmetic ----

# Scan duration, exclusions for head motion, and the t that the voxel threshold corresponds to.
duration_recomputed <- text_number("volumes") * text_number("tr_ms") / 1000
duration_verdict <- ifelse(
  duration_recomputed == text_number("scan_duration_s"),
  "consistent",
  "inconsistent"
)
duration_detail <- sprintf(
  "%d volumes x %.0f s = %.0f s; 7 min 4 s = %.0f s",
  text_number("volumes"),
  text_number("tr_ms") / 1000,
  duration_recomputed,
  text_number("scan_duration_s")
)
add_check("G", "Scan duration from volumes and TR", duration_verdict, duration_detail)

excluded_sad <- text_number("excluded_motion_sad")
excluded_hc <- text_number("excluded_motion_hc")
scanned_sad <- n_sad + excluded_sad
scanned_hc <- n_hc + excluded_hc
exclusion_test <- suppressWarnings(chisq.test(
  matrix(c(excluded_sad, n_sad, excluded_hc, n_hc), nrow = 2, byrow = TRUE),
  correct = FALSE
))
flow <- tibble(
  group = c("SAD", "HC", "both"),
  scanned = c(scanned_sad, scanned_hc, scanned_sad + scanned_hc),
  excluded_motion = c(excluded_sad, excluded_hc, excluded_sad + excluded_hc),
  analysed = c(n_sad, n_hc, n_total),
  pct_excluded = 100 * excluded_motion / scanned
)
write_table(flow, "consistency_G_flow.csv")

flow_detail <- sprintf(
  paste0(
    "excluded for head motion: %d of %d patients (%.1f%%), %d of %d controls (%.1f%%), %d of ",
    "%d in all (%.1f%%); chi-square P = %.2f"
  ),
  excluded_sad,
  scanned_sad,
  flow$pct_excluded[1],
  excluded_hc,
  scanned_hc,
  flow$pct_excluded[2],
  excluded_sad + excluded_hc,
  scanned_sad + scanned_hc,
  flow$pct_excluded[3],
  exclusion_test$p.value
)
add_check("G", "Exclusions for head motion by group", "note", flow_detail)

ancova_df <- n_total - 2 - text_number("n_covariates_ancova")
voxel_t_two_sided <- qt(1 - text_number("voxel_p_threshold") / 2, ancova_df)
voxel_t_one_sided <- qt(1 - text_number("voxel_p_threshold"), ancova_df)
table2 <- read_raw("data/raw/table2_clusters.csv")
voxel_detail <- sprintf(
  paste0(
    "df = %d: |t| above %.2f (two-sided) or %.2f (one-sided) for voxel P < 0.001; peak |t| ",
    "from %.2f to %.2f; clusters of %d to %d voxels of 27 mm3"
  ),
  ancova_df,
  voxel_t_two_sided,
  voxel_t_one_sided,
  min(abs(table2$peak_t)),
  max(abs(table2$peak_t)),
  min(table2$voxels),
  max(table2$voxels)
)
voxel_verdict <- ifelse(
  all(abs(table2$peak_t) > voxel_t_two_sided),
  "consistent",
  "inconsistent"
)
add_check("G", "Table 2: peak t against the voxel threshold", voxel_verdict, voxel_detail)

# H. The tests of the paper: how many, on what, under which correction ----

tests_inventory <- read_raw("data/raw/tests_inventory.csv")
countable_tests <- tests_inventory %>%
  filter(kind == "test")
n_tests_total <- sum(countable_tests$n_tests)
n_tests_corrected <- sum(countable_tests$n_tests[countable_tests$correction_reported != "none"])
n_tests_descriptive <- sum(countable_tests$n_tests[countable_tests$object == "descriptive"])
n_tests_selected <- sum(countable_tests$n_tests[countable_tests$on_selected_clusters == "yes"])
n_maps <- sum(tests_inventory$kind == "map")

tests_by_object <- countable_tests %>%
  group_by(object) %>%
  summarise(
    families = n(),
    n_under_a_correction = sum(n_tests[correction_reported != "none"]),
    n_on_selected_clusters = sum(n_tests[on_selected_clusters == "yes"]),
    n_tests_in_all = sum(n_tests)
  )
write_table(tests_by_object, "consistency_H_tests_by_object.csv")

inventory_detail <- sprintf(
  paste0(
    "%d tests outside the %d voxel-wise maps: %d on descriptives, %d on the cluster values; ",
    "%d under a stated correction (18 FDR, 6 Bonferroni); %d compare the groups on clusters ",
    "selected for differing between the groups"
  ),
  n_tests_total,
  n_maps,
  n_tests_descriptive,
  n_tests_total - n_tests_descriptive,
  n_tests_corrected,
  n_tests_selected
)
add_check("H", "Number of tests and corrections", "note", inventory_detail)

# What one Bonferroni level over all the countable tests would leave, among the P values that
# can be recomputed from the printed numbers. The tests on selected clusters are counted apart:
# their P values are not valid tests whatever the level.
global_alpha <- 0.05 / n_tests_total
recomputed_p <- bind_rows(
  tibble(
    family = "Table 3",
    selected = FALSE,
    p = table3_check$p_recomputed
  ),
  tibble(
    family = "Table 4",
    selected = TRUE,
    p = table4_check$p_mann_whitney
  ),
  tibble(
    family = "Table 5",
    selected = TRUE,
    p = table4_check$p_hanley_mcneil
  ),
  tibble(
    family = "Table 7",
    selected = TRUE,
    p = table7_check$p_from_reported_t
  ),
  tibble(
    family = "Table 8",
    selected = TRUE,
    p = table8_check$p_from_reported_t
  )
) %>%
  mutate(
    below_0.05 = p < 0.05,
    below_global_level = p < global_alpha
  )
global_by_family <- recomputed_p %>%
  group_by(family, selected) %>%
  summarise(
    n_tests = n(),
    n_below_0.05 = sum(below_0.05),
    n_below_global_level = sum(below_global_level),
    .groups = "drop"
  ) %>%
  mutate(global_level = global_alpha)
write_table(global_by_family, "consistency_H_global_bonferroni.csv")

global_detail <- sprintf(
  paste0(
    "0.05 / %d = %.5f. Below it: Table 3 %d of 18; Table 4 %d of 6; Table 5 %d of 6; ",
    "Table 7 %d of 6; Table 8 %d of 6 (the last four on selected clusters)"
  ),
  n_tests_total,
  global_alpha,
  global_by_family$n_below_global_level[global_by_family$family == "Table 3"],
  global_by_family$n_below_global_level[global_by_family$family == "Table 4"],
  global_by_family$n_below_global_level[global_by_family$family == "Table 5"],
  global_by_family$n_below_global_level[global_by_family$family == "Table 7"],
  global_by_family$n_below_global_level[global_by_family$family == "Table 8"]
)
add_check("H", "One Bonferroni level over all countable tests", "note", global_detail)

# I. What the printed summaries allow to say on the assumptions of the tests ----

# Age: distance of each group mean from the limits of the inclusion range, in SDs of the group.
age_ceiling <- text_number("age_max_inclusion")
age_shape <- tibble(
  group = c("SAD", "HC"),
  mean_age = c(age_mean_sad, age_mean_hc),
  sd_age = c(age_sd_sad, age_sd_hc),
  sds_above_floor = (mean_age - age_floor) / sd_age,
  sds_below_ceiling = (age_ceiling - mean_age) / sd_age
)
write_table(age_shape, "consistency_I_age_shape.csv")

age_shape_detail <- sprintf(
  paste0(
    "controls: mean %.2f, %.1f SD below the upper limit of %d years, %d of %d aged 16 or more; ",
    "SD ratio %.2f with unequal n; Student t %.2f, Welch t %.2f"
  ),
  age_mean_hc,
  age_shape$sds_below_ceiling[2],
  age_ceiling,
  text_number("overlap_n_hc"),
  n_hc,
  age_check$sd_ratio,
  age_check$t_student,
  age_check$t_welch
)
add_check("I", "Age: shape and variance behind the t test of Table 1", "note", age_shape_detail)

# Sex: smallest expected count of the chi-square test.
sex_expected_detail <- sprintf(
  "smallest expected count %.1f (above 5: the chi-square approximation holds)",
  min(sex_test$expected)
)
add_check("I", "Sex: expected counts of the chi-square test", "note", sex_expected_detail)

# Head movement: what U says on the size of the difference. U / (n1 n2) is the share of the
# patient-control pairs in which one group has the larger mean FD; the paper does not say which
# group U was computed for, so the share is given with its complement. Interval with the
# Hanley-McNeil standard error at the observed share.
motion_share <- motion_check$auc_equivalent
motion_share_se <- hanley_mcneil_se(motion_share, n_sad, n_hc)
motion_size <- tibble(
  share_of_pairs = motion_share,
  se_hanley_mcneil = motion_share_se,
  lower_95 = motion_share - qnorm(0.975) * motion_share_se,
  upper_95 = motion_share + qnorm(0.975) * motion_share_se,
  complement = 1 - share_of_pairs,
  complement_lower_95 = 1 - upper_95,
  complement_upper_95 = 1 - lower_95
)
write_table(motion_size, "consistency_I_head_movement_size.csv")

motion_size_detail <- sprintf(
  paste0(
    "U / (n1 n2) = %.3f (95%% interval %.3f to %.3f); in the other direction %.3f (%.3f to ",
    "%.3f); 0.5 is no difference, and the direction of U is not printed"
  ),
  motion_size$share_of_pairs,
  motion_size$lower_95,
  motion_size$upper_95,
  motion_size$complement,
  motion_size$complement_lower_95,
  motion_size$complement_upper_95
)
add_check("I", "Head movement: size of the difference behind U", "note", motion_size_detail)

# Tables 7 and 8: ratio of the two SDs, and Student against Welch.
variance_check <- bind_rows(
  table7_check %>%
    mutate(table = "Table 7"),
  table8_check %>%
    mutate(table = "Table 8")
) %>%
  mutate(
    sd_ratio = pmax(sad_sd, hc_sd) / pmin(sad_sd, hc_sd),
    student_minus_welch = abs(t_student) - abs(t_welch)
  ) %>%
  select(
    table,
    region,
    measure,
    sad_n,
    hc_n,
    sd_ratio,
    t_student,
    t_welch,
    student_minus_welch
  )
write_table(variance_check, "consistency_I_variances.csv")

variance_detail <- sprintf(
  "SD ratios from %.2f to %.2f; |t| Student minus |t| Welch from %.2f to %.2f",
  min(variance_check$sd_ratio),
  max(variance_check$sd_ratio),
  min(variance_check$student_minus_welch),
  max(variance_check$student_minus_welch)
)
add_check("I", "Tables 7 and 8: equal variances behind the t tests", "note", variance_detail)

# Summary of the checks ----

stopifnot(length(check_rows) > 0)
check_summary <- bind_rows(check_rows)
write_table(check_summary, "consistency_summary.csv")

# Print the summary to the console.
print(as.data.frame(check_summary), right = FALSE)
