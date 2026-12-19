# 04_reproduce_authors.R — Kong et al. 2026, BMC Psychiatry (P004)
#
# Stage 2: the authors' analyses that can be run again without their data, on the order of the
# participants read from Fig. 3 (exact) and on the values given to that order (assumed, two
# spacings). Blocks A to E; what cannot be run again is listed in data/derived/DERIVATION_LOG.md.
#   A  Table 4 and the AUC-p of Table 5 from the rebuilt ROC curves
#   B  the cut-offs of Table 4 against the rebuilt values
#   C  the leave-one-out AUC of each region (Table 5)
#   D  the best single region of the nested procedure (Table 6, first row)
#   E  the selection of the regions inside the folds (Results, "Stability")
# Inputs : data/derived/fig3_roc_steps.csv, data/derived/region_values_reconstructed.csv
#          data/raw/table4_roc.csv, table5_fixed_feature.csv, table6_nested.csv, text_numbers.csv
# Outputs: output/tables/reproduction_*.csv (one file per block) and
#          output/tables/reproduction_summary.csv (one row per item)
# Run    : from the nix shell, after tools/digitise_roc.py (repository) and R/01_prepare_data.R:
#          Rscript BMCPsychiatry_brain_function_adolescent_social_anxiety_Kong_2026/R/04_reproduce_authors.R

library(dplyr)
library(readr)

# Paths and helpers ----

article_dir <- here::here("BMCPsychiatry_brain_function_adolescent_social_anxiety_Kong_2026")

# Scratch runs redirect the folders with the environment variables.
derived_dir <- Sys.getenv("P004_DERIVED", file.path(article_dir, "data/derived"))
tables_dir <- Sys.getenv("P004_TABLES", file.path(article_dir, "output/tables"))

# Read a CSV of the article folder.
read_raw <- function(relative_path) {
  read_csv(file.path(article_dir, relative_path), show_col_types = FALSE, progress = FALSE)
}

# Read a CSV of the derived folder.
read_derived <- function(file_name) {
  read_csv(file.path(derived_dir, file_name), show_col_types = FALSE, progress = FALSE)
}

# Round a number to six significant digits (the tables are compared byte for byte between runs).
six_digits <- function(number) {
  signif(number, 6)
}

# Write a table to the output folder, its non-integer numbers rounded.
write_table <- function(table_to_write, file_name) {
  rounded_table <- table_to_write %>%
    mutate(across(where(is.double), six_digits))
  write_csv(rounded_table, file.path(tables_dir, file_name))
}

# Add one row to the summary.
summary_rows <- list()
add_item <- function(block, item, result, detail) {
  summary_row <- tibble(block = block, item = item, result = result, detail = detail)
  summary_rows[[length(summary_rows) + 1]] <<- summary_row
}

# Does a recomputed number round to the printed one?
same_as_printed <- function(recomputed, printed, decimals) {
  abs(round(recomputed, decimals) - printed) < 1e-9
}

n_patients <- 55
n_controls <- 36
n_all <- n_patients + n_controls

# A difference from a printed AUC up to this size counts as approximately reproduced when the
# values under the order are assumed and not known.
tolerance_assumed_values <- 0.015

# Read ----

roc_steps <- read_derived("fig3_roc_steps.csv")
region_values <- read_derived("region_values_reconstructed.csv")
table4 <- read_raw("data/raw/table4_roc.csv")
table5 <- read_raw("data/raw/table5_fixed_feature.csv")
table6 <- read_raw("data/raw/table6_nested.csv")
text_numbers <- read_raw("data/raw/text_numbers.csv")

# A number printed in the text, by its name in text_numbers.csv.
text_number <- function(quantity_name) {
  text_numbers$value[text_numbers$quantity == quantity_name]
}

stopifnot(
  nrow(roc_steps) == 6 * n_controls,
  nrow(region_values) == 6 * n_all
)

# A. Table 4 and the AUC-p of Table 5 from the rebuilt curves ----

