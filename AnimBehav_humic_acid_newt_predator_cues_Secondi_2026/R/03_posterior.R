# 03_posterior.R — Secondi et al. 2026, Animal Behaviour (P003)
#
# The main block of R/03_postprocess.R (stage 4, step S4 of notes/04_analysis_plan.md, section
# 8): the posterior runs of run_all.sh. It is sourced by R/03_postprocess.R, which sets the
# paths, loads the packages and the functions and defines write_table() and add_check(); it is
# not run on its own. Nothing is fitted here.
#   S: the sampler of each of the 104 runs against the thresholds of plan section 5.
#   E: the estimands E1-E5 of B, C and D under M3 (posterior median, central 95 % interval).
#   T: the comparison table of plan section 6: A, stage 3 and stage 4 side by side; the gap
#      between stage 3 and stage 4 for B and C; the sensitivity runs.
#   P: the scores: WAIC and PSIS-LOO of the full runs, the 10-fold log score, CRPS and RMSE of
#      the fold runs, the differences between mean structures (E6) and between C and D.
#   R: the replicated datasets of C and D: T1 and T2 (condition 3), shares of zeros and of
#      sequences above 100 cm, SD within cell against the share above 100 cm.
#   K: the three conditions under which D is the primary model.
#
# Inputs : $FITS_DIR/<article>/<model>/<model>_<suffix>_<chain>.csv, 104 runs (run_all.sh), and
#          <model>_<suffix>_diagnose_delta095.txt where a run was done again at adapt_delta 0.99
#          data/derived/stan_data/<model>_<structure>.json, stan_newts.csv (R/01_prepare_data.R)
#          output/tables/stage3_*.csv (R/06_fit_frequentist.R, R/01_prepare_data.R)
# Outputs: output/tables/stage4_summary.csv (the table to read first), stage4_runs.csv,
#          stage4_conditions.csv, stage4_estimands.csv, stage4_cue_ratio_by_hour.csv,
#          stage4_deepest_hour.csv, stage4_E4.csv, stage4_E5_dependence.csv,
#          stage4_parameters.csv, stage4_comparison.csv, stage4_against_stage3.csv,
#          stage4_sensitivity.csv, stage4_scores.csv, stage4_scores_by_newt.csv,
#          stage4_criteria_by_newt.csv, stage4_score_differences.csv,
#          stage4_posterior_predictive.csv, stage4_predictive_shares.csv,
#          stage4_predictive_sd_by_share.csv
#          output/figures/stage4_cue_ratio_by_hour.png, stage4_posterior_predictive.png
# Run    : Rscript AnimBehav_humic_acid_newt_predator_cues_Secondi_2026/R/03_postprocess.R

# Settings ----

# Plan section 5, condition 3: the number of replicated datasets; the threshold of an active
# sequence, as in the prior predictive check.
replicated_datasets <- 1000
active_threshold_cm <- 100

# Plan section 5, condition 2: the difference of the log scores is at least this many times
# its standard error.
prediction_threshold <- 2

# The names of the cue-term priors in the tables.
prior_names <- c("1" = "planned, N(0, 1.5)", "2" = "SD x 2", "4" = "SD x 4")

# The six cells in words.
cell_labels <- cell_grid %>%
  distinct(cell, colour, fish)

# Read a table of the earlier stages.
read_table <- function(file_name) {
  read_csv(file.path(tables_dir, file_name), show_col_types = FALSE)
}

# The rows of a table of estimands that plan section 6 puts in the comparison table: E1 and E2
# over the evening window, E3a.
headline_rows <- function(estimands) {
  estimands %>%
    filter(
      (symbol %in% c("R", "Q") & window == "evening") |
        symbol %in% c("F", "G")
    )
}

# The runs ----

runs_table <- list_runs()
stopifnot(
  nrow(runs_table) == 104,
  !anyDuplicated(paste(runs_table$model, runs_table$suffix))
)

# Every run must be there, complete (its diagnose file is written last).
diagnose_files <- file.path(
  fits_dir,
  runs_table$model,
  paste0(runs_table$model, "_", runs_table$suffix, "_diagnose.txt")
)
missing_runs <- paste(runs_table$model, runs_table$suffix)[!file.exists(diagnose_files)]
if (length(missing_runs) > 0) {
  stop(
    length(missing_runs),
    " runs not found (run_all.sh resumes where it stopped): ",
    paste(head(missing_runs, 10), collapse = "; ")
  )
}

# The newts in the order of the data files of the Stan programs.
newts <- read_csv(file.path(derived_dir, "stan_newts.csv"), show_col_types = FALSE)
stopifnot(nrow(newts) == 53)

