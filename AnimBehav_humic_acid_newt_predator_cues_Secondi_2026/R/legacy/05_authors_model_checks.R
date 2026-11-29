# 05_authors_model_checks.R — Secondi et al. 2026, Animal Behaviour (P003)
#
# LEGACY (2026-11-29): superseded by R/05_authors_model_checks.R, which makes the same computations in the R
# style of the root CLAUDE.md and writes the same outputs. Kept for reference; not run. The
# run command below is the one of the time, when this file was in R/.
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
# Run    : Rscript AnimBehav_humic_acid_newt_predator_cues_Secondi_2026/R/05_authors_model_checks.R
#          (about ten minutes: 159 + 30 refits for the cross-validation)

suppressPackageStartupMessages({ library(dplyr); library(tidyr); library(readr); library(glmmTMB); library(DHARMa) })
art <- here::here("AnimBehav_humic_acid_newt_predator_cues_Secondi_2026")
der <- Sys.getenv("P003_DERIVED", file.path(art, "data/derived"))
tab <- Sys.getenv("P003_TABLES",  file.path(art, "output/tables"))
fig <- Sys.getenv("P003_FIGURES", file.path(art, "output/figures"))
out <- function(x, name) { write_csv(x, file.path(tab, name)); invisible(x) }
summary_rows <- list()
add <- function(block, check, result, detail)
  summary_rows[[length(summary_rows) + 1]] <<- tibble(block = block, check = check, result = result, detail = detail)
warns <- character()
quiet <- function(expr, label) withCallingHandlers(expr, warning = function(w) {
  warns <<- c(warns, paste0(label, ": ", conditionMessage(w))); invokeRestart("muffleWarning") })
set.seed(20261128)

a <- read_csv(file.path(der, "sequences.csv"), show_col_types = FALSE) |>
  mutate(SiteID = factor(site), NewtID = factor(newt), Arena = factor(arena), Trial = factor(slot, levels = 1:22),
         ColorT = factor(colour, levels = c("clear", "medium", "dark")), FishT = factor(fish, levels = c("fish", "no fish")))
dD <- filter(a, !is.na(distance)) |> mutate(y = log10(distance + 1))
dT <- filter(a, !is.na(moving_zeros_restored)) |> mutate(y = moving_zeros_restored / 1800)
re <- "(1|Arena)+(1|SiteID/NewtID)"
rhs <- c("three-way (authors' model)" = "ColorT*FishT*Trial",
         "two-way interactions only"  = "ColorT*FishT+ColorT*Trial+FishT*Trial",
         "additive"                   = "ColorT+FishT+Trial")
fit <- function(r, data, family, extra = "", label = r)
  quiet(glmmTMB(as.formula(paste("y ~", r, "+", re, extra)), family = family, data = data), label)
ll  <- function(m) -m$fit$objective; np <- function(m) length(m$fit$par)
mD <- fit(rhs[1], dD, gaussian()); mT <- fit(rhs[1], dT, ordbeta())

# ---- N. Shape of the response and of the residuals ----------------------------------------------
skew <- function(x) mean((x - mean(x))^3) / sd(x)^3
rD <- residuals(mD, type = "response")                      # conditional on the random intercepts
simD <- simulateResiduals(mD, n = 1000, plot = FALSE); simT <- simulateResiduals(mT, n = 1000, plot = FALSE)
dh <- function(sim, lab) tibble(model = lab,
  uniformity_KS_D = unname(testUniformity(sim, plot = FALSE)$statistic), uniformity_p = testUniformity(sim, plot = FALSE)$p.value,
  dispersion_ratio = unname(testDispersion(sim, plot = FALSE)$statistic), dispersion_p = testDispersion(sim, plot = FALSE)$p.value,
  outliers_p = testOutliers(sim, plot = FALSE)$p.value)
N <- bind_rows(dh(simD, "distance, normal on log10(x + 1)"), dh(simT, "time moving, ordered beta, zeros restored")) |>
  mutate(rows = c(nrow(dD), nrow(dT)), at_lower_bound = c(sum(dD$y == 0), sum(dT$y == 0)),
         residual_skewness = c(skew(rD), NA), share_residuals_below_minus_2sd = c(mean(rD < -2 * sigma(mD)), NA),
         share_residuals_above_plus_2sd = c(mean(rD > 2 * sigma(mD)), NA))
