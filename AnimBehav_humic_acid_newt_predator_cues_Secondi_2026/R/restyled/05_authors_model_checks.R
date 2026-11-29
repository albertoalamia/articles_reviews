# 05_authors_model_checks.R — Secondi et al. 2026, Animal Behaviour (P003)
#
# Restyled copy of R/05_authors_model_checks.R (R style of the root CLAUDE.md, 2026-11-29): the
# same computations, tables and figures, written one statement per line with named objects.
#
# Stage 2, second part: checks on the authors' two models as refitted by R/04_reproduce_authors.R
# (distance on the public dataset; time moving with the 72 zeros restored, the copy that
# reproduces the Results). STATUS 2026-11-27 (night), point (a):
#   N. shape of the response and of the residuals (the DHARMa tests the script calls);
#   O. residual autocorrelation within newt; an AR(1) term added to the authors' model;
#   P. overfitting: the 132-mean model against the model without the three-way term and the
#      additive model, by AIC, BIC and prediction of newts left out;
#   Q. (added after the first run, on what the residual figure showed) two activity states:
#      sequences below and above a fixed cut, residual SD by fitted value, persistence, the cue.
# The reduced models are the authors' own nested models, not a proposal: stage 3 has its own plan.
#
# Inputs : data/derived/sequences.csv
# Outputs: output/tables/checks_*.csv, output/tables/checks_summary.csv,
#          output/figures/authors_distance_residuals.png, authors_residual_acf.png,
#          authors_distance_by_cell.png
# Run    : Rscript AnimBehav_humic_acid_newt_predator_cues_Secondi_2026/R/restyled/05_authors_model_checks.R
#          (159 + 30 refits for the cross-validation, on parallel worker processes: about
#          six minutes with one, less with several; P003_CORES sets their number)

library(dplyr)
library(tidyr)
library(readr)
library(glmmTMB)
library(DHARMa)
library(parallel)

# Paths and helpers ----

article_dir <- here::here("AnimBehav_humic_acid_newt_predator_cues_Secondi_2026")

# Scratch runs redirect the folders with the environment variables.
derived_dir <- Sys.getenv("P003_DERIVED", file.path(article_dir, "data/derived"))
tables_dir <- Sys.getenv("P003_TABLES", file.path(article_dir, "output/tables"))
figures_dir <- Sys.getenv("P003_FIGURES", file.path(article_dir, "output/figures"))

# Number of processes for the cross-validation (block P); P003_CORES=1 runs it serially.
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

# Warnings raised by the model fits, each with the label of its model.
fit_warnings <- character()

# Skewness and kurtosis of a vector.
skewness <- function(values) {
  mean((values - mean(values))^3) / sd(values)^3
}
kurtosis <- function(values) {
  mean((values - mean(values))^4) / mean((values - mean(values))^2)^2
}

# The seed fixes the DHARMa simulations and the folds of newts.
set.seed(20261128)

# The sequences, with the authors' variable names ----

sequences <- read_csv(file.path(derived_dir, "sequences.csv"), show_col_types = FALSE) %>%
  mutate(
    SiteID = factor(site),
    NewtID = factor(newt),
    Arena = factor(arena),
    Trial = factor(slot, levels = 1:22),
    ColorT = factor(colour, levels = c("clear", "medium", "dark")),
    FishT = factor(fish, levels = c("fish", "no fish"))
  )

# Distance on the public dataset; time moving with the 72 zeros restored.
distance_data <- sequences %>%
  filter(!is.na(distance)) %>%
  mutate(y = log10(distance + 1))
moving_data <- sequences %>%
  filter(!is.na(moving_zeros_restored)) %>%
  mutate(y = moving_zeros_restored / 1800)

# The authors' model and its two reduced versions ----

random_part <- "(1|Arena)+(1|SiteID/NewtID)"
three_way_part <- "ColorT*FishT*Trial"
two_way_part <- "ColorT*FishT+ColorT*Trial+FishT*Trial"
additive_part <- "ColorT+FishT+Trial"
fixed_parts <- c(
  "three-way (authors' model)" = three_way_part,
  "two-way interactions only" = two_way_part,
  "additive" = additive_part
)
ar1_term <- "+ ar1(Trial + 0 | NewtID)"

# Fit y ~ fixed part + the authors' random intercepts (+ an extra term when one is given).
# Returns the fit and the warnings it raised, labelled; the warnings are not printed.
fit_with_warnings <- function(fixed_part, data, family, extra_term = "", label = fixed_part) {
  model_formula <- as.formula(paste("y ~", fixed_part, "+", random_part, extra_term))
  warnings_raised <- character()
  model_fit <- withCallingHandlers(
    glmmTMB(model_formula, family = family, data = data),
    warning = function(warning_raised) {
      warning_text <- paste0(label, ": ", conditionMessage(warning_raised))
      warnings_raised <<- c(warnings_raised, warning_text)
      invokeRestart("muffleWarning")
    }
  )
  list(fit = model_fit, warnings = warnings_raised)
}

