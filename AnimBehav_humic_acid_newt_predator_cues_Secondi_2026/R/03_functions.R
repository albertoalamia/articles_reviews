# 03_functions.R — Secondi et al. 2026, Animal Behaviour (P003)
#
# Functions of stage 4 (notes/04_analysis_plan.md, sections 3b.2 and 5), sourced by
# R/03_postprocess.R after R/06_functions.R, whose constants and functions they use (the 132
# cells, the estimands, the quadrature, the covariance and the density of a newt's series).
# Nothing is read, fitted or written when this file is sourced.
#
# Contents: reading a run from the archive disk; the quantities that the Stan programs generate,
# computed again in R from the draws of the parameters (cell means, estimands, density of each
# newt's series), one function per program; the forward algorithm of the hidden Markov model
# and a sum over all state paths to check it; the comparison of two sets of values.
# Needs  : dplyr, tibble, posterior, cmdstanr (read_cmdstan_csv only) loaded by the caller.

# Reading a run ----

# The programs of the plan: the step, the Stan file, the scale of the simulated series.
programs <- tibble(
  program = c("B", "C", "D"),
  model = c("normal_spline_ar1", "twopart_lognormal_spline_ar1", "hmm2_spline_transitions"),
  simulated_variable = c("y_new", "d_new", "d_new")
)

# A matrix of draws without the classes and attributes of the posterior package.
plain_matrix <- function(draws) {
  matrix(as.vector(draws), nrow = nrow(draws), dimnames = list(NULL, colnames(draws)))
}

# The draws of one run: every variable (one row per draw) and the sampler's diagnostics.
# fits_dir is the folder of the article on the archive disk; the files are
# <model>/<model>_<suffix>_<chain>.csv, as run_model.sh writes them.
read_run <- function(fits_dir, model, suffix) {
  file_pattern <- paste0("^", model, "_", suffix, "_[0-9]+\\.csv$")
  draw_files <- list.files(file.path(fits_dir, model), pattern = file_pattern, full.names = TRUE)
  if (length(draw_files) == 0) {
    stop("no draws for ", model, " [", suffix, "] in ", fits_dir)
  }
  fit <- read_cmdstan_csv(draw_files)
  list(
    draws = plain_matrix(as_draws_matrix(fit$post_warmup_draws)),
    sampler = plain_matrix(as_draws_matrix(fit$post_warmup_sampler_diagnostics)),
    draws_by_chain = fit$post_warmup_draws,
    chains = length(draw_files)
  )
}

# Names of the elements of a Stan vector or matrix, as they are written in the draws.
vector_names <- function(variable, positions) {
  sprintf("%s[%d]", variable, positions)
}
matrix_names <- function(variable, rows, columns) {
  sprintf("%s[%d,%d]", variable, rows, columns)
}

# The name in the Stan programs of each estimand of compute_estimands(): R[colour, window],
# Q[colour - 1, window], F[colour], G[colour - 1], m_window[cell, window].
stan_estimand_names <- function(labels) {
  colour_number <- match(labels$colour, colour_names)
  window_number <- match(labels$window, reported_windows)
  stan_names <- character(nrow(labels))
  for (row_number in seq_len(nrow(labels))) {
    colour <- colour_number[row_number]
    window <- window_number[row_number]
    stan_names[row_number] <- switch(
      labels$symbol[row_number],
      "mean distance with cue, cm" = sprintf("m_window[%d,%d]", 2 * colour, window),
      "mean distance without cue, cm" = sprintf("m_window[%d,%d]", 2 * colour - 1, window),
      "R" = sprintf("R[%d,%d]", colour, window),
      "Q" = sprintf("Q[%d,%d]", colour - 1, window),
      "F" = sprintf("F[%d]", colour),
      "G" = sprintf("G[%d]", colour - 1)
    )
  }
  stan_names
}

# Comparison of two sets of values ----

# Largest difference between the values of Stan and those computed in R, each difference
# divided by the size of the value where that is above 1; the values that are not finite in
# one set must be not finite in the other.
compare_values <- function(stan_values, r_values) {
  stan_values <- as.vector(stan_values)
  r_values <- as.vector(r_values)
  stopifnot(length(stan_values) == length(r_values))
  both_finite <- is.finite(stan_values) & is.finite(r_values)
  scaled_difference <- abs(stan_values - r_values) / pmax(abs(r_values), 1)
  tibble(
    values = length(r_values),
    compared = sum(both_finite),
    finite_in_one_only = sum(is.finite(stan_values) != is.finite(r_values)),
    largest_difference = max(scaled_difference[both_finite])
  )
}

# Pieces shared by the programs ----