# The data and the draws of one run.
read_posterior_run <- function(run_row) {
  data_file <- file.path(
    derived_dir,
    "stan_data",
    paste0(run_row$model, "_", run_row$structure, ".json")
  )
  stopifnot(file.exists(data_file))
  run <- read_run(fits_dir, run_row$model, run_row$suffix)
  run$data <- fromJSON(data_file)
  stopifnot(
    identical(as.integer(run$data$cell), as.integer(newts$cell)),
    identical(as.integer(run$data$fold), as.integer(newts$fold))
  )
  run
}

# One pass over the 104 runs ----

# What is taken from one run: the sampler's diagnostics of every run; the scores of the
# left-out newts of a fold run; WAIC and PSIS-LOO of a run on the full data; E1 to E3a of a run
# under M3 on the full data (the planned one and the sensitivity runs).
process_run <- function(run_number) {
  run_row <- runs_table[run_number, ]
  run <- read_posterior_run(run_row)
  first_attempt <- first_attempt_divergences(fits_dir, run_row$model, run_row$suffix)
  diagnostics <- bind_cols(run_row, sampler_diagnostics(run, run_row$program)) %>%
    mutate(divergent_first_attempt = first_attempt)
  result <- list(diagnostics = diagnostics)
  if (run_row$kind == "fold") {
    result$fold_scores <- score_fold_run(run, run_row, newts$newt)
  }
  if (run_row$kind == "full data") {
    result$criteria <- information_criteria(run, run_row$model_name, newts$newt)
  }
  if (run_row$kind != "fold" & grepl("^M3", run_row$structure)) {
    result$estimands <- posterior_estimands(run$draws, run_row$program) %>%
      mutate(structure = run_row$structure, prior_scale = run_row$prior_scale, .after = step)
  }
  progress <- sprintf(
    "read %3d of %d: %s [%s]",
    run_number,
    nrow(runs_table),
    run_row$model,
    run_row$suffix
  )
  message(progress)
  result
}
run_results <- lapply(seq_len(nrow(runs_table)), process_run)

# The pieces, one table each.
take_diagnostics <- function(result) result$diagnostics
take_fold_scores <- function(result) result$fold_scores
take_criteria_by_newt <- function(result) result$criteria$by_newt
take_criteria_totals <- function(result) result$criteria$totals
take_estimands <- function(result) result$estimands
run_diagnostics <- bind_rows(lapply(run_results, take_diagnostics))
scores_by_newt <- bind_rows(lapply(run_results, take_fold_scores))
criteria_by_newt <- bind_rows(lapply(run_results, take_criteria_by_newt))
criteria_totals <- bind_rows(lapply(run_results, take_criteria_totals))
m3_estimands <- bind_rows(lapply(run_results, take_estimands))

# S. The sampler of every run ----

write_table(run_diagnostics, "stage4_runs.csv")

# One row of the summary per program and kind of run.
run_groups <- run_diagnostics %>%
  distinct(program, kind)
for (group_number in seq_len(nrow(run_groups))) {
  group_runs <- run_diagnostics %>%
    filter(program == run_groups$program[group_number], kind == run_groups$kind[group_number])
  runs_meeting <- sum(group_runs$meets_thresholds)
  second_attempts <- sum(!is.na(group_runs$divergent_first_attempt))
  sampler_result <- ifelse(
    runs_meeting == nrow(group_runs),
    "all runs within the thresholds",
    "NOT all runs within the thresholds"
  )
  sampler_detail <- sprintf(
    paste(
      "%d of %d runs within the thresholds; %d divergent in all; %d runs done again at",
      "adapt_delta 0.99; largest R-hat %.3f; smallest bulk ESS %.0f, tail ESS %.0f; smallest",
      "E-BFMI %.2f; largest share at the maximum tree depth %.3f"
    ),
    runs_meeting,
    nrow(group_runs),
    sum(group_runs$divergent),
    second_attempts,
    max(group_runs$largest_rhat),
    min(group_runs$smallest_ess_bulk),
    min(group_runs$smallest_ess_tail),
    min(group_runs$smallest_ebfmi),
    max(group_runs$share_max_treedepth)
  )
  add_check(
    "S sampler",
    run_groups$program[group_number],
    paste("runs:", run_groups$kind[group_number]),
    sampler_result,
    sampler_detail
  )
}

# E. Estimands of B, C and D under M3 ----

# The three planned runs on the full data under M3, read again and kept.
planned_rows <- runs_table %>%
  filter(kind == "full data", structure == "M3")
read_planned_run <- function(row_number) {
  read_posterior_run(planned_rows[row_number, ])
}
planned_runs <- lapply(seq_len(nrow(planned_rows)), read_planned_run)
names(planned_runs) <- planned_rows$program

# E1, E2, E3a: from the pass over the runs, with the raw values that stage 3 computed.
raw_estimands <- read_table("stage3_C_estimands.csv") %>%
  select(estimand, symbol, colour, window, raw)