# The same, for the fits made one after the other: the warnings go to fit_warnings and the
# fit is returned.
fit_model <- function(fixed_part, data, family, extra_term = "", label = fixed_part) {
  fit_result <- fit_with_warnings(fixed_part, data, family, extra_term, label)
  fit_warnings <<- c(fit_warnings, fit_result$warnings)
  fit_result$fit
}

# Log-likelihood at the optimum and number of parameters, from the optimiser.
log_likelihood <- function(model_fit) {
  -model_fit$fit$objective
}
n_parameters <- function(model_fit) {
  length(model_fit$fit$par)
}

fit_distance <- fit_model(three_way_part, distance_data, gaussian())
fit_moving <- fit_model(three_way_part, moving_data, ordbeta())

# N. Shape of the response and of the residuals ----

# Residuals of the distance model, conditional on the random intercepts.
residuals_distance <- residuals(fit_distance, type = "response")
residual_sd_distance <- sigma(fit_distance)

# The simulated residuals and the tests that the authors' script calls.
simulated_distance <- simulateResiduals(fit_distance, n = 1000, plot = FALSE)
simulated_moving <- simulateResiduals(fit_moving, n = 1000, plot = FALSE)
dharma_tests <- function(simulated_residuals, model_label) {
  uniformity <- testUniformity(simulated_residuals, plot = FALSE)
  dispersion <- testDispersion(simulated_residuals, plot = FALSE)
  outliers <- testOutliers(simulated_residuals, plot = FALSE)
  tibble(
    model = model_label,
    uniformity_KS_D = unname(uniformity$statistic),
    uniformity_p = uniformity$p.value,
    dispersion_ratio = unname(dispersion$statistic),
    dispersion_p = dispersion$p.value,
    outliers_p = outliers$p.value
  )
}
tests_distance <- dharma_tests(simulated_distance, "distance, normal on log10(x + 1)")
tests_moving <- dharma_tests(simulated_moving, "time moving, ordered beta, zeros restored")

share_below_2sd <- mean(residuals_distance < -2 * residual_sd_distance)
share_above_2sd <- mean(residuals_distance > 2 * residual_sd_distance)
residual_shape <- bind_rows(tests_distance, tests_moving) %>%
  mutate(
    rows = c(nrow(distance_data), nrow(moving_data)),
    at_lower_bound = c(sum(distance_data$y == 0), sum(moving_data$y == 0)),
    residual_skewness = c(skewness(residuals_distance), NA),
    share_residuals_below_minus_2sd = c(share_below_2sd, NA),
    share_residuals_above_plus_2sd = c(share_above_2sd, NA)
  )
write_table(residual_shape, "checks_N_residual_shape.csv")

# Figure: the response, the residuals against the fitted values, the Q-Q plot.
png(
  file.path(figures_dir, "authors_distance_residuals.png"),
  width = 1800,
  height = 650,
  res = 200
)
par(mfrow = c(1, 3), mar = c(4, 4, 2, 1), cex = 0.6)
hist(
  distance_data$y,
  breaks = 40,
  main = "Response: log10(distance + 1)",
  xlab = "log10(distance + 1)",
  col = "grey80",
  border = "white"
)
point_colour <- ifelse(distance_data$y == 0, "firebrick", "grey30")
plot(
  fitted(fit_distance),
  residuals_distance,
  pch = 16,
  cex = 0.4,
  col = point_colour,
  main = "Residuals against fitted values",
  xlab = "fitted value",
  ylab = "residual"
)
abline(h = 0, lty = 3)
legend("bottomleft", legend = "distance = 0", pch = 16, col = "firebrick", bty = "n")
qqnorm(
  residuals_distance / residual_sd_distance,
  pch = 16,
  cex = 0.4,
  main = "Normal Q-Q plot of the residuals"
)
abline(0, 1, lty = 3)
invisible(dev.off())

shape_verdict <- ifelse(
  residual_shape$uniformity_p[1] < 0.05,
  "DHARMa uniformity test below 0.05",
  "DHARMa uniformity test not below 0.05; point mass at 0"
)
shape_detail <- sprintf(
  paste0(
    "%d of %d responses are exactly 0 (distance 0); residual skewness %.2f; ",
    "%.1f %% of residuals below -2 SD against %.1f %% above +2 SD (2.3 %% each expected); ",
    "DHARMa uniformity test D = %.3f, P = %.2g"
  ),
  residual_shape$at_lower_bound[1],
  residual_shape$rows[1],
  residual_shape$residual_skewness[1],
  100 * residual_shape$share_residuals_below_minus_2sd[1],
  100 * residual_shape$share_residuals_above_plus_2sd[1],
  residual_shape$uniformity_KS_D[1],
  residual_shape$uniformity_p[1]
)
add_check(
  "N",
  "Distance model: normal errors on log10(x + 1)",
  shape_verdict,
  shape_detail
)

moving_shape_detail <- sprintf(
  paste0(
    "%d of %d responses at 0; uniformity D = %.3f, P = %.2g; ",
    "dispersion ratio %.2f, P = %.2g"
  ),
  residual_shape$at_lower_bound[2],
  residual_shape$rows[2],
  residual_shape$uniformity_KS_D[2],
  residual_shape$uniformity_p[2],
  residual_shape$dispersion_ratio[2],
  residual_shape$dispersion_p[2]
)
add_check(
  "N",
  "Time-moving model (ordered beta, zeros restored): DHARMa tests",
  "descriptive",
  moving_shape_detail
)