# AUC, its standard errors and the Youden corner of one curve. patients_above[k] is the number
# of patients ranked above the k-th highest control.
curve_statistics <- function(curve_steps) {
  patients_above <- curve_steps$patients_above
  auc <- sum(patients_above) / (n_patients * n_controls)
  # Nonparametric standard error (Hanley and McNeil 1982), from the curve itself.
  share_above_control <- patients_above / n_patients
  patients_at_column <- diff(c(0, patients_above, n_patients))
  share_below_patient <- 1 - (0:n_controls) / n_controls
  q_one <- mean(share_above_control^2)
  q_two <- sum(patients_at_column * share_below_patient^2) / n_patients
  variance <- (
    auc * (1 - auc) +
      (n_patients - 1) * (q_one - auc^2) +
      (n_controls - 1) * (q_two - auc^2)
  ) / (n_patients * n_controls)
  se_nonparametric <- sqrt(variance)
  # Mann-Whitney test of the two groups, normal approximation without ties.
  se_null <- sqrt((n_all + 1) / (12 * n_patients * n_controls))
  p_mann_whitney <- 2 * pnorm(-abs(auc - 0.5) / se_null)
  # Test of the AUC against 0.5 with the standard error of Hanley and McNeil from the AUC alone.
  q_one_from_auc <- auc / (2 - auc)
  q_two_from_auc <- 2 * auc^2 / (1 + auc)
  variance_from_auc <- (
    auc * (1 - auc) +
      (n_patients - 1) * (q_one_from_auc - auc^2) +
      (n_controls - 1) * (q_two_from_auc - auc^2)
  ) / (n_patients * n_controls)
  p_auc <- 2 * pnorm(-abs(auc - 0.5) / sqrt(variance_from_auc))
  # Corners of the curve: with k - 1 controls above the cut, patients_above[k] patients above it.
  controls_above <- 0:(n_controls - 1)
  youden <- patients_above / n_patients - controls_above / n_controls
  best_corner <- which.max(youden)
  tibble(
    region = curve_steps$region[1],
    measure = curve_steps$measure[1],
    auc = auc,
    ci_low = auc - qnorm(0.975) * se_nonparametric,
    ci_high = auc + qnorm(0.975) * se_nonparametric,
    p_mann_whitney = p_mann_whitney,
    p_auc = p_auc,
    youden_index = max(youden),
    corners_at_maximum = sum(abs(youden - max(youden)) < 1e-9),
    sensitivity_pct = 100 * patients_above[best_corner] / n_patients,
    specificity_pct = 100 * (1 - controls_above[best_corner] / n_controls),
    participants_above_cut = patients_above[best_corner] + controls_above[best_corner]
  )
}

curve_list <- split(roc_steps, paste(roc_steps$region, roc_steps$measure))
curve_statistics_list <- lapply(curve_list, curve_statistics)
curves_recomputed <- bind_rows(curve_statistics_list)

table4_compared <- table4 %>%
  select(
    region,
    measure,
    auc_printed = auc,
    ci_low_printed = ci_low,
    ci_high_printed = ci_high,
    p_printed = p_reported,
    p_type,
    sensitivity_printed = sensitivity_pct,
    specificity_printed = specificity_pct
  ) %>%
  left_join(curves_recomputed, by = c("region", "measure")) %>%
  left_join(
    table5 %>%
      select(region, measure, p_auc_printed = auc_p_reported, p_auc_type = auc_p_type),
    by = c("region", "measure")
  ) %>%
  mutate(
    auc_same = same_as_printed(auc, auc_printed, 3),
    interval_same = same_as_printed(ci_low, ci_low_printed, 3) &
      same_as_printed(ci_high, ci_high_printed, 3),
    corner_same = same_as_printed(sensitivity_pct, sensitivity_printed, 1) &
      same_as_printed(specificity_pct, specificity_printed, 1),
    p_same = ifelse(
      p_type == "less_than",
      p_mann_whitney < p_printed,
      same_as_printed(p_mann_whitney, p_printed, 3)
    ),
    p_auc_same = ifelse(
      p_auc_type == "less_than",
      p_auc < p_auc_printed,
      same_as_printed(p_auc, p_auc_printed, 3)
    )
  )
