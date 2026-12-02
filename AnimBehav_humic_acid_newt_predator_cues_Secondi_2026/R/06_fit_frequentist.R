# 06_fit_frequentist.R — Secondi et al. 2026, Animal Behaviour (P003)
#
# Stage 3 of notes/04_analysis_plan.md. This file grows step by step (plan section 8):
#   S1 (this version): step A, the authors' distance model of stage 2, with the estimands E1-E3
#       of plan section 1 on the scale of distance (cm), by the formula of plan section 3b.2.
#   S2 (not yet written): random structures R0-R3, steps B and C under M0-M3, scores, sensitivity.
#
# Inputs : data/derived/sequences.csv (R/01_prepare_data.R)
#          output/tables/reproduction_M_variance_r2.csv (R/04_reproduce_authors.R; read only to
#          check that the refit here is the refit of stage 2)
# Outputs: output/tables/stage3_A_estimands.csv, stage3_A_cue_ratio_by_hour.csv,
#          stage3_A_deepest_hour.csv, stage3_summary.csv
# Run    : Rscript AnimBehav_humic_acid_newt_predator_cues_Secondi_2026/R/06_fit_frequentist.R
#          (a few seconds)

library(dplyr)
library(tidyr)
library(readr)
library(glmmTMB)

# Paths and helpers ----

article_dir <- here::here("AnimBehav_humic_acid_newt_predator_cues_Secondi_2026")

# Scratch runs redirect the folders with the environment variables.
derived_dir <- Sys.getenv("P003_DERIVED", file.path(article_dir, "data/derived"))
tables_dir <- Sys.getenv("P003_TABLES", file.path(article_dir, "output/tables"))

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

# Section 4: 10,000 draws from the multivariate normal of all parameters, seed 20261129,
# percentile intervals at 95 %.
number_of_draws <- 10000
draws_seed <- 20261129
interval_probabilities <- c(0.025, 0.975)

# A standard deviation of a random term estimated below this value is at the boundary: its
# parameter (a log SD) has no usable standard error, and it is held at its estimate in the draws.
boundary_sd <- 1e-3

# Section 1: the windows of slots. "late" is night and morning together (E3a).
colour_names <- c("clear", "medium", "dark")
window_slots <- list(
  "evening" = 1:8,
  "night" = 9:13,
  "morning" = 14:22,
  "whole run" = 1:22,
  "late" = 9:22
)
reported_windows <- c("evening", "night", "morning", "whole run")

# The paper's name of each slot: 1500 is 15:30-16:00, ..., 1200 is 12:30-13:00.
slot_hours <- sprintf("%02d00", c(15:23, 0:12))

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

# The 132 cells: colour, cue and slot ----

# One row per cell mean m_cf(t). Every matrix of cell means below has its columns in this order.
cell_grid <- expand.grid(
  slot = 1:22,
  fish = c("no fish", "fish"),
  colour = colour_names,
  stringsAsFactors = FALSE
) %>%
  as_tibble() %>%
  mutate(
    Trial = factor(slot, levels = levels(sequences$Trial)),
    ColorT = factor(colour, levels = levels(sequences$ColorT)),
    FishT = factor(fish, levels = levels(sequences$FishT))
  )

# Estimands from cell means (used by every step) ----

# cell_means: a matrix with one row per set of parameters (the estimate first, then the draws)
# and one column per row of cell_grid, holding m_cf(t) in cm.

# Mean of m_cf(t) over the slots of a window, one value per set of parameters.
window_mean <- function(cell_means, colour_name, fish_name, slots) {
  in_window <- cell_grid$colour == colour_name &
    cell_grid$fish == fish_name &
    cell_grid$slot %in% slots
  rowMeans(cell_means[, in_window, drop = FALSE])
}

# R_c(W): mean distance with cue over mean distance without, colour c, window W.
cue_ratio <- function(cell_means, colour_name, window_name) {
  slots <- window_slots[[window_name]]
  mean_cue <- window_mean(cell_means, colour_name, "fish", slots)
  mean_no_cue <- window_mean(cell_means, colour_name, "no fish", slots)
  mean_cue / mean_no_cue
}

# R_c(t), slot by slot: a matrix with one column per slot.
cue_ratio_by_hour <- function(cell_means, colour_name) {
  is_cue <- cell_grid$colour == colour_name & cell_grid$fish == "fish"
  is_no_cue <- cell_grid$colour == colour_name & cell_grid$fish == "no fish"
  cell_means[, is_cue, drop = FALSE] / cell_means[, is_no_cue, drop = FALSE]
}

# One estimand: its values over the sets of parameters, with its labels.
estimand_entry <- function(values, estimand, symbol, colour, window) {
  labels <- tibble(estimand = estimand, symbol = symbol, colour = colour, window = window)
  list(values = values, labels = labels)
}