# O. Residual autocorrelation within newt ----

# Autocorrelation of the residuals at each lag, over the pairs of sequences of the same newt
# that are that many hours apart: pooled over newts, and newt by newt.
autocorrelation_within_newt <- function(data, residual_values, lags = 1:8) {
  # One row per newt and one column per slot; a missing sequence is NA.
  residual_wide <- data %>%
    mutate(residual = residual_values) %>%
    select(newt, slot, residual) %>%
    complete(newt, slot = 1:22) %>%
    arrange(newt, slot) %>%
    pivot_wider(names_from = slot, values_from = residual) %>%
    select(-newt) %>%
    as.matrix()

  lag_rows <- list()
  for (lag_hours in lags) {
    earlier <- residual_wide[, 1:(22 - lag_hours), drop = FALSE]
    later <- residual_wide[, (1 + lag_hours):22, drop = FALSE]
    both_present <- !is.na(earlier) & !is.na(later)
    pooled_correlation <- cor(earlier[both_present], later[both_present])

    # The same correlation within each newt that has more than five pairs.
    newt_correlations <- rep(NA_real_, nrow(residual_wide))
    for (newt_row in seq_len(nrow(residual_wide))) {
      newt_present <- both_present[newt_row, ]
      newt_earlier <- earlier[newt_row, newt_present]
      newt_later <- later[newt_row, newt_present]
      enough_pairs <- sum(newt_present) > 5
      if (enough_pairs && sd(newt_earlier) > 0 && sd(newt_later) > 0) {
        newt_correlations[newt_row] <- cor(newt_earlier, newt_later)
      }
    }

    lag_rows[[length(lag_rows) + 1]] <- tibble(
      lag_hours = lag_hours,
      pairs = sum(both_present),
      autocorrelation = pooled_correlation,
      median_within_newt = median(newt_correlations, na.rm = TRUE),
      newts_positive = sum(newt_correlations > 0, na.rm = TRUE),
      newts_used = sum(!is.na(newt_correlations))
    )
  }
  bind_rows(lag_rows)
}

acf_distance <- autocorrelation_within_newt(distance_data, residuals_distance) %>%
  mutate(model = "distance", residual = "conditional, log10 scale", .before = 1)

# Time moving: observed proportion minus the fitted mean, conditional on the random intercepts.
residuals_moving <- moving_data$y - predict(fit_moving, type = "response")
acf_moving <- autocorrelation_within_newt(moving_data, residuals_moving) %>%
  mutate(
    model = "time moving, zeros restored",
    residual = "conditional, proportion scale",
    .before = 1
  )
residual_acf <- bind_rows(acf_distance, acf_moving)
write_table(residual_acf, "checks_O_residual_autocorrelation.csv")

# Figure: autocorrelation by lag, one panel per model.
png(
  file.path(figures_dir, "authors_residual_acf.png"),
  width = 1400,
  height = 650,
  res = 200
)
par(mfrow = c(1, 2), mar = c(4, 4, 2, 1), cex = 0.6)
for (model_name in unique(residual_acf$model)) {
  acf_one_model <- filter(residual_acf, model == model_name)
  plot(
    acf_one_model$lag_hours,
    acf_one_model$autocorrelation,
    type = "h",
    lwd = 4,
    ylim = c(-0.25, 0.6),
    main = model_name,
    xlab = "lag (hours)",
    ylab = "autocorrelation of residuals within newt"
  )
  abline(h = 0)
}
invisible(dev.off())

# Add an AR(1) term within newt to the authors' distance model, and repeat the three-way test
# with that term in both models.
fit_distance_ar1 <- fit_model(
  three_way_part,
  distance_data,
  gaussian(),
  ar1_term,
  "distance, three-way + AR(1)"
)
fit_distance_two_way_ar1 <- fit_model(
  two_way_part,
  distance_data,
  gaussian(),
  ar1_term,
  "distance, two-way + AR(1)"
)
fit_distance_two_way <- fit_model(two_way_part, distance_data, gaussian())

# Standard deviation and lag-1 correlation of the AR(1) term.
ar1_variance <- VarCorr(fit_distance_ar1)$cond$NewtID
ar1_sd <- attr(ar1_variance, "stddev")[[1]]
ar1_correlation <- attr(ar1_variance, "correlation")[1, 2]

loglik_authors <- log_likelihood(fit_distance)
loglik_ar1 <- log_likelihood(fit_distance_ar1)
parameters_authors <- n_parameters(fit_distance)
parameters_ar1 <- n_parameters(fit_distance_ar1)
three_way_lrt_authors <- 2 * (loglik_authors - log_likelihood(fit_distance_two_way))
three_way_lrt_ar1 <- 2 * (loglik_ar1 - log_likelihood(fit_distance_two_way_ar1))
three_way_df_authors <- parameters_authors - n_parameters(fit_distance_two_way)
three_way_df_ar1 <- parameters_ar1 - n_parameters(fit_distance_two_way_ar1)
converged_authors <- fit_distance$fit$convergence == 0 &&
  fit_distance_two_way$fit$convergence == 0