write_table(table4_compared, "reproduction_A_table4.csv")

# How much of each curve was read directly in its own colour.
steps_in_own_colour <- roc_steps %>%
  group_by(region, measure) %>%
  summarise(in_own_colour = sum(seen_in_own_colour), .groups = "drop")

constraints_met <- all(
  table4_compared$auc_same,
  table4_compared$interval_same,
  table4_compared$corner_same
)
constraints_result <- ifelse(constraints_met, "reproduced", "not reproduced")
constraints_detail <- sprintf(
  paste(
    "one set of six step curves on the ink of Fig. 3 gives the AUC (%d of 6), the 95%% interval",
    "(%d of 6) and the sensitivity and specificity (%d of 6) of Table 4 to the printed decimals;",
    "these numbers were used to identify the curves, so the agreement shows that Fig. 3 and",
    "Table 4 describe the same data; steps read directly in the curve's own colour: %d to %d of 36"
  ),
  sum(table4_compared$auc_same),
  sum(table4_compared$interval_same),
  sum(table4_compared$corner_same),
  min(steps_in_own_colour$in_own_colour),
  max(steps_in_own_colour$in_own_colour)
)
add_item(
  block = "A",
  item = "Table 4: AUC, interval, sensitivity and specificity",
  result = constraints_result,
  detail = constraints_detail
)

p_values_result <- ifelse(
  all(table4_compared$p_same) & all(table4_compared$p_auc_same),
  "reproduced",
  "not reproduced"
)
p_values_detail <- sprintf(
  paste(
    "P of Table 4 as the Mann-Whitney test (normal approximation): %d of 6;",
    "AUC-p of Table 5 with the Hanley-McNeil standard error from the AUC: %d of 6;",
    "the interval of Table 4 uses a third standard error (nonparametric, from the curve)"
  ),
  sum(table4_compared$p_same),
  sum(table4_compared$p_auc_same)
)
add_item("A", "Table 4 P and Table 5 AUC-p", p_values_result, p_values_detail)

unique_corner_detail <- sprintf(
  paste(
    "corners with the largest Youden index: %s",
    "(one per curve means that the printed cut-off is the only optimum)"
  ),
  paste(table4_compared$corners_at_maximum, collapse = ", ")
)
add_item("A", "Table 4: uniqueness of the optimal cut-off", "note", unique_corner_detail)

# B. The cut-offs of Table 4 against the rebuilt values ----

# The printed cut-off lies between two neighbours in the order: the last participant above the
# cut and the first below it. The rebuilt values of those two should enclose it.
cutoff_for_region <- function(curve_row) {
  region_rows <- region_values %>%
    filter(
      region == curve_row$region,
      measure == curve_row$measure
    ) %>%
    arrange(rank_from_highest)
  last_above <- curve_row$participants_above_cut
  tibble(
    region = curve_row$region,
    measure = curve_row$measure,
    value_above_cut = region_rows$value_mixture[last_above],
    value_below_cut = region_rows$value_mixture[last_above + 1]
  )
}

curve_rows <- split(curves_recomputed, seq_len(nrow(curves_recomputed)))
cutoff_list <- lapply(curve_rows, cutoff_for_region)
cutoffs_compared <- bind_rows(cutoff_list) %>%
  left_join(
    table4 %>%
      select(region, measure, cutoff_printed = cutoff),
    by = c("region", "measure")
  ) %>%
  left_join(
    read_raw("data/raw/table8_motion.csv") %>%
      select(region, measure, sad_sd, hc_sd),
    by = c("region", "measure")
  ) %>%
  mutate(
    cutoff_rebuilt = (value_above_cut + value_below_cut) / 2,
    difference = cutoff_rebuilt - cutoff_printed,
    difference_in_sd = difference / ((sad_sd + hc_sd) / 2)
  ) %>%
  select(-sad_sd, -hc_sd)