# E1, E2 and E3a for every set of parameters. Returns the matrix of values (sets in rows,
# estimands in columns) and the table of labels (one row per column).
compute_estimands <- function(cell_means) {
  entries <- list()

  # E1: the two window means and their ratio R_c(W).
  for (colour_name in colour_names) {
    for (window_name in reported_windows) {
      slots <- window_slots[[window_name]]
      mean_cue <- window_mean(cell_means, colour_name, "fish", slots)
      mean_no_cue <- window_mean(cell_means, colour_name, "no fish", slots)
      entries[[length(entries) + 1]] <- estimand_entry(
        mean_cue,
        "E1",
        "mean distance with cue, cm",
        colour_name,
        window_name
      )
      entries[[length(entries) + 1]] <- estimand_entry(
        mean_no_cue,
        "E1",
        "mean distance without cue, cm",
        colour_name,
        window_name
      )
      entries[[length(entries) + 1]] <- estimand_entry(
        mean_cue / mean_no_cue,
        "E1",
        "R",
        colour_name,
        window_name
      )
    }
  }

  # E2: Q_c(W) = R_c(W) / R_clear(W), for medium and dark water.
  for (colour_name in c("medium", "dark")) {
    for (window_name in reported_windows) {
      ratio_colour <- cue_ratio(cell_means, colour_name, window_name)
      ratio_clear <- cue_ratio(cell_means, "clear", window_name)
      entries[[length(entries) + 1]] <- estimand_entry(
        ratio_colour / ratio_clear,
        "E2",
        "Q",
        colour_name,
        window_name
      )
    }
  }

  # E3a: F_c = log R_c(late) - log R_c(evening), and G_c = F_c - F_clear.
  change_clear <- log(cue_ratio(cell_means, "clear", "late")) -
    log(cue_ratio(cell_means, "clear", "evening"))
  for (colour_name in colour_names) {
    change_colour <- log(cue_ratio(cell_means, colour_name, "late")) -
      log(cue_ratio(cell_means, colour_name, "evening"))
    entries[[length(entries) + 1]] <- estimand_entry(
      change_colour,
      "E3a",
      "F",
      colour_name,
      "late against evening"
    )
    if (colour_name != "clear") {
      entries[[length(entries) + 1]] <- estimand_entry(
        change_colour - change_clear,
        "E3a",
        "G",
        colour_name,
        "late against evening"
      )
    }
  }

  value_columns <- lapply(entries, function(entry) entry$values)
  label_rows <- lapply(entries, function(entry) entry$labels)
  list(
    values = do.call(cbind, value_columns),
    labels = bind_rows(label_rows)
  )
}

# Estimate (first row), percentile interval over the draws (the other rows), and the number of
# draws in which the quantity is not a finite number, for each column of a matrix of values.
summarise_columns <- function(values) {
  draws <- values[-1, , drop = FALSE]
  tibble(
    estimate = values[1, ],
    lower = apply(draws, 2, quantile, probs = interval_probabilities[1], na.rm = TRUE),
    upper = apply(draws, 2, quantile, probs = interval_probabilities[2], na.rm = TRUE),
    draws_not_finite = colSums(!is.finite(draws))
  )
}

# E3b for one colour: R_c(t) by hour with its pointwise band, and the hour t* at which it is
# lowest, with the share of the draws that put t* in each window.
hourly_estimands <- function(cell_means, colour_name) {
  hourly_ratio <- cue_ratio_by_hour(cell_means, colour_name)
  ratio_rows <- tibble(colour = colour_name, slot = 1:22) %>%
    mutate(t = slot - 1, hour = slot_hours[slot]) %>%
    bind_cols(summarise_columns(hourly_ratio))

  # which.min gives the slot; t = slot - 1.
  deepest_hour <- apply(hourly_ratio, 1, which.min) - 1
  deepest_hour_draws <- deepest_hour[-1]
  deepest_row <- tibble(
    colour = colour_name,
    symbol = "t*",
    estimate = deepest_hour[1],
    lower = quantile(deepest_hour_draws, interval_probabilities[1], names = FALSE),
    upper = quantile(deepest_hour_draws, interval_probabilities[2], names = FALSE),
    share_draws_evening = mean(deepest_hour_draws <= 7),
    share_draws_night = mean(deepest_hour_draws >= 8 & deepest_hour_draws <= 12),
    share_draws_morning = mean(deepest_hour_draws >= 13)
  )
  list(ratio = ratio_rows, deepest = deepest_row, deepest_hour = deepest_hour)
}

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
grid_design <- model.matrix(~ ColorT * FishT * Trial, data = cell_grid)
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
print(estimand_table, n = Inf, width = 200)
print(deepest_hour_table, width = 200)
print(check_summary, n = Inf, width = 200)

versions_line <- sprintf(
  "\nglmmTMB %s, MASS %s, %s\n",
  packageVersion("glmmTMB"),
  packageVersion("MASS"),
  R.version.string
)
cat(versions_line)