out(N, "checks_N_residual_shape.csv")
png(file.path(fig, "authors_distance_residuals.png"), width = 1800, height = 650, res = 200)
par(mfrow = c(1, 3), mar = c(4, 4, 2, 1), cex = 0.6)
hist(dD$y, breaks = 40, main = "Response: log10(distance + 1)", xlab = "log10(distance + 1)", col = "grey80", border = "white")
plot(fitted(mD), rD, pch = 16, cex = 0.4, col = ifelse(dD$y == 0, "firebrick", "grey30"), main = "Residuals against fitted values",
     xlab = "fitted value", ylab = "residual"); abline(h = 0, lty = 3)
legend("bottomleft", legend = "distance = 0", pch = 16, col = "firebrick", bty = "n")
qqnorm(rD / sigma(mD), pch = 16, cex = 0.4, main = "Normal Q-Q plot of the residuals"); abline(0, 1, lty = 3)
invisible(dev.off())
add("N", "Distance model: normal errors on log10(x + 1)", ifelse(N$uniformity_p[1] < 0.05, "DHARMa uniformity test below 0.05", "DHARMa uniformity test not below 0.05; point mass at 0"),
    sprintf("%d of %d responses are exactly 0 (distance 0); residual skewness %.2f; %.1f %% of residuals below -2 SD against %.1f %% above +2 SD (2.3 %% each expected); DHARMa uniformity test D = %.3f, P = %.2g",
            N$at_lower_bound[1], N$rows[1], N$residual_skewness[1], 100 * N$share_residuals_below_minus_2sd[1], 100 * N$share_residuals_above_plus_2sd[1], N$uniformity_KS_D[1], N$uniformity_p[1]))
add("N", "Time-moving model (ordered beta, zeros restored): DHARMa tests", "descriptive",
    sprintf("%d of %d responses at 0; uniformity D = %.3f, P = %.2g; dispersion ratio %.2f, P = %.2g", N$at_lower_bound[2], N$rows[2], N$uniformity_KS_D[2], N$uniformity_p[2], N$dispersion_ratio[2], N$dispersion_p[2]))

# ---- O. Residual autocorrelation within newt ----------------------------------------------------
acf_within <- function(d, res, lags = 1:8) {
  W <- d |> mutate(res = res) |> select(newt, slot, res) |> complete(newt, slot = 1:22) |> arrange(newt, slot) |>
    pivot_wider(names_from = slot, values_from = res) |> select(-newt) |> as.matrix()
  bind_rows(lapply(lags, function(k) { x <- as.vector(W[, 1:(22 - k)]); y <- as.vector(W[, (1 + k):22]); ok <- !is.na(x) & !is.na(y)
    per <- sapply(seq_len(nrow(W)), function(i) { u <- W[i, 1:(22 - k)]; v <- W[i, (1 + k):22]; o <- !is.na(u) & !is.na(v)
      if (sum(o) > 5 && sd(u[o]) > 0 && sd(v[o]) > 0) cor(u[o], v[o]) else NA })
    tibble(lag_hours = k, pairs = sum(ok), autocorrelation = cor(x[ok], y[ok]), median_within_newt = median(per, na.rm = TRUE),
           newts_positive = sum(per > 0, na.rm = TRUE), newts_used = sum(!is.na(per))) }))
}
O <- bind_rows(acf_within(dD, rD) |> mutate(model = "distance", residual = "conditional, log10 scale", .before = 1),
               acf_within(dT, dT$y - predict(mT, type = "response")) |> mutate(model = "time moving, zeros restored", residual = "conditional, proportion scale", .before = 1))
out(O, "checks_O_residual_autocorrelation.csv")
png(file.path(fig, "authors_residual_acf.png"), width = 1400, height = 650, res = 200)
par(mfrow = c(1, 2), mar = c(4, 4, 2, 1), cex = 0.6)
for (mm in unique(O$model)) { o <- filter(O, model == mm)
  plot(o$lag_hours, o$autocorrelation, type = "h", lwd = 4, ylim = c(-0.25, 0.6), main = mm, xlab = "lag (hours)", ylab = "autocorrelation of residuals within newt"); abline(h = 0) }
