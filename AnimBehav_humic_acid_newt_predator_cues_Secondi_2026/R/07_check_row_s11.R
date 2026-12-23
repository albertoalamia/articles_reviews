# 07_check_row_s11.R — Secondi et al. 2026, Animal Behaviour (P003)
#
# A check on one row (notes/04_analysis_plan.md, section 7, 2026-12-23). The sequence of newt
# s11 at slot 5 (clear water, cue) has a distance of 0 in the public dataset and no distance in
# the second file of the authors (stage 2, block U). Stages 3 and 4 used the public dataset.
# Here step C under M3 is fitted with that sequence as untracked, in both stages, and its
# estimands are set against those with the sequence at 0.
#   Stage 3: the positive part of C does not read a distance of 0, so it is the same fit; the
#      zero part is fitted with and without the row. Same draws and seeds as
#      R/06_fit_frequentist.R, whose table of estimands must be obtained again here.
#   Stage 4: the planned run of C under M3 against the run on the data file without the row
#      (same program, priors, seed and sampler settings). Nothing is fitted from R.
# The rule that reads the result is in the plan; this script only computes the changes.
#
# Inputs : data/derived/sequences.csv (R/01_prepare_data.R)
#          output/tables/stage3_random_structures.csv, stage3_C_estimands.csv,
#          stage4_estimands.csv (R/06_fit_frequentist.R, R/03_postprocess.R)
#          $FITS_DIR/AnimBehav_humic_acid_newt_predator_cues_Secondi_2026/
#          twopart_lognormal_spline_ar1/twopart_lognormal_spline_ar1_M3_<chain>.csv and
#          twopart_lognormal_spline_ar1_M3_s11_<chain>.csv; the second from
#          ./<article>/run_model.sh twopart_lognormal_spline_ar1 M3_s11
#          (its data file, ..._M3_s11.json, is written by R/01_prepare_data.R)
# Outputs: output/tables/check_s11_summary.csv (the table to read first),
#          check_s11_estimands.csv
# Run    : Rscript AnimBehav_humic_acid_newt_predator_cues_Secondi_2026/R/07_check_row_s11.R

library(cmdstanr)
library(posterior)
library(dplyr)
library(readr)
library(glmmTMB)

# Paths and helpers ----

article_name <- "AnimBehav_humic_acid_newt_predator_cues_Secondi_2026"
article_dir <- here::here(article_name)

# Scratch runs redirect the folders with the environment variables.
derived_dir <- Sys.getenv("P003_DERIVED", file.path(article_dir, "data/derived"))
tables_dir <- Sys.getenv("P003_TABLES", file.path(article_dir, "output/tables"))

# Where the tables of the earlier stages are read: the tree, also in a scratch run.
earlier_tables_dir <- file.path(article_dir, "output/tables")

# The functions of stage 3 (constants, estimands, designs, fits, draws) and of stage 4.
source(file.path(article_dir, "R/06_functions.R"))
source(file.path(article_dir, "R/03_functions.R"))

# The draws are on the archive disk, which must be mounted.
fits_dir <- file.path(Sys.getenv("FITS_DIR"), article_name)
stopifnot(
  nzchar(Sys.getenv("FITS_DIR")),
  dir.exists(fits_dir)
)

# Write a table to the output folder.
write_table <- function(table_to_write, file_name) {
  write_csv(table_to_write, file.path(tables_dir, file_name))
}

# Read a table of the earlier stages.
read_earlier_table <- function(file_name) {
  read_csv(file.path(earlier_tables_dir, file_name), show_col_types = FALSE)
}

# Add one row to the summary of checks.
check_rows <- list()
add_check <- function(stage, check, result, detail) {
  check_row <- tibble(stage = stage, check = check, result = result, detail = detail)
  check_rows[[length(check_rows) + 1]] <<- check_row
}

# Settings ----

# The row: newt and slot, as in R/01_prepare_data.R.
check_newt <- "s11"
check_slot <- 5

# The draws of stage 3: number and seed of R/06_fit_frequentist.R (plan section 4).
number_of_draws <- 10000
draws_seed <- 20261129

# The run of stage 4 with the row and the run without it.
model_c <- "twopart_lognormal_spline_ar1"
suffix_with_row <- "M3"
suffix_without_row <- "M3_s11"

# The identifying columns of a table of estimands.
estimand_keys <- c("estimand", "symbol", "colour", "window")

# The sequences ----