write_table(cutoffs_compared, "reproduction_B_cutoffs.csv")

cutoffs_detail <- sprintf(
  paste(
    "rebuilt cut-off minus printed cut-off, in units of the group SD: from %.2f to %.2f",
    "(mixture spacing; the cut-offs were not used to build the values)"
  ),
  min(cutoffs_compared$difference_in_sd),
  max(cutoffs_compared$difference_in_sd)
)
add_item("B", "Table 4 cut-offs against the rebuilt values", "note", cutoffs_detail)

# C. Leave-one-out AUC of each region (Table 5) ----

# Logistic regression of group on one predictor by Newton's method. ridge = 0 is maximum
# likelihood; ridge = 1 adds half the squared slope to the summed log-loss, the default of
# scikit-learn's LogisticRegression (C = 1), which does not penalise the intercept.
fit_logistic <- function(predictor, is_patient, ridge) {
  design <- cbind(1, predictor)
  penalty <- diag(c(0, ridge))
  coefficients <- c(0, 0)
  for (iteration in 1:100) {
    fitted <- as.vector(plogis(design %*% coefficients))
    gradient <- t(design) %*% (is_patient - fitted) - penalty %*% coefficients
    hessian <- t(design) %*% (design * (fitted * (1 - fitted))) + penalty
    step <- as.vector(solve(hessian, gradient))
    coefficients <- coefficients + step
    if (max(abs(step)) < 1e-10) {
      break
    }
  }
  coefficients
}

# AUC of a score for telling patients from controls (mid-ranks for ties).
auc_of_scores <- function(scores, is_patient) {
  score_ranks <- rank(scores)
  rank_sum <- sum(score_ranks[is_patient == 1])
  (rank_sum - n_patients * (n_patients + 1) / 2) / (n_patients * n_controls)
}

# The cut on a score with the largest sensitivity + specificity - 1: positive at or above it.
youden_threshold <- function(scores, is_patient) {
  candidate_cuts <- sort(unique(scores))
  youden_of_cut <- function(cut) {
    sensitivity <- mean(scores[is_patient == 1] >= cut)
    specificity <- mean(scores[is_patient == 0] < cut)
    sensitivity + specificity - 1
  }
  youden_values <- vapply(candidate_cuts, youden_of_cut, numeric(1))
  candidate_cuts[which.max(youden_values)]
}

# One fold: the model is fitted without one participant, on the predictor standardised with
# the mean and SD of the other 90, and gives that participant a probability and a class.
leave_one_out_fold <- function(left_out, predictor, is_patient, ridge) {
  training_predictor <- predictor[-left_out]
  training_group <- is_patient[-left_out]
  training_mean <- mean(training_predictor)
  training_sd <- sd(training_predictor)
  training_standardised <- (training_predictor - training_mean) / training_sd
  coefficients <- fit_logistic(training_standardised, training_group, ridge)
  training_probability <- plogis(coefficients[1] + coefficients[2] * training_standardised)
  threshold <- youden_threshold(training_probability, training_group)
  left_out_standardised <- (predictor[left_out] - training_mean) / training_sd
  probability <- plogis(coefficients[1] + coefficients[2] * left_out_standardised)
  student_test <- t.test(
    training_predictor[training_group == 1],
    training_predictor[training_group == 0],
    var.equal = TRUE
  )
  data.frame(
    left_out = left_out,
    probability = probability,
    classified_patient = probability >= threshold,
    t_in_fold = unname(student_test$statistic),
    p_in_fold = student_test$p.value
  )
}

# All 91 folds of one region, for one spacing of the values and one penalty.
leave_one_out_region <- function(region_rows, value_column, ridge) {
  predictor <- region_rows[[value_column]]
  is_patient <- as.integer(region_rows$group == "SAD")
  fold_list <- lapply(
    seq_along(predictor),
    leave_one_out_fold,
    predictor = predictor,
    is_patient = is_patient,
    ridge = ridge
  )
  folds <- bind_rows(fold_list)
  folds %>%
    mutate(
      region = region_rows$region[1],
      measure = region_rows$measure[1],
      spacing = value_column,
      ridge = ridge,
      is_patient = is_patient
    )
}