converged_ar1 <- fit_distance_ar1$fit$convergence == 0 &&
  fit_distance_two_way_ar1$fit$convergence == 0

ar1_comparison <- tibble(
  model = c("authors' model", "authors' model + AR(1) within newt"),
  loglik = c(loglik_authors, loglik_ar1),
  parameters = c(parameters_authors, parameters_ar1),
  AIC = 2 * parameters - 2 * loglik,
  ar1_sd = c(NA, ar1_sd),
  ar1_correlation_lag1 = c(NA, ar1_correlation),
  residual_sd = c(residual_sd_distance, sigma(fit_distance_ar1)),
  three_way_lrt = c(three_way_lrt_authors, three_way_lrt_ar1),
  three_way_df = c(three_way_df_authors, three_way_df_ar1),
  three_way_p = pchisq(three_way_lrt, three_way_df, lower.tail = FALSE),
  optimiser_converged = c(converged_authors, converged_ar1)
)
write_table(ar1_comparison, "checks_O_ar1_distance.csv")

acf_distance_result <- sprintf("lag-1 autocorrelation %.2f", acf_distance$autocorrelation[1])
acf_distance_detail <- sprintf(
  paste0(
    "lag 1 h: %.2f (%d pairs; positive in %d of %d newts); ",
    "lag 2: %.2f; lag 3: %.2f; lag 6: %.2f"
  ),
  acf_distance$autocorrelation[1],
  acf_distance$pairs[1],
  acf_distance$newts_positive[1],
  acf_distance$newts_used[1],
  acf_distance$autocorrelation[2],
  acf_distance$autocorrelation[3],
  acf_distance$autocorrelation[6]
)
add_check(
  "O",
  paste0(
    "Distance model: autocorrelation of the residuals within newt ",
    "(the model assumes none beyond a newt intercept)"
  ),
  acf_distance_result,
  acf_distance_detail
)

acf_moving_result <- sprintf("lag-1 autocorrelation %.2f", acf_moving$autocorrelation[1])
acf_moving_detail <- sprintf(
  "lag 1 h: %.2f (positive in %d of %d newts); lag 2: %.2f; lag 3: %.2f",
  acf_moving$autocorrelation[1],
  acf_moving$newts_positive[1],
  acf_moving$newts_used[1],
  acf_moving$autocorrelation[2],
  acf_moving$autocorrelation[3]
)
add_check(
  "O",
  "Time-moving model (zeros restored): autocorrelation of the residuals within newt",
  acf_moving_result,
  acf_moving_detail
)

ar1_detail <- sprintf(
  paste0(
    "likelihood ratio %.1f on %d df; AIC %.1f against %.1f; ",
    "lag-1 correlation of the AR(1) term %.2f"
  ),
  2 * (loglik_ar1 - loglik_authors),
  parameters_ar1 - parameters_authors,
  ar1_comparison$AIC[2],
  ar1_comparison$AIC[1],
  ar1_comparison$ar1_correlation_lag1[2]
)
add_check(
  "O",
  "Distance: AR(1) within newt added to the authors' model",
  "descriptive",
  ar1_detail
)

three_way_ar1_verdict <- ifelse(
  ar1_comparison$three_way_p[2] < 0.05,
  "still below 0.05",
  "no longer below 0.05"
)
three_way_ar1_detail <- sprintf(
  "authors' model: %.2f on %d df, P = %.4f; with AR(1): %.2f on %d df, P = %.3f",
  ar1_comparison$three_way_lrt[1],
  ar1_comparison$three_way_df[1],
  ar1_comparison$three_way_p[1],
  ar1_comparison$three_way_lrt[2],
  ar1_comparison$three_way_df[2],
  ar1_comparison$three_way_p[2]
)
add_check(
  "O",
  "Distance: the three-way test repeated with the AR(1) term in both models",
  three_way_ar1_verdict,
  three_way_ar1_detail
)

# P. Overfitting: information criteria and prediction of newts left out ----

# AIC and BIC of one of the three models on all the rows.
criteria_one_model <- function(model_name, data, family, response_label) {
  model_fit <- fit_model(
    fixed_parts[[model_name]],
    data,
    family,
    label = paste(response_label, model_name)
  )
  model_loglik <- log_likelihood(model_fit)
  model_parameters <- n_parameters(model_fit)
  tibble(
    response = response_label,
    model = model_name,
    rows = nrow(data),
    parameters = model_parameters,
    loglik = model_loglik,
    AIC = 2 * model_parameters - 2 * model_loglik,
    BIC = log(nrow(data)) * model_parameters - 2 * model_loglik
  )
}
information_criteria <- function(data, family, response_label) {
  criteria_rows <- lapply(
    names(fixed_parts),
    criteria_one_model,
    data = data,
    family = family,
    response_label = response_label
  )
  bind_rows(criteria_rows)
}