# One row per tracked sequence, with the variables the two parts of C use, as in
# R/06_fit_frequentist.R.
sequences <- read_csv(file.path(derived_dir, "sequences.csv"), show_col_types = FALSE)
tracked_rows <- sequences %>%
  filter(!is.na(distance)) %>%
  transmute(
    newt,
    site,
    arena,
    test_day = as.character(test_date),
    colour,
    fish,
    slot,
    slot_f = factor(slot, levels = 1:22),
    t = slot - 1,
    hinge_off = hinge(t, 8),
    hinge_on = hinge(t, 13),
    t10 = t / 10,
    cue = as.numeric(fish == "fish"),
    colour_f = factor(colour, levels = colour_names),
    distance,
    is_zero = distance == 0
  )
is_check_row <- tracked_rows$newt == check_newt & tracked_rows$slot == check_slot
rows_without <- tracked_rows[!is_check_row, ]
stopifnot(
  nrow(tracked_rows) == 1128,
  sum(is_check_row) == 1,
  tracked_rows$distance[is_check_row] == 0,
  tracked_rows$colour[is_check_row] == "clear",
  tracked_rows$fish[is_check_row] == "fish",
  nrow(rows_without) == 1127
)

# The raw cell means with and without the row, for the record.
raw_window_mean <- function(rows) {
  in_cell <- rows$colour == "clear" & rows$fish == "fish" & rows$slot %in% window_slots$evening
  by_slot <- tapply(rows$distance[in_cell], rows$slot[in_cell], mean)
  mean(by_slot)
}
group_with <- tracked_rows %>%
  filter(colour == "clear", fish == "fish")
group_without <- rows_without %>%
  filter(colour == "clear", fish == "fish")
raw_format <- paste(
  "clear water, cue, evening window: mean of the hourly means %.1f cm with the row,",
  "%.1f without; zeros in the group %d of %d tracked sequences with the row, %d of %d without"
)
raw_detail <- sprintf(
  raw_format,
  raw_window_mean(tracked_rows),
  raw_window_mean(rows_without),
  sum(group_with$is_zero),
  nrow(group_with),
  sum(group_without$is_zero),
  nrow(group_without)
)
add_check("data", "The row and its group", "descriptive", raw_detail)

# Stage 3: the positive part, fitted once ----

# The random structure that went on at stage 3.
random_structures <- read_earlier_table("stage3_random_structures.csv")
chosen_random <- random_structures %>%
  filter(step == "C", goes_on) %>%
  pull(random)
stopifnot(length(chosen_random) == 1)

# The designs of M3: the tracked sequences and the 132 cells.
planned_basis <- linear_spline_basis(c(8, 13))
design_tracked <- build_design(
  planned_basis,
  tracked_rows$colour,
  tracked_rows$fish,
  tracked_rows$slot
)
grid_design <- build_design(planned_basis, cell_grid$colour, cell_grid$fish, cell_grid$slot)

# The positive part of C under M3 reads the sequences with a distance above 0: the row is not
# among them, so one fit serves both sides of the comparison.
spec_c <- model_spec(
  name = paste0("C_M3_", chosen_random),
  step = "C",
  response = "ln",
  mean = "M3",
  random = chosen_random,
  number = 6
)
positive_fitted <- fit_normal_part(spec_c, tracked_rows, design_tracked)
positive_drawn <- draw_parameter_sets(
  positive_fitted$fit,
  positive_fitted$roles,
  number_of_draws,
  draws_seed
)
positive_part <- normal_part_over_sets(
  positive_drawn$sets,
  positive_fitted,
  grid_design,
  planned_basis
)
positive_means <- positive_means_ln(positive_part)
stopifnot(
  positive_fitted$rows_used == sum(tracked_rows$distance > 0),
  positive_fitted$rows_used == sum(rows_without$distance > 0),
  positive_fitted$converged,
  positive_fitted$pd_hessian
)

# Stage 3: the zero part with and without the row ----

# The zero part for the 132 cells: intercept, medium, dark, cue, t / 10.
zero_grid <- cell_grid %>%
  mutate(
    colour_f = factor(colour, levels = colour_names),
    cue = as.numeric(fish == "fish"),
    t10 = (slot - 1) / 10
  )
zero_grid_design <- model.matrix(~ colour_f + cue + t10, zero_grid)