# The linear predictor of the 132 cells for each draw: one row per draw, columns in the order
# of cell_grid (which is the order of the rows of X).
linear_predictor_draws <- function(draws, run_data) {
  coefficients <- draws[, vector_names("beta", seq_len(run_data$K)), drop = FALSE]
  coefficients %*% t(run_data$X)
}

# The covariance pieces of the normal part for one draw, in the form series_covariance() of
# R/06_functions.R takes: newt intercept, AR(1), residual.
covariance_parts <- function(draws, draw_number) {
  list(
    newt_covariance = matrix(draws[draw_number, "tau"]^2, 1, 1),
    other_variance = 0,
    ar1_sd = draws[draw_number, "omega"],
    ar1_correlation = draws[draw_number, "rho"],
    residual_sd = draws[draw_number, "sigma"]
  )
}

# A basis whose first column is 1: series_covariance() reads from it the column that goes with
# the newt intercept.
intercept_basis <- matrix(1, 22, 1)

# The slots of one newt, by kind of sequence.
newt_slots <- function(run_data, newt_number) {
  distance <- run_data$distance[newt_number, ]
  is_tracked <- run_data$tracked[newt_number, ] == 1
  list(
    distance = distance,
    is_tracked = is_tracked,
    tracked = which(is_tracked),
    positive = which(is_tracked & distance > 0)
  )
}

# The columns of the 132 cells that belong to the cell of a newt.
cell_columns <- function(cell_number) {
  (cell_number - 1) * 22 + 1:22
}

# Program B ----

# Cell means in cm for each draw: 10^eta * exp((ln 10)^2 v2 / 2) - 1 (plan 3b.2).
recompute_b <- function(draws, run_data, density_draws) {
  linear_predictor <- linear_predictor_draws(draws, run_data)
  total_variance <- draws[, "tau"]^2 + draws[, "omega"]^2 + draws[, "sigma"]^2
  normal_part <- list(
    linear_predictor = linear_predictor,
    variance = matrix(total_variance, nrow(draws), 132)
  )

  # Density of each newt's series of log10(d + 1), for the first draws.
  log_density <- matrix(NA_real_, density_draws, run_data$J)
  for (draw_number in seq_len(density_draws)) {
    parts <- covariance_parts(draws, draw_number)
    for (newt_number in seq_len(run_data$J)) {
      slots <- newt_slots(run_data, newt_number)
      newt_predictor <- linear_predictor[draw_number, cell_columns(run_data$cell[newt_number])]
      log_density[draw_number, newt_number] <- multivariate_normal_log_density(
        log10(slots$distance[slots$tracked] + 1),
        newt_predictor[slots$tracked],
        series_covariance(parts, slots$tracked, intercept_basis)
      )
    }
  }
  list(cell_means = cell_means_log10(normal_part), log_density = log_density, other = list())
}

# Program C ----

# Probability of a zero in the 132 cells for each draw, the newt intercept averaged out by
# quadrature; cell means (1 - pi) exp(eta + v2 / 2) (plan 3b.2).
recompute_c <- function(draws, run_data, density_draws) {
  linear_predictor <- linear_predictor_draws(draws, run_data)
  total_variance <- draws[, "tau"]^2 + draws[, "omega"]^2 + draws[, "sigma"]^2
  normal_part <- list(
    linear_predictor = linear_predictor,
    variance = matrix(total_variance, nrow(draws), 132)
  )
  positive_means <- positive_means_ln(normal_part)

  zero_coefficients <- draws[, vector_names("zeta", 1:5), drop = FALSE]
  zero_predictor <- zero_coefficients %*% t(run_data$Z)
  zero_probability <- matrix(0, nrow(draws), 132)
  for (node_number in seq_along(quadrature$nodes)) {
    shifted <- zero_predictor + draws[, "tau_z"] * quadrature$nodes[node_number]
    zero_probability <- zero_probability + quadrature$weights[node_number] * plogis(shifted)
  }

  # Density of each newt's series of distances, for the first draws: zero part with the newt
  # intercept integrated out, positive part, and the change from ln d to d.
  log_density <- matrix(NA_real_, density_draws, run_data$J)
  for (draw_number in seq_len(density_draws)) {
    parts <- covariance_parts(draws, draw_number)
    for (newt_number in seq_len(run_data$J)) {
      slots <- newt_slots(run_data, newt_number)
      columns <- cell_columns(run_data$cell[newt_number])
      newt_predictor <- linear_predictor[draw_number, columns]
      newt_zero_predictor <- zero_predictor[draw_number, columns]
      zero_log_score <- zero_part_log_score(
        slots$distance[slots$tracked] == 0,
        newt_zero_predictor[slots$tracked],
        draws[draw_number, "tau_z"]
      )
      log_positive <- log(slots$distance[slots$positive])
      positive_log_density <- multivariate_normal_log_density(
        log_positive,
        newt_predictor[slots$positive],
        series_covariance(parts, slots$positive, intercept_basis)
      )
      log_density[draw_number, newt_number] <- zero_log_score +
        positive_log_density -
        sum(log_positive)
    }
  }
  list(
    cell_means = (1 - zero_probability) * positive_means,
    log_density = log_density,
    other = list(pi_zero = zero_probability, m_positive = positive_means)
  )
}