# Predict the newts of one fold from one model fitted without them. A left-out newt is
# predicted from the fixed part and the fitted site and arena intercepts (its own intercept
# is 0). For the normal model the log density adds the newt variance to the residual variance.
# Returns the predictions and the warnings of the fit: the folds run in parallel processes,
# which cannot write to fit_warnings.
predict_one_fold <- function(fold, model_name, data, family, folds, response_label) {
  newts_left_out <- names(folds)[folds == fold]
  is_left_out <- data$newt %in% newts_left_out
  training_data <- data[!is_left_out, ]
  test_data <- data[is_left_out, ]
  fold_result <- fit_with_warnings(
    fixed_parts[[model_name]],
    training_data,
    family,
    label = paste(response_label, model_name, "fold", fold)
  )
  fold_fit <- fold_result$fit
  predicted_mean <- predict(
    fold_fit,
    newdata = test_data,
    type = "response",
    allow.new.levels = TRUE
  )
  if (family$family == "gaussian") {
    newt_variance <- VarCorr(fold_fit)$cond[["NewtID:SiteID"]][1]
    predictive_sd <- sqrt(sigma(fold_fit)^2 + newt_variance)
    log_density <- dnorm(test_data$y, predicted_mean, predictive_sd, log = TRUE)
  } else {
    log_density <- NA_real_
  }
  fold_predictions <- tibble(
    response = response_label,
    model = model_name,
    newt = test_data$newt,
    y = test_data$y,
    mu = predicted_mean,
    lpd = log_density,
    ok = fold_fit$fit$convergence == 0
  )
  list(predictions = fold_predictions, warnings = fold_result$warnings)
}

# All the folds of one model, on the worker processes when there are any; results and
# warnings come back in fold order.
predict_one_model <- function(model_name, data, family, folds, response_label) {
  fold_numbers <- sort(unique(folds))
  if (is.null(workers)) {
    fold_results <- lapply(
      fold_numbers,
      predict_one_fold,
      model_name = model_name,
      data = data,
      family = family,
      folds = folds,
      response_label = response_label
    )
  } else {
    fold_results <- parLapply(
      workers,
      fold_numbers,
      predict_one_fold,
      model_name = model_name,
      data = data,
      family = family,
      folds = folds,
      response_label = response_label
    )
  }
  fold_warnings <- lapply(fold_results, function(fold_result) fold_result$warnings)
  fit_warnings <<- c(fit_warnings, unlist(fold_warnings))
  fold_predictions <- lapply(fold_results, function(fold_result) fold_result$predictions)
  bind_rows(fold_predictions)
}

# The three models, one after the other; then the summary of the predictions by model.
predict_left_out <- function(data, family, folds, response_label) {
  model_predictions <- lapply(
    names(fixed_parts),
    predict_one_model,
    data = data,
    family = family,
    folds = folds,
    response_label = response_label
  )
  bind_rows(model_predictions) %>%
    group_by(response, model) %>%
    summarise(
      left_out_rows = n(),
      rmse_left_out = sqrt(mean((y - mu)^2)),
      mae_left_out = mean(abs(y - mu)),
      mean_log_density_left_out = mean(lpd),
      fits = n_distinct(newt),
      all_converged = all(ok),
      .groups = "drop"
    )
}

# Start the worker processes: separate R sessions, each with glmmTMB loaded and with the
# objects that predict_one_fold needs. (Forked processes, as mclapply makes them, hang here.)
if (n_cores > 1) {
  workers <- makeCluster(n_cores)
  clusterEvalQ(workers, library(glmmTMB))
  clusterEvalQ(workers, library(tibble))
  clusterExport(workers, c("fit_with_warnings", "fixed_parts", "random_part"))
} else {
  workers <- NULL
}

# Distance: every newt is its own fold. Time moving: 10 random folds of newts.
newts_distance <- unique(distance_data$newt)
folds_distance <- setNames(seq_along(newts_distance), newts_distance)
newts_moving <- unique(moving_data$newt)
fold_numbers <- sample(rep(1:10, length.out = length(newts_moving)))
folds_moving <- setNames(fold_numbers, newts_moving)

distance_label <- "distance, log10(x + 1)"
moving_label <- "time moving, proportion, zeros restored"

criteria_distance <- information_criteria(distance_data, gaussian(), distance_label)
left_out_distance <- predict_left_out(distance_data, gaussian(), folds_distance, distance_label) %>%
  mutate(scheme = "each of 53 newts left out")
overfitting_distance <- left_join(
  criteria_distance,
  left_out_distance,
  by = c("response", "model")
)

criteria_moving <- information_criteria(moving_data, ordbeta(), moving_label)
left_out_moving <- predict_left_out(moving_data, ordbeta(), folds_moving, moving_label) %>%
  mutate(scheme = "10 folds of newts")
overfitting_moving <- left_join(
  criteria_moving,
  left_out_moving,
  by = c("response", "model")
)

overfitting <- bind_rows(overfitting_distance, overfitting_moving) %>%
  select(-fits) %>%
  group_by(response) %>%
  mutate(
    delta_AIC = AIC - min(AIC),
    delta_BIC = BIC - min(BIC)
  ) %>%
  ungroup()
write_table(overfitting, "checks_P_overfitting.csv")

# Close the worker processes.
if (!is.null(workers)) {
  stopCluster(workers)
}