region_list <- split(region_values, paste(region_values$region, region_values$measure))

# The four variants: two spacings of the values, with and without the penalty.
variants <- expand.grid(
  value_column = c("value_mixture", "value_normal_score"),
  ridge = c(1, 0),
  stringsAsFactors = FALSE
)

# All regions under one variant.
leave_one_out_variant <- function(variant_index) {
  variant <- variants[variant_index, ]
  variant_list <- lapply(
    region_list,
    leave_one_out_region,
    value_column = variant$value_column,
    ridge = variant$ridge
  )
  bind_rows(variant_list)
}

all_folds_list <- lapply(seq_len(nrow(variants)), leave_one_out_variant)
all_folds <- bind_rows(all_folds_list)

loocv_recomputed <- all_folds %>%
  group_by(region, measure, spacing, ridge) %>%
  summarise(
    loocv_auc = auc_of_scores(probability, is_patient),
    sensitivity_pct = 100 * mean(classified_patient[is_patient == 1]),
    specificity_pct = 100 * mean(!classified_patient[is_patient == 0]),
    accuracy_pct = 100 * mean(classified_patient == (is_patient == 1)),
    .groups = "drop"
  ) %>%
  left_join(
    table5 %>%
      select(region, measure, auc_in_sample_printed = auc, loocv_auc_printed = loocv_auc),
    by = c("region", "measure")
  ) %>%
  mutate(difference = loocv_auc - loocv_auc_printed)
write_table(loocv_recomputed, "reproduction_C_loocv_auc.csv")

loocv_by_variant <- loocv_recomputed %>%
  group_by(spacing, ridge) %>%
  summarise(
    smallest_difference = min(difference),
    largest_difference = max(difference),
    largest_absolute = max(abs(difference)),
    .groups = "drop"
  )
write_table(loocv_by_variant, "reproduction_C_loocv_by_variant.csv")

loocv_reference <- loocv_by_variant %>%
  filter(
    spacing == "value_mixture",
    ridge == 1
  )
loocv_result <- ifelse(
  max(loocv_by_variant$largest_absolute) <= tolerance_assumed_values,
  "approximately reproduced",
  "not reproduced"
)
loocv_detail <- sprintf(
  paste(
    "recomputed minus printed leave-one-out AUC over the six regions: from %.3f to %.3f",
    "(mixture spacing, penalised fit); largest absolute difference over the four variants",
    "(two spacings, with and without the penalty): %.3f; the order is exact, the values assumed"
  ),
  loocv_reference$smallest_difference,
  loocv_reference$largest_difference,
  max(loocv_by_variant$largest_absolute)
)
add_item("C", "Table 5: leave-one-out AUC of each region", loocv_result, loocv_detail)

# D. Best single region of the nested procedure (Table 6, first row) ----

# The paper says that the region with the smallest in-fold P was the same in all folds: ReHo of
# the right middle occipital gyrus. Its leave-one-out predictions are then the "best single
# region" model, with the cut chosen by the Youden index in each training fold.
best_single_printed <- table6 %>%
  filter(model == "Best single region")

best_single <- loocv_recomputed %>%
  filter(
    region == "Occipital_Mid_R",
    measure == "ReHo"
  ) %>%
  transmute(
    spacing,
    ridge,
    auc = loocv_auc,
    sensitivity_pct,
    specificity_pct,
    accuracy_pct,
    auc_printed = best_single_printed$auc,
    sensitivity_printed = best_single_printed$sensitivity_pct,
    specificity_printed = best_single_printed$specificity_pct,
    accuracy_printed = best_single_printed$accuracy_pct
  )
write_table(best_single, "reproduction_D_best_single_region.csv")

best_single_reference <- best_single %>%
  filter(
    spacing == "value_mixture",
    ridge == 1
  )