invisible(dev.off())
# AR(1) within newt added to the authors' distance model, and the three-way test repeated under it
mD_ar  <- fit(rhs[1], dD, gaussian(), "+ ar1(Trial + 0 | NewtID)", "distance, three-way + AR(1)")
mD_ar0 <- fit(rhs[2], dD, gaussian(), "+ ar1(Trial + 0 | NewtID)", "distance, two-way + AR(1)")
mD_0   <- fit(rhs[2], dD, gaussian())
ar_par <- function(m) { v <- VarCorr(m)$cond$NewtID; c(sd = attr(v, "stddev")[[1]], rho = attr(v, "correlation")[1, 2]) }
O2 <- tibble(model = c("authors' model", "authors' model + AR(1) within newt"),
             loglik = c(ll(mD), ll(mD_ar)), parameters = c(np(mD), np(mD_ar)), AIC = 2 * parameters - 2 * loglik,
             ar1_sd = c(NA, ar_par(mD_ar)["sd"]), ar1_correlation_lag1 = c(NA, ar_par(mD_ar)["rho"]), residual_sd = c(sigma(mD), sigma(mD_ar)),
             three_way_lrt = c(2 * (ll(mD) - ll(mD_0)), 2 * (ll(mD_ar) - ll(mD_ar0))), three_way_df = c(np(mD) - np(mD_0), np(mD_ar) - np(mD_ar0)),
             three_way_p = pchisq(three_way_lrt, three_way_df, lower.tail = FALSE),
             optimiser_converged = c(mD$fit$convergence == 0 && mD_0$fit$convergence == 0, mD_ar$fit$convergence == 0 && mD_ar0$fit$convergence == 0))
out(O2, "checks_O_ar1_distance.csv")
oD <- filter(O, model == "distance")
add("O", "Distance model: autocorrelation of the residuals within newt (the model assumes none beyond a newt intercept)", sprintf("lag-1 autocorrelation %.2f", oD$autocorrelation[1]),
    sprintf("lag 1 h: %.2f (%d pairs; positive in %d of %d newts); lag 2: %.2f; lag 3: %.2f; lag 6: %.2f", oD$autocorrelation[1], oD$pairs[1], oD$newts_positive[1], oD$newts_used[1], oD$autocorrelation[2], oD$autocorrelation[3], oD$autocorrelation[6]))
oT <- filter(O, model != "distance")
add("O", "Time-moving model (zeros restored): autocorrelation of the residuals within newt", sprintf("lag-1 autocorrelation %.2f", oT$autocorrelation[1]),
    sprintf("lag 1 h: %.2f (positive in %d of %d newts); lag 2: %.2f; lag 3: %.2f", oT$autocorrelation[1], oT$newts_positive[1], oT$newts_used[1], oT$autocorrelation[2], oT$autocorrelation[3]))
add("O", "Distance: AR(1) within newt added to the authors' model", "descriptive",
    sprintf("likelihood ratio %.1f on %d df; AIC %.1f against %.1f; lag-1 correlation of the AR(1) term %.2f", 2 * (ll(mD_ar) - ll(mD)), np(mD_ar) - np(mD), O2$AIC[2], O2$AIC[1], O2$ar1_correlation_lag1[2]))
add("O", "Distance: the three-way test repeated with the AR(1) term in both models", ifelse(O2$three_way_p[2] < 0.05, "still below 0.05", "no longer below 0.05"),
    sprintf("authors' model: %.2f on %d df, P = %.4f; with AR(1): %.2f on %d df, P = %.3f", O2$three_way_lrt[1], O2$three_way_df[1], O2$three_way_p[1], O2$three_way_lrt[2], O2$three_way_df[2], O2$three_way_p[2]))

# ---- P. Overfitting: information criteria and prediction of newts left out ----------------------
# A left-out newt is predicted from the fixed part and the fitted site and arena intercepts (its own
# intercept is 0). Distance: every newt left out in turn. Time moving: 10 folds of newts.
ic <- function(d, family, lab) bind_rows(lapply(names(rhs), function(nm) { m <- fit(rhs[[nm]], d, family, label = paste(lab, nm))
  tibble(response = lab, model = nm, rows = nrow(d), parameters = np(m), loglik = ll(m), AIC = 2 * np(m) - 2 * ll(m), BIC = log(nrow(d)) * np(m) - 2 * ll(m)) }))