for (response_label in unique(overfitting$response)) {
  one_response <- filter(overfitting, response == response_label)
  overfitting_title <- sprintf(
    "Overfitting, %s: authors' model against its two reduced versions",
    response_label
  )
  overfitting_result <- sprintf(
    "lowest AIC: %s; lowest BIC: %s; best prediction of left-out newts: %s",
    one_response$model[which.min(one_response$AIC)],
    one_response$model[which.min(one_response$BIC)],
    one_response$model[which.min(one_response$rmse_left_out)]
  )
  log_density_text <- ifelse(
    is.na(one_response$mean_log_density_left_out),
    "",
    sprintf(", mean log density %.3f", one_response$mean_log_density_left_out)
  )
  models_listed <- sprintf(
    "%s: %d parameters, AIC %.1f, BIC %.1f, RMSE on left-out newts %.3f%s",
    one_response$model,
    one_response$parameters,
    one_response$AIC,
    one_response$BIC,
    one_response$rmse_left_out,
    log_density_text
  )
  overfitting_detail <- paste(models_listed, collapse = " | ")
  add_check("P", overfitting_title, overfitting_result, overfitting_detail)
}

# Q. Two activity states? Distance below and above a fixed cut ----

# The cut is log10 = 2 (100 distance units), the reference line the authors draw in their
# Figure 2 code, not a value searched in the data; 2.3 and 2.5 are given for sensitivity.
# Descriptive only.
activity_cut <- 2
states <- distance_data %>%
  mutate(
    fitted = fitted(fit_distance),
    res = residuals_distance,
    zero = y == 0,
    active = y >= activity_cut
  )

# Count the sequences at 0, below a cut and at or above it.
log_distance <- distance_data$y
count_states <- function(cut_value) {
  low_values <- log_distance[log_distance > 0 & log_distance < cut_value]
  active_values <- log_distance[log_distance >= cut_value]
  tibble(
    cut_log10 = cut_value,
    rows = length(log_distance),
    zero = sum(log_distance == 0),
    low = length(low_values),
    active = length(active_values),
    mean_low = mean(low_values),
    sd_low = sd(low_values),
    mean_active = mean(active_values),
    sd_active = sd(active_values),
    sd_all = sd(log_distance)
  )
}
state_rows <- lapply(c(2, 2.3, 2.5), count_states)
state_counts <- bind_rows(state_rows)
write_table(state_counts, "checks_Q_states.csv")

# Residual spread by fitted value: one residual SD is what the normal model assumes.
fitted_breaks <- c(-Inf, 1.5, 2, 2.5, 3, Inf)
fitted_labels <- c("below 1.5", "1.5 to 2", "2 to 2.5", "2.5 to 3", "3 and above")
residual_sd_by_fitted <- states %>%
  mutate(fitted_band = cut(fitted, fitted_breaks, labels = fitted_labels)) %>%
  group_by(fitted_band) %>%
  summarise(
    rows = n(),
    residual_sd = sd(res),
    residual_kurtosis = kurtosis(res),
    share_zero = mean(zero),
    share_active = mean(active),
    .groups = "drop"
  ) %>%
  mutate(model_residual_sd = residual_sd_distance)
write_table(residual_sd_by_fitted, "checks_Q_residual_sd_by_fitted.csv")

# The 132 colour x cue x slot cells: spread within a cell against the share of active
# sequences in it.
cells <- states %>%
  group_by(colour, fish, slot) %>%
  summarise(
    n = n(),
    sd = sd(y),
    share_active = mean(active),
    .groups = "drop"
  )
share_breaks <- c(-Inf, 0.2, 0.4, 0.6, 0.8, Inf)
share_labels <- c("0 to 0.2", "0.2 to 0.4", "0.4 to 0.6", "0.6 to 0.8", "0.8 to 1")
cell_sd_by_share <- cells %>%
  mutate(share_active_band = cut(share_active, share_breaks, labels = share_labels)) %>%
  group_by(share_active_band) %>%
  summarise(
    cells = n(),
    sequences = sum(n),
    mean_within_cell_sd = mean(sd),
    min_within_cell_sd = min(sd),
    max_within_cell_sd = max(sd),
    .groups = "drop"
  )
write_table(cell_sd_by_share, "checks_Q_cell_sd_by_share_active.csv")

# Persistence of the state from one hour to the next, within newt (raw: not adjusted for cell).
state_persistence <- states %>%
  arrange(newt, slot) %>%
  group_by(newt) %>%
  mutate(
    active_next = lead(active),
    gap = lead(slot) - slot
  ) %>%
  ungroup() %>%
  filter(gap == 1) %>%
  group_by(state_now = ifelse(active, "active", "not active")) %>%
  summarise(
    pairs = n(),
    active_next_hour = mean(active_next),
    .groups = "drop"
  )
write_table(state_persistence, "checks_Q_state_persistence.csv")

# The cue and the state: share active, and distance when active, by colour, cue and block of
# hours.
state_by_block <- states %>%
  mutate(hours = ifelse(slot <= 6, "slots 1-6 (1500-2000)", "slots 7-22 (2100-1200)")) %>%
  group_by(hours, colour = factor(colour, c("clear", "medium", "dark")), fish) %>%
  summarise(
    newts = n_distinct(newt),
    sequences = n(),
    share_zero = mean(zero),
    share_active = mean(active),
    median_distance_when_active = median(distance[active]),
    median_distance_all = median(distance),
    .groups = "drop"
  )