best_single_auc_difference <- abs(best_single$auc - best_single$auc_printed)
best_single_auc_close <- all(best_single_auc_difference <= tolerance_assumed_values)
best_single_result <- ifelse(best_single_auc_close, "approximately reproduced", "not reproduced")
best_single_detail <- sprintf(
  paste(
    "AUC %.3f, sensitivity %.1f%%, specificity %.1f%%, accuracy %.1f%% (mixture spacing,",
    "penalised fit); printed %.3f, %.1f%%, %.1f%%, %.1f%%; over the four variants: AUC from",
    "%.3f to %.3f, sensitivity from %.1f%% to %.1f%%, specificity from %.1f%% to %.1f%%"
  ),
  best_single_reference$auc,
  best_single_reference$sensitivity_pct,
  best_single_reference$specificity_pct,
  best_single_reference$accuracy_pct,
  best_single_printed$auc,
  best_single_printed$sensitivity_pct,
  best_single_printed$specificity_pct,
  best_single_printed$accuracy_pct,
  min(best_single$auc),
  max(best_single$auc),
  min(best_single$sensitivity_pct),
  max(best_single$sensitivity_pct),
  min(best_single$specificity_pct),
  max(best_single$specificity_pct)
)
add_item(
  block = "D",
  item = "Table 6: best single region, nested leave-one-out",
  result = best_single_result,
  detail = best_single_detail
)

# E. Selection of the regions inside the folds ----

# Student t test of each region on all 91 participants, for one spacing of the values.
full_sample_test <- function(region_rows, value_column) {
  student_test <- t.test(
    region_rows[[value_column]][region_rows$group == "SAD"],
    region_rows[[value_column]][region_rows$group == "HC"],
    var.equal = TRUE
  )
  tibble(
    region = region_rows$region[1],
    measure = region_rows$measure[1],
    spacing = value_column,
    t_all = unname(student_test$statistic),
    p_all = student_test$p.value
  )
}

full_sample_mixture_list <- lapply(
  region_list,
  full_sample_test,
  value_column = "value_mixture"
)
full_sample_normal_list <- lapply(
  region_list,
  full_sample_test,
  value_column = "value_normal_score"
)
full_sample_mixture <- bind_rows(full_sample_mixture_list)
full_sample_normal <- bind_rows(full_sample_normal_list)
full_sample_tests <- bind_rows(full_sample_mixture, full_sample_normal)

# The in-fold tests do not depend on the penalty: one set of folds per spacing is enough.
in_fold_tests <- all_folds %>%
  filter(ridge == 1) %>%
  group_by(region, measure, spacing) %>%
  summarise(
    smallest_abs_t = min(abs(t_in_fold)),
    largest_abs_t = max(abs(t_in_fold)),
    largest_p = max(p_in_fold),
    folds_below_05 = sum(p_in_fold < 0.05),
    folds_below_01 = sum(p_in_fold < 0.01),
    folds_below_001 = sum(p_in_fold < 0.001),
    .groups = "drop"
  ) %>%
  left_join(full_sample_tests, by = c("region", "measure", "spacing"))
write_table(in_fold_tests, "reproduction_E_in_fold_selection.csv")

regions_in_all_folds <- in_fold_tests %>%
  group_by(spacing) %>%
  summarise(
    at_05 = sum(folds_below_05 == n_all),
    at_01 = sum(folds_below_01 == n_all),
    at_001 = sum(folds_below_001 == n_all),
    .groups = "drop"
  )

# The three counts of one spacing as text: "6, 5, 4".
counts_as_text <- function(spacing_name) {
  spacing_row <- regions_in_all_folds %>%
    filter(spacing == spacing_name)
  paste(spacing_row$at_05, spacing_row$at_01, spacing_row$at_001, sep = ", ")
}

printed_at_05 <- 6
printed_at_01 <- text_number("regions_selected_all_folds_p01")
printed_at_001 <- text_number("regions_selected_all_folds_p001")
stopifnot(
  text_number("folds_all_six_selected_p05") == n_all
)