cv <- function(d, family, folds, lab) bind_rows(lapply(names(rhs), function(nm) bind_rows(lapply(sort(unique(folds)), function(k) {
  test <- d$newt %in% names(folds)[folds == k]
  m <- fit(rhs[[nm]], d[!test, ], family, label = paste(lab, nm, "fold", k))
  mu <- predict(m, newdata = d[test, ], type = "response", allow.new.levels = TRUE)
  lpd <- if (family$family == "gaussian") dnorm(d$y[test], mu, sqrt(sigma(m)^2 + VarCorr(m)$cond[["NewtID:SiteID"]][1]), log = TRUE) else NA_real_
  tibble(response = lab, model = nm, newt = d$newt[test], y = d$y[test], mu = mu, lpd = lpd, ok = m$fit$convergence == 0) })))) |>
  group_by(response, model) |>
  summarise(left_out_rows = n(), rmse_left_out = sqrt(mean((y - mu)^2)), mae_left_out = mean(abs(y - mu)),
            mean_log_density_left_out = mean(lpd), fits = n_distinct(newt), all_converged = all(ok), .groups = "drop")
newtsD <- unique(dD$newt); foldD <- setNames(seq_along(newtsD), newtsD)
newtsT <- unique(dT$newt); foldT <- setNames(sample(rep(1:10, length.out = length(newtsT))), newtsT)
P <- bind_rows(left_join(ic(dD, gaussian(), "distance, log10(x + 1)"), cv(dD, gaussian(), foldD, "distance, log10(x + 1)") |> mutate(scheme = "each of 53 newts left out"), by = c("response", "model")),
               left_join(ic(dT, ordbeta(), "time moving, proportion, zeros restored"), cv(dT, ordbeta(), foldT, "time moving, proportion, zeros restored") |> mutate(scheme = "10 folds of newts"), by = c("response", "model"))) |>
  select(-fits) |> group_by(response) |>
  mutate(delta_AIC = AIC - min(AIC), delta_BIC = BIC - min(BIC)) |> ungroup()
out(P, "checks_P_overfitting.csv")
for (r in unique(P$response)) { p <- filter(P, response == r)
  add("P", sprintf("Overfitting, %s: authors' model against its two reduced versions", r),
      sprintf("lowest AIC: %s; lowest BIC: %s; best prediction of left-out newts: %s", p$model[which.min(p$AIC)], p$model[which.min(p$BIC)], p$model[which.min(p$rmse_left_out)]),
      paste(sprintf("%s: %d parameters, AIC %.1f, BIC %.1f, RMSE on left-out newts %.3f%s", p$model, p$parameters, p$AIC, p$BIC, p$rmse_left_out,
                    ifelse(is.na(p$mean_log_density_left_out), "", sprintf(", mean log density %.3f", p$mean_log_density_left_out))), collapse = " | ")) }

# ---- Q. Two activity states? Distance below and above a fixed cut ---------------------------------
# The cut is log10 = 2 (100 distance units), the reference line the authors draw in their Figure 2
# code, not a value searched in the data; 2.3 and 2.5 are given for sensitivity. Descriptive only.
cut0 <- 2
kurt <- function(x) mean((x - mean(x))^4) / mean((x - mean(x))^2)^2
st <- dD |> mutate(fitted = fitted(mD), res = rD, zero = y == 0, active = y >= cut0)
Q1 <- bind_rows(lapply(c(2, 2.3, 2.5), function(k) { lo <- dD$y[dD$y > 0 & dD$y < k]; hi <- dD$y[dD$y >= k]
  tibble(cut_log10 = k, rows = nrow(dD), zero = sum(dD$y == 0), low = length(lo), active = length(hi),
         mean_low = mean(lo), sd_low = sd(lo), mean_active = mean(hi), sd_active = sd(hi), sd_all = sd(dD$y)) }))
out(Q1, "checks_Q_states.csv")
# residual spread by fitted value: one residual SD is what the normal model assumes
Q2 <- st |> mutate(fitted_band = cut(fitted, c(-Inf, 1.5, 2, 2.5, 3, Inf), labels = c("below 1.5", "1.5 to 2", "2 to 2.5", "2.5 to 3", "3 and above"))) |>
  group_by(fitted_band) |>
  summarise(rows = n(), residual_sd = sd(res), residual_kurtosis = kurt(res), share_zero = mean(zero), share_active = mean(active), .groups = "drop") |>
  mutate(model_residual_sd = sigma(mD))
