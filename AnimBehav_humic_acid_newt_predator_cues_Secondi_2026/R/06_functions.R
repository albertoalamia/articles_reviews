# 06_functions.R — Secondi et al. 2026, Animal Behaviour (P003)
#
# Functions of stage 3 (notes/04_analysis_plan.md), sourced by R/06_fit_frequentist.R and by its
# worker processes. Nothing is read, fitted or written when this file is sourced.
#
# Contents: constants of the plan; estimands from cell means; design matrices; Gauss-Hermite
# nodes; covariance of a newt's series from a glmmTMB fit; fits of the normal part and of the
# zero part; draws of the parameters; cell means on the cm scale; scores for left-out newts.
# Needs  : dplyr, tibble, glmmTMB loaded by the calling script.

# Constants of the plan ----

# Section 1: colours, windows of slots ("late" is night and morning together, E3a).
colour_names <- c("clear", "medium", "dark")
window_slots <- list(
  "evening" = 1:8,
  "night" = 9:13,
  "morning" = 14:22,
  "whole run" = 1:22,
  "late" = 9:22
)
reported_windows <- c("evening", "night", "morning", "whole run")

# Section 4: percentile intervals at 95 %; 21 quadrature nodes; 2,000 simulated series per fold.
interval_probabilities <- c(0.025, 0.975)
quadrature_nodes <- 21
simulated_series <- 2000

# A standard deviation of a random term estimated below this value is at the boundary: its
# parameter (a log SD) has no usable standard error, and it is held at its estimate in the draws
# (plan section 7, 2026-11-30).
boundary_sd <- 1e-3

# The paper's name of each slot: 1500 is 15:30-16:00, ..., 1200 is 12:30-13:00.
slot_hours <- sprintf("%02d00", c(15:23, 0:12))

# The 132 cells (colour, cue, slot): one row per cell mean m_cf(t). Every matrix of cell means
# has its columns in this order. cell is 1 to 6: clear, medium, dark; no fish before fish.
cell_grid <- expand.grid(
  slot = 1:22,
  fish = c("no fish", "fish"),
  colour = colour_names,
  stringsAsFactors = FALSE
)
cell_grid <- tibble::as_tibble(cell_grid)
cell_grid$cell <- rep(1:6, each = 22)