# The estimands of C at stage 3 for one set of tracked rows: the zero part is fitted on them,
# its parameters drawn, and the cell means are (1 - probability of a zero) x the mean of a
# sequence that is not a zero, as in block E of R/06_fit_frequentist.R.
stage3_estimands_for <- function(rows) {
  zero_fitted <- fit_zero_part(rows, "additive")
  zero_drawn <- draw_parameter_sets(
    zero_fitted$fit,
    zero_fitted$roles,
    number_of_draws,
    draws_seed + 1
  )
  zero_probability <- zero_probability_over_sets(zero_drawn$sets, zero_fitted, zero_grid_design)
  sets_in_common <- min(nrow(zero_probability), nrow(positive_means))
  sets_kept <- seq_len(sets_in_common)
  cell_means <- (1 - zero_probability[sets_kept, , drop = FALSE]) *
    positive_means[sets_kept, , drop = FALSE]
  computed <- compute_estimands(cell_means)
  estimand_table <- computed$labels %>%
    bind_cols(summarise_columns(computed$values)) %>%
    select(all_of(estimand_keys), estimate, lower, upper)
  list(
    estimands = estimand_table,
    zero_fitted = zero_fitted,
    draws_status = zero_drawn$status
  )
}
stage3_with <- stage3_estimands_for(tracked_rows)
stage3_without <- stage3_estimands_for(rows_without)

# The side with the row must be the table of stage 3.
stage3_committed <- read_earlier_table("stage3_C_estimands.csv")
stage3_against_committed <- stage3_with$estimands %>%
  inner_join(stage3_committed, by = estimand_keys, suffix = c("_here", "_committed"))
largest_stage3_gap <- max(
  abs(stage3_against_committed$estimate_here / stage3_against_committed$estimate_committed - 1),
  abs(stage3_against_committed$lower_here / stage3_against_committed$lower_committed - 1),
  abs(stage3_against_committed$upper_here / stage3_against_committed$upper_committed - 1)
)
stage3_same <- nrow(stage3_against_committed) == nrow(stage3_committed) &
  largest_stage3_gap < 1e-6
stage3_same_result <- ifelse(stage3_same, "reproduced", "NOT reproduced")
stage3_same_format <- paste(
  "%d estimands; largest relative difference of estimate or limit from",
  "stage3_C_estimands.csv %.1e"
)
stage3_same_detail <- sprintf(
  stage3_same_format,
  nrow(stage3_against_committed),
  largest_stage3_gap
)
add_check(
  "stage 3",
  "Estimands of C with the row, against the table of stage 3",
  stage3_same_result,
  stage3_same_detail
)

# The two fits of the zero part.
zero_fits_fine <- stage3_with$zero_fitted$converged &
  stage3_with$zero_fitted$pd_hessian &
  stage3_without$zero_fitted$converged &
  stage3_without$zero_fitted$pd_hessian
zero_fits_result <- ifelse(zero_fits_fine, "converged", "NOT converged")
zero_fits_format <- paste(
  "rows %d and %d; cue coefficient (logit) %.3f with the row, %.3f without;",
  "newt SD %.3f and %.3f; warnings %d"
)
zero_fits_detail <- sprintf(
  zero_fits_format,
  stage3_with$zero_fitted$rows_used,
  stage3_without$zero_fitted$rows_used,
  stage3_with$zero_fitted$coefficients[["cue"]],
  stage3_without$zero_fitted$coefficients[["cue"]],
  stage3_with$zero_fitted$newt_sd,
  stage3_without$zero_fitted$newt_sd,
  length(stage3_with$zero_fitted$warnings) + length(stage3_without$zero_fitted$warnings)
)
add_check(
  "stage 3",
  "Zero part of C, with and without the row",
  zero_fits_result,
  zero_fits_detail
)

# Stage 4: the planned run and the run without the row ----

run_with <- read_run(fits_dir, model_c, suffix_with_row)
run_without <- read_run(fits_dir, model_c, suffix_without_row)

# The run without the row read the data file without it, and nothing else differs in its call.
data_without <- jsonlite::fromJSON(
  file.path(fits_dir, model_c, "data", paste0(model_c, "_", suffix_without_row, ".json"))
)
data_with <- jsonlite::fromJSON(
  file.path(fits_dir, model_c, "data", paste0(model_c, "_", suffix_with_row, ".json"))
)
tracked_differs <- which(data_with$tracked != data_without$tracked, arr.ind = TRUE)
stopifnot(
  sum(data_without$tracked) == 1127,
  nrow(tracked_differs) == 1,
  tracked_differs[1, "col"] == check_slot,
  data_with$distance[tracked_differs] == 0,
  identical(data_with$prior_scale, data_without$prior_scale),
  identical(data_with$holdout_fold, data_without$holdout_fold),
  identical(data_with$prior_only, data_without$prior_only),
  run_with$metadata$seed == run_without$metadata$seed
)