estimands <- m3_estimands %>%
  filter(structure == "M3", prior_scale == 1) %>%
  select(-structure, -prior_scale) %>%
  left_join(raw_estimands, by = c("estimand", "symbol", "colour", "window"))
stopifnot(
  nrow(estimands) == 3 * 49,
  !anyNA(estimands$raw)
)
write_table(estimands, "stage4_estimands.csv")

# E3b: the ratio by hour and the hour at which it is lowest.
raw_by_hour <- read_table("stage3_C_cue_ratio_by_hour.csv") %>%
  select(colour, slot, raw)
raw_deepest <- read_table("stage3_C_deepest_hour.csv") %>%
  select(colour, raw)
hourly_tables <- list()
for (program_name in programs$program) {
  program_draws <- planned_runs[[program_name]]$draws
  hourly_tables[[program_name]] <- posterior_hourly(program_draws, program_name)
}
take_ratio_by_hour <- function(hourly) hourly$ratio_by_hour
take_deepest_hour <- function(hourly) hourly$deepest_hour
ratio_by_hour <- bind_rows(lapply(hourly_tables, take_ratio_by_hour)) %>%
  left_join(raw_by_hour, by = c("colour", "slot"))
deepest_hour <- bind_rows(lapply(hourly_tables, take_deepest_hour)) %>%
  left_join(raw_deepest, by = "colour")
write_table(ratio_by_hour, "stage4_cue_ratio_by_hour.csv")
write_table(deepest_hour, "stage4_deepest_hour.csv")

# E4: what the reduction is made of, in C and in D (two different cuts of "still").
e4_table <- bind_rows(
  posterior_e4_c(planned_runs[["C"]]$draws),
  posterior_e4_d(planned_runs[["D"]]$draws)
)
write_table(e4_table, "stage4_E4.csv")

# E5: dependence within a newt.
e5_parameters <- list(
  B = tibble(
    step = "B",
    scale = "log10(distance + 1)",
    parameter = c("newt_sd", "ar1_sd", "ar1_correlation", "residual_sd"),
    variable = c("tau", "omega", "rho", "sigma")
  ),
  C = tibble(
    step = c(rep("C, positive part", 4), "C, zero part"),
    scale = c(rep("ln(distance)", 4), "logit"),
    parameter = c("newt_sd", "ar1_sd", "ar1_correlation", "residual_sd", "newt_sd"),
    variable = c("tau", "omega", "rho", "sigma", "tau_z")
  ),
  D = tibble(
    step = "D",
    scale = c("logit", "logit", "logit", "hours"),
    parameter = c(
      "newt_sd",
      "persistence: shift after an active hour (kappa)",
      "shift for the first sequence (kappa_0)",
      "expected length of an active bout"
    ),
    variable = c("tau", "kappa", "kappa_0", "bout_length")
  )
)
e5_rows <- list()
for (program_name in programs$program) {
  e5_rows[[program_name]] <- posterior_e5(
    planned_runs[[program_name]]$draws,
    e5_parameters[[program_name]]
  )
}
e5_table <- bind_rows(e5_rows)
write_table(e5_table, "stage4_E5_dependence.csv")

# The parameters of the three programs: median, interval, R-hat and effective sample sizes.
# The newt intercepts are left out (their SDs are in the table).
reported_parameters <- list(
  B = c("beta", "knot_value", "tau", "omega", "rho", "sigma"),
  C = c("beta", "knot_value", "tau", "omega", "rho", "sigma", "zeta", "tau_z"),
  D = c(
    "beta", "knot_value", "kappa", "kappa_0", "tau", "pi_0", "mu_1", "sigma_1", "sigma_2",
    "lambda", "g"
  )
)
lower_bound <- function(values) {
  quantile(values, interval_probabilities[1], names = FALSE)
}
upper_bound <- function(values) {
  quantile(values, interval_probabilities[2], names = FALSE)
}
parameter_rows <- list()
for (program_name in programs$program) {
  parameter_draws <- subset_draws(
    planned_runs[[program_name]]$draws_by_chain,
    variable = reported_parameters[[program_name]]
  )
  parameter_rows[[program_name]] <- summarise_draws(
    parameter_draws,
    estimate = median,
    lower = lower_bound,
    upper = upper_bound,
    "rhat",
    "ess_bulk",
    "ess_tail"
  ) %>%
    mutate(step = program_name, .before = 1)
}
parameter_table <- bind_rows(parameter_rows)
write_table(parameter_table, "stage4_parameters.csv")

# T. Stage 3 against stage 4 (plan section 6) ----

# The comparison table: the rows of the plan, one line per source.
stage3_estimands <- bind_rows(
  read_table("stage3_A_estimands.csv"),
  read_table("stage3_B_estimands.csv"),
  read_table("stage3_C_estimands.csv")
)
stage3_headline <- headline_rows(stage3_estimands) %>%
  mutate(
    source = ifelse(step == "A", "A, the authors' model on the cm scale", paste("stage 3", step)),
    estimate_is = "maximum likelihood; interval from 10,000 parameter draws"
  )