# Position in cell_grid of each (colour, cue, slot).
cell_slot_index <- function(colour, fish, slot) {
  grid_keys <- paste(cell_grid$colour, cell_grid$fish, cell_grid$slot)
  match(paste(colour, fish, slot), grid_keys)
}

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
# Without draws (a fit whose parameters could not be drawn) the interval is missing.
summarise_columns <- function(values) {
  draws <- values[-1, , drop = FALSE]
  if (nrow(draws) == 0) {
    no_interval <- tibble(
      estimate = values[1, ],
      lower = NA_real_,
      upper = NA_real_,
      draws_not_finite = NA_real_
    )
    return(no_interval)
  }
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

# The three tables of estimands of one step, from its matrix of cell means: E1, E2, E3a; the
# ratio by hour; the hour at which the ratio is lowest. raw_cell_means is the one-row matrix of
# the raw means, whose estimands are put beside the model's.
estimand_tables <- function(cell_means, step_name, raw_cell_means) {
  step_estimands <- compute_estimands(cell_means)
  raw_estimands <- compute_estimands(raw_cell_means)
  estimands <- step_estimands$labels %>%
    mutate(step = step_name, .before = 1) %>%
    bind_cols(summarise_columns(step_estimands$values)) %>%
    mutate(raw = raw_estimands$values[1, ])

  hourly <- lapply(colour_names, hourly_estimands, cell_means = cell_means)
  hourly_raw <- lapply(colour_names, cue_ratio_by_hour, cell_means = raw_cell_means)
  names(hourly) <- colour_names
  ratio_rows <- lapply(hourly, function(one_colour) one_colour$ratio)
  deepest_rows <- lapply(hourly, function(one_colour) one_colour$deepest)
  ratio_by_hour <- bind_rows(ratio_rows) %>%
    mutate(step = step_name, .before = 1) %>%
    mutate(raw = unlist(lapply(hourly_raw, as.vector)))

  # Pr(t* in dark water earlier than in clear water), over the draws; ties are not earlier.
  deepest_dark <- hourly[["dark"]]$deepest_hour[-1]
  deepest_clear <- hourly[["clear"]]$deepest_hour[-1]
  share_dark_earlier <- mean(deepest_dark < deepest_clear)
  deepest_hour <- bind_rows(deepest_rows) %>%
    mutate(step = step_name, .before = 1) %>%
    mutate(
      raw = sapply(hourly_raw, which.min) - 1,
      share_draws_dark_earlier_than_clear = ifelse(colour == "dark", share_dark_earlier, NA)
    )
  list(estimands = estimands, ratio_by_hour = ratio_by_hour, deepest_hour = deepest_hour)
}

# Design matrices ----

# One spline term above a knot: (t - knot) where positive, 0 otherwise.
hinge <- function(hours, knot) {
  pmax(hours - knot, 0)
}

# A linear spline basis over the 22 slots: 1, t, and one hinge per knot. One row per slot.
linear_spline_basis <- function(knots) {
  hours <- 0:21
  hinge_columns <- lapply(knots, hinge, hours = hours)
  cbind(1, hours, do.call(cbind, hinge_columns))
}

# The design matrix of mean structure M3 for given rows, from a basis with one row per slot:
# the basis times the indicator of each colour (alpha), of the cue (gamma), and of the cue in
# medium and in dark water (delta). Columns are named <block>_0, <block>_1, ...
build_design <- function(basis_by_slot, colour, fish, slot) {
  basis_rows <- basis_by_slot[slot, , drop = FALSE]
  has_cue <- as.numeric(fish == "fish")
  indicators <- list(
    alpha_clear = as.numeric(colour == "clear"),
    alpha_medium = as.numeric(colour == "medium"),
    alpha_dark = as.numeric(colour == "dark"),
    gamma = has_cue,
    delta_medium = has_cue * as.numeric(colour == "medium"),
    delta_dark = has_cue * as.numeric(colour == "dark")
  )
  blocks <- list()
  for (block_name in names(indicators)) {
    block <- basis_rows * indicators[[block_name]]
    colnames(block) <- paste0(block_name, "_", seq_len(ncol(block)) - 1)
    blocks[[block_name]] <- block
  }
  do.call(cbind, blocks)
}

# The columns of the M3 design that a mean structure uses (plan section 3).
structure_columns <- function(column_names, structure) {
  is_alpha <- grepl("^alpha", column_names)
  is_gamma <- grepl("^gamma", column_names)
  is_delta_level <- grepl("^delta_.*_0$", column_names)
  if (structure == "M0") {
    return(is_alpha)
  }
  if (structure == "M1") {
    return(is_alpha | is_gamma)
  }
  if (structure == "M2") {
    return(is_alpha | is_gamma | is_delta_level)
  }
  rep(TRUE, length(column_names))
}

# Gauss-Hermite quadrature ----

# Nodes and weights for the integral of a function against the standard normal density
# (Golub and Welsch: eigenvalues of the Jacobi matrix of the Hermite polynomials).
gauss_hermite <- function(number_of_nodes) {
  jacobi <- matrix(0, number_of_nodes, number_of_nodes)
  off_diagonal <- sqrt(seq_len(number_of_nodes - 1))
  above <- cbind(seq_len(number_of_nodes - 1), 2:number_of_nodes)
  below <- cbind(2:number_of_nodes, seq_len(number_of_nodes - 1))
  jacobi[above] <- off_diagonal
  jacobi[below] <- off_diagonal
  decomposition <- eigen(jacobi, symmetric = TRUE)
  list(nodes = decomposition$values, weights = decomposition$vectors[1, ]^2)
}
quadrature <- gauss_hermite(quadrature_nodes)

# Model specifications ----

# One model of the normal part. step: A, B or C. response: "log10" (log10(d + 1), all tracked
# sequences) or "ln" (ln d, sequences with d > 0). mean: the name of a design matrix. random:
# "authors", "R0" to "R3", or "R1_site_day". covariance: "us" or "diag" for the random slopes
# of R2 and R3. number: used only to give each model its own stream of simulated series.
model_spec <- function(
  name,
  step,
  response,
  mean,
  random,
  number,
  covariance = "us",
  family = "gaussian",
  extra_fixed = ""
) {
  list(
    name = name,
    step = step,
    response = response,
    mean = mean,
    random = random,
    number = number,
    covariance = covariance,
    family = family,
    extra_fixed = extra_fixed
  )
}

# The random part of a model as glmmTMB writes it.
random_formula <- function(random, covariance) {
  slopes <- "1 + t + hinge_off + hinge_on | newt"
  if (covariance == "diag") {
    slopes_term <- paste0("diag(", slopes, ")")
  } else {
    slopes_term <- paste0("(", slopes, ")")
  }
  ar1_term <- "ar1(0 + slot_f | newt)"
  switch(
    random,
    "authors" = "(1 | arena) + (1 | site / newt)",
    "R0" = "(1 | newt)",
    "R1" = paste("(1 | newt) +", ar1_term),
    "R2" = slopes_term,
    "R3" = paste(slopes_term, "+", ar1_term),
    "R1_site_day" = paste("(1 | newt) +", ar1_term, "+ (1 | site) + (1 | test_day)")
  )
}

# What each covariance parameter of glmmTMB (theta) is, in the order of the random terms.
theta_roles <- function(random, covariance) {
  if (covariance == "diag") {
    slope_roles <- rep("newt_log_sd", 4)
  } else {
    slope_roles <- c(rep("newt_log_sd", 4), rep("newt_correlation", 6))
  }
  ar1_roles <- c("ar1_log_sd", "ar1_rho")
  switch(
    random,
    "authors" = c("other_log_sd", "newt_log_sd", "other_log_sd"),
    "R0" = "newt_log_sd",
    "R1" = c("newt_log_sd", ar1_roles),
    "R2" = slope_roles,
    "R3" = c(slope_roles, ar1_roles),
    "R1_site_day" = c("newt_log_sd", ar1_roles, "other_log_sd", "other_log_sd")
  )
}

# Covariance of a newt's series ----

# An unstructured covariance matrix from glmmTMB's parameters: the log SDs, then the elements
# below the diagonal of a unit lower-triangular matrix L, row by row; the correlation matrix is
# L L' rescaled to a unit diagonal. Checked against VarCorr() by check_parts_against_fit().
unstructured_covariance <- function(log_sds, correlation_parameters) {
  dimension <- length(log_sds)
  upper_filled <- diag(dimension)
  upper_filled[upper.tri(upper_filled)] <- correlation_parameters
  lower_factor <- t(upper_filled)
  product <- lower_factor %*% t(lower_factor)
  scale <- 1 / sqrt(diag(product))
  correlation <- product * outer(scale, scale)
  standard_deviations <- exp(log_sds)
  correlation * outer(standard_deviations, standard_deviations)
}

# The pieces of the covariance from one vector of theta: the covariance matrix of the newt's
# random effects (1 x 1, or 4 x 4 over the spline terms), the variance of any other random
# intercept (arena, site, test day), and the SD and correlation of the AR(1) term.
theta_to_parts <- function(theta, roles) {
  newt_log_sds <- theta[roles == "newt_log_sd"]
  correlation_parameters <- theta[roles == "newt_correlation"]
  if (length(correlation_parameters) > 0) {
    newt_covariance <- unstructured_covariance(newt_log_sds, correlation_parameters)
  } else {
    newt_covariance <- diag(exp(2 * newt_log_sds), nrow = length(newt_log_sds))
  }
  other_variance <- sum(exp(2 * theta[roles == "other_log_sd"]))
  if (any(roles == "ar1_log_sd")) {
    ar1_sd <- exp(theta[roles == "ar1_log_sd"])
    rho_parameter <- theta[roles == "ar1_rho"]
    ar1_correlation <- rho_parameter / sqrt(1 + rho_parameter^2)
  } else {
    ar1_sd <- 0
    ar1_correlation <- 0
  }
  list(
    newt_covariance = newt_covariance,
    other_variance = other_variance,
    ar1_sd = unname(ar1_sd),
    ar1_correlation = unname(ar1_correlation)
  )
}

# Variance of the random terms at each slot, without the residual: z(t)' D z(t), the other
# intercepts and the AR(1) variance. random_basis has one row per slot.
latent_variance_by_slot <- function(parts, random_basis) {
  basis_used <- random_basis[, seq_len(ncol(parts$newt_covariance)), drop = FALSE]
  newt_variance <- rowSums((basis_used %*% parts$newt_covariance) * basis_used)
  newt_variance + parts$other_variance + parts$ar1_sd^2
}

# Covariance matrix of the series of a new newt at the given slots:
# Z D Z' + other intercepts + AR(1) + residual.
series_covariance <- function(parts, slots, random_basis) {
  basis_used <- random_basis[slots, seq_len(ncol(parts$newt_covariance)), drop = FALSE]
  hours_apart <- abs(outer(slots, slots, "-"))
  basis_used %*% parts$newt_covariance %*% t(basis_used) +
    parts$other_variance +
    parts$ar1_sd^2 * parts$ar1_correlation^hours_apart +
    diag(parts$residual_sd^2, length(slots))
}

# Fits ----

# Evaluate a fit and return it with the warnings it raised (a worker process cannot write to an
# object of the main process).
fit_with_warnings <- function(expression_to_run) {
  warnings_raised <- character()
  fit <- withCallingHandlers(
    expression_to_run,
    warning = function(warning_raised) {
      warnings_raised <<- c(warnings_raised, conditionMessage(warning_raised))
      invokeRestart("muffleWarning")
    }
  )
  list(fit = fit, warnings = warnings_raised)
}

# Fit the normal part of one model by maximum likelihood. rows: one row per sequence; design:
# the matrix of the mean structure for the same rows. Returns the fit, its warnings, and what
# is needed to read its parameters.
fit_normal_part <- function(spec, rows, design) {
  if (spec$response == "ln" || spec$family == "gamma") {
    is_used <- rows$distance > 0
  } else {
    is_used <- rep(TRUE, nrow(rows))
  }
  model_data <- rows[is_used, ]
  model_data$newt <- factor(model_data$newt)
  model_data$site <- factor(model_data$site)
  model_data$arena <- factor(model_data$arena)
  model_data$test_day <- factor(model_data$test_day)
  model_data$X <- design[is_used, , drop = FALSE]
  if (spec$family == "gamma") {
    model_data$y <- model_data$distance
    model_family <- Gamma(link = "log")
  } else if (spec$response == "ln") {
    model_data$y <- log(model_data$distance)
    model_family <- gaussian()
  } else {
    model_data$y <- log10(model_data$distance + 1)
    model_family <- gaussian()
  }
  formula_text <- paste(
    "y ~ 0 + X",
    spec$extra_fixed,
    "+",
    random_formula(spec$random, spec$covariance)
  )
  fitted <- fit_with_warnings(
    glmmTMB(as.formula(formula_text), family = model_family, data = model_data)
  )
  fit <- fitted$fit

  # The pieces of the covariance at the estimate; the residual SD is on the scale of y (0 for
  # the gamma model, whose spread around the conditional mean is not a normal residual).
  parameter_names <- names(fit$fit$par)
  roles <- theta_roles(spec$random, spec$covariance)
  theta <- fit$fit$par[parameter_names == "theta"]
  stopifnot(length(theta) == length(roles))
  parts <- theta_to_parts(theta, roles)
  if (spec$family == "gaussian") {
    parts$residual_sd <- sigma(fit)
  } else {
    parts$residual_sd <- 0
  }
  list(
    spec = spec,
    fit = fit,
    warnings = fitted$warnings,
    roles = roles,
    parts = parts,
    design_columns = ncol(design),
    coefficients = fixef(fit)$cond[seq_len(ncol(design))],
    rows_used = sum(is_used),
    converged = fit$fit$convergence == 0,
    pd_hessian = isTRUE(fit$sdr$pdHess),
    loglik = -fit$fit$objective
  )
}

# Is the reading of theta right? The pieces at the estimate against glmmTMB's own VarCorr():
# the variance of the random intercepts, the newt's covariance matrix, the AR(1) SD and
# correlation. Largest absolute difference; it must be negligible.
check_parts_against_fit <- function(fitted) {
  variance_terms <- VarCorr(fitted$fit)$cond
  term_sizes <- sapply(variance_terms, ncol)
  is_ar1 <- term_sizes == 22
  differences <- 0
  intercept_variances <- sapply(variance_terms[!is_ar1], function(term) term[1, 1])
  intercept_here <- fitted$parts$newt_covariance[1, 1] + fitted$parts$other_variance
  differences <- c(differences, sum(intercept_variances) - intercept_here)
  is_slopes <- term_sizes == 4
  if (any(is_slopes)) {
    slopes_reported <- variance_terms[[which(is_slopes)]]
    differences <- c(differences, as.vector(slopes_reported - fitted$parts$newt_covariance))
  }
  if (any(is_ar1)) {
    ar1_reported <- variance_terms[[which(is_ar1)]]
    differences <- c(
      differences,
      attr(ar1_reported, "stddev")[1] - fitted$parts$ar1_sd,
      attr(ar1_reported, "correlation")[1, 2] - fitted$parts$ar1_correlation
    )
  }
  max(abs(differences))
}

# Fit the zero part of step C: Bernoulli with a logit link for "the distance is 0", a random
# intercept per newt. terms: "additive" (colour + cue + t / 10, the plan) or "interaction"
# (colour x cue, sensitivity e).
fit_zero_part <- function(rows, terms = "additive") {
  model_data <- rows
  model_data$newt <- factor(model_data$newt)
  if (terms == "additive") {
    fixed_formula <- ~ colour_f + cue + t10
  } else {
    fixed_formula <- ~ colour_f * cue + t10
  }
  model_formula <- update(fixed_formula, is_zero ~ . + (1 | newt))
  fitted <- fit_with_warnings(
    glmmTMB(model_formula, family = binomial(), data = model_data)
  )
  fit <- fitted$fit
  list(
    fit = fit,
    warnings = fitted$warnings,
    fixed_formula = fixed_formula,
    roles = "newt_log_sd",
    coefficients = fixef(fit)$cond,
    newt_sd = exp(unname(fit$fit$par[names(fit$fit$par) == "theta"])),
    rows_used = nrow(model_data),
    converged = fit$fit$convergence == 0,
    pd_hessian = isTRUE(fit$sdr$pdHess),
    loglik = -fit$fit$objective
  )
}

# Draws of the parameters ----

# Sets of parameters of a fit: the estimate in the first row, then draws from the multivariate
# normal of all parameters (plan section 4). A random-term SD at the boundary is held at its
# estimate, with the correlation parameters that go with it. If the covariance matrix cannot be
# used, only the estimate is returned and the status says why.
draw_parameter_sets <- function(fit, roles, number_of_draws, seed) {
  estimate <- fit$fit$par
  is_theta <- names(estimate) == "theta"
  theta <- estimate[is_theta]

  # Which covariance parameters are held.
  is_log_sd <- roles %in% c("newt_log_sd", "other_log_sd", "ar1_log_sd")
  theta_held <- is_log_sd & exp(theta) < boundary_sd
  ar1_held <- any(theta_held & roles == "ar1_log_sd")
  newt_held <- any(theta_held & roles == "newt_log_sd")
  theta_held[roles == "ar1_rho"] <- ar1_held
  theta_held[roles == "newt_correlation"] <- newt_held
  is_drawn <- rep(TRUE, length(estimate))
  is_drawn[is_theta] <- !theta_held

  covariance <- suppressWarnings(try(vcov(fit, full = TRUE), silent = TRUE))
  usable <- !inherits(covariance, "try-error") && all(is.finite(covariance))
  drawn_values <- NULL
  if (usable) {
    set.seed(seed)
    drawn_values <- try(
      MASS::mvrnorm(
        number_of_draws,
        mu = estimate[is_drawn],
        Sigma = covariance[is_drawn, is_drawn]
      ),
      silent = TRUE
    )
    usable <- !inherits(drawn_values, "try-error")
  }
  if (!usable) {
    no_draws <- list(
      sets = matrix(estimate, nrow = 1),
      parameters_held = sum(!is_drawn),
      status = "no draws: the covariance matrix of the parameters cannot be used"
    )
    return(no_draws)
  }
  draws <- matrix(estimate, nrow = number_of_draws, ncol = length(estimate), byrow = TRUE)
  draws[, is_drawn] <- drawn_values
  list(
    sets = rbind(estimate, draws),
    parameters_held = sum(!is_drawn),
    status = sprintf("%d draws, %d parameters held", number_of_draws, sum(!is_drawn))
  )
}

# Cell means on the cm scale ----

# The normal part over the sets of parameters: the linear predictor of the 132 cells and the
# variance around it at each of them (residual included for a normal model), plus the
# dependence parameters of E5. grid_design: the design of the 132 cells; random_basis: one row
# per slot.
normal_part_over_sets <- function(parameter_sets, fitted, grid_design, random_basis) {
  parameter_names <- names(fitted$fit$fit$par)
  is_theta <- parameter_names == "theta"
  coefficient_sets <- parameter_sets[, seq_len(fitted$design_columns), drop = FALSE]
  linear_predictor <- coefficient_sets %*% t(grid_design)
  if (fitted$spec$family == "gaussian") {
    residual_sd <- exp(parameter_sets[, parameter_names == "betadisp"])
  } else {
    residual_sd <- rep(0, nrow(parameter_sets))
  }
  theta_sets <- parameter_sets[, is_theta, drop = FALSE]
  variance_by_slot <- matrix(NA_real_, nrow(parameter_sets), 22)
  dependence <- matrix(NA_real_, nrow(parameter_sets), 4)
  colnames(dependence) <- c("newt_sd", "ar1_sd", "ar1_correlation", "residual_sd")
  for (set_number in seq_len(nrow(parameter_sets))) {
    parts <- theta_to_parts(theta_sets[set_number, ], fitted$roles)
    latent_variance <- latent_variance_by_slot(parts, random_basis)
    variance_by_slot[set_number, ] <- latent_variance + residual_sd[set_number]^2
    dependence[set_number, ] <- c(
      sqrt(parts$newt_covariance[1, 1] + parts$other_variance),
      parts$ar1_sd,
      parts$ar1_correlation,
      residual_sd[set_number]
    )
  }
  list(
    linear_predictor = linear_predictor,
    variance = variance_by_slot[, cell_grid$slot, drop = FALSE],
    dependence = dependence
  )
}

# Step B (plan 3b.2): m = 10^eta * exp((ln 10)^2 v^2 / 2) - 1.
cell_means_log10 <- function(normal_part) {
  10^normal_part$linear_predictor * exp(0.5 * log(10)^2 * normal_part$variance) - 1
}

# Mean distance of a sequence that is not a zero, step C: exp(eta + v^2 / 2).
positive_means_ln <- function(normal_part) {
  exp(normal_part$linear_predictor + 0.5 * normal_part$variance)
}

# Probability of a zero for a new newt in each of the 132 cells, over the sets of parameters of
# the zero part: the inverse logit averaged over the newt effect by quadrature.
zero_probability_over_sets <- function(parameter_sets, zero_fitted, zero_grid_design) {
  number_of_coefficients <- length(zero_fitted$coefficients)
  coefficient_sets <- parameter_sets[, seq_len(number_of_coefficients), drop = FALSE]
  newt_sd <- exp(parameter_sets[, number_of_coefficients + 1])
  linear_predictor <- coefficient_sets %*% t(zero_grid_design)
  probability <- matrix(0, nrow(linear_predictor), ncol(linear_predictor))
  for (node_number in seq_along(quadrature$nodes)) {
    shifted <- linear_predictor + newt_sd * quadrature$nodes[node_number]
    probability <- probability + quadrature$weights[node_number] * plogis(shifted)
  }
  probability
}

# Scores for left-out newts ----

# Log density of a multivariate normal vector.
multivariate_normal_log_density <- function(values, means, covariance) {
  upper_factor <- chol(covariance)
  standardised <- backsolve(upper_factor, values - means, transpose = TRUE)
  -0.5 * length(values) * log(2 * pi) - sum(log(diag(upper_factor))) - 0.5 * sum(standardised^2)
}

# Log probability of a newt's sequence of zeros and non-zeros under the zero part, the newt
# effect integrated out by quadrature.
zero_part_log_score <- function(is_zero, linear_predictor, newt_sd) {
  node_log_probability <- numeric(length(quadrature$nodes))
  for (node_number in seq_along(quadrature$nodes)) {
    shifted <- linear_predictor + newt_sd * quadrature$nodes[node_number]
    log_terms <- ifelse(
      is_zero,
      plogis(shifted, log.p = TRUE),
      plogis(shifted, lower.tail = FALSE, log.p = TRUE)
    )
    node_log_probability[node_number] <- sum(log_terms)
  }
  largest <- max(node_log_probability)
  largest + log(sum(quadrature$weights * exp(node_log_probability - largest)))
}

# Continuous ranked probability score of one observation against a sample of the predictive
# distribution: E|X - y| - E|X - X'| / 2, the second term from the sorted sample.
crps_from_sample <- function(simulated, observed) {
  sample_size <- length(simulated)
  sorted <- sort(simulated)
  half_spread <- sum((2 * seq_len(sample_size) - sample_size - 1) * sorted) / sample_size^2
  mean(abs(simulated - observed)) - half_spread
}

# Simulated series of new newts of one cell under the normal part: a matrix with one row per
# simulated newt and one column per slot.
simulate_normal_series <- function(cell_linear_predictor, covariance_22) {
  upper_factor <- chol(covariance_22)
  standard_normal <- matrix(rnorm(simulated_series * 22), simulated_series, 22)
  deviations <- standard_normal %*% upper_factor
  sweep(deviations, 2, cell_linear_predictor, "+")
}

# Score one model on one fold. training and test: the rows; the designs are those of the mean
# structure for the same rows; analysis holds the grids. zero_part: the zero part fitted on the
# training rows (step C only). Returns one row per left-out newt.
score_model_on_fold <- function(
  spec,
  fold_number,
  training,
  test,
  design_training,
  design_test,
  analysis,
  zero_part
) {
  fitted <- fit_normal_part(spec, training, design_training)
  grid_design <- analysis$grid_designs[[spec$mean]]
  grid_linear_predictor <- as.vector(grid_design %*% fitted$coefficients)
  covariance_22 <- series_covariance(fitted$parts, 1:22, analysis$random_basis)
  is_two_part <- spec$response == "ln"

  # Simulated series of new newts, by cell, on the two scales of the CRPS.
  set.seed(analysis$simulation_seed + 1000 * fold_number + spec$number)
  simulated_log10 <- list()
  simulated_cm <- list()
  for (cell_number in 1:6) {
    in_cell <- analysis$grid$cell == cell_number
    normal_series <- simulate_normal_series(grid_linear_predictor[in_cell], covariance_22)
    if (is_two_part) {
      newt_effect <- rnorm(simulated_series, 0, zero_part$newt_sd)
      zero_probability <- plogis(outer(newt_effect, zero_part$grid_linear_predictor[in_cell], "+"))
      uniform <- matrix(runif(simulated_series * 22), simulated_series, 22)
      distance_cm <- ifelse(uniform < zero_probability, 0, exp(normal_series))
      simulated_cm[[cell_number]] <- distance_cm
      simulated_log10[[cell_number]] <- log10(distance_cm + 1)
    } else {
      simulated_log10[[cell_number]] <- normal_series
      simulated_cm[[cell_number]] <- 10^normal_series - 1
    }
  }

  # One row per left-out newt.
  test_linear_predictor <- as.vector(design_test %*% fitted$coefficients)
  newt_rows <- list()
  for (newt_name in unique(test$newt)) {
    is_newt <- test$newt == newt_name
    newt_data <- test[is_newt, ]
    newt_linear_predictor <- test_linear_predictor[is_newt]
    cell_number <- newt_data$cell[1]

    # Log score: the joint density of the newt's series, random effects integrated out.
    if (is_two_part) {
      is_positive <- newt_data$distance > 0
      positive_slots <- newt_data$slot[is_positive]
      positive_log_density <- 0
      if (any(is_positive)) {
        positive_log_density <- multivariate_normal_log_density(
          log(newt_data$distance[is_positive]),
          newt_linear_predictor[is_positive],
          series_covariance(fitted$parts, positive_slots, analysis$random_basis)
        )
      }
      # From the density of ln d to the density of d.
      jacobian <- -sum(log(newt_data$distance[is_positive]))
      zero_log_score <- zero_part_log_score(
        newt_data$is_zero,
        zero_part$test_linear_predictor[is_newt],
        zero_part$newt_sd
      )
      log_score <- positive_log_density + jacobian + zero_log_score
    } else {
      log_score <- multivariate_normal_log_density(
        log10(newt_data$distance + 1),
        newt_linear_predictor,
        series_covariance(fitted$parts, newt_data$slot, analysis$random_basis)
      )
    }

    # CRPS of each sequence, and the error of the predicted mean on the log10(d + 1) scale.
    crps_log10 <- 0
    crps_cm <- 0
    squared_error <- 0
    for (row_number in seq_len(nrow(newt_data))) {
      slot <- newt_data$slot[row_number]
      observed_cm <- newt_data$distance[row_number]
      observed_log10 <- log10(observed_cm + 1)
      sample_log10 <- simulated_log10[[cell_number]][, slot]
      sample_cm <- simulated_cm[[cell_number]][, slot]
      crps_log10 <- crps_log10 + crps_from_sample(sample_log10, observed_log10)
      crps_cm <- crps_cm + crps_from_sample(sample_cm, observed_cm)
      if (is_two_part) {
        predicted_mean <- mean(sample_log10)
      } else {
        predicted_mean <- newt_linear_predictor[row_number]
      }
      squared_error <- squared_error + (observed_log10 - predicted_mean)^2
    }
    newt_rows[[length(newt_rows) + 1]] <- tibble(
      model = spec$name,
      fold = fold_number,
      newt = newt_name,
      sequences = nrow(newt_data),
      log_score = log_score,
      crps_log10 = crps_log10,
      crps_cm = crps_cm,
      squared_error = squared_error,
      converged = fitted$converged,
      pd_hessian = fitted$pd_hessian
    )
  }
  list(
    rows = bind_rows(newt_rows),
    warnings = paste0(spec$name, ", fold ", fold_number, ": ", fitted$warnings)
  )
}

# Score every model of a list on one fold: fit each on the newts outside the fold, score the
# newts inside it. Returns the rows of all models and the warnings of the fits.
score_fold <- function(fold_number, specs, analysis) {
  rows <- analysis$rows
  is_test <- rows$fold == fold_number
  training <- rows[!is_test, ]
  test <- rows[is_test, ]
  fold_warnings <- character()

  # The zero part of step C, fitted once per fold.
  zero_part <- NULL
  steps <- sapply(specs, function(spec) spec$step)
  if (any(steps == "C")) {
    zero_fitted <- fit_zero_part(training, "additive")
    zero_part <- list(
      newt_sd = zero_fitted$newt_sd,
      grid_linear_predictor = as.vector(analysis$zero_grid_design %*% zero_fitted$coefficients),
      test_linear_predictor = as.vector(
        analysis$zero_design[is_test, , drop = FALSE] %*% zero_fitted$coefficients
      )
    )
    zero_warnings <- paste0("C zero part, fold ", fold_number, ": ", zero_fitted$warnings)
    fold_warnings <- c(fold_warnings, zero_warnings[length(zero_fitted$warnings) > 0])
  }

  score_rows <- list()
  for (spec in specs) {
    design <- analysis$designs[[spec$mean]]
    scored <- score_model_on_fold(
      spec,
      fold_number,
      training,
      test,
      design[!is_test, , drop = FALSE],
      design[is_test, , drop = FALSE],
      analysis,
      zero_part
    )
    score_rows[[length(score_rows) + 1]] <- scored$rows
    has_warnings <- !grepl(": $", scored$warnings)
    fold_warnings <- c(fold_warnings, scored$warnings[has_warnings])
  }
  list(rows = bind_rows(score_rows), warnings = fold_warnings)
}

# Difference between two models in a score, paired over the newts: the sum over newts of
# (first - second), and its standard error, sqrt(n) times the SD of the differences.
paired_difference <- function(scores_by_newt, first_model, second_model, score_column) {
  first <- scores_by_newt[scores_by_newt$model == first_model, ]
  second <- scores_by_newt[scores_by_newt$model == second_model, ]
  second <- second[match(first$newt, second$newt), ]
  stopifnot(nrow(first) == 53, !anyNA(second$newt))
  differences <- first[[score_column]] - second[[score_column]]
  tibble(
    first = first_model,
    second = second_model,
    score = score_column,
    difference = sum(differences),
    se = sqrt(length(differences)) * sd(differences)
  )
}