out(Q2, "checks_Q_residual_sd_by_fitted.csv")
# the 132 colour x cue x slot cells: spread within a cell against the share of active sequences in it
cells <- st |> group_by(colour, fish, slot) |> summarise(n = n(), sd = sd(y), share_active = mean(active), .groups = "drop")
Q3 <- cells |> mutate(share_active_band = cut(share_active, c(-Inf, 0.2, 0.4, 0.6, 0.8, Inf), labels = c("0 to 0.2", "0.2 to 0.4", "0.4 to 0.6", "0.6 to 0.8", "0.8 to 1"))) |>
  group_by(share_active_band) |>
  summarise(cells = n(), sequences = sum(n), mean_within_cell_sd = mean(sd), min_within_cell_sd = min(sd), max_within_cell_sd = max(sd), .groups = "drop")
out(Q3, "checks_Q_cell_sd_by_share_active.csv")
# persistence of the state from one hour to the next, within newt (raw: not adjusted for cell)
Q4 <- st |> arrange(newt, slot) |> group_by(newt) |> mutate(active_next = lead(active), gap = lead(slot) - slot) |> ungroup() |>
  filter(gap == 1) |> group_by(state_now = ifelse(active, "active", "not active")) |>
  summarise(pairs = n(), active_next_hour = mean(active_next), .groups = "drop")
out(Q4, "checks_Q_state_persistence.csv")
# the cue and the state: share active, and distance when active, by colour, cue and block of hours
Q5 <- st |> mutate(hours = ifelse(slot <= 6, "slots 1-6 (1500-2000)", "slots 7-22 (2100-1200)")) |>
  group_by(hours, colour = factor(colour, c("clear", "medium", "dark")), fish) |>
  summarise(newts = n_distinct(newt), sequences = n(), share_zero = mean(zero), share_active = mean(active),
            median_distance_when_active = median(distance[active]), median_distance_all = median(distance), .groups = "drop")
out(Q5, "checks_Q_state_by_cell_block.csv")
png(file.path(fig, "authors_distance_by_cell.png"), width = 1800, height = 1100, res = 200)
par(mfrow = c(2, 3), mar = c(4, 4, 2, 1), cex = 0.6)
for (f in c("fish", "no fish")) for (cl in c("clear", "medium", "dark")) {
  hist(dD$y[dD$fish == f & dD$colour == cl], breaks = seq(0, 4, 0.1), main = paste(cl, "water,", f), xlab = "log10(distance + 1)", col = "grey80", border = "white")
  abline(v = cut0, lty = 3) }
invisible(dev.off())
q1 <- Q1[1, ]
add("Q", "Distance: sequences below and above log10 = 2 (the authors' reference line)", "descriptive",
    sprintf("%d at 0, %d low, %d active of %d; low: mean %.2f, SD %.2f; active: mean %.2f, SD %.2f; all sequences: SD %.2f. Active at cut 2.3: %d; at 2.5: %d",
            q1$zero, q1$low, q1$active, q1$rows, q1$mean_low, q1$sd_low, q1$mean_active, q1$sd_active, q1$sd_all, Q1$active[2], Q1$active[3]))
add("Q", "Distance model: residual SD by fitted value (the model assumes one SD)", sprintf("residual SD from %.2f to %.2f across bands; model %.2f", min(Q2$residual_sd), max(Q2$residual_sd), sigma(mD)),
    paste(sprintf("fitted %s: SD %.2f, kurtosis %.2f, %d rows", Q2$fitted_band, Q2$residual_sd, Q2$residual_kurtosis, Q2$rows), collapse = " | "))
add("Q", "Distance: SD within the 132 cells against the share of active sequences in the cell", "descriptive",
    paste(sprintf("share active %s: %d cells, mean SD %.2f", Q3$share_active_band, Q3$cells, Q3$mean_within_cell_sd), collapse = " | "))
add("Q", "Distance: persistence of the state from one hour to the next, within newt", "descriptive",
    paste(sprintf("%s now: active in the next hour %.0f %% (%d pairs)", Q4$state_now, 100 * Q4$active_next_hour, Q4$pairs), collapse = " | "))