stage4_headline <- headline_rows(estimands) %>%
  mutate(
    source = paste("stage 4", step),
    estimate_is = "posterior median; central 95 % interval"
  )
comparison_table <- bind_rows(stage3_headline, stage4_headline) %>%
  select(estimand, symbol, colour, window, source, step, estimate, lower, upper, estimate_is) %>%
  arrange(estimand, symbol, match(colour, colour_names), step, source)
stopifnot(nrow(comparison_table) == 10 * 6)
write_table(comparison_table, "stage4_comparison.csv")

# The gap between the two stages, on the log scale: R and Q are ratios, so the gap is the log
# of stage 4 over stage 3; F and G are already differences of logs. For B and C under the
# planned prior, and for C with the wider priors of the cue terms.
stage3_points <- headline_rows(stage3_estimands) %>%
  filter(step %in% c("B", "C")) %>%
  select(step, estimand, symbol, colour, window, stage3 = estimate)
stage4_points <- headline_rows(m3_estimands) %>%
  filter(structure == "M3", step %in% c("B", "C")) %>%
  select(step, prior_scale, estimand, symbol, colour, window, stage4 = estimate)
against_stage3 <- stage4_points %>%
  left_join(stage3_points, by = c("step", "estimand", "symbol", "colour", "window")) %>%
  mutate(
    cue_prior = prior_names[as.character(prior_scale)],
    is_ratio = symbol %in% c("R", "Q"),
    gap_log = ifelse(is_ratio, log(stage4 / stage3), stage4 - stage3),
    gap_percent = ifelse(is_ratio, 100 * (stage4 / stage3 - 1), NA)
  ) %>%
  select(
    step,
    cue_prior,
    estimand,
    symbol,
    colour,
    window,
    stage3,
    stage4,
    gap_log,
    gap_percent
  ) %>%
  arrange(step, cue_prior, estimand, symbol, match(colour, colour_names))
stopifnot(
  nrow(against_stage3) == 10 * 4,
  !anyNA(against_stage3$stage3)
)
write_table(against_stage3, "stage4_against_stage3.csv")

# One row of the summary per step and prior: the largest gap among the ten headline numbers.
gap_groups <- against_stage3 %>%
  distinct(step, cue_prior)
for (group_number in seq_len(nrow(gap_groups))) {
  group_gaps <- against_stage3 %>%
    filter(step == gap_groups$step[group_number], cue_prior == gap_groups$cue_prior[group_number])
  largest_row <- group_gaps[which.max(abs(group_gaps$gap_log)), ]
  gap_result <- sprintf("largest gap %.2f on the log scale", abs(largest_row$gap_log))
  gap_detail <- sprintf(
    "%s %s: stage 3 %.2f, stage 4 %.2f; median absolute gap of the ten numbers %.2f",
    largest_row$symbol,
    largest_row$colour,
    largest_row$stage3,
    largest_row$stage4,
    median(abs(group_gaps$gap_log))
  )
  add_check(
    "T stage 3 against stage 4",
    gap_groups$step[group_number],
    paste("cue-term priors:", gap_groups$cue_prior[group_number]),
    gap_result,
    gap_detail
  )
}

# The sensitivity runs: the ten headline numbers under each, with the sampler's verdict.
sensitivity_names <- runs_table %>%
  filter(kind != "fold", grepl("^M3", structure)) %>%
  mutate(
    analysis = case_when(
      structure == "M3_gcommon" ~ "one active-state mean",
      prior_scale != 1 ~ paste("cue-term priors,", prior_names[as.character(prior_scale)]),
      TRUE ~ "planned"
    )
  ) %>%
  left_join(
    select(run_diagnostics, model, suffix, meets_thresholds, divergent),
    by = c("model", "suffix")
  ) %>%
  select(step = program, structure, prior_scale, analysis, meets_thresholds, divergent)
sensitivity_table <- headline_rows(m3_estimands) %>%
  left_join(sensitivity_names, by = c("step", "structure", "prior_scale")) %>%
  filter(step %in% c("C", "D")) %>%
  select(
    analysis,
    meets_thresholds,
    divergent,
    step,
    estimand,
    symbol,
    colour,
    window,
    estimate,
    lower,
    upper,
    draws_not_finite
  ) %>%
  arrange(step, analysis != "planned", analysis, estimand, symbol, match(colour, colour_names))
stopifnot(
  nrow(sensitivity_table) == 10 * 7,
  !anyNA(sensitivity_table$analysis)
)
write_table(sensitivity_table, "stage4_sensitivity.csv")

# P. Scores ----