selection_same <- all(
  regions_in_all_folds$at_05 == printed_at_05,
  regions_in_all_folds$at_01 == printed_at_01,
  regions_in_all_folds$at_001 == printed_at_001
)
selection_result <- ifelse(selection_same, "reproduced", "not reproduced")
in_fold_mixture <- in_fold_tests %>%
  filter(spacing == "value_mixture")
largest_p_by_region <- sprintf(
  "%s %s %.2g",
  in_fold_mixture$region,
  in_fold_mixture$measure,
  in_fold_mixture$largest_p
)
largest_p_as_text <- paste(largest_p_by_region, collapse = "; ")
selection_detail <- sprintf(
  paste(
    "regions with in-fold P below 0.05, 0.01 and 0.001 in 91 of 91 folds: %s (mixture spacing),",
    "%s (normal scores); printed %d, %d, %d; largest in-fold P by region (mixture): %s"
  ),
  counts_as_text("value_mixture"),
  counts_as_text("value_normal_score"),
  printed_at_05,
  printed_at_01,
  printed_at_001,
  largest_p_as_text
)
add_item(
  block = "E",
  item = "Regions selected in every fold at three thresholds",
  result = selection_result,
  detail = selection_detail
)

# The region with the smallest in-fold P in every fold: the folds of different regions cannot be
# matched (a participant is not followed across regions), so the comparison is between the
# weakest fold of the right occipital ReHo and the strongest fold of every other region.
top_region <- in_fold_tests %>%
  filter(
    region == "Occipital_Mid_R",
    measure == "ReHo"
  ) %>%
  select(spacing, top_smallest_abs_t = smallest_abs_t)
other_regions <- in_fold_tests %>%
  filter(!(region == "Occipital_Mid_R" & measure == "ReHo")) %>%
  group_by(spacing) %>%
  summarise(others_largest_abs_t = max(largest_abs_t), .groups = "drop")
top_compared <- top_region %>%
  left_join(other_regions, by = "spacing") %>%
  mutate(always_first = top_smallest_abs_t > others_largest_abs_t)
write_table(top_compared, "reproduction_E_top_region.csv")

top_result <- ifelse(all(top_compared$always_first), "reproduced", "not settled")
top_detail <- sprintf(
  paste(
    "smallest in-fold |t| of the right middle occipital ReHo against the largest in-fold |t| of",
    "the other five regions: %.2f against %.2f (mixture spacing), %.2f against %.2f (normal",
    "scores);",
    "when the first exceeds the second the region is first in every fold whatever the matching"
  ),
  top_compared$top_smallest_abs_t[top_compared$spacing == "value_mixture"],
  top_compared$others_largest_abs_t[top_compared$spacing == "value_mixture"],
  top_compared$top_smallest_abs_t[top_compared$spacing == "value_normal_score"],
  top_compared$others_largest_abs_t[top_compared$spacing == "value_normal_score"]
)
add_item("E", "Smallest in-fold P: the same region in all folds", top_result, top_detail)

# What the folds can and cannot show: leaving one participant out moves t very little.
fold_range <- in_fold_tests %>%
  filter(spacing == "value_mixture") %>%
  mutate(relative_range = (largest_abs_t - smallest_abs_t) / abs(t_all))
fold_range_detail <- sprintf(
  paste(
    "largest minus smallest in-fold |t| is %.0f%% to %.0f%% of |t| on the 91 participants,",
    "across the six regions (mixture spacing): leaving one participant out moves the test",
    "little, so the folds in which a region is selected follow from its test on the full sample"
  ),
  100 * min(fold_range$relative_range),
  100 * max(fold_range$relative_range)
)
add_item("E", "In-fold tests against the full-sample tests", "note", fold_range_detail)

# Summary ----

reproduction_summary <- bind_rows(summary_rows)
write_table(reproduction_summary, "reproduction_summary.csv")
print(as.data.frame(reproduction_summary), right = FALSE)
