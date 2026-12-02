# 06_fit_frequentist.R — Secondi et al. 2026, Animal Behaviour (P003)
#
# Stage 3 of notes/04_analysis_plan.md (sections 3, 3b.2, 4), in the steps of its section 8.
#   A (S1): the authors' distance model of stage 2, with the estimands E1-E3 of plan section 1
#      on the scale of distance (cm).
#   R (S2): the random structures R0-R3 under M3, for B and for the positive part of C, and the
#      rule that says which goes on.
#   M (S2): the mean structures M0-M3 and the 132 cell means for B and C; the authors' model;
#      information criteria and 10-fold scores (E6).
#   E (S2): estimands E1-E5 of B and C; what C fits against the observed.
#   D (S2): residual diagnostics. S (S2): sensitivity analyses (a)-(e). F (S2): figure.
# The functions are in R/06_functions.R.
#
# Inputs : data/derived/sequences.csv, design_M3.csv, folds.csv (R/01_prepare_data.R)
#          data/raw/authors/2026-11-25_zenodo_18200380_dataset.xlsx (capture dates only)
#          output/tables/reproduction_M_variance_r2.csv (R/04_reproduce_authors.R; read only to
#          check that the refit here is the refit of stage 2)
# Outputs: output/tables/stage3_*.csv (stage3_summary.csv lists the checks);
#          output/figures/stage3_residuals.png, stage3_cue_ratio_by_hour.png
# Run    : Rscript AnimBehav_humic_acid_newt_predator_cues_Secondi_2026/R/06_fit_frequentist.R
#          (the folds run on worker processes; P003_CORES sets their number, 1 runs serially)

library(dplyr)
library(tidyr)
library(readr)
library(readxl)
library(glmmTMB)
library(parallel)

# Paths and helpers ----

article_dir <- here::here("AnimBehav_humic_acid_newt_predator_cues_Secondi_2026")

# Scratch runs redirect the folders with the environment variables.
derived_dir <- Sys.getenv("P003_DERIVED", file.path(article_dir, "data/derived"))
tables_dir <- Sys.getenv("P003_TABLES", file.path(article_dir, "output/tables"))
figures_dir <- Sys.getenv("P003_FIGURES", file.path(article_dir, "output/figures"))
dataset_path <- file.path(article_dir, "data/raw/authors/2026-11-25_zenodo_18200380_dataset.xlsx")

# The functions of stage 3: constants of the plan, estimands, designs, fits, scores.
functions_path <- file.path(article_dir, "R/06_functions.R")
source(functions_path)

# Number of processes for the folds; P003_CORES=1 runs them serially.
default_cores <- max(1, detectCores() - 1)
n_cores <- as.integer(Sys.getenv("P003_CORES", default_cores))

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

# Evaluate a model fit, keep its warnings with the label of the model, and go on.
fit_warnings <- character()
record_warnings <- function(expression_to_run, label) {
  withCallingHandlers(
    expression_to_run,
    warning = function(warning_raised) {
      fit_warnings <<- c(fit_warnings, paste0(label, ": ", conditionMessage(warning_raised)))
      invokeRestart("muffleWarning")
    }
  )
}

# Settings of the plan ----

# Section 4: 10,000 draws from the multivariate normal of all parameters, seed 20261129. The
# other constants (windows, interval, boundary, quadrature) are in R/06_functions.R.
number_of_draws <- 10000
draws_seed <- 20261129

# The sequences ----

# The authors' names and level order, so that the formula of step A is theirs verbatim.
sequences <- read_csv(file.path(derived_dir, "sequences.csv"), show_col_types = FALSE) %>%
  mutate(
    SiteID = factor(site),
    NewtID = factor(newt),
    Arena = factor(arena),
    Trial = factor(slot),
    ColorT = factor(colour, levels = c("clear", "medium", "dark")),
    FishT = factor(fish, levels = c("fish", "no fish"))
  )
tracked_sequences <- sequences %>%
  filter(!is.na(distance)) %>%
  mutate(y = log10(distance + 1))
stopifnot(nrow(tracked_sequences) == 1128)

# The 132 cells with the authors' factors, for the cell means of step A ----

authors_grid <- cell_grid %>%
  mutate(
    Trial = factor(slot, levels = levels(sequences$Trial)),
    ColorT = factor(colour, levels = levels(sequences$ColorT)),
    FishT = factor(fish, levels = levels(sequences$FishT))
  )

# Raw cell means, for the comparison of every step with the data ----

# Mean distance of the tracked sequences of each cell and slot, zeros included, in the order of
# cell_grid: one "set of parameters" for the functions above.
raw_means_by_cell <- tracked_sequences %>%
  group_by(colour, fish, slot) %>%
  summarise(mean_distance = mean(distance), newts = n(), .groups = "drop")
raw_means_ordered <- cell_grid %>%
  left_join(raw_means_by_cell, by = c("colour", "fish", "slot"))
stopifnot(
  !anyNA(raw_means_ordered$mean_distance),
  all(raw_means_ordered$mean_distance > 0)
)
raw_cell_means <- matrix(raw_means_ordered$mean_distance, nrow = 1)
raw_estimands <- compute_estimands(raw_cell_means)

# A. The authors' model: estimands on the scale of distance ----

# The model of the paper for distance, formula from the supplementary script (stage 2, block J):
# 132 cell means, random intercepts for arena, site and newt within site, normal errors on
# log10(distance + 1).
fit_authors <- record_warnings(
  glmmTMB(
    y ~ ColorT * FishT * Trial + (1 | Arena) + (1 | SiteID / NewtID),
    family = gaussian(),
    data = tracked_sequences
  ),
  "A"
)

# All parameters and their covariance: 132 coefficients, the log of the residual SD, and the
# logs of the three random-intercept SDs.
parameters_estimate <- fit_authors$fit$par
parameters_covariance <- vcov(fit_authors, full = TRUE)
parameter_labels <- rownames(parameters_covariance)
is_coefficient <- names(parameters_estimate) == "beta"
is_log_residual_sd <- names(parameters_estimate) == "betadisp"
is_log_random_sd <- names(parameters_estimate) == "theta"

# The parameterisation relied on below, checked against the fitted model's own accessors.
random_sd_reported <- sapply(
  VarCorr(fit_authors)$cond,
  function(variance_matrix) attr(variance_matrix, "stddev")
)
names(random_sd_reported) <- names(VarCorr(fit_authors)$cond)
stopifnot(
  length(parameters_estimate) == nrow(parameters_covariance),
  sum(is_coefficient) == 132,
  sum(is_log_residual_sd) == 1,
  sum(is_log_random_sd) == 3,
  all(grepl("^theta", parameter_labels[is_log_random_sd])),
  max(abs(exp(parameters_estimate[is_log_residual_sd]) - sigma(fit_authors))) < 1e-8,
  max(abs(exp(parameters_estimate[is_log_random_sd]) - random_sd_reported)) < 1e-8
)

# Is this the refit of stage 2? The four SDs against reproduction_M_variance_r2.csv.
stage2_variance <- read_csv(
  file.path(tables_dir, "reproduction_M_variance_r2.csv"),
  show_col_types = FALSE
) %>%
  filter(response == "Total distance", grepl("as supplied", copy))
sd_stage2 <- c(
  arena = stage2_variance$sd_arena,
  site = stage2_variance$sd_site,
  newt = stage2_variance$sd_newt,
  residual = stage2_variance$sd_residual
)
sd_here <- c(
  arena = unname(random_sd_reported["Arena"]),
  site = unname(random_sd_reported["SiteID"]),
  newt = unname(random_sd_reported["NewtID:SiteID"]),
  residual = sigma(fit_authors)
)
largest_sd_difference <- max(abs(sd_here - sd_stage2))
same_fit_verdict <- ifelse(largest_sd_difference < 1e-4, "same fit", "differs")
same_fit_detail <- sprintf(
  paste0(
    "SD arena %.4f, site %.3f, newt %.3f, residual %.3f (log10 units); largest absolute ",
    "difference from stage 2 %.1e; optimiser converged: %s; Hessian positive definite: %s"
  ),
  sd_here["arena"],
  sd_here["site"],
  sd_here["newt"],
  sd_here["residual"],
  largest_sd_difference,
  fit_authors$fit$convergence == 0,
  fit_authors$sdr$pdHess
)
add_check(
  "A",
  "The authors' distance model refitted here against the refit of stage 2",
  same_fit_verdict,
  same_fit_detail
)