# Every model is scored on the 53 newts and the 1,128 tracked sequences.
fold_totals <- scores_by_newt %>%
  group_by(model) %>%
  summarise(
    newts = n(),
    sequences = sum(sequences),
    log_score = sum(log_score),
    crps_log10 = sum(crps_log10) / sum(sequences),
    crps_cm = sum(crps_cm) / sum(sequences),
    rmse_log10 = sqrt(sum(squared_error) / sum(sequences)),
    .groups = "drop"
  )
stopifnot(
  nrow(fold_totals) == 9,
  all(fold_totals$newts == 53),
  all(fold_totals$sequences == 1128),
  nrow(criteria_totals) == 9
)
write_table(scores_by_newt, "stage4_scores_by_newt.csv")
write_table(criteria_by_newt, "stage4_criteria_by_newt.csv")

# The second table of plan section 6: stage 3 (AIC, BIC, 10-fold scores of B and C) beside
# stage 4 (WAIC, PSIS-LOO, 10-fold scores), by step and mean structure.
stage3_scores <- read_table("stage3_mean_structures.csv") %>%
  filter(random == "R1", mean_structure %in% paste0("M", 0:3)) %>%
  mutate(model = paste(step, mean_structure, sep = "_")) %>%
  select(
    model,
    stage3_parameters = parameters,
    stage3_AIC = AIC,
    stage3_BIC_53_newts = BIC_53_newts,
    stage3_log_score = log_score,
    stage3_crps_log10 = crps_log10,
    stage3_crps_cm = crps_cm,
    stage3_rmse_log10 = rmse_log10
  )
score_table <- runs_table %>%
  filter(kind == "full data") %>%
  select(model = model_name, step = program, mean_structure = structure) %>%
  left_join(criteria_totals, by = "model") %>%
  left_join(select(fold_totals, -newts, -sequences), by = "model") %>%
  left_join(stage3_scores, by = "model") %>%
  mutate(
    likelihood_of = ifelse(step == "B", "log10(distance + 1)", "distance, with its point mass at 0")
  )
stopifnot(
  !anyNA(score_table$elpd_loo),
  !anyNA(score_table$log_score)
)
write_table(score_table, "stage4_scores.csv")

# Differences between two models in a score, paired over the 53 newts: mean structures within
# C and within D (E6), D against C under each mean structure (the same scale: every score),
# C and D against B (two scales: the CRPS only).
structure_pairs <- tibble(
  comparison = c("M1 - M0", "M2 - M1", "M3 - M2", "M3 - M1"),
  first = c("M1", "M2", "M3", "M3"),
  second = c("M0", "M1", "M2", "M1")
)
within_step <- bind_rows(
  mutate(structure_pairs, first = paste0("C_", first), second = paste0("C_", second)),
  mutate(structure_pairs, first = paste0("D_", first), second = paste0("D_", second))
) %>%
  mutate(scores = "all")
between_steps <- tibble(
  comparison = c(paste0("D - C (M", 0:3, ")"), "C (M3) - B (M3)", "D (M3) - B (M3)"),
  first = c(paste0("D_M", 0:3), "C_M3", "D_M3"),
  second = c(paste0("C_M", 0:3), "B_M3", "B_M3"),
  scores = c(rep("all", 4), "crps", "crps")
)
model_pairs <- bind_rows(within_step, between_steps)
fold_score_columns <- c("log_score", "crps_log10", "crps_cm")
criteria_columns <- c("elpd_loo", "elpd_waic")
difference_rows <- list()
for (pair_number in seq_len(nrow(model_pairs))) {
  pair <- model_pairs[pair_number, ]
  pair_fold_columns <- fold_score_columns
  pair_criteria_columns <- criteria_columns
  if (pair$scores == "crps") {
    pair_fold_columns <- c("crps_log10", "crps_cm")
    pair_criteria_columns <- character()
  }
  for (score_column in pair_fold_columns) {
    difference_rows[[length(difference_rows) + 1]] <- paired_difference(
      scores_by_newt,
      pair$first,
      pair$second,
      score_column
    ) %>%
      mutate(comparison = pair$comparison, from = "10 folds", .before = 1)
  }
  for (score_column in pair_criteria_columns) {
    difference_rows[[length(difference_rows) + 1]] <- paired_difference(
      criteria_by_newt,
      pair$first,
      pair$second,
      score_column
    ) %>%
      mutate(comparison = pair$comparison, from = "full data", .before = 1)
  }
}
score_differences <- bind_rows(difference_rows) %>%
  mutate(
    difference_over_se = difference / se,
    higher_is_better = !score %in% c("crps_log10", "crps_cm"),
    note = ifelse(
      score %in% c("crps_log10", "crps_cm"),
      "sum over the 1,128 sequences, paired over the 53 newts",
      "sum over the 53 newts"
    )
  )
write_table(score_differences, "stage4_score_differences.csv")