# Program D ----

# log(exp(a) + exp(b)), element by element; an element may be -Inf.
log_sum_exp_pair <- function(first, second) {
  larger <- pmax(first, second)
  smaller <- pmin(first, second)
  ifelse(is.finite(larger), larger + log1p(exp(smaller - larger)), larger)
}

# Log density of each sequence of one newt in each state: column 1 low, column 2 active.
# An untracked sequence has density 1 in both; a zero cannot come from the active state.
log_emissions <- function(distance, is_tracked, pi_0, mu_low, sigma_low, mu_active, sigma_active) {
  log_emission <- matrix(0, length(distance), 2)
  is_zero <- is_tracked & distance == 0
  is_positive <- is_tracked & distance > 0
  log_emission[is_zero, 1] <- log(pi_0)
  log_emission[is_zero, 2] <- -Inf
  log_emission[is_positive, 1] <- log1p(-pi_0) +
    dlnorm(distance[is_positive], mu_low, sigma_low, log = TRUE)
  log_emission[is_positive, 2] <- dlnorm(distance[is_positive], mu_active, sigma_active, log = TRUE)
  log_emission
}

# Forward algorithm: log density of a newt's series with the states summed out, for each of a
# vector of newt intercepts. log_low and log_active hold log Pr(series up to t, state at t).
forward_log_density <- function(newt_predictor, intercepts, kappa_0, kappa, log_emission) {
  logit_first <- newt_predictor[1] + intercepts + kappa_0
  log_low <- plogis(logit_first, lower.tail = FALSE, log.p = TRUE) + log_emission[1, 1]
  log_active <- plogis(logit_first, log.p = TRUE) + log_emission[1, 2]
  for (slot in seq_along(newt_predictor)[-1]) {
    logit_after_low <- newt_predictor[slot] + intercepts
    logit_after_active <- logit_after_low + kappa
    low_next <- log_sum_exp_pair(
      log_low + plogis(logit_after_low, lower.tail = FALSE, log.p = TRUE),
      log_active + plogis(logit_after_active, lower.tail = FALSE, log.p = TRUE)
    )
    active_next <- log_sum_exp_pair(
      log_low + plogis(logit_after_low, log.p = TRUE),
      log_active + plogis(logit_after_active, log.p = TRUE)
    )
    log_low <- low_next + log_emission[slot, 1]
    log_active <- active_next + log_emission[slot, 2]
  }
  log_sum_exp_pair(log_low, log_active)
}

# The same density by brute force, for a short series and one intercept: the probability of
# every path of states (2^length of them) times the density of the series given the path,
# summed on the natural scale. Written without the recursion, to check it.
brute_force_log_density <- function(newt_predictor, intercept, kappa_0, kappa, log_emission) {
  series_length <- length(newt_predictor)
  state_choices <- rep(list(1:2), series_length)
  paths <- as.matrix(expand.grid(state_choices))
  path_density <- numeric(nrow(paths))
  for (path_number in seq_len(nrow(paths))) {
    states <- paths[path_number, ]
    probability_active <- plogis(newt_predictor[1] + intercept + kappa_0)
    density <- ifelse(states[1] == 2, probability_active, 1 - probability_active)
    density <- density * exp(log_emission[1, states[1]])
    for (slot in seq_len(series_length)[-1]) {
      was_active <- states[slot - 1] == 2
      probability_active <- plogis(newt_predictor[slot] + intercept + kappa * was_active)
      transition <- ifelse(states[slot] == 2, probability_active, 1 - probability_active)
      density <- density * transition * exp(log_emission[slot, states[slot]])
    }
    path_density[path_number] <- density
  }
  log(sum(path_density))
}