# Draws of the parameters. A random-intercept SD at the boundary is held at its estimate.
at_boundary <- is_log_random_sd & exp(parameters_estimate) < boundary_sd
is_drawn <- !at_boundary
set.seed(draws_seed)
drawn_values <- MASS::mvrnorm(
  number_of_draws,
  mu = parameters_estimate[is_drawn],
  Sigma = parameters_covariance[is_drawn, is_drawn]
)
parameter_draws <- matrix(
  parameters_estimate,
  nrow = number_of_draws,
  ncol = length(parameters_estimate),
  byrow = TRUE
)
parameter_draws[, is_drawn] <- drawn_values

# The estimate in the first row, the draws below it.
parameter_sets <- rbind(parameters_estimate, parameter_draws)

boundary_names <- parameter_labels[at_boundary]
boundary_verdict <- sprintf("%d held at its estimate", sum(at_boundary))
boundary_detail <- sprintf(
  paste0(
    "%s: SD below %.0e, standard error of its log SD %.0f; %d of %d parameters drawn, ",
    "%d draws, seed %d"
  ),
  paste(boundary_names, collapse = ", "),
  boundary_sd,
  max(sqrt(diag(parameters_covariance)[at_boundary]), 0),
  sum(is_drawn),
  length(parameters_estimate),
  number_of_draws,
  draws_seed
)
add_check(
  "A",
  "Variance parameters at the boundary, not drawn",
  boundary_verdict,
  boundary_detail
)

# Cell means on the cm scale (plan 3b.2): m = 10^mu * exp((ln 10)^2 v^2 / 2) - 1, with mu the
# cell mean of log10(d + 1) and v^2 the sum of the four variances.
grid_design <- model.matrix(~ ColorT * FishT * Trial, data = authors_grid)
stopifnot(identical(colnames(grid_design), names(fixef(fit_authors)$cond)))
log_scale_means <- parameter_sets[, is_coefficient] %*% t(grid_design)
residual_variance <- exp(2 * parameter_sets[, is_log_residual_sd])
random_variance <- rowSums(exp(2 * parameter_sets[, is_log_random_sd]))
total_variance <- residual_variance + random_variance
back_transform_factor <- exp(0.5 * log(10)^2 * total_variance)
cell_means_authors <- 10^log_scale_means * back_transform_factor - 1

# E1, E2, E3a, with the same quantities from the raw cell means beside them.
estimands_authors <- compute_estimands(cell_means_authors)
stopifnot(identical(estimands_authors$labels, raw_estimands$labels))
estimand_table <- estimands_authors$labels %>%
  mutate(step = "A", .before = 1) %>%
  bind_cols(summarise_columns(estimands_authors$values)) %>%
  mutate(raw = raw_estimands$values[1, ])
write_table(estimand_table, "stage3_A_estimands.csv")

# E3b: the ratio by hour and the hour at which it is lowest, by colour.
hourly_authors <- lapply(colour_names, hourly_estimands, cell_means = cell_means_authors)
hourly_raw <- lapply(colour_names, cue_ratio_by_hour, cell_means = raw_cell_means)
names(hourly_authors) <- colour_names
ratio_rows <- lapply(hourly_authors, function(hourly) hourly$ratio)
deepest_rows <- lapply(hourly_authors, function(hourly) hourly$deepest)
ratio_by_hour <- bind_rows(ratio_rows) %>%
  mutate(step = "A", .before = 1) %>%
  mutate(raw = unlist(lapply(hourly_raw, as.vector)))
raw_deepest_hour <- sapply(hourly_raw, which.min) - 1

# Pr(t* in dark water earlier than in clear water), over the draws; ties count as not earlier.
deepest_dark <- hourly_authors[["dark"]]$deepest_hour[-1]
deepest_clear <- hourly_authors[["clear"]]$deepest_hour[-1]
share_dark_earlier <- mean(deepest_dark < deepest_clear)
deepest_hour_table <- bind_rows(deepest_rows) %>%
  mutate(step = "A", .before = 1) %>%
  mutate(
    raw = raw_deepest_hour,
    share_draws_dark_earlier_than_clear = ifelse(colour == "dark", share_dark_earlier, NA)
  )
write_table(ratio_by_hour, "stage3_A_cue_ratio_by_hour.csv")
write_table(deepest_hour_table, "stage3_A_deepest_hour.csv")

# The check of S1: the evening ratios of A against the raw ratios of means, by colour.
evening_ratios <- estimand_table %>%
  filter(symbol == "R", window == "evening")
same_direction <- sign(log(evening_ratios$estimate)) == sign(log(evening_ratios$raw))
direction_verdict <- ifelse(
  all(same_direction),
  "same direction in the three colours",
  "see detail"
)
evening_listed <- sprintf(
  "%s: A %.2f (%.2f to %.2f), raw %.2f",
  evening_ratios$colour,
  evening_ratios$estimate,
  evening_ratios$lower,
  evening_ratios$upper,
  evening_ratios$raw
)
add_check(
  "A",
  "E1, evening window: R_c from the authors' model against the raw ratio of mean distances",
  direction_verdict,
  paste(evening_listed, collapse = " | ")
)

# How far the model's absolute means are from the raw ones: the back-transformation factor.
evening_means <- estimand_table %>%
  filter(grepl("^mean distance", symbol), window == "evening")
factor_detail <- sprintf(
  paste0(
    "exp((ln 10)^2 v^2 / 2) = %.2f at the estimate (v^2 = %.3f); evening means, model over ",
    "raw: from %.2f to %.2f across the six cells"
  ),
  back_transform_factor[1],
  total_variance[1],
  min(evening_means$estimate / evening_means$raw),
  max(evening_means$estimate / evening_means$raw)
)
add_check(
  "A",
  "Absolute means of A on the cm scale against the raw means",
  "descriptive",
  factor_detail
)

# Draws in which an estimand is not a finite number (a cell mean at or below 0).
not_finite_total <- sum(estimand_table$draws_not_finite) + sum(ratio_by_hour$draws_not_finite)
not_finite_verdict <- ifelse(not_finite_total == 0, "none", sprintf("%d", not_finite_total))
not_finite_detail <- sprintf(
  "smallest cell mean over all draws %.2f cm",
  min(cell_means_authors)
)
add_check(
  "A",
  "Draws with an estimand that is not finite",
  not_finite_verdict,
  not_finite_detail
)

# Data and designs for steps B and C ----

# Days from capture to the test, one value per newt, from the authors' file (sensitivity c).
dataset <- read_excel(dataset_path, sheet = 1, na = "NA")
names(dataset) <- trimws(names(dataset))
capture_days <- dataset %>%
  transmute(
    newt = trimws(NewtID),
    days_since_capture = as.numeric(as.Date(Date_Test) - as.Date(Capture_date))
  ) %>%
  distinct()
stopifnot(
  nrow(capture_days) == 53,
  !anyNA(capture_days$days_since_capture)
)
mean_days_since_capture <- mean(capture_days$days_since_capture)

# One row per sequence (1,166), with the variables the models use.
folds <- read_csv(file.path(derived_dir, "folds.csv"), show_col_types = FALSE)
model_rows <- sequences %>%
  left_join(select(folds, newt, fold), by = "newt") %>%
  left_join(capture_days, by = "newt") %>%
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
    cell = cell_grid$cell[cell_slot_index(colour, fish, slot)],
    distance,
    is_tracked = !is.na(distance),
    is_zero = distance == 0,
    fold,
    days_centred = days_since_capture - mean_days_since_capture
  )
stopifnot(
  nrow(model_rows) == 1166,
  !anyNA(model_rows$fold),
  !anyNA(model_rows$cell)
)

# The bases: the planned one (knots at lights off and lights on), and the two of sensitivity
# (b): knots at t = 4, 8, 13, 17, and a natural cubic spline with the planned knots.
planned_basis <- linear_spline_basis(c(8, 13))
four_knot_basis <- linear_spline_basis(c(4, 8, 13, 17))
cubic_basis <- cbind(1, splines::ns(0:21, knots = c(8, 13), Boundary.knots = c(0, 21)))