# E6 in the summary: the 10-fold log score of each mean structure against the one before.
for (program_name in c("C", "D")) {
  e6_rows <- score_differences %>%
    filter(
      score == "log_score",
      grepl(paste0("^", program_name, "_"), first),
      grepl(paste0("^", program_name, "_"), second)
    )
  e6_parts <- sprintf(
    "%s %+.1f (SE %.1f)",
    e6_rows$comparison,
    e6_rows$difference,
    e6_rows$se
  )
  largest_k <- score_table %>%
    filter(step == program_name)
  e6_detail <- sprintf(
    "%s; PSIS-LOO: newts with Pareto k above 0.7, M0 to M3: %s",
    paste(e6_parts, collapse = "; "),
    paste(largest_k$newts_pareto_k_above_0.7, collapse = ", ")
  )
  add_check(
    "P scores",
    program_name,
    "E6: 10-fold log score between mean structures",
    "reported",
    e6_detail
  )
}

# R. Replicated datasets of C and D (condition 3) ----

observed_statistics <- read_table("stage3_observed_T1_T2.csv")

# The replicated datasets of one program: T1 and T2, the shares by cell and window, the SD
# within cell by band of the share above the threshold; each for the data and for each
# replicate. The replicates are draws at equal steps through the run.
replicate_program <- function(program_name) {
  run <- planned_runs[[program_name]]
  number_of_draws <- nrow(run$draws)
  replicate_draws <- unique(floor(seq(
    1,
    number_of_draws,
    length.out = min(replicated_datasets, number_of_draws)
  )))
  cell_of_newt <- run$data$cell
  observed <- observed_distances(run$data)
  statistics <- matrix(NA_real_, length(replicate_draws), 2)
  shares <- matrix(NA_real_, length(replicate_draws), 36)
  sd_by_share <- matrix(NA_real_, length(replicate_draws), 10)
  for (replicate_number in seq_along(replicate_draws)) {
    replicate <- replicated_distances(run$draws, replicate_draws[replicate_number], run$data)
    statistics[replicate_number, ] <- predictive_statistics(replicate)
    shares[replicate_number, ] <- shares_by_cell_window(
      replicate,
      cell_of_newt,
      active_threshold_cm
    )
    sd_by_share[replicate_number, ] <- cell_sd_by_share(
      replicate,
      cell_of_newt,
      active_threshold_cm
    )
  }
  list(
    program = program_name,
    replicates = length(replicate_draws),
    statistics = statistics,
    shares = shares,
    sd_by_share = sd_by_share,
    observed_statistics = predictive_statistics(observed),
    observed_shares = shares_by_cell_window(observed, cell_of_newt, active_threshold_cm),
    observed_sd_by_share = cell_sd_by_share(observed, cell_of_newt, active_threshold_cm)
  )
}
replicated <- lapply(c("C", "D"), replicate_program)
names(replicated) <- c("C", "D")

# T1 and T2 of the data, computed here from the data file of the Stan programs, must be the
# values that stage 3 wrote before any fit.
recomputed_observed <- replicated[["C"]]$observed_statistics
observed_gap <- max(abs(recomputed_observed - observed_statistics$value))
stopifnot(observed_gap < 1e-10)

# Where the data fall among the replicates: median and central 95 % of the replicates, the
# share of the replicates below the data, and whether the data are inside the central 95 %.
against_replicates <- function(observed_values, replicate_values) {
  replicate_below <- sweep(replicate_values, 2, observed_values, "<")
  tibble(
    observed = observed_values,
    replicate_median = apply(replicate_values, 2, median, na.rm = TRUE),
    replicate_lower = apply(replicate_values, 2, quantile, probs = 0.025, na.rm = TRUE),
    replicate_upper = apply(replicate_values, 2, quantile, probs = 0.975, na.rm = TRUE),
    share_replicates_below = colMeans(replicate_below, na.rm = TRUE),
    replicates_not_finite = colSums(!is.finite(replicate_values))
  ) %>%
    mutate(inside_95 = observed >= replicate_lower & observed <= replicate_upper)
}

statistic_rows <- list()
share_rows <- list()
sd_rows <- list()
# The 36 shares in the order of shares_by_cell_window(): zeros first, cell within window.
share_grid <- expand.grid(
  cell = 1:6,
  window = reported_windows[1:3],
  quantity = c("share of zeros", "share above 100 cm"),
  stringsAsFactors = FALSE
)
share_labels_table <- as_tibble(share_grid) %>%
  left_join(cell_labels, by = "cell")