# The sampler of the run without the row, against the thresholds of plan section 5.
diagnostics_without <- sampler_diagnostics(run_without, "C")
sampler_result <- ifelse(
  diagnostics_without$meets_thresholds,
  "within the thresholds",
  "OUTSIDE the thresholds"
)
sampler_format <- paste(
  "%d chains, %d draws, adapt_delta %.2f; divergent %d; largest R-hat %.4f (%s);",
  "smallest bulk ESS %.0f, tail ESS %.0f"
)
sampler_detail <- sprintf(
  sampler_format,
  diagnostics_without$chains,
  diagnostics_without$draws,
  diagnostics_without$adapt_delta,
  diagnostics_without$divergent,
  diagnostics_without$largest_rhat,
  diagnostics_without$largest_rhat_variable,
  diagnostics_without$smallest_ess_bulk,
  diagnostics_without$smallest_ess_tail
)
add_check("stage 4", "Sampler of the run without the row", sampler_result, sampler_detail)

# Posterior median and central 95 % interval of E1 to E3a of one run, with the Monte Carlo
# standard error of each of the three numbers.
labels <- estimand_labels()
lower_error <- function(values) {
  unname(mcse_quantile(values, probs = interval_probabilities[1]))
}
upper_error <- function(values) {
  unname(mcse_quantile(values, probs = interval_probabilities[2]))
}
stage4_estimands_for <- function(run) {
  estimand_draws <- subset_draws(run$draws_by_chain, variable = labels$stan_name)
  errors <- summarise_draws(
    estimand_draws,
    mcse_estimate = mcse_median,
    mcse_lower = lower_error,
    mcse_upper = upper_error
  )
  stopifnot(identical(errors$variable, labels$stan_name))
  posterior_estimands(run$draws, "C") %>%
    select(all_of(estimand_keys), estimate, lower, upper) %>%
    bind_cols(select(errors, mcse_estimate, mcse_lower, mcse_upper))
}
stage4_with <- stage4_estimands_for(run_with)
stage4_without <- stage4_estimands_for(run_without)

# The side with the row must be the table of stage 4.
stage4_committed <- read_earlier_table("stage4_estimands.csv") %>%
  filter(step == "C")
stage4_against_committed <- stage4_with %>%
  inner_join(stage4_committed, by = estimand_keys, suffix = c("_here", "_committed"))
largest_stage4_gap <- max(
  abs(stage4_against_committed$estimate_here / stage4_against_committed$estimate_committed - 1),
  abs(stage4_against_committed$lower_here / stage4_against_committed$lower_committed - 1),
  abs(stage4_against_committed$upper_here / stage4_against_committed$upper_committed - 1)
)
stage4_same <- nrow(stage4_against_committed) == nrow(stage4_committed) &
  largest_stage4_gap < 1e-6
stage4_same_result <- ifelse(stage4_same, "reproduced", "NOT reproduced")
stage4_same_format <- paste(
  "%d estimands; largest relative difference of median or limit from",
  "stage4_estimands.csv %.1e"
)
stage4_same_detail <- sprintf(
  stage4_same_format,
  nrow(stage4_against_committed),
  largest_stage4_gap
)
add_check(
  "stage 4",
  "Estimands of C with the row, against the table of stage 4",
  stage4_same_result,
  stage4_same_detail
)

# The changes ----

# Means and ratios (E1, E2) are compared on the log scale; F and G are already differences of
# logs. change = without the row minus with the row.
on_log_scale <- function(values, symbol) {
  is_difference <- symbol %in% c("F", "G")
  positive_values <- ifelse(is_difference, 1, values)
  ifelse(is_difference, values, log(positive_values))
}

# The table of one stage: both sides, the change of the estimate and of each limit, and, for
# stage 4, the Monte Carlo standard error of each change.
changes_of <- function(with_row, without_row, stage_name) {
  both <- with_row %>%
    inner_join(without_row, by = estimand_keys, suffix = c("_with", "_without"))
  stopifnot(nrow(both) == nrow(with_row))
  both %>%
    mutate(stage = stage_name, .before = 1) %>%
    mutate(
      change_estimate = on_log_scale(estimate_without, symbol) -
        on_log_scale(estimate_with, symbol),
      change_lower = on_log_scale(lower_without, symbol) -
        on_log_scale(lower_with, symbol),
      change_upper = on_log_scale(upper_without, symbol) -
        on_log_scale(upper_with, symbol),
      headline = (symbol %in% c("R", "Q") & window == "evening") | symbol %in% c("F", "G")
    )
}
stage3_changes <- changes_of(stage3_with$estimands, stage3_without$estimands, "stage 3") %>%
  mutate(
    mcse_change_estimate = NA_real_,
    mcse_change_lower = NA_real_,
    mcse_change_upper = NA_real_
  )