# The design matrices of every mean structure used below, for given rows: M0 to M3 (subsets of
# the columns of M3), the 132 cell means, and the two bases of sensitivity (b) under M3.
all_designs <- function(colour, fish, slot) {
  design_m3 <- build_design(planned_basis, colour, fish, slot)
  column_names <- colnames(design_m3)
  list(
    M0 = design_m3[, structure_columns(column_names, "M0"), drop = FALSE],
    M1 = design_m3[, structure_columns(column_names, "M1"), drop = FALSE],
    M2 = design_m3[, structure_columns(column_names, "M2"), drop = FALSE],
    M3 = design_m3,
    cells = diag(132)[cell_slot_index(colour, fish, slot), , drop = FALSE],
    knots4 = build_design(four_knot_basis, colour, fish, slot),
    cubic = build_design(cubic_basis, colour, fish, slot)
  )
}
designs_all_rows <- all_designs(model_rows$colour, model_rows$fish, model_rows$slot)
grid_designs <- all_designs(cell_grid$colour, cell_grid$fish, cell_grid$slot)

# The design built here is the one R/01_prepare_data.R wrote.
design_file <- read_csv(file.path(derived_dir, "design_M3.csv"), show_col_types = FALSE)
design_written <- as.matrix(design_file[, -(1:3)])
stopifnot(
  identical(design_file$newt, model_rows$newt),
  identical(as.integer(design_file$slot), as.integer(model_rows$slot)),
  identical(colnames(designs_all_rows$M3), colnames(design_written)),
  max(abs(designs_all_rows$M3 - design_written)) == 0,
  ncol(designs_all_rows$M0) == 12,
  ncol(designs_all_rows$M1) == 16,
  ncol(designs_all_rows$M2) == 18
)

# Keep the rows of one design that belong to the tracked sequences.
keep_tracked <- function(design) {
  design[model_rows$is_tracked, , drop = FALSE]
}

# The zero part: its fixed design for the tracked rows and for the 132 cells.
tracked_rows <- model_rows[model_rows$is_tracked, ]
zero_grid <- cell_grid %>%
  mutate(
    colour_f = factor(colour, levels = colour_names),
    cue = as.numeric(fish == "fish"),
    t10 = (slot - 1) / 10
  )

# Everything a fit or a fold needs, in one object (it is sent to the worker processes).
analysis <- list(
  rows = tracked_rows,
  designs = lapply(designs_all_rows, keep_tracked),
  grid_designs = grid_designs,
  grid = cell_grid,
  random_basis = planned_basis,
  zero_design = model.matrix(~ colour_f + cue + t10, tracked_rows),
  zero_grid_design = model.matrix(~ colour_f + cue + t10, zero_grid),
  simulation_seed = draws_seed
)
stopifnot(nrow(analysis$rows) == 1128)

# Helpers of steps B and C ----

# Fit one model on all the tracked sequences; its warnings go to the summary.
fit_full <- function(spec) {
  fitted <- fit_normal_part(spec, analysis$rows, analysis$designs[[spec$mean]])
  if (length(fitted$warnings) > 0) {
    fit_warnings <<- c(fit_warnings, paste0(spec$name, ": ", fitted$warnings))
  }
  fitted
}

# One row describing a fit of the normal part.
fit_status <- function(fitted) {
  theta <- fitted$fit$fit$par[names(fitted$fit$fit$par) == "theta"]
  is_log_sd <- fitted$roles %in% c("newt_log_sd", "other_log_sd", "ar1_log_sd")
  has_slopes <- fitted$spec$random %in% c("R2", "R3")
  tibble(
    model = fitted$spec$name,
    step = fitted$spec$step,
    mean_structure = fitted$spec$mean,
    random = fitted$spec$random,
    slopes_covariance = ifelse(has_slopes, fitted$spec$covariance, "-"),
    rows = fitted$rows_used,
    parameters = length(fitted$fit$fit$par),
    covariance_parameters = length(theta) + 1,
    converged = fitted$converged,
    pd_hessian = fitted$pd_hessian,
    sds_at_boundary = sum(is_log_sd & exp(theta) < boundary_sd),
    loglik = fitted$loglik
  )
}

# Score a list of models on the 10 folds: on worker processes, or serially with P003_CORES=1.
# The simulated series of a model on a fold have their own seed, so the result does not depend
# on the number of workers.
score_on_folds <- function(specs) {
  fold_numbers <- sort(unique(analysis$rows$fold))
  if (n_cores > 1) {
    workers <- makeCluster(min(n_cores, length(fold_numbers)))
    clusterExport(workers, "functions_path")
    clusterEvalQ(workers, library(dplyr))
    clusterEvalQ(workers, library(glmmTMB))
    clusterEvalQ(workers, source(functions_path))
    fold_results <- parLapply(
      workers,
      fold_numbers,
      score_fold,
      specs = specs,
      analysis = analysis
    )
    stopCluster(workers)
  } else {
    fold_results <- lapply(fold_numbers, score_fold, specs = specs, analysis = analysis)
  }
  score_rows <- lapply(fold_results, function(fold_result) fold_result$rows)
  warning_lists <- lapply(fold_results, function(fold_result) fold_result$warnings)
  fit_warnings <<- c(fit_warnings, unlist(warning_lists))
  bind_rows(score_rows)
}

# The scores of each model summed over the 53 left-out newts. The log score is the sum of the
# joint log densities; CRPS is per sequence; RMSE is of the predicted mean of log10(d + 1).
summarise_scores <- function(scores_by_newt) {
  scores_by_newt %>%
    group_by(model) %>%
    summarise(
      newts = n(),
      sequences = sum(sequences),
      log_score = sum(log_score),
      crps_log10 = sum(crps_log10) / sum(sequences),
      crps_cm = sum(crps_cm) / sum(sequences),
      rmse_log10 = sqrt(sum(squared_error) / sum(sequences)),
      folds_not_converged = n_distinct(fold[!converged]),
      folds_hessian_not_pd = n_distinct(fold[!pd_hessian]),
      .groups = "drop"
    )
}

# The sets of parameters of the normal part of one fit, and what they give at the 132 cells.
normal_part_of <- function(fitted) {
  drawn <- draw_parameter_sets(fitted$fit, fitted$roles, number_of_draws, draws_seed)
  normal_part <- normal_part_over_sets(
    drawn$sets,
    fitted,
    analysis$grid_designs[[fitted$spec$mean]],
    planned_basis
  )
  normal_part$status <- drawn$status
  normal_part
}

# Cell means of the two-part model: (1 - probability of a zero) x mean of a non-zero sequence.
# The two parts are drawn independently. If one part has no draws, only the estimate is kept.
two_part_cell_means <- function(zero_probability, positive_means) {
  sets_in_common <- min(nrow(zero_probability), nrow(positive_means))
  rows_kept <- seq_len(sets_in_common)
  (1 - zero_probability[rows_kept, , drop = FALSE]) * positive_means[rows_kept, , drop = FALSE]
}

# The rows of an estimand table that the comparisons report: E1 and E2 for the evening window,
# and E3a.
headline_rows <- function(estimand_table) {
  is_evening_ratio <- estimand_table$symbol %in% c("R", "Q") & estimand_table$window == "evening"
  is_time_course <- estimand_table$estimand == "E3a"
  estimand_table[is_evening_ratio | is_time_course, ]
}

# R. Random structures under M3 (plan section 4) ----

# R0 to R3 for step B and for the positive part of step C. R2 and R3 are fitted with an
# unstructured covariance of the random slopes; if that fit does not converge or its Hessian is
# not positive definite, it is refitted once with a diagonal covariance.
random_names <- c("R0", "R1", "R2", "R3")
structure_fits <- list()
unstructured_attempts <- list()
spec_number <- 0
for (step_name in c("B", "C")) {
  response_name <- ifelse(step_name == "B", "log10", "ln")
  for (random_name in random_names) {
    spec_number <- spec_number + 1
    model_name <- paste(step_name, "M3", random_name, sep = "_")
    spec <- model_spec(model_name, step_name, response_name, "M3", random_name, spec_number)
    fitted <- fit_full(spec)
    has_slopes <- random_name %in% c("R2", "R3")
    usable <- fitted$converged && fitted$pd_hessian
    if (has_slopes && !usable) {
      unstructured_attempts[[model_name]] <- fit_status(fitted)
      spec$covariance <- "diag"
      fitted <- fit_full(spec)
    }
    structure_fits[[model_name]] <- fitted
  }
}
structure_specs <- lapply(structure_fits, function(fitted) fitted$spec)
structure_status <- bind_rows(lapply(structure_fits, fit_status))

