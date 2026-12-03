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
# and a sum over all state paths to check it; the comparison of two sets of values. For the
# posterior runs (S4): the list of runs; the sampler's diagnostics of a run against the
# thresholds of plan section 5; summaries of draws; the scores of the left-out newts of a fold
# run; the terms of WAIC and PSIS-LOO; the replicated datasets and their statistics.
# Needs  : dplyr, tibble, posterior, loo, cmdstanr (read_cmdstan_csv only) loaded by the
#          caller; R/01_functions.R (T1, T2) sourced by the caller for the replicated datasets.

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
    chains = length(draw_files),
    metadata = fit$metadata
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

# The posterior runs (S4) ----

# The runs of run_all.sh, one row each: the nine models on the full data, the same on each of
# the 10 folds, the five sensitivity runs. suffix is the name run_model.sh gives to the files.
list_runs <- function() {
  models <- tibble(
    program = c("B", rep("C", 4), rep("D", 4)),
    structure = c("M3", paste0("M", 0:3), paste0("M", 0:3))
  )
  full_runs <- models %>%
    mutate(fold = 0, prior_scale = 1, kind = "full data")
  fold_runs <- models %>%
    slice(rep(seq_len(nrow(models)), times = 10)) %>%
    mutate(fold = rep(1:10, each = nrow(models)), prior_scale = 1, kind = "fold")
  sensitivity_runs <- tibble(
    program = c("C", "C", "D", "D", "D"),
    structure = c("M3", "M3", "M3", "M3", "M3_gcommon"),
    fold = 0,
    prior_scale = c(2, 4, 2, 4, 1),
    kind = "sensitivity"
  )
  bind_rows(full_runs, fold_runs, sensitivity_runs) %>%
    mutate(
      model = programs$model[match(program, programs$program)],
      suffix = paste0(
        structure,
        ifelse(fold > 0, paste0("_fold", fold), ""),
        ifelse(prior_scale != 1, paste0("_ps", prior_scale), "")
      ),
      model_name = paste(program, structure, sep = "_")
    )
}

# The variables of each program that condition 1 of plan section 5 reads: every parameter, and
# every estimand (E1 to E5) that the program generates.
checked_variables <- list(
  B = c(
    "beta", "tau", "omega", "rho", "sigma",
    "m_window", "R", "Q", "F", "G", "R_hour", "t_star"
  ),
  C = c(
    "beta", "tau", "omega", "rho", "sigma", "zeta", "tau_z", "z_q",
    "m_window", "R", "Q", "F", "G", "R_hour", "t_star", "zero_difference", "R_positive"
  ),
  D = c(
    "beta", "kappa", "kappa_0", "tau", "z_u", "pi_0", "mu_1", "sigma_1", "sigma_2", "lambda",
    "m_window", "R", "Q", "F", "G", "R_hour", "t_star", "low_difference", "R_active",
    "bout_length"
  )
)

# The thresholds of condition 1 (plan section 5).
sampler_thresholds <- list(
  rhat = 1.01,
  ess = 400,
  ebfmi = 0.3,
  share_max_treedepth = 0.01
)

# E-BFMI of one chain, as CmdStan's diagnose computes it: the sum of the squared changes of
# the energy from one iteration to the next over the sum of its squared deviations.
energy_bfmi <- function(energy) {
  sum(diff(energy)^2) / sum((energy - mean(energy))^2)
}

# TRUE for a variable that does not vary over the draws (a cue ratio under M0, a t* that is the
# same hour in every draw): it has no R-hat. The draws are written with 9 significant figures,
# so a spread below 1e-7 of the size of the value is rounding.
is_constant <- function(values) {
  finite_values <- values[is.finite(values)]
  if (length(finite_values) < 2) {
    return(TRUE)
  }
  spread <- max(finite_values) - min(finite_values)
  spread <= 1e-7 * max(1, abs(mean(finite_values)))
}

# Divergent transitions of the first attempt of a run that run_all.sh did again at adapt_delta
# 0.99: read from the diagnose file it kept. NA if the run was not done again.
first_attempt_divergences <- function(fits_dir, model, suffix) {
  first_file <- file.path(fits_dir, model, paste0(model, "_", suffix, "_diagnose_delta095.txt"))
  if (!file.exists(first_file)) {
    return(NA_integer_)
  }
  diagnose_lines <- readLines(first_file)
  divergence_line <- grep("transitions ended with a divergence", diagnose_lines, value = TRUE)
  stopifnot(length(divergence_line) == 1)
  as.integer(sub("^\\s*([0-9]+) of .*$", "\\1", divergence_line))
}