# For a ratio or a mean the Monte Carlo standard error goes to the log scale by dividing by
# the value; the two runs are independent, so the errors of a change add in squares.
log_scale_error <- function(error, values, symbol) {
  ifelse(symbol %in% c("F", "G"), error, error / abs(values))
}
stage4_changes <- changes_of(stage4_with, stage4_without, "stage 4") %>%
  mutate(
    mcse_change_estimate = sqrt(
      log_scale_error(mcse_estimate_with, estimate_with, symbol)^2 +
        log_scale_error(mcse_estimate_without, estimate_without, symbol)^2
    ),
    mcse_change_lower = sqrt(
      log_scale_error(mcse_lower_with, lower_with, symbol)^2 +
        log_scale_error(mcse_lower_without, lower_without, symbol)^2
    ),
    mcse_change_upper = sqrt(
      log_scale_error(mcse_upper_with, upper_with, symbol)^2 +
        log_scale_error(mcse_upper_without, upper_without, symbol)^2
    )
  ) %>%
  select(
    -starts_with("mcse_estimate"),
    -starts_with("mcse_lower"),
    -starts_with("mcse_upper")
  )
changes <- bind_rows(stage3_changes, stage4_changes)
write_table(changes, "check_s11_estimands.csv")

# The headline rows (plan section 6: R and Q over the evening window, F and G), one check per
# stage: the largest change of an estimate or of a limit, and whether any interval changes
# side with respect to no effect (1 for R and Q, 0 for F and G).
excludes_no_effect <- function(lower, upper, symbol) {
  no_effect <- ifelse(symbol %in% c("F", "G"), 0, 1)
  lower > no_effect | upper < no_effect
}
headline <- changes %>%
  filter(headline) %>%
  mutate(
    largest_change = pmax(abs(change_estimate), abs(change_lower), abs(change_upper)),
    largest_in_errors = pmax(
      abs(change_estimate) / mcse_change_estimate,
      abs(change_lower) / mcse_change_lower,
      abs(change_upper) / mcse_change_upper
    ),
    excludes_with = excludes_no_effect(lower_with, upper_with, symbol),
    excludes_without = excludes_no_effect(lower_without, upper_without, symbol)
  )
for (stage_name in c("stage 3", "stage 4")) {
  stage_rows <- headline %>%
    filter(stage == stage_name)
  largest_row <- stage_rows[which.max(stage_rows$largest_change), ]
  sides_changed <- sum(stage_rows$excludes_with != stage_rows$excludes_without)
  largest_errors <- c(
    largest_row$mcse_change_estimate,
    largest_row$mcse_change_lower,
    largest_row$mcse_change_upper
  )
  largest_format <- paste(
    "%d headline rows; largest absolute change on the log scale %.4f (%s, %s;",
    "estimate %.3f without the row against %.3f with it; interval %.3f to %.3f against",
    "%.3f to %.3f); intervals that change side with respect to no effect: %d"
  )
  largest_detail <- sprintf(
    largest_format,
    nrow(stage_rows),
    largest_row$largest_change,
    largest_row$symbol,
    largest_row$colour,
    largest_row$estimate_without,
    largest_row$estimate_with,
    largest_row$lower_without,
    largest_row$upper_without,
    largest_row$lower_with,
    largest_row$upper_with,
    sides_changed
  )
  if (stage_name == "stage 4") {
    in_errors_row <- stage_rows[which.max(stage_rows$largest_in_errors), ]
    errors_format <- paste(
      "%s; Monte Carlo SE of the changes of that row: %.4f to %.4f; largest change in units",
      "of its Monte Carlo SE, over the %d numbers of the headline rows: %.2f (%s, %s)"
    )
    largest_detail <- sprintf(
      errors_format,
      largest_detail,
      min(largest_errors),
      max(largest_errors),
      3 * nrow(stage_rows),
      in_errors_row$largest_in_errors,
      in_errors_row$symbol,
      in_errors_row$colour
    )
  }
  add_check(
    stage_name,
    "Headline estimands of C: without the row against with the row",
    "descriptive",
    largest_detail
  )
}

# Write the summary ----

summary_table <- bind_rows(check_rows)
write_table(summary_table, "check_s11_summary.csv")
print(summary_table, width = 250)