# The 10-fold scores of the eight models.
structure_scores <- score_on_folds(structure_specs)
structure_score_summary <- summarise_scores(structure_scores)

# The log score of each structure minus that of R1, paired over newts.
difference_from_r1 <- function(model_name) {
  r1_name <- sub("R[0-3]$", "R1", model_name)
  paired_difference(structure_scores, model_name, r1_name, "log_score") %>%
    transmute(
      model = model_name,
      log_score_minus_r1 = difference,
      se_of_difference = se
    )
}
structure_differences <- bind_rows(lapply(names(structure_fits), difference_from_r1))

# The rule: R1 goes on unless R2 or R3 converges with a positive-definite Hessian and has a log
# score above R1's by at least twice the standard error of the difference, in B and in C alike.
random_structures <- structure_status %>%
  left_join(structure_score_summary, by = "model") %>%
  left_join(structure_differences, by = "model") %>%
  mutate(
    AIC = 2 * parameters - 2 * loglik,
    BIC_rows = log(rows) * parameters - 2 * loglik,
    meets_rule = random %in% c("R2", "R3") &
      converged &
      pd_hessian &
      log_score_minus_r1 >= 2 * se_of_difference
  )
rule_by_structure <- random_structures %>%
  filter(random %in% c("R2", "R3")) %>%
  group_by(random) %>%
  summarise(
    meets_in_both = all(meets_rule),
    summed_difference = sum(log_score_minus_r1),
    .groups = "drop"
  ) %>%
  filter(meets_in_both) %>%
  arrange(desc(summed_difference))
if (nrow(rule_by_structure) == 0) {
  chosen_random <- "R1"
} else {
  chosen_random <- rule_by_structure$random[1]
}
random_structures <- random_structures %>%
  mutate(goes_on = random == chosen_random)
write_table(random_structures, "stage3_random_structures.csv")

# The models that go on: M3 with the chosen random structure, B and C.
fit_b <- structure_fits[[paste0("B_M3_", chosen_random)]]
fit_c <- structure_fits[[paste0("C_M3_", chosen_random)]]

# Checks of block R.
slope_rows <- random_structures %>%
  filter(random %in% c("R2", "R3"))
slopes_listed <- sprintf(
  "%s: %s covariance, converged %s, Hessian positive definite %s, %d SD at the boundary",
  slope_rows$model,
  slope_rows$slopes_covariance,
  slope_rows$converged,
  slope_rows$pd_hessian,
  slope_rows$sds_at_boundary
)
slopes_verdict <- sprintf(
  "%d of 4 refitted with a diagonal covariance",
  length(unstructured_attempts)
)
add_check(
  "R",
  "Random slopes (R2, R3): the unstructured fit, and the diagonal refit where it failed",
  slopes_verdict,
  paste(slopes_listed, collapse = " | ")
)

structures_listed <- sprintf(
  "%s: log score %.1f, minus R1 %.1f (SE %.1f), CRPS %.4f, AIC %.1f",
  random_structures$model,
  random_structures$log_score,
  random_structures$log_score_minus_r1,
  random_structures$se_of_difference,
  random_structures$crps_log10,
  random_structures$AIC
)
add_check(
  "R",
  "The rule of plan section 4: which random structure goes on",
  paste(chosen_random, "goes on"),
  paste(structures_listed, collapse = " | ")
)

r0_rows <- random_structures %>%
  filter(random == "R0")
r1_beats_r0 <- all(-r0_rows$log_score_minus_r1 >= 2 * r0_rows$se_of_difference)
r0_verdict <- ifelse(
  r1_beats_r0,
  "R1 above R0 by at least 2 SE in B and in C",
  "R1 not above R0 by 2 SE in both: for Alberto to decide"
)
r0_listed <- sprintf(
  "%s: R1 minus R0 %.1f (SE %.1f)",
  r0_rows$step,
  -r0_rows$log_score_minus_r1,
  r0_rows$se_of_difference
)
add_check(
  "R",
  "The AR(1) term against a plain random intercept (R1 against R0), 10-fold log score",
  r0_verdict,
  paste(r0_listed, collapse = " | ")
)

# M. Mean structures M0 to M3, the 132 cell means, and the authors' model ----

# M0, M1, M2 and the cell means with the random structure that goes on; M3 is fitted already.
mean_fits <- list()
for (step_name in c("B", "C")) {
  response_name <- ifelse(step_name == "B", "log10", "ln")
  chosen_fit <- structure_fits[[paste(step_name, "M3", chosen_random, sep = "_")]]
  for (mean_name in c("M0", "M1", "M2", "cells")) {
    spec_number <- spec_number + 1
    model_name <- paste(step_name, mean_name, chosen_random, sep = "_")
    spec <- model_spec(
      model_name,
      step_name,
      response_name,
      mean_name,
      chosen_random,
      spec_number,
      covariance = chosen_fit$spec$covariance
    )
    mean_fits[[model_name]] <- fit_full(spec)
  }
  mean_fits[[chosen_fit$spec$name]] <- chosen_fit
}

# The authors' model written with the 132 cell means as columns: the same model as in block A,
# in the form the scoring functions read.
spec_number <- spec_number + 1
spec_authors <- model_spec("A", "A", "log10", "cells", "authors", spec_number)
fit_authors_cells <- fit_full(spec_authors)
same_likelihood <- abs(fit_authors_cells$loglik + fit_authors$fit$objective)
authors_cells_verdict <- ifelse(same_likelihood < 1e-4, "same likelihood", "differs")
authors_cells_detail <- sprintf(
  "log-likelihood %.4f; absolute difference from the fit of block A %.1e",
  fit_authors_cells$loglik,
  same_likelihood
)
add_check(
  "M",
  "The authors' model refitted with the cell means as columns, against block A",
  authors_cells_verdict,
  authors_cells_detail
)

# The zero part of step C on all the tracked sequences.
zero_full <- fit_zero_part(analysis$rows, "additive")
if (length(zero_full$warnings) > 0) {
  fit_warnings <- c(fit_warnings, paste0("C zero part: ", zero_full$warnings))
}

# The 10-fold scores of the models not yet scored.
is_new_model <- !(names(mean_fits) %in% names(structure_fits))
new_specs <- lapply(mean_fits[is_new_model], function(fitted) fitted$spec)
new_specs[["A"]] <- spec_authors
mean_scores <- score_on_folds(new_specs)
scores_by_newt <- bind_rows(structure_scores, mean_scores)
score_summary <- summarise_scores(scores_by_newt)
write_table(scores_by_newt, "stage3_scores_by_newt.csv")

# Likelihood, parameters and information criteria. For step C the likelihood is that of the
# distance with its point mass at 0: zero part + positive part - sum of ln d (the change of
# variable from ln d to d), and the parameters of the two parts are added.
positive_distances <- analysis$rows$distance[analysis$rows$distance > 0]
log_jacobian <- -sum(log(positive_distances))
zero_parameters <- length(zero_full$fit$fit$par)
criteria_row <- function(fitted) {
  status <- fit_status(fitted)
  if (fitted$spec$step == "C") {
    parameters <- status$parameters + zero_parameters
    loglik <- status$loglik + zero_full$loglik + log_jacobian
    likelihood_of <- "distance, point mass at 0"
    converged <- status$converged && zero_full$converged
    pd_hessian <- status$pd_hessian && zero_full$pd_hessian
  } else {
    parameters <- status$parameters
    loglik <- status$loglik
    likelihood_of <- "log10(distance + 1)"
    converged <- status$converged
    pd_hessian <- status$pd_hessian
  }
  tibble(
    model = status$model,
    step = status$step,
    mean_structure = status$mean_structure,
    random = status$random,
    likelihood_of = likelihood_of,
    rows = nrow(analysis$rows),
    parameters = parameters,
    loglik = loglik,
    AIC = 2 * parameters - 2 * loglik,
    BIC_53_newts = log(53) * parameters - 2 * loglik,
    BIC_rows = log(nrow(analysis$rows)) * parameters - 2 * loglik,
    converged = converged,
    pd_hessian = pd_hessian,
    sds_at_boundary = status$sds_at_boundary
  )
}
criteria_rows <- lapply(mean_fits, criteria_row)
criteria_rows[["A"]] <- criteria_row(fit_authors_cells)
mean_structures <- bind_rows(criteria_rows) %>%
  left_join(score_summary, by = "model") %>%
  arrange(step, match(mean_structure, c("M0", "M1", "M2", "M3", "cells")))