write_table(state_by_block, "checks_Q_state_by_cell_block.csv")

# Figure: the response by water colour and cue, with the cut.
png(
  file.path(figures_dir, "authors_distance_by_cell.png"),
  width = 1800,
  height = 1100,
  res = 200
)
par(mfrow = c(2, 3), mar = c(4, 4, 2, 1), cex = 0.6)
for (fish_level in c("fish", "no fish")) {
  for (colour_level in c("clear", "medium", "dark")) {
    in_this_cell <- distance_data$fish == fish_level & distance_data$colour == colour_level
    hist(
      distance_data$y[in_this_cell],
      breaks = seq(0, 4, 0.1),
      main = paste(colour_level, "water,", fish_level),
      xlab = "log10(distance + 1)",
      col = "grey80",
      border = "white"
    )
    abline(v = activity_cut, lty = 3)
  }
}
invisible(dev.off())

counts_at_cut <- state_counts[1, ]
states_detail <- sprintf(
  paste0(
    "%d at 0, %d low, %d active of %d; low: mean %.2f, SD %.2f; active: mean %.2f, SD %.2f; ",
    "all sequences: SD %.2f. Active at cut 2.3: %d; at 2.5: %d"
  ),
  counts_at_cut$zero,
  counts_at_cut$low,
  counts_at_cut$active,
  counts_at_cut$rows,
  counts_at_cut$mean_low,
  counts_at_cut$sd_low,
  counts_at_cut$mean_active,
  counts_at_cut$sd_active,
  counts_at_cut$sd_all,
  state_counts$active[2],
  state_counts$active[3]
)
add_check(
  "Q",
  "Distance: sequences below and above log10 = 2 (the authors' reference line)",
  "descriptive",
  states_detail
)

residual_sd_result <- sprintf(
  "residual SD from %.2f to %.2f across bands; model %.2f",
  min(residual_sd_by_fitted$residual_sd),
  max(residual_sd_by_fitted$residual_sd),
  residual_sd_distance
)
bands_listed <- sprintf(
  "fitted %s: SD %.2f, kurtosis %.2f, %d rows",
  residual_sd_by_fitted$fitted_band,
  residual_sd_by_fitted$residual_sd,
  residual_sd_by_fitted$residual_kurtosis,
  residual_sd_by_fitted$rows
)
residual_sd_detail <- paste(bands_listed, collapse = " | ")
add_check(
  "Q",
  "Distance model: residual SD by fitted value (the model assumes one SD)",
  residual_sd_result,
  residual_sd_detail
)

shares_listed <- sprintf(
  "share active %s: %d cells, mean SD %.2f",
  cell_sd_by_share$share_active_band,
  cell_sd_by_share$cells,
  cell_sd_by_share$mean_within_cell_sd
)
cell_sd_detail <- paste(shares_listed, collapse = " | ")
add_check(
  "Q",
  "Distance: SD within the 132 cells against the share of active sequences in the cell",
  "descriptive",
  cell_sd_detail
)

persistence_listed <- sprintf(
  "%s now: active in the next hour %.0f %% (%d pairs)",
  state_persistence$state_now,
  100 * state_persistence$active_next_hour,
  state_persistence$pairs
)
persistence_detail <- paste(persistence_listed, collapse = " | ")
add_check(
  "Q",
  "Distance: persistence of the state from one hour to the next, within newt",
  "descriptive",
  persistence_detail
)

first_six_slots <- state_by_block %>%
  filter(grepl("^slots 1-6", hours))
cue_listed <- sprintf(
  "%s, %s: %.0f %% active, median when active %.0f, %.0f %% at 0",
  first_six_slots$colour,
  first_six_slots$fish,
  100 * first_six_slots$share_active,
  first_six_slots$median_distance_when_active,
  100 * first_six_slots$share_zero
)
cue_detail <- paste(cue_listed, collapse = " | ")
add_check(
  "Q",
  paste0(
    "Distance: share of active sequences and median distance when active, ",
    "slots 1-6, by colour and cue"
  ),
  "descriptive",
  cue_detail
)

# A two-component normal mixture on the non-zero log distances: no covariates, no newt
# effects, so a description of the marginal distribution only. Maximum likelihood from three
# starting points. Parameters: logit of the share of the lower component, its mean, the log of
# its SD, the mean of the upper component, the log of its SD.
log_distance_nonzero <- log_distance[log_distance > 0]
mixture_negloglik <- function(parameters) {
  share_lower <- plogis(parameters[1])
  density_lower <- dnorm(log_distance_nonzero, parameters[2], exp(parameters[3]))
  density_upper <- dnorm(log_distance_nonzero, parameters[4], exp(parameters[5]))
  -sum(log(share_lower * density_lower + (1 - share_lower) * density_upper))
}
starting_points <- list(
  c(0, 1.5, log(0.4), 3, log(0.4)),
  c(0, 1.5, log(0.4), 2.9, log(0.5)),
  c(1, 1.9, log(0.6), 3.3, log(0.2))
)
mixture_fits <- lapply(starting_points, optim, fn = mixture_negloglik, method = "BFGS")
negloglik_by_start <- sapply(mixture_fits, function(mixture_fit) mixture_fit$value)
mixture_estimate <- mixture_fits[[which.min(negloglik_by_start)]]$par