add("Q", "Distance: share of active sequences and median distance when active, slots 1-6, by colour and cue", "descriptive",
    paste(with(filter(Q5, grepl("^slots 1-6", hours)), sprintf("%s, %s: %.0f %% active, median when active %.0f, %.0f %% at 0", colour, fish, 100 * share_active, median_distance_when_active, 100 * share_zero)), collapse = " | "))

# A two-component normal mixture on the non-zero log distances: no covariates, no newt effects, so a
# description of the marginal distribution only. Maximum likelihood from three starting points.
ynz <- dD$y[dD$y > 0]
mixnll <- function(p) -sum(log(plogis(p[1]) * dnorm(ynz, p[2], exp(p[3])) + (1 - plogis(p[1])) * dnorm(ynz, p[4], exp(p[5]))))
starts <- list(c(0, 1.5, log(0.4), 3, log(0.4)), c(0, 1.5, log(0.4), 2.9, log(0.5)), c(1, 1.9, log(0.6), 3.3, log(0.2)))
mfits <- lapply(starts, function(s0) optim(s0, mixnll, method = "BFGS"))
mx <- mfits[[which.min(sapply(mfits, function(o) o$value))]]$par
plow <- function(x) { a <- plogis(mx[1]) * dnorm(x, mx[2], exp(mx[3])); a / (a + (1 - plogis(mx[1])) * dnorm(x, mx[4], exp(mx[5]))) }
Q6 <- tibble(rows = length(ynz), share_lower = plogis(mx[1]), mean_lower = mx[2], sd_lower = exp(mx[3]),
             share_upper = 1 - plogis(mx[1]), mean_upper = mx[4], sd_upper = exp(mx[5]),
             crossing_log10 = uniroot(function(x) plow(x) - 0.5, c(mx[2], mx[4]))$root,
             AIC_mixture = 2 * 5 + 2 * mixnll(mx), AIC_one_normal = 4 - 2 * sum(dnorm(ynz, mean(ynz), sd(ynz), log = TRUE)),
             minus_loglik_by_start = paste(sprintf("%.2f", sapply(mfits, function(o) o$value)), collapse = "; "))
out(Q6, "checks_Q_mixture_nonzero.csv")
# the same response without the transformation
qs <- c(0.05, 0.25, 0.5, 0.75, 0.95, 1)
Q7 <- tibble(quantile = qs, distance_non_zero = as.numeric(quantile(dD$distance[dD$distance > 0], qs)), log10_distance_plus_1 = as.numeric(quantile(ynz, qs))) |>
  mutate(skewness_distance = skew(dD$distance[dD$distance > 0]), skewness_log10 = skew(ynz))
out(Q7, "checks_Q_distance_raw_scale.csv")
add("Q", "Distance, non-zero sequences: two-component normal mixture on the log10 scale (no covariates)", "descriptive",
    sprintf("lower: %.0f %%, mean %.2f, SD %.2f; upper: %.0f %%, mean %.2f, SD %.2f; the components cross at %.2f, not at the cut of 2; AIC %.1f against %.1f for one normal; minus log-likelihood from three starts: %s",
            100 * Q6$share_lower, Q6$mean_lower, Q6$sd_lower, 100 * Q6$share_upper, Q6$mean_upper, Q6$sd_upper, Q6$crossing_log10, Q6$AIC_mixture, Q6$AIC_one_normal, Q6$minus_loglik_by_start))
add("Q", "Distance, non-zero sequences, without the transformation", "descriptive",
    sprintf("quartiles %.0f, %.0f, %.0f; 95th centile %.0f; maximum %.0f; skewness %.2f on the raw scale, %.2f on the log10 scale",
            Q7$distance_non_zero[2], Q7$distance_non_zero[3], Q7$distance_non_zero[4], Q7$distance_non_zero[5], Q7$distance_non_zero[6], Q7$skewness_distance[1], Q7$skewness_log10[1]))

add("-", "Warnings raised by glmmTMB during the fits", ifelse(length(warns) == 0, "none", sprintf("%d", length(warns))),
    ifelse(length(warns) == 0, "", paste(unique(sub(" fold [0-9]+", "", warns)), collapse = " || ")))
S <- bind_rows(summary_rows)
out(S, "checks_summary.csv")
print(as.data.frame(S), right = FALSE)
cat(sprintf("\nglmmTMB %s, DHARMa %s, %s\n", packageVersion("glmmTMB"), packageVersion("DHARMa"), R.version.string))