write_table(mean_structures, "stage3_mean_structures.csv")

# Differences between models, paired over newts (E6 and the other comparisons of the plan).
# The log score is compared within a response scale only; CRPS across all steps.
model_of <- function(step_name, mean_name) {
  paste(step_name, mean_name, chosen_random, sep = "_")
}
comparisons <- bind_rows(
  tibble(
    comparison = c("M1 - M0", "M2 - M1", "M3 - M2", "M3 - M1", "M3 - cell means"),
    first = model_of("B", c("M1", "M2", "M3", "M3", "M3")),
    second = model_of("B", c("M0", "M1", "M2", "M1", "cells")),
    log_score_comparable = TRUE
  ),
  tibble(
    comparison = c("M1 - M0", "M2 - M1", "M3 - M2", "M3 - M1", "M3 - cell means"),
    first = model_of("C", c("M1", "M2", "M3", "M3", "M3")),
    second = model_of("C", c("M0", "M1", "M2", "M1", "cells")),
    log_score_comparable = TRUE
  ),
  tibble(
    comparison = c("B (M3) - A", "C (M3) - B (M3)", "C (M3) - A"),
    first = c(model_of("B", "M3"), model_of("C", "M3"), model_of("C", "M3")),
    second = c("A", model_of("B", "M3"), "A"),
    log_score_comparable = c(TRUE, FALSE, FALSE)
  )
)

# One comparison in the three scores.
compare_models <- function(comparison_number) {
  comparison <- comparisons[comparison_number, ]
  score_columns <- c("log_score", "crps_log10", "crps_cm")
  if (!comparison$log_score_comparable) {
    score_columns <- c("crps_log10", "crps_cm")
  }
  difference_rows <- lapply(
    score_columns,
    paired_difference,
    scores_by_newt = scores_by_newt,
    first_model = comparison$first,
    second_model = comparison$second
  )
  bind_rows(difference_rows) %>%
    mutate(comparison = comparison$comparison, .before = 1)
}
score_differences <- bind_rows(lapply(seq_len(nrow(comparisons)), compare_models)) %>%
  mutate(
    difference_over_se = difference / se,
    higher_is_better = score == "log_score",
    note = ifelse(
      score == "log_score",
      "sum over the 53 newts",
      "sum over the 1,128 sequences"
    )
  )
write_table(score_differences, "stage3_score_differences.csv")

# Check of S2: every planned fit converges with a positive-definite Hessian.
planned_fits <- mean_structures %>%
  filter(step %in% c("B", "C"))
not_converged <- planned_fits$model[!(planned_fits$converged & planned_fits$pd_hessian)]
zero_usable <- zero_full$converged && zero_full$pd_hessian
if (length(not_converged) == 0 && zero_usable) {
  convergence_verdict <- "all converge, Hessian positive definite"
} else {
  convergence_verdict <- "see detail"
}
convergence_detail <- sprintf(
  paste0(
    "%d fits of B and C (M0-M3 and cell means, %s) and the zero part; not converged or ",
    "Hessian not positive definite: %s; SDs at the boundary: %d; fold fits not converged: %d ",
    "of %d; largest error in the reading of the covariance parameters: %.1e"
  ),
  nrow(planned_fits),
  chosen_random,
  ifelse(length(not_converged) == 0, "none", paste(not_converged, collapse = ", ")),
  sum(planned_fits$sds_at_boundary),
  sum(planned_fits$folds_not_converged),
  10 * nrow(planned_fits),
  max(sapply(mean_fits, check_parts_against_fit))
)
add_check(
  "M",
  "Convergence of the fits of B and C on all the sequences",
  convergence_verdict,
  convergence_detail
)

# The scoring functions against glmmTMB: the log-likelihood of a fit of the normal part,
# recomputed as the sum over newts of the joint density of each series (the density that scores
# a left-out newt).
recomputed_loglik <- function(fitted) {
  if (fitted$spec$response == "ln") {
    is_used <- analysis$rows$distance > 0
    response <- log(analysis$rows$distance[is_used])
  } else {
    is_used <- rep(TRUE, nrow(analysis$rows))
    response <- log10(analysis$rows$distance + 1)
  }
  rows_used <- analysis$rows[is_used, ]
  design_used <- analysis$designs[[fitted$spec$mean]][is_used, , drop = FALSE]
  fitted_values <- as.vector(design_used %*% fitted$coefficients)
  total <- 0
  for (newt_name in unique(rows_used$newt)) {
    is_newt <- rows_used$newt == newt_name
    total <- total + multivariate_normal_log_density(
      response[is_newt],
      fitted_values[is_newt],
      series_covariance(fitted$parts, rows_used$slot[is_newt], planned_basis)
    )
  }
  total
}

# The same for the zero part: quadrature here, the Laplace approximation in glmmTMB.
zero_linear_predictor <- as.vector(analysis$zero_design %*% zero_full$coefficients)
zero_recomputed <- 0
for (newt_name in unique(analysis$rows$newt)) {
  is_newt <- analysis$rows$newt == newt_name
  zero_recomputed <- zero_recomputed + zero_part_log_score(
    analysis$rows$is_zero[is_newt],
    zero_linear_predictor[is_newt],
    zero_full$newt_sd
  )
}
loglik_error_b <- abs(recomputed_loglik(fit_b) - fit_b$loglik)
loglik_error_c <- abs(recomputed_loglik(fit_c) - fit_c$loglik)
loglik_error_zero <- abs(zero_recomputed - zero_full$loglik)
recomputed_verdict <- ifelse(
  max(loglik_error_b, loglik_error_c) < 1e-4,
  "normal parts agree",
  "see detail"
)
recomputed_detail <- sprintf(
  paste0(
    "absolute difference: B %.1e, C positive part %.1e; C zero part %.3f (%d-node ",
    "quadrature here, Laplace approximation in glmmTMB: %.3f against %.3f)"
  ),
  loglik_error_b,
  loglik_error_c,
  loglik_error_zero,
  quadrature_nodes,
  zero_recomputed,
  zero_full$loglik
)
add_check(
  "M",
  "Log-likelihood of B and C (M3) recomputed with the functions that score left-out newts",
  recomputed_verdict,
  recomputed_detail
)

# Check of S2: M3 against the 132 cell means, and E6.
describe_differences <- function(step_name) {
  step_rows <- score_differences %>%
    filter(
      grepl(paste0("^", step_name, "_"), first),
      grepl(paste0("^", step_name, "_"), second),
      score == "log_score"
    )
  criteria <- mean_structures %>%
    filter(step == step_name)
  aic_m3 <- criteria$AIC[criteria$mean_structure == "M3"]
  aic_cells <- criteria$AIC[criteria$mean_structure == "cells"]
  differences_listed <- sprintf(
    "%s %.1f (SE %.1f)",
    step_rows$comparison,
    step_rows$difference,
    step_rows$se
  )
  sprintf(
    "%s, log score: %s; AIC of M3 minus cell means %.1f",
    step_name,
    paste(differences_listed, collapse = ", "),
    aic_m3 - aic_cells
  )
}
add_check(
  "M",
  "E6 and the adequacy of the spline: 10-fold log score between mean structures",
  "descriptive",
  paste(describe_differences("B"), describe_differences("C"), sep = " | ")
)

across_steps <- mean_structures %>%
  filter(model %in% c("A", model_of("B", "M3"), model_of("C", "M3")))
across_listed <- sprintf(
  "%s: CRPS %.4f (log10 scale), %.1f (cm), RMSE %.3f, log score %.1f",
  across_steps$model,
  across_steps$crps_log10,
  across_steps$crps_cm,
  across_steps$rmse_log10,
  across_steps$log_score
)
add_check(
  "M",
  "A, B and C under M3: scores for left-out newts (log score comparable between A and B only)",
  "descriptive",
  paste(across_listed, collapse = " | ")
)

# E. Estimands of B and C (M3) ----

# Step B.
normal_b <- normal_part_of(fit_b)
cell_means_b <- cell_means_log10(normal_b)
tables_b <- estimand_tables(cell_means_b, "B", raw_cell_means)
write_table(tables_b$estimands, "stage3_B_estimands.csv")
write_table(tables_b$ratio_by_hour, "stage3_B_cue_ratio_by_hour.csv")
write_table(tables_b$deepest_hour, "stage3_B_deepest_hour.csv")