for (program_name in names(replicated)) {
  one_program <- replicated[[program_name]]
  statistic_rows[[program_name]] <- tibble(
    program = program_name,
    statistic = c("T1", "T2"),
    definition = observed_statistics$definition,
    replicates = one_program$replicates
  ) %>%
    bind_cols(against_replicates(one_program$observed_statistics, one_program$statistics))
  share_rows[[program_name]] <- share_labels_table %>%
    mutate(program = program_name, .before = 1) %>%
    bind_cols(against_replicates(one_program$observed_shares, one_program$shares))
  sd_rows[[program_name]] <- tibble(
    program = program_name,
    share_above_100_band = share_labels,
    observed_cells = one_program$observed_sd_by_share[6:10],
    replicate_median_cells = apply(one_program$sd_by_share[, 6:10], 2, median)
  ) %>%
    bind_cols(
      against_replicates(one_program$observed_sd_by_share[1:5], one_program$sd_by_share[, 1:5])
    )
}
predictive_table <- bind_rows(statistic_rows)
predictive_shares <- bind_rows(share_rows)
predictive_sd <- bind_rows(sd_rows)
write_table(predictive_table, "stage4_posterior_predictive.csv")
write_table(predictive_shares, "stage4_predictive_shares.csv")
write_table(predictive_sd, "stage4_predictive_sd_by_share.csv")

# The descriptions that decide nothing, in the summary: how many of the 18 shares of each kind
# have the data inside the central 95 % of the replicates.
for (program_name in names(replicated)) {
  program_shares <- predictive_shares %>%
    filter(program == program_name) %>%
    group_by(quantity) %>%
    summarise(inside = sum(inside_95), cells = n(), .groups = "drop")
  program_sd <- predictive_sd %>%
    filter(program == program_name)
  shares_inside <- sprintf(
    "%s: %d of %d inside",
    program_shares$quantity,
    program_shares$inside,
    program_shares$cells
  )
  shares_detail <- sprintf(
    "%s; mean SD within cell by band of the share above 100 cm: %d of %d bands inside",
    paste(shares_inside, collapse = "; "),
    sum(program_sd$inside_95, na.rm = TRUE),
    nrow(program_sd)
  )
  add_check(
    "R replicated datasets",
    program_name,
    "data inside the central 95 % of the replicates, by cell and window (decides nothing)",
    "reported",
    shares_detail
  )
}

# K. The three conditions under which D is the primary model (plan section 5) ----

condition_rows <- list()
for (program_name in c("C", "D")) {
  # 1. Sampling: the full run and the 10 fold runs under M3.
  condition_runs <- run_diagnostics %>%
    filter(program == program_name, structure == "M3", prior_scale == 1)
  stopifnot(nrow(condition_runs) == 11)
  sampling_met <- all(condition_runs$meets_thresholds)
  sampling_observed <- sprintf(
    paste(
      "%d of 11 runs within the thresholds; %d divergent; %d runs done again at adapt_delta",
      "0.99; largest R-hat %.3f; smallest bulk ESS %.0f, tail ESS %.0f; smallest E-BFMI %.2f;",
      "largest share at the maximum tree depth %.3f"
    ),
    sum(condition_runs$meets_thresholds),
    sum(condition_runs$divergent),
    sum(!is.na(condition_runs$divergent_first_attempt)),
    max(condition_runs$largest_rhat),
    min(condition_runs$smallest_ess_bulk),
    min(condition_runs$smallest_ess_tail),
    min(condition_runs$smallest_ebfmi),
    max(condition_runs$share_max_treedepth)
  )

  # 3. Posterior predictive: T1 and T2 of the data inside the central 95 % of the replicates.
  program_statistics <- predictive_table %>%
    filter(program == program_name)
  predictive_met <- all(program_statistics$inside_95)
  predictive_observed <- paste(
    sprintf(
      "%s: data %.3f, replicates %.3f to %.3f",
      program_statistics$statistic,
      program_statistics$observed,
      program_statistics$replicate_lower,
      program_statistics$replicate_upper
    ),
    collapse = "; "
  )
  condition_rows[[length(condition_rows) + 1]] <- tibble(
    program = program_name,
    condition = c("1 sampling", "3 posterior predictive"),
    threshold = c(
      paste(
        "full run and 10 fold runs under M3: no divergent transition (one rerun at 0.99",
        "allowed), R-hat below 1.01, bulk and tail ESS above 400, E-BFMI above 0.3, fewer than",
        "1 % of iterations at the maximum tree depth"
      ),
      sprintf(
        "T1 and T2 of the data inside the central 95 %% of %d replicated datasets",
        replicated[[program_name]]$replicates
      )
    ),
    observed = c(sampling_observed, predictive_observed),
    met = c(sampling_met, predictive_met)
  )
}

# 2. Prediction: the 10-fold log score of D minus that of C, under M3.
prediction_row <- score_differences %>%
  filter(comparison == "D - C (M3)", score == "log_score")
stopifnot(nrow(prediction_row) == 1)
prediction_met <- prediction_row$difference > 0 &
  prediction_row$difference_over_se >= prediction_threshold