# Probability of the active state in the 132 cells for each draw, averaged over newts: the
# recursion p_t of plan 3b.2 at each quadrature node, weighted.
active_probability_draws <- function(linear_predictor, tau, kappa_0, kappa) {
  probability <- matrix(0, nrow(linear_predictor), 132)
  for (node_number in seq_along(quadrature$nodes)) {
    intercept <- tau * quadrature$nodes[node_number]
    node_weight <- quadrature$weights[node_number]
    for (cell_number in 1:6) {
      columns <- cell_columns(cell_number)
      probability_now <- plogis(linear_predictor[, columns[1]] + intercept + kappa_0)
      probability[, columns[1]] <- probability[, columns[1]] + node_weight * probability_now
      for (slot in 2:22) {
        logit_after_low <- linear_predictor[, columns[slot]] + intercept
        probability_now <- (1 - probability_now) * plogis(logit_after_low) +
          probability_now * plogis(logit_after_low + kappa)
        probability[, columns[slot]] <- probability[, columns[slot]] +
          node_weight * probability_now
      }
    }
  }
  probability
}

# Cell means for each draw: (1 - p) (1 - pi_0) exp(mu_1 + sigma_1^2 / 2) +
# p exp(mu_1 + g + sigma_2^2 / 2) (plan 3b.2); density of each newt's series with its
# intercept integrated out by quadrature.
recompute_d <- function(draws, run_data, density_draws) {
  linear_predictor <- linear_predictor_draws(draws, run_data)
  active_probability <- active_probability_draws(
    linear_predictor,
    draws[, "tau"],
    draws[, "kappa_0"],
    draws[, "kappa"]
  )
  active_gap <- draws[, vector_names("g", 1:6), drop = FALSE]
  mean_low <- (1 - draws[, "pi_0"]) * exp(draws[, "mu_1"] + 0.5 * draws[, "sigma_1"]^2)
  mean_active <- exp(draws[, "mu_1"] + active_gap + 0.5 * draws[, "sigma_2"]^2)
  mean_active_by_cell <- mean_active[, cell_grid$cell, drop = FALSE]
  cell_means <- (1 - active_probability) * mean_low + active_probability * mean_active_by_cell

  log_density <- matrix(NA_real_, density_draws, run_data$J)
  for (draw_number in seq_len(density_draws)) {
    intercepts <- draws[draw_number, "tau"] * quadrature$nodes
    for (newt_number in seq_len(run_data$J)) {
      slots <- newt_slots(run_data, newt_number)
      cell_number <- run_data$cell[newt_number]
      log_emission <- log_emissions(
        slots$distance,
        slots$is_tracked,
        draws[draw_number, "pi_0"],
        draws[draw_number, "mu_1"],
        draws[draw_number, "sigma_1"],
        draws[draw_number, "mu_1"] + active_gap[draw_number, cell_number],
        draws[draw_number, "sigma_2"]
      )
      node_log_density <- forward_log_density(
        linear_predictor[draw_number, cell_columns(cell_number)],
        intercepts,
        draws[draw_number, "kappa_0"],
        draws[draw_number, "kappa"],
        log_emission
      )
      weighted <- log(quadrature$weights) + node_log_density
      largest <- max(weighted)
      log_density[draw_number, newt_number] <- largest + log(sum(exp(weighted - largest)))
    }
  }
  list(
    cell_means = cell_means,
    log_density = log_density,
    other = list(p_active = active_probability)
  )
}

# The forward algorithm against the sum over all paths: the first slots of every newt, with
# the parameters and the newt's own intercept of each of the first draws. Largest absolute
# difference of the two log densities.
forward_against_brute_force <- function(draws, run_data, check_draws, check_slots) {
  linear_predictor <- linear_predictor_draws(draws, run_data)
  differences <- numeric()
  for (draw_number in seq_len(check_draws)) {
    for (newt_number in seq_len(run_data$J)) {
      slots <- newt_slots(run_data, newt_number)
      cell_number <- run_data$cell[newt_number]
      log_emission <- log_emissions(
        slots$distance[check_slots],
        slots$is_tracked[check_slots],
        draws[draw_number, "pi_0"],
        draws[draw_number, "mu_1"],
        draws[draw_number, "sigma_1"],
        draws[draw_number, "mu_1"] + draws[draw_number, sprintf("g[%d]", cell_number)],
        draws[draw_number, "sigma_2"]
      )
      newt_predictor <- linear_predictor[draw_number, cell_columns(cell_number)[check_slots]]
      intercept <- draws[draw_number, sprintf("u[%d]", newt_number)]
      by_recursion <- forward_log_density(
        newt_predictor,
        intercept,
        draws[draw_number, "kappa_0"],
        draws[draw_number, "kappa"],
        log_emission
      )
      by_enumeration <- brute_force_log_density(
        newt_predictor,
        intercept,
        draws[draw_number, "kappa_0"],
        draws[draw_number, "kappa"],
        log_emission
      )
      differences <- c(differences, by_recursion - by_enumeration)
    }
  }
  both_finite <- is.finite(differences)
  list(
    comparisons = length(differences),
    finite = sum(both_finite),
    largest = max(abs(differences[both_finite]))
  )
}