# The sampler's diagnostics of one run, as one row, with the verdict against the thresholds.
# The R-hat and the effective sample sizes are those of the variables of checked_variables
# that vary over the draws. t* is an hour and takes few values (0, 8, 13 or 21 with this
# spline): where its 5 % and 95 % quantiles fall on its lowest or highest value the tail
# effective sample size does not exist, and it is then read for the other variables only.
sampler_diagnostics <- function(run, program_name) {
  sampler <- run$sampler
  draws_per_chain <- nrow(sampler) / run$chains
  chain_of_draw <- rep(seq_len(run$chains), each = draws_per_chain)
  bfmi_by_chain <- tapply(sampler[, "energy__"], chain_of_draw, energy_bfmi)
  divergent <- sum(sampler[, "divergent__"])
  share_max_treedepth <- mean(sampler[, "treedepth__"] >= run$metadata$max_treedepth)

  # R-hat, bulk and tail effective sample size of the variables that vary.
  checked_draws <- subset_draws(run$draws_by_chain, variable = checked_variables[[program_name]])
  checked_names <- variables(checked_draws)
  constant <- apply(run$draws[, checked_names, drop = FALSE], 2, is_constant)
  varying_draws <- subset_draws(checked_draws, variable = checked_names[!constant])
  convergence <- summarise_draws(varying_draws, "rhat", "ess_bulk", "ess_tail")
  without_tail_ess <- is.na(convergence$ess_tail)
  stopifnot(
    !anyNA(convergence$rhat),
    !anyNA(convergence$ess_bulk),
    all(grepl("^t_star", convergence$variable[without_tail_ess]))
  )
  tail_ess <- convergence[!without_tail_ess, ]

  meets_thresholds <- divergent == 0 &
    max(convergence$rhat) < sampler_thresholds$rhat &
    min(convergence$ess_bulk) > sampler_thresholds$ess &
    min(tail_ess$ess_tail) > sampler_thresholds$ess &
    min(bfmi_by_chain) > sampler_thresholds$ebfmi &
    share_max_treedepth < sampler_thresholds$share_max_treedepth
  tibble(
    chains = run$chains,
    draws = nrow(sampler),
    adapt_delta = run$metadata$adapt_delta,
    divergent = divergent,
    share_max_treedepth = share_max_treedepth,
    smallest_ebfmi = min(bfmi_by_chain),
    variables_checked = sum(!constant),
    variables_constant = sum(constant),
    variables_without_tail_ess = sum(without_tail_ess),
    largest_rhat = max(convergence$rhat),
    largest_rhat_variable = convergence$variable[which.max(convergence$rhat)],
    smallest_ess_bulk = min(convergence$ess_bulk),
    smallest_ess_bulk_variable = convergence$variable[which.min(convergence$ess_bulk)],
    smallest_ess_tail = min(tail_ess$ess_tail),
    smallest_ess_tail_variable = tail_ess$variable[which.min(tail_ess$ess_tail)],
    meets_thresholds = meets_thresholds
  )
}

# Summaries of posterior draws ----

# Posterior median, central 95 % interval and number of draws that are not finite, for each
# column of a matrix of draws. The median takes the place of the estimate of stage 3.
summarise_posterior <- function(values) {
  tibble(
    estimate = apply(values, 2, median, na.rm = TRUE),
    lower = apply(values, 2, quantile, probs = interval_probabilities[1], na.rm = TRUE),
    upper = apply(values, 2, quantile, probs = interval_probabilities[2], na.rm = TRUE),
    draws_not_finite = colSums(!is.finite(values))
  )
}

# The labels of E1, E2 and E3a in the order of compute_estimands(), with the name of each in
# the Stan programs.
estimand_labels <- function() {
  one_set <- matrix(1, 1, nrow(cell_grid))
  labels <- compute_estimands(one_set)$labels
  labels %>%
    mutate(stan_name = stan_estimand_names(labels))
}

# E1, E2 and E3a of one run, from the quantities that Stan generated: one row per estimand.
posterior_estimands <- function(draws, step_name) {
  labels <- estimand_labels()
  labels %>%
    mutate(step = step_name, .before = 1) %>%
    bind_cols(summarise_posterior(draws[, labels$stan_name, drop = FALSE])) %>%
    select(-stan_name)
}

# The mean over the slots of a window of a quantity that Stan wrote by cell and slot (the
# probability of a zero, of the active state), for one cell: one value per draw.
window_mean_of_cell <- function(draws, variable, cell_number, window_name) {
  slots <- window_slots[[window_name]]
  rowMeans(draws[, matrix_names(variable, cell_number, slots), drop = FALSE])
}