# Probability that a value belongs to the lower component; the components cross where it is 0.5.
probability_lower <- function(value) {
  share_lower <- plogis(mixture_estimate[1])
  weight_lower <- share_lower * dnorm(value, mixture_estimate[2], exp(mixture_estimate[3]))
  weight_upper <- (1 - share_lower) * dnorm(value, mixture_estimate[4], exp(mixture_estimate[5]))
  weight_lower / (weight_lower + weight_upper)
}
crossing <- uniroot(
  function(value) probability_lower(value) - 0.5,
  c(mixture_estimate[2], mixture_estimate[4])
)
loglik_one_normal <- sum(
  dnorm(
    log_distance_nonzero,
    mean(log_distance_nonzero),
    sd(log_distance_nonzero),
    log = TRUE
  )
)
mixture_fit_table <- tibble(
  rows = length(log_distance_nonzero),
  share_lower = plogis(mixture_estimate[1]),
  mean_lower = mixture_estimate[2],
  sd_lower = exp(mixture_estimate[3]),
  share_upper = 1 - plogis(mixture_estimate[1]),
  mean_upper = mixture_estimate[4],
  sd_upper = exp(mixture_estimate[5]),
  crossing_log10 = crossing$root,
  AIC_mixture = 2 * 5 + 2 * mixture_negloglik(mixture_estimate),
  AIC_one_normal = 4 - 2 * loglik_one_normal,
  minus_loglik_by_start = paste(sprintf("%.2f", negloglik_by_start), collapse = "; ")
)
write_table(mixture_fit_table, "checks_Q_mixture_nonzero.csv")

# The same response without the transformation.
distance_nonzero <- distance_data$distance[distance_data$distance > 0]
quantile_levels <- c(0.05, 0.25, 0.5, 0.75, 0.95, 1)
raw_scale <- tibble(
  quantile = quantile_levels,
  distance_non_zero = as.numeric(quantile(distance_nonzero, quantile_levels)),
  log10_distance_plus_1 = as.numeric(quantile(log_distance_nonzero, quantile_levels))
) %>%
  mutate(
    skewness_distance = skewness(distance_nonzero),
    skewness_log10 = skewness(log_distance_nonzero)
  )
write_table(raw_scale, "checks_Q_distance_raw_scale.csv")

mixture_detail <- sprintf(
  paste0(
    "lower: %.0f %%, mean %.2f, SD %.2f; upper: %.0f %%, mean %.2f, SD %.2f; ",
    "the components cross at %.2f, not at the cut of 2; AIC %.1f against %.1f for one normal; ",
    "minus log-likelihood from three starts: %s"
  ),
  100 * mixture_fit_table$share_lower,
  mixture_fit_table$mean_lower,
  mixture_fit_table$sd_lower,
  100 * mixture_fit_table$share_upper,
  mixture_fit_table$mean_upper,
  mixture_fit_table$sd_upper,
  mixture_fit_table$crossing_log10,
  mixture_fit_table$AIC_mixture,
  mixture_fit_table$AIC_one_normal,
  mixture_fit_table$minus_loglik_by_start
)
add_check(
  "Q",
  paste0(
    "Distance, non-zero sequences: two-component normal mixture on the log10 scale ",
    "(no covariates)"
  ),
  "descriptive",
  mixture_detail
)

raw_scale_detail <- sprintf(
  paste0(
    "quartiles %.0f, %.0f, %.0f; 95th centile %.0f; maximum %.0f; ",
    "skewness %.2f on the raw scale, %.2f on the log10 scale"
  ),
  raw_scale$distance_non_zero[2],
  raw_scale$distance_non_zero[3],
  raw_scale$distance_non_zero[4],
  raw_scale$distance_non_zero[5],
  raw_scale$distance_non_zero[6],
  raw_scale$skewness_distance[1],
  raw_scale$skewness_log10[1]
)
add_check(
  "Q",
  "Distance, non-zero sequences, without the transformation",
  "descriptive",
  raw_scale_detail
)

# Warnings and summary ----

# The same warning from several folds is listed once.
if (length(fit_warnings) == 0) {
  warnings_result <- "none"
  warnings_detail <- ""
} else {
  warnings_result <- sprintf("%d", length(fit_warnings))
  warnings_without_fold <- sub(" fold [0-9]+", "", fit_warnings)
  warnings_detail <- paste(unique(warnings_without_fold), collapse = " || ")
}
add_check(
  "-",
  "Warnings raised by glmmTMB during the fits",
  warnings_result,
  warnings_detail
)

check_summary <- bind_rows(check_rows)
write_table(check_summary, "checks_summary.csv")
print(as.data.frame(check_summary), right = FALSE)

versions_line <- sprintf(
  "\nglmmTMB %s, DHARMa %s, %s\n",
  packageVersion("glmmTMB"),
  packageVersion("DHARMa"),
  R.version.string
)
cat(versions_line)