# Step C: the zero part and the positive part are drawn independently.
zero_drawn <- draw_parameter_sets(zero_full$fit, zero_full$roles, number_of_draws, draws_seed + 1)
zero_probability <- zero_probability_over_sets(
  zero_drawn$sets,
  zero_full,
  analysis$zero_grid_design
)
normal_c <- normal_part_of(fit_c)
positive_means_c <- positive_means_ln(normal_c)
cell_means_c <- two_part_cell_means(zero_probability, positive_means_c)
tables_c <- estimand_tables(cell_means_c, "C", raw_cell_means)
write_table(tables_c$estimands, "stage3_C_estimands.csv")
write_table(tables_c$ratio_by_hour, "stage3_C_cue_ratio_by_hour.csv")
write_table(tables_c$deepest_hour, "stage3_C_deepest_hour.csv")

draws_detail <- sprintf(
  "B: %s; C positive part: %s; C zero part: %s; seeds %d and %d",
  normal_b$status,
  normal_c$status,
  zero_drawn$status,
  draws_seed,
  draws_seed + 1
)
add_check("E", "Draws of the parameters of B and C", "descriptive", draws_detail)

# The evening ratios of the three steps side by side.
evening_of <- function(estimand_table) {
  estimand_table %>%
    filter(symbol == "R", window == "evening")
}
evening_steps <- bind_rows(
  evening_of(estimand_table),
  evening_of(tables_b$estimands),
  evening_of(tables_c$estimands)
)
evening_steps_listed <- sprintf(
  "%s %s: %.2f (%.2f to %.2f)",
  evening_steps$step,
  evening_steps$colour,
  evening_steps$estimate,
  evening_steps$lower,
  evening_steps$upper
)
evening_raw <- evening_of(estimand_table)
evening_raw_listed <- sprintf("%s %.2f", evening_raw$colour, evening_raw$raw)
evening_steps_detail <- sprintf(
  "%s | raw: %s",
  paste(evening_steps_listed, collapse = " | "),
  paste(evening_raw_listed, collapse = ", ")
)
add_check(
  "E",
  "E1, evening window: R_c in steps A, B and C",
  "descriptive",
  evening_steps_detail
)

# E4 (step C): what the reduction is made of. The cue effect on the probability of a zero
# (difference) and on the mean distance of a sequence that is not a zero (ratio).
sets_in_common <- seq_len(nrow(cell_means_c))
zero_probability_common <- zero_probability[sets_in_common, , drop = FALSE]
positive_means_common <- positive_means_c[sets_in_common, , drop = FALSE]
e4_entries <- list()
for (colour_name in colour_names) {
  for (window_name in reported_windows) {
    slots <- window_slots[[window_name]]
    zero_cue <- window_mean(zero_probability_common, colour_name, "fish", slots)
    zero_no_cue <- window_mean(zero_probability_common, colour_name, "no fish", slots)
    positive_cue <- window_mean(positive_means_common, colour_name, "fish", slots)
    positive_no_cue <- window_mean(positive_means_common, colour_name, "no fish", slots)
    e4_entries[[length(e4_entries) + 1]] <- estimand_entry(
      zero_cue,
      "E4",
      "probability of a zero, with cue",
      colour_name,
      window_name
    )
    e4_entries[[length(e4_entries) + 1]] <- estimand_entry(
      zero_no_cue,
      "E4",
      "probability of a zero, without cue",
      colour_name,
      window_name
    )
    e4_entries[[length(e4_entries) + 1]] <- estimand_entry(
      zero_cue - zero_no_cue,
      "E4",
      "difference in the probability of a zero",
      colour_name,
      window_name
    )
    e4_entries[[length(e4_entries) + 1]] <- estimand_entry(
      positive_cue / positive_no_cue,
      "E4",
      "ratio of mean distance when not a zero",
      colour_name,
      window_name
    )
  }
}
e4_values <- do.call(cbind, lapply(e4_entries, function(entry) entry$values))
e4_labels <- bind_rows(lapply(e4_entries, function(entry) entry$labels))
e4_table <- e4_labels %>%
  mutate(step = "C", .before = 1) %>%
  bind_cols(summarise_columns(e4_values))
write_table(e4_table, "stage3_C_E4.csv")

# E5: dependence within a newt. SD between newts, SD and correlation per hour of the AR(1)
# term, residual SD, on the scale of each step; and the newt SD of the zero part (logit scale).
dependence_table <- function(dependence, step_name, scale_name) {
  tibble(
    step = step_name,
    scale = scale_name,
    parameter = colnames(dependence)
  ) %>%
    bind_cols(summarise_columns(dependence))
}
zero_theta_column <- length(zero_full$coefficients) + 1
zero_newt_sd <- matrix(exp(zero_drawn$sets[, zero_theta_column]), ncol = 1)
colnames(zero_newt_sd) <- "newt_sd"
e5_table <- bind_rows(
  dependence_table(normal_b$dependence, "B", "log10(distance + 1)"),
  dependence_table(normal_c$dependence, "C, positive part", "ln(distance)"),
  dependence_table(zero_newt_sd, "C, zero part", "logit")
)
write_table(e5_table, "stage3_E5_dependence.csv")

# Coefficients with Wald intervals: B, the positive part of C, the zero part of C.
coefficient_table <- function(fit, step_name) {
  estimates <- fixef(fit)$cond
  standard_errors <- sqrt(diag(vcov(fit)$cond))
  tibble(
    step = step_name,
    coefficient = sub("^X", "", names(estimates)),
    estimate = unname(estimates),
    se = unname(standard_errors),
    lower = estimate - qnorm(0.975) * se,
    upper = estimate + qnorm(0.975) * se
  )
}
coefficients_all <- bind_rows(
  coefficient_table(fit_b$fit, "B"),
  coefficient_table(fit_c$fit, "C, positive part"),
  coefficient_table(zero_full$fit, "C, zero part")
)
write_table(coefficients_all, "stage3_coefficients.csv")

# E1, E2 (evening) and E3a under the four random structures, whatever the rule gives.
estimands_of_structure <- function(fitted) {
  normal_part <- normal_part_of(fitted)
  if (fitted$spec$step == "B") {
    cell_means <- cell_means_log10(normal_part)
  } else {
    cell_means <- two_part_cell_means(zero_probability, positive_means_ln(normal_part))
  }
  step_tables <- estimand_tables(cell_means, fitted$spec$step, raw_cell_means)
  headline_rows(step_tables$estimands) %>%
    mutate(
      model = fitted$spec$name,
      random = fitted$spec$random,
      draws = normal_part$status,
      .after = step
    )
}
estimands_by_structure <- bind_rows(lapply(structure_fits, estimands_of_structure))
write_table(estimands_by_structure, "stage3_estimands_by_random_structure.csv")

# Check of S2: what C fits against what is observed, by cell and window. The observed share of
# zeros and the observed mean are averaged over the slots of the window, as the estimands are.
raw_zero_by_cell <- analysis$rows %>%
  group_by(colour, fish, slot) %>%
  summarise(share_zero = mean(is_zero), .groups = "drop")
raw_zero_ordered <- cell_grid %>%
  left_join(raw_zero_by_cell, by = c("colour", "fish", "slot"))
raw_zero_shares <- matrix(raw_zero_ordered$share_zero, nrow = 1)
fitted_rows <- list()
for (colour_name in colour_names) {
  for (fish_name in c("no fish", "fish")) {
    for (window_name in reported_windows) {
      slots <- window_slots[[window_name]]
      fitted_rows[[length(fitted_rows) + 1]] <- tibble(
        colour = colour_name,
        fish = fish_name,
        window = window_name,
        observed_share_zero = window_mean(raw_zero_shares, colour_name, fish_name, slots),
        fitted_share_zero_C = window_mean(zero_probability, colour_name, fish_name, slots)[1],
        observed_mean_cm = window_mean(raw_cell_means, colour_name, fish_name, slots),
        fitted_mean_cm_A = window_mean(cell_means_authors, colour_name, fish_name, slots)[1],
        fitted_mean_cm_B = window_mean(cell_means_b, colour_name, fish_name, slots)[1],
        fitted_mean_cm_C = window_mean(cell_means_c, colour_name, fish_name, slots)[1]
      )
    }
  }
}
fitted_against_observed <- bind_rows(fitted_rows) %>%
  mutate(
    C_over_observed = fitted_mean_cm_C / observed_mean_cm,
    B_over_observed = fitted_mean_cm_B / observed_mean_cm
  )