condition_rows[[length(condition_rows) + 1]] <- tibble(
  program = "D",
  condition = "2 prediction",
  threshold = paste(
    "10-fold log score of D minus that of C, summed over the 53 newts: positive and at least",
    "twice its standard error"
  ),
  observed = sprintf(
    "difference %.1f, standard error %.1f, ratio %.2f",
    prediction_row$difference,
    prediction_row$se,
    prediction_row$difference_over_se
  ),
  met = prediction_met
)
conditions_table <- bind_rows(condition_rows) %>%
  mutate(decides = ifelse(program == "D", "yes", "no (reported)")) %>%
  arrange(program, condition)
write_table(conditions_table, "stage4_conditions.csv")

# The verdict: D is the primary model if its three conditions hold.
conditions_of_d <- conditions_table %>%
  filter(program == "D")
stopifnot(nrow(conditions_of_d) == 3)
primary_result <- ifelse(
  all(conditions_of_d$met),
  "the three conditions hold: conclusions rest on D",
  "NOT all three hold: conclusions rest on C"
)
primary_detail <- paste(
  sprintf(
    "%s: %s (%s)",
    conditions_of_d$condition,
    ifelse(conditions_of_d$met, "met", "NOT met"),
    conditions_of_d$observed
  ),
  collapse = " | "
)
add_check(
  "K conditions",
  "D",
  "the three conditions of plan section 5",
  primary_result,
  primary_detail
)
conditions_of_c <- conditions_table %>%
  filter(program == "C")
reported_detail <- paste(
  sprintf(
    "%s: %s (%s)",
    conditions_of_c$condition,
    ifelse(conditions_of_c$met, "met", "NOT met"),
    conditions_of_c$observed
  ),
  collapse = " | "
)
add_check(
  "K conditions",
  "C",
  "conditions 1 and 3, computed for C (decide nothing)",
  "reported",
  reported_detail
)

# Figures ----

# The cue ratio by hour: stage 4 (median and pointwise 95 % band), the estimate of stage 3 for
# B and C (dashed), the raw ratio of means (points). One row of panels per step.
stage3_by_hour <- bind_rows(
  read_table("stage3_B_cue_ratio_by_hour.csv"),
  read_table("stage3_C_cue_ratio_by_hour.csv")
) %>%
  select(step, colour, t, stage3 = estimate)
figure_ratio <- ratio_by_hour %>%
  left_join(stage3_by_hour, by = c("step", "colour", "t")) %>%
  mutate(
    step = paste("step", step),
    colour = factor(colour, levels = colour_names)
  )
ratio_figure <- ggplot(figure_ratio, aes(x = t)) +
  geom_hline(yintercept = 1, colour = "grey50") +
  geom_ribbon(aes(ymin = lower, ymax = upper), fill = "grey80") +
  geom_line(aes(y = estimate)) +
  geom_line(aes(y = stage3), linetype = "dashed", na.rm = TRUE) +
  geom_point(aes(y = raw), size = 0.7, colour = "grey30") +
  facet_grid(step ~ colour) +
  scale_y_log10() +
  labs(
    x = "hours of the run",
    y = "cue ratio R(t): mean distance with cue over without",
    title = "Cue ratio by hour under M3: stage 4 (line, 95 % band), stage 3 (dashed), raw (points)"
  ) +
  theme_bw(base_size = 10)
ggsave(
  file.path(figures_dir, "stage4_cue_ratio_by_hour.png"),
  ratio_figure,
  width = 8,
  height = 6,
  dpi = 150,
  bg = "white"
)

# T1 and T2 of the replicated datasets against the data.
statistic_titles <- c("T1: bimodality coefficient", "T2: lag-1 autocorrelation")
replicate_values <- list()
for (program_name in names(replicated)) {
  one_program <- replicated[[program_name]]
  replicate_values[[program_name]] <- tibble(
    program = paste("program", program_name),
    statistic = rep(statistic_titles, each = one_program$replicates),
    value = as.vector(one_program$statistics)
  )
}
observed_lines <- tibble(
  statistic = statistic_titles,
  value = observed_statistics$value
)
predictive_figure <- ggplot(bind_rows(replicate_values), aes(x = value)) +
  geom_histogram(bins = 40, fill = "grey70", colour = "white") +
  geom_vline(data = observed_lines, aes(xintercept = value), linewidth = 0.8) +
  facet_grid(program ~ statistic, scales = "free_x") +
  labs(
    x = NULL,
    y = "replicated datasets",
    title = "Posterior predictive, M3: replicated datasets (grey) and the data (line)"
  ) +
  theme_bw(base_size = 10)
ggsave(
  file.path(figures_dir, "stage4_posterior_predictive.png"),
  predictive_figure,
  width = 7,
  height = 4.5,
  dpi = 150,
  bg = "white"
)

# Write the summary ----

checks_summary <- bind_rows(check_rows)
write_table(checks_summary, "stage4_summary.csv")
print(checks_summary, n = Inf, width = 250)
print(conditions_table, n = Inf, width = 250)