# E3b of one run: the cue ratio by hour with its pointwise band, and the hour at which it is
# lowest, with the share of the draws that put it in each window and Pr(dark before clear).
posterior_hourly <- function(draws, step_name) {
  ratio_rows <- list()
  deepest_rows <- list()
  for (colour_number in 1:3) {
    hourly_ratio <- draws[, matrix_names("R_hour", colour_number, 1:22), drop = FALSE]
    ratio_rows[[colour_number]] <- tibble(
      step = step_name,
      colour = colour_names[colour_number],
      slot = 1:22
    ) %>%
      mutate(t = slot - 1, hour = slot_hours[slot]) %>%
      bind_cols(summarise_posterior(hourly_ratio))
    deepest_hour <- draws[, sprintf("t_star[%d]", colour_number)]
    deepest_rows[[colour_number]] <- tibble(
      step = step_name,
      colour = colour_names[colour_number],
      symbol = "t*",
      estimate = median(deepest_hour),
      lower = quantile(deepest_hour, interval_probabilities[1], names = FALSE),
      upper = quantile(deepest_hour, interval_probabilities[2], names = FALSE),
      share_draws_evening = mean(deepest_hour <= 7),
      share_draws_night = mean(deepest_hour >= 8 & deepest_hour <= 12),
      share_draws_morning = mean(deepest_hour >= 13)
    )
  }
  # Ties are not earlier, as at stage 3.
  share_dark_earlier <- mean(draws[, "t_star[3]"] < draws[, "t_star[1]"])
  deepest <- bind_rows(deepest_rows) %>%
    mutate(
      share_draws_dark_earlier_than_clear = ifelse(colour == "dark", share_dark_earlier, NA)
    )
  list(ratio_by_hour = bind_rows(ratio_rows), deepest_hour = deepest)
}

# Scores of the left-out newts of a fold run ----

# log(mean(exp(values))), without overflow.
log_mean_exp <- function(values) {
  largest <- max(values)
  largest + log(mean(exp(values - largest)))
}

# One row per newt of the fold that the run left out. Log score: the log of the posterior mean
# of the density of the newt's series (random effects integrated out, as Stan wrote it in
# log_lik). CRPS of each tracked sequence against the simulated new newt of the same cell, one
# simulated value per draw, on the two scales. Squared error of the predicted mean of
# log10(d + 1): the posterior mean of the linear predictor in B, the mean of the simulated
# values in C and D (as at stage 3).
score_fold_run <- function(run, run_row, newt_names) {
  run_data <- run$data
  draws <- run$draws
  simulated_variable <- programs$simulated_variable[programs$program == run_row$program]
  left_out <- which(run_data$fold == run_row$fold)
  newt_rows <- list()
  for (newt_number in left_out) {
    slots <- newt_slots(run_data, newt_number)
    cell_number <- run_data$cell[newt_number]
    log_score <- log_mean_exp(draws[, sprintf("log_lik[%d]", newt_number)])
    crps_log10 <- 0
    crps_cm <- 0
    squared_error <- 0
    for (slot in slots$tracked) {
      observed_cm <- slots$distance[slot]
      observed_log10 <- log10(observed_cm + 1)
      simulated <- draws[, sprintf("%s[%d,%d]", simulated_variable, cell_number, slot)]
      if (run_row$program == "B") {
        sample_log10 <- simulated
        sample_cm <- 10^simulated - 1
        predicted_mean <- mean(draws[, sprintf("eta[%d]", cell_columns(cell_number)[slot])])
      } else {
        sample_cm <- simulated
        sample_log10 <- log10(simulated + 1)
        predicted_mean <- mean(sample_log10)
      }
      crps_log10 <- crps_log10 + crps_from_sample(sample_log10, observed_log10)
      crps_cm <- crps_cm + crps_from_sample(sample_cm, observed_cm)
      squared_error <- squared_error + (observed_log10 - predicted_mean)^2
    }
    newt_rows[[length(newt_rows) + 1]] <- tibble(
      model = run_row$model_name,
      fold = run_row$fold,
      newt = newt_names[newt_number],
      sequences = length(slots$tracked),
      log_score = log_score,
      crps_log10 = crps_log10,
      crps_cm = crps_cm,
      squared_error = squared_error
    )
  }
  bind_rows(newt_rows)
}