write_table(fitted_against_observed, "stage3_fitted_against_observed.csv")

whole_run <- fitted_against_observed %>%
  filter(window == "whole run")
fitted_detail <- sprintf(
  paste0(
    "whole run, six cells: share of zeros observed %.3f to %.3f, fitted %.3f to %.3f, largest ",
    "absolute difference %.3f; mean distance, C over observed %.2f to %.2f, B over observed ",
    "%.2f to %.2f; over the 24 cells by window, C over observed %.2f to %.2f"
  ),
  min(whole_run$observed_share_zero),
  max(whole_run$observed_share_zero),
  min(whole_run$fitted_share_zero_C),
  max(whole_run$fitted_share_zero_C),
  max(abs(whole_run$fitted_share_zero_C - whole_run$observed_share_zero)),
  min(whole_run$C_over_observed),
  max(whole_run$C_over_observed),
  min(whole_run$B_over_observed),
  max(whole_run$B_over_observed),
  min(fitted_against_observed$C_over_observed),
  max(fitted_against_observed$C_over_observed)
)
add_check(
  "E",
  "Step C: fitted share of zeros and fitted cell means against the observed",
  "descriptive",
  fitted_detail
)

# D. Diagnostics of B and of the positive part of C (M3) ----

# Residuals of one fit: as they are, and decorrelated by the Cholesky factor of the fitted
# covariance of each newt's series (independent standard normal if the model holds).
residuals_of <- function(fitted) {
  if (fitted$spec$response == "ln") {
    is_used <- analysis$rows$distance > 0
    response <- log(analysis$rows$distance[is_used])
  } else {
    is_used <- rep(TRUE, nrow(analysis$rows))
    response <- log10(analysis$rows$distance + 1)
  }
  rows_used <- analysis$rows[is_used, ]
  design_used <- analysis$designs[[fitted$spec$mean]][is_used, , drop = FALSE]
  fitted_values <- as.vector(design_used %*% fitted$coefficients)
  residual_values <- response - fitted_values
  decorrelated <- rep(NA_real_, length(residual_values))
  for (newt_name in unique(rows_used$newt)) {
    is_newt <- rows_used$newt == newt_name
    newt_covariance <- series_covariance(fitted$parts, rows_used$slot[is_newt], planned_basis)
    upper_factor <- chol(newt_covariance)
    decorrelated[is_newt] <- backsolve(upper_factor, residual_values[is_newt], transpose = TRUE)
  }

  # The fitted value in log10 units, for the bands of block Q.
  if (fitted$spec$response == "ln") {
    fitted_log10 <- fitted_values / log(10)
  } else {
    fitted_log10 <- fitted_values
  }
  tibble(
    step = fitted$spec$step,
    newt = rows_used$newt,
    slot = rows_used$slot,
    fitted = fitted_values,
    fitted_log10 = fitted_log10,
    residual = residual_values,
    decorrelated = decorrelated
  )
}

# Correlation between the residuals of consecutive hours of the same newt, pooled over newts.
lag1_correlation <- function(residual_rows, column) {
  next_hour <- residual_rows
  next_hour$slot <- next_hour$slot - 1
  pairs <- inner_join(residual_rows, next_hour, by = c("newt", "slot"), suffix = c("", "_next"))
  cor(pairs[[column]], pairs[[paste0(column, "_next")]])
}

# The five bands of fitted values of block Q (log10 units).
fitted_breaks <- c(-Inf, 1.5, 2, 2.5, 3, Inf)
fitted_labels <- c("below 1.5", "1.5 to 2", "2 to 2.5", "2.5 to 3", "3 and above")

residuals_b <- residuals_of(fit_b)
residuals_c <- residuals_of(fit_c)
residuals_both <- bind_rows(residuals_b, residuals_c) %>%
  mutate(fitted_band = cut(fitted_log10, fitted_breaks, labels = fitted_labels))
diagnostics_by_fitted <- residuals_both %>%
  group_by(step, fitted_band) %>%
  summarise(
    sequences = n(),
    mean_decorrelated = mean(decorrelated),
    sd_decorrelated = sd(decorrelated),
    sd_residual = sd(residual),
    .groups = "drop"
  )
diagnostics_by_hour <- residuals_both %>%
  group_by(step, slot) %>%
  summarise(
    sequences = n(),
    mean_decorrelated = mean(decorrelated),
    sd_decorrelated = sd(decorrelated),
    .groups = "drop"
  ) %>%
  mutate(t = slot - 1, hour = slot_hours[slot], .after = slot)
write_table(diagnostics_by_fitted, "stage3_diagnostics_by_fitted.csv")
write_table(diagnostics_by_hour, "stage3_diagnostics_by_hour.csv")

# One check row per step.
for (step_name in c("B", "C")) {
  step_residuals <- filter(residuals_both, step == step_name)
  step_bands <- filter(diagnostics_by_fitted, step == step_name)
  step_hours <- filter(diagnostics_by_hour, step == step_name)
  diagnostics_title <- sprintf(
    "Step %s (M3, %s): residuals decorrelated by the fitted covariance",
    step_name,
    chosen_random
  )
  diagnostics_detail <- sprintf(
    paste0(
      "lag-1 autocorrelation %.2f before and %.2f after decorrelation; SD by band of fitted ",
      "value from %.2f to %.2f (1 expected); mean by hour from %.2f to %.2f (0 expected); ",
      "share beyond 2 in absolute value %.3f (0.046 expected)"
    ),
    lag1_correlation(step_residuals, "residual"),
    lag1_correlation(step_residuals, "decorrelated"),
    min(step_bands$sd_decorrelated),
    max(step_bands$sd_decorrelated),
    min(step_hours$mean_decorrelated),
    max(step_hours$mean_decorrelated),
    mean(abs(step_residuals$decorrelated) > 2)
  )
  add_check("D", diagnostics_title, "descriptive", diagnostics_detail)
}

# Figure: decorrelated residuals against fitted values, by hour, and against normal quantiles;
# B in the first row, the positive part of C in the second.
png(
  file.path(figures_dir, "stage3_residuals.png"),
  width = 1800,
  height = 1100,
  res = 200
)
par(mfrow = c(2, 3), mar = c(4, 4, 2, 1), cex = 0.6)
for (step_name in c("B", "C")) {
  step_residuals <- filter(residuals_both, step == step_name)
  step_label <- ifelse(step_name == "B", "B, log10(d + 1)", "C, ln d of non-zero sequences")
  plot(
    step_residuals$fitted,
    step_residuals$decorrelated,
    pch = 16,
    col = rgb(0, 0, 0, 0.25),
    xlab = "fitted value",
    ylab = "decorrelated residual",
    main = step_label
  )
  abline(h = 0, col = "red")
  boxplot(
    decorrelated ~ slot,
    data = step_residuals,
    xlab = "slot",
    ylab = "decorrelated residual",
    main = "by hour of the run"
  )
  abline(h = 0, col = "red")
  qqnorm(step_residuals$decorrelated, pch = 16, col = rgb(0, 0, 0, 0.25), main = "normal Q-Q")
  qqline(step_residuals$decorrelated, col = "red")
}
invisible(dev.off())

# S. Sensitivity analyses on C under M3 (plan section 4) ----

# Each analysis changes one part of C and keeps the other, and reports E1 and E2 for the
# evening window and E3a.
sensitivity_rows <- list()
add_sensitivity <- function(analysis_name, what_changed, cell_means, converged, pd_hessian) {
  analysis_tables <- estimand_tables(cell_means, "C", raw_cell_means)
  analysis_rows <- headline_rows(analysis_tables$estimands) %>%
    mutate(
      analysis = analysis_name,
      what_changed = what_changed,
      converged = converged,
      pd_hessian = pd_hessian,
      .before = 1
    )
  sensitivity_rows[[length(sensitivity_rows) + 1]] <<- analysis_rows
}

# Fit a zero part, keep its warnings, and return the probability of a zero at the 132 cells.
zero_part_sensitivity <- function(rows, terms, label) {
  zero_fitted <- fit_zero_part(rows, terms)
  if (length(zero_fitted$warnings) > 0) {
    fit_warnings <<- c(fit_warnings, paste0(label, ": ", zero_fitted$warnings))
  }
  drawn <- draw_parameter_sets(
    zero_fitted$fit,
    zero_fitted$roles,
    number_of_draws,
    draws_seed + 1
  )
  grid_design <- model.matrix(zero_fitted$fixed_formula, zero_grid)
  list(
    probability = zero_probability_over_sets(drawn$sets, zero_fitted, grid_design),
    converged = zero_fitted$converged,
    pd_hessian = zero_fitted$pd_hessian
  )
}