# WAIC and PSIS-LOO of a run on the full data, one term per newt (the density of its series
# with its effects integrated out): the two loo objects and the terms by newt.
information_criteria <- function(run, model_name, newt_names) {
  log_density <- run$draws[, vector_names("log_lik", seq_along(newt_names)), drop = FALSE]
  draws_per_chain <- nrow(log_density) / run$chains
  chain_of_draw <- rep(seq_len(run$chains), each = draws_per_chain)
  relative_efficiency <- loo::relative_eff(exp(log_density), chain_id = chain_of_draw)
  # loo warns when a Pareto k is high; the values are in the tables, by newt and in total.
  psis_loo <- suppressWarnings(loo::loo(log_density, r_eff = relative_efficiency))
  waic <- suppressWarnings(loo::waic(log_density))
  by_newt <- tibble(
    model = model_name,
    newt = newt_names,
    elpd_loo = psis_loo$pointwise[, "elpd_loo"],
    pareto_k = psis_loo$diagnostics$pareto_k,
    elpd_waic = waic$pointwise[, "elpd_waic"],
    p_waic = waic$pointwise[, "p_waic"]
  )
  totals <- tibble(
    model = model_name,
    elpd_waic = waic$estimates["elpd_waic", "Estimate"],
    p_waic = waic$estimates["p_waic", "Estimate"],
    waic = waic$estimates["waic", "Estimate"],
    newts_p_waic_above_0.4 = sum(by_newt$p_waic > 0.4),
    elpd_loo = psis_loo$estimates["elpd_loo", "Estimate"],
    se_elpd_loo = psis_loo$estimates["elpd_loo", "SE"],
    p_loo = psis_loo$estimates["p_loo", "Estimate"],
    looic = psis_loo$estimates["looic", "Estimate"],
    largest_pareto_k = max(by_newt$pareto_k),
    newts_pareto_k_above_0.7 = sum(by_newt$pareto_k > 0.7)
  )
  list(by_newt = by_newt, totals = totals)
}

# Replicated datasets (condition 3 of plan section 5) ----

# The data as a matrix of newts by slots, NA where the sequence was not tracked.
observed_distances <- function(run_data) {
  distances <- run_data$distance
  distances[run_data$tracked == 0] <- NA
  distances
}

# One replicated dataset from a draw of the full run: the same newts, NA at the same untracked
# hours. d_rep is written by Stan by newt and slot.
replicated_distances <- function(draws, draw_number, run_data) {
  newt_of_column <- rep(seq_len(run_data$J), times = run_data$T)
  slot_of_column <- rep(seq_len(run_data$T), each = run_data$J)
  replicate_names <- matrix_names("d_rep", newt_of_column, slot_of_column)
  distances <- matrix(draws[draw_number, replicate_names], run_data$J, run_data$T)
  distances[run_data$tracked == 0] <- NA
  distances
}

# T1 and T2 of a dataset (matrix of newts by slots, NA where untracked), with the two functions
# of R/01_functions.R that gave the observed values at stage 3.
predictive_statistics <- function(distances) {
  tracked_values <- distances[!is.na(distances)]
  series <- tibble(
    newt = rep(seq_len(nrow(distances)), times = ncol(distances)),
    slot = rep(seq_len(ncol(distances)), each = nrow(distances)),
    distance = as.vector(distances)
  )
  c(
    T1 = bimodality_coefficient(log10(tracked_values[tracked_values > 0])),
    T2 = lag1_autocorrelation(series)$value
  )
}

# Shares of zeros and of sequences above the threshold in the six cells and three windows of a
# dataset: a vector of 36 values, the 18 shares of zeros first, cell within window.
shares_by_cell_window <- function(distances, cell_of_newt, threshold_cm) {
  share_zero <- numeric()
  share_above <- numeric()
  for (window_name in reported_windows[1:3]) {
    for (cell_number in 1:6) {
      values <- distances[cell_of_newt == cell_number, window_slots[[window_name]]]
      share_zero <- c(share_zero, mean(values == 0, na.rm = TRUE))
      share_above <- c(share_above, mean(values > threshold_cm, na.rm = TRUE))
    }
  }
  c(share_zero, share_above)
}

# The bands of the share of sequences above the threshold, as in block Q of stage 2.
share_breaks <- c(-Inf, 0.2, 0.4, 0.6, 0.8, Inf)
share_labels <- c("0 to 0.2", "0.2 to 0.4", "0.4 to 0.6", "0.6 to 0.8", "0.8 to 1")

# SD of log10(d + 1) within each of the 132 cells (colour, cue, slot) against the share of its
# sequences above the threshold: the mean SD of the cells of each band (NA for a band with no
# cell), then the number of cells of each band. A vector of 10 values.
cell_sd_by_share <- function(distances, cell_of_newt, threshold_cm) {
  cell_sd <- numeric()
  cell_share <- numeric()
  for (cell_number in 1:6) {
    values <- distances[cell_of_newt == cell_number, , drop = FALSE]
    cell_sd <- c(cell_sd, apply(log10(values + 1), 2, sd, na.rm = TRUE))
    cell_share <- c(cell_share, colMeans(values > threshold_cm, na.rm = TRUE))
  }
  band <- cut(cell_share, share_breaks, labels = share_labels)
  mean_sd <- tapply(cell_sd, band, mean)
  cells <- table(band)
  c(as.vector(mean_sd), as.vector(cells))
}

# E4 and E5 from the posterior draws ----

# One row of a table of estimands: the labels and the summary of one vector of draws.
posterior_row <- function(step_name, estimand, symbol, colour, window_name, values) {
  labels <- tibble(
    step = step_name,
    estimand = estimand,
    symbol = symbol,
    colour = colour,
    window = window_name
  )
  bind_cols(labels, summarise_posterior(matrix(values, ncol = 1)))
}

# E4 of program C, by colour and window: the probability of a zero with and without cue (the
# newt intercept averaged out), their difference, and the ratio of the mean distances of the
# sequences that are not zeros.
posterior_e4_c <- function(draws) {
  e4_rows <- list()
  for (colour_number in 1:3) {
    colour_name <- colour_names[colour_number]
    for (window_name in reported_windows) {
      window_number <- match(window_name, reported_windows)
      zero_cue <- window_mean_of_cell(draws, "pi_zero", 2 * colour_number, window_name)
      zero_no_cue <- window_mean_of_cell(draws, "pi_zero", 2 * colour_number - 1, window_name)
      zero_difference <- draws[, sprintf("zero_difference[%d,%d]", colour_number, window_number)]
      positive_ratio <- draws[, sprintf("R_positive[%d,%d]", colour_number, window_number)]
      e4_rows[[length(e4_rows) + 1]] <- bind_rows(
        posterior_row(
          "C",
          "E4",
          "probability of a zero, with cue",
          colour_name,
          window_name,
          zero_cue
        ),
        posterior_row(
          "C",
          "E4",
          "probability of a zero, without cue",
          colour_name,
          window_name,
          zero_no_cue
        ),
        posterior_row(
          "C",
          "E4",
          "difference in the probability of a zero",
          colour_name,
          window_name,
          zero_difference
        ),
        posterior_row(
          "C",
          "E4",
          "ratio of mean distance when not a zero",
          colour_name,
          window_name,
          positive_ratio
        )
      )
    }
  }
  bind_rows(e4_rows)
}

# E4 of program D, by colour and window: the probability of the low state with and without
# cue (the newt intercept averaged out) and their difference; by colour, the ratio of the
# median distances of the active state, which does not change with the hour.
posterior_e4_d <- function(draws) {
  e4_rows <- list()
  for (colour_number in 1:3) {
    colour_name <- colour_names[colour_number]
    for (window_name in reported_windows) {
      window_number <- match(window_name, reported_windows)
      low_cue <- 1 - window_mean_of_cell(draws, "p_active", 2 * colour_number, window_name)
      low_no_cue <- 1 - window_mean_of_cell(draws, "p_active", 2 * colour_number - 1, window_name)
      low_difference <- draws[, sprintf("low_difference[%d,%d]", colour_number, window_number)]
      e4_rows[[length(e4_rows) + 1]] <- bind_rows(
        posterior_row(
          "D",
          "E4",
          "probability of the low state, with cue",
          colour_name,
          window_name,
          low_cue
        ),
        posterior_row(
          "D",
          "E4",
          "probability of the low state, without cue",
          colour_name,
          window_name,
          low_no_cue
        ),
        posterior_row(
          "D",
          "E4",
          "difference in the probability of the low state",
          colour_name,
          window_name,
          low_difference
        )
      )
    }
    active_ratio <- draws[, sprintf("R_active[%d]", colour_number)]
    e4_rows[[length(e4_rows) + 1]] <- posterior_row(
      "D",
      "E4",
      "ratio of the median distance in the active state",
      colour_name,
      "every hour",
      active_ratio
    )
  }
  bind_rows(e4_rows)
}

# E5: the parameters of the dependence within a newt, one row per parameter of the table
# given (columns step, scale, parameter, variable; variable is the name in the draws).
posterior_e5 <- function(draws, parameter_table) {
  parameter_table %>%
    select(step, scale, parameter) %>%
    bind_cols(summarise_posterior(draws[, parameter_table$variable, drop = FALSE]))
}