# Fit a positive part and return the mean of a non-zero sequence at the 132 cells.
positive_part_sensitivity <- function(spec) {
  fitted <- fit_full(spec)
  normal_part <- normal_part_of(fitted)
  list(
    means = positive_means_ln(normal_part),
    converged = fitted$converged,
    pd_hessian = fitted$pd_hessian
  )
}

# The planned analysis, for reference.
add_sensitivity(
  "planned",
  "nothing",
  cell_means_c,
  fit_c$converged && zero_full$converged,
  fit_c$pd_hessian && zero_full$pd_hessian
)

# (a) The 38 untracked sequences as zeros: only the zero part changes.
rows_untracked_zero <- model_rows
rows_untracked_zero$is_zero <- ifelse(model_rows$is_tracked, model_rows$is_zero, TRUE)
zero_a <- zero_part_sensitivity(rows_untracked_zero, "additive", "sensitivity a")
add_sensitivity(
  "a",
  "the 38 untracked sequences counted as zeros (zero part)",
  two_part_cell_means(zero_a$probability, positive_means_c),
  zero_a$converged,
  zero_a$pd_hessian
)

# (b) Other shapes in time for the positive part: knots at t = 4, 8, 13, 17; a natural cubic
# spline with the planned knots.
chosen_covariance <- fit_c$spec$covariance
spec_number <- spec_number + 1
spec_knots <- model_spec(
  "C_knots4",
  "C",
  "ln",
  "knots4",
  chosen_random,
  spec_number,
  covariance = chosen_covariance
)
positive_knots <- positive_part_sensitivity(spec_knots)
add_sensitivity(
  "b1",
  "linear spline with knots at t = 4, 8, 13, 17 (positive part)",
  two_part_cell_means(zero_probability, positive_knots$means),
  positive_knots$converged,
  positive_knots$pd_hessian
)
spec_number <- spec_number + 1
spec_cubic <- model_spec(
  "C_cubic",
  "C",
  "ln",
  "cubic",
  chosen_random,
  spec_number,
  covariance = chosen_covariance
)
positive_cubic <- positive_part_sensitivity(spec_cubic)
add_sensitivity(
  "b2",
  "natural cubic spline, knots at t = 8, 13 (positive part)",
  two_part_cell_means(zero_probability, positive_cubic$means),
  positive_cubic$converged,
  positive_cubic$pd_hessian
)

# (c) Random intercepts for site and test day, days since capture as a covariate (positive
# part, random structure R1). The cell means are for a newt at the mean number of days.
spec_number <- spec_number + 1
spec_site_day <- model_spec(
  "C_site_day",
  "C",
  "ln",
  "M3",
  "R1_site_day",
  spec_number,
  extra_fixed = "+ days_centred"
)
positive_site_day <- positive_part_sensitivity(spec_site_day)
add_sensitivity(
  "c",
  "random intercepts for site and test day, days since capture (positive part, R1)",
  two_part_cell_means(zero_probability, positive_site_day$means),
  positive_site_day$converged,
  positive_site_day$pd_hessian
)

# (d) Positive part as a gamma model with a log link, same structure.
spec_number <- spec_number + 1
spec_gamma <- model_spec(
  "C_gamma",
  "C",
  "ln",
  "M3",
  chosen_random,
  spec_number,
  covariance = chosen_covariance,
  family = "gamma"
)
positive_gamma <- positive_part_sensitivity(spec_gamma)
add_sensitivity(
  "d",
  "gamma with log link (positive part)",
  two_part_cell_means(zero_probability, positive_gamma$means),
  positive_gamma$converged,
  positive_gamma$pd_hessian
)

# (e) Zero part with the cue by colour term.
zero_e <- zero_part_sensitivity(analysis$rows, "interaction", "sensitivity e")
add_sensitivity(
  "e",
  "cue by colour term in the zero part",
  two_part_cell_means(zero_e$probability, positive_means_c),
  zero_e$converged,
  zero_e$pd_hessian
)

sensitivity_table <- bind_rows(sensitivity_rows)
write_table(sensitivity_table, "stage3_sensitivity.csv")

# The evening ratio in dark water and its contrast with clear water, across the analyses.
dark_evening <- sensitivity_table %>%
  filter(colour == "dark", symbol %in% c("R", "Q", "G"))
sensitivity_listed <- sprintf(
  "%s %s %.2f (%.2f to %.2f)",
  dark_evening$analysis,
  dark_evening$symbol,
  dark_evening$estimate,
  dark_evening$lower,
  dark_evening$upper
)
sensitivity_fits <- sensitivity_table %>%
  distinct(analysis, converged, pd_hessian)
sensitivity_failed <- sensitivity_fits$analysis[
  !(sensitivity_fits$converged & sensitivity_fits$pd_hessian)
]
sensitivity_verdict <- ifelse(
  length(sensitivity_failed) == 0,
  "all fits converge, Hessian positive definite",
  paste("not converged or Hessian not positive definite:", toString(sensitivity_failed))
)
add_check(
  "S",
  "Sensitivity (a)-(e) on C: dark water, R and Q (evening) and G",
  sensitivity_verdict,
  paste(sensitivity_listed, collapse = " | ")
)

# F. Figure: the cue ratio by hour in the three steps ----

# R_c(t) on a log axis, one panel per colour: raw ratio of means (grey points), A (open
# circles), B (blue) and C (red) with their pointwise 95 % bands.
png(
  file.path(figures_dir, "stage3_cue_ratio_by_hour.png"),
  width = 1800,
  height = 700,
  res = 200
)
par(mfrow = c(1, 3), mar = c(4, 4, 2, 1), cex = 0.6)
for (colour_name in colour_names) {
  ratio_a <- filter(ratio_by_hour, colour == colour_name)
  ratio_b <- filter(tables_b$ratio_by_hour, colour == colour_name)
  ratio_c <- filter(tables_c$ratio_by_hour, colour == colour_name)
  plot(
    ratio_a$t,
    ratio_a$raw,
    log = "y",
    ylim = c(0.005, 50),
    pch = 16,
    col = "grey60",
    xlab = "hours of the run",
    ylab = "mean distance with cue / without",
    main = paste(colour_name, "water")
  )
  abline(h = 1, lty = 3)
  abline(v = c(8, 13), lty = 3, col = "grey60")
  points(ratio_a$t, ratio_a$estimate, pch = 1)
  lines(ratio_b$t, ratio_b$estimate, col = "blue")
  lines(ratio_b$t, ratio_b$lower, col = "blue", lty = 2)
  lines(ratio_b$t, ratio_b$upper, col = "blue", lty = 2)
  lines(ratio_c$t, ratio_c$estimate, col = "red")
  lines(ratio_c$t, ratio_c$lower, col = "red", lty = 2)
  lines(ratio_c$t, ratio_c$upper, col = "red", lty = 2)
}
legend(
  "topright",
  legend = c("raw", "A", "B", "C"),
  pch = c(16, 1, NA, NA),
  lty = c(NA, NA, 1, 1),
  col = c("grey60", "black", "blue", "red"),
  bty = "n"
)
invisible(dev.off())

# Warnings and summary ----

if (length(fit_warnings) == 0) {
  warnings_result <- "none"
  warnings_detail <- ""
} else {
  warnings_result <- sprintf("%d", length(fit_warnings))
  warnings_detail <- paste(unique(fit_warnings), collapse = " || ")
}
add_check(
  "-",
  "Warnings raised by glmmTMB during the fits",
  warnings_result,
  warnings_detail
)

check_summary <- bind_rows(check_rows)
write_table(check_summary, "stage3_summary.csv")
print(random_structures, n = Inf, width = 200)
print(mean_structures, n = Inf, width = 200)
print(score_differences, n = Inf, width = 200)
print(sensitivity_table, n = Inf, width = 200)
print(check_summary, n = Inf, width = 200)

versions_line <- sprintf(
  "\nglmmTMB %s, MASS %s, %s\n",
  packageVersion("glmmTMB"),
  packageVersion("MASS"),
  R.version.string
)
cat(versions_line)
