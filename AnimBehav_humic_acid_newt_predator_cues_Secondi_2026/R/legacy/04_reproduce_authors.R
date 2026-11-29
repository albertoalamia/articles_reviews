# 04_reproduce_authors.R — Secondi et al. 2026, Animal Behaviour (P003)
#
# LEGACY (2026-11-29): superseded by R/04_reproduce_authors.R, which makes the same computations in the R
# style of the root CLAUDE.md and writes the same outputs. Kept for reference; not run. The
# run command below is the one of the time, when this file was in R/.
#
# Stage 2: refit the authors' models exactly as their script writes them (glmmTMB; the formulas
# are copied from the supplementary R script) on the public dataset, and on the copies of it that
# the script's second, unsupplied data file ("NAs converted to 0") may have been. Compare with
# Table 1, the Results text, Tables S2-S3 and the R2 values. No model of ours is fitted here.
#
# Inputs : data/derived/sequences.csv (R/01_prepare_data.R)
#          data/raw/table1_lrt.csv, text_numbers.csv, pairwise_significant.csv
#          data/raw/tableS2_S3_contrasts.csv (local, R/00_parse_supplement.R)
# Outputs: output/tables/reproduction_*.csv; output/tables/reproduction_summary.csv
# Run    : Rscript AnimBehav_humic_acid_newt_predator_cues_Secondi_2026/R/04_reproduce_authors.R
#          (about one minute)

suppressPackageStartupMessages({ library(dplyr); library(tidyr); library(readr); library(glmmTMB); library(emmeans) })
art <- here::here("AnimBehav_humic_acid_newt_predator_cues_Secondi_2026")
der <- Sys.getenv("P003_DERIVED", file.path(art, "data/derived"))
tab <- Sys.getenv("P003_TABLES",  file.path(art, "output/tables"))
rd  <- function(p) read_csv(file.path(art, p), show_col_types = FALSE, progress = FALSE)
out <- function(x, name) { write_csv(x, file.path(tab, name)); invisible(x) }
summary_rows <- list()
add <- function(block, check, result, detail)
  summary_rows[[length(summary_rows) + 1]] <<- tibble(block = block, check = check, result = result, detail = detail)
warns <- character()
quiet <- function(expr, label) withCallingHandlers(expr, warning = function(w) {
  warns <<- c(warns, paste0(label, ": ", conditionMessage(w))); invokeRestart("muffleWarning") })

lrt <- rd("data/raw/table1_lrt.csv")
tx  <- rd("data/raw/text_numbers.csv"); TX <- function(q) as.numeric(tx$value[tx$quantity == q])
pw  <- rd("data/raw/pairwise_significant.csv")
S23 <- rd("data/raw/tableS2_S3_contrasts.csv")
hours <- sprintf("%02d00", c(15:23, 0:12))

# The authors' variable names and level order, so that the formulas below are theirs verbatim.
a <- read_csv(file.path(der, "sequences.csv"), show_col_types = FALSE) |>
  mutate(SiteID = factor(site), NewtID = factor(newt), Arena = factor(arena), Trial = factor(slot),
         ColorT = factor(colour, levels = c("clear", "medium", "dark")),
         FishT  = factor(fish, levels = c("fish", "no fish")))
re <- "(1|Arena)+(1|SiteID/NewtID)"
fit <- function(lhs, rhs, data, family = gaussian(), label)
  quiet(glmmTMB(as.formula(paste(lhs, "~", rhs, "+", re)), family = family, data = data), label)
# log-likelihood at the optimum taken from the optimiser: logLik() returns NA when the Hessian is not
# positive definite, which happens here when a random-intercept variance is estimated at zero
lr <- function(full, reduced) {
  stat <- 2 * (reduced$fit$objective - full$fit$objective); df <- length(full$fit$par) - length(reduced$fit$par)
  tibble(lrt_refit = stat, df_refit = df, p_refit = pchisq(stat, df, lower.tail = FALSE)) }
conv <- function(m) m$fit$convergence == 0      # optimiser converged; Hessian warnings are listed at the end

# ---- J. The three-way term: distance and time moving, by copy of the data -----------------------
copies <- list(
  list(response = "Total distance",    copy = "as supplied (38 untracked dropped)",
       data = filter(a, !is.na(distance)) |> mutate(y = log10(distance + 1)), family = gaussian()),
  list(response = "Total distance",    copy = "38 untracked set to 0",
       data = mutate(a, y = log10(coalesce(distance, 0) + 1)), family = gaussian()),
  list(response = "Time spent moving", copy = "as supplied (110 missing dropped)",
       data = filter(a, !is.na(moving)) |> mutate(y = moving / 1800), family = ordbeta()),
  list(response = "Time spent moving", copy = "72 zeros restored (38 untracked dropped)",
       data = filter(a, !is.na(moving_zeros_restored)) |> mutate(y = moving_zeros_restored / 1800), family = ordbeta()),
  list(response = "Time spent moving", copy = "all 110 missing set to 0",
       data = mutate(a, y = moving_all_missing_0 / 1800), family = ordbeta()))

contrasts_of <- function(m) {
  f <- as.data.frame(contrast(emmeans(m, ~ FishT | ColorT | Trial), "tukey")) |>      # the script's call
    transmute(contrast = "fish - no fish", within = as.character(ColorT), slot = as.integer(as.character(Trial)),
              estimate, se = SE, df, ratio = estimate / SE, p_value = p.value)
  k <- as.data.frame(contrast(emmeans(m, ~ ColorT | FishT | Trial), "tukey")) |>      # Tukey over 3 pairs
    transmute(contrast = as.character(contrast), within = as.character(FishT), slot = as.integer(as.character(Trial)),
              estimate, se = SE, df, ratio = estimate / SE, p_value = p.value)
  bind_rows(f, k) |> mutate(hour = hours[slot], .after = slot)
}

J <- list(); K <- list(); V <- list(); fits <- list()
for (cp in copies) {
  lab  <- paste(cp$response, cp$copy, sep = " | ")
  full <- fit("y", "ColorT*FishT*Trial", cp$data, cp$family, lab)
  red  <- fit("y", "ColorT*FishT+ColorT*Trial+FishT*Trial", cp$data, cp$family, paste(lab, "(no three-way)"))
  rep  <- filter(lrt, response == cp$response, term == "Colour:Fish:Trial", source == "Table 1")
  J[[lab]] <- bind_cols(tibble(response = cp$response, copy = cp$copy, rows = nrow(cp$data), converged = conv(full) && conv(red)),
                        lr(full, red), tibble(lrt_table1 = rep$lrt, p_table1 = rep$p_reported))
  K[[lab]] <- contrasts_of(full) |> mutate(response = cp$response, copy = cp$copy, .before = 1)
  vc <- VarCorr(full)$cond
  V[[lab]] <- tibble(response = cp$response, copy = cp$copy, sd_arena = attr(vc$Arena, "stddev"),
                     sd_site = attr(vc$SiteID, "stddev"), sd_newt = attr(vc[["NewtID:SiteID"]], "stddev"),
                     sd_residual = if (cp$family$family == "gaussian") sigma(full) else NA_real_)
  fits[[lab]] <- full
}
J <- bind_rows(J) |>
  mutate(lrt_text = ifelse(response == "Total distance", lrt$lrt[lrt$source == "Results text"], NA_real_),
         diff_table1 = lrt_refit - lrt_table1, p_same_3dp = abs(round(p_refit, 3) - p_table1) <= 0.0011)
K <- bind_rows(K)
out(J, "reproduction_J_three_way_lrt.csv")
jj <- function(r, cpat) filter(J, response == r, grepl(cpat, copy))
d1 <- jj("Total distance", "as supplied"); t1 <- jj("Time spent moving", "as supplied"); t2 <- jj("Time spent moving", "zeros restored")
t3 <- jj("Time spent moving", "all 110")
add("J", "Distance, three-way term: refit on the public dataset against the Results text and Table 1",
    ifelse(abs(d1$lrt_refit - d1$lrt_text) < 0.0015, "reproduces the text, not Table 1", "see detail"),
    sprintf("refit %.3f on %d df, P = %.4f (%d rows); text %.3f; Table 1 %.3f", d1$lrt_refit, d1$df_refit, d1$p_refit, d1$rows, d1$lrt_text, d1$lrt_table1))
add("J", "Time moving, three-way term: refit on the public dataset as supplied",
    ifelse(t1$p_refit < 0.05, "below 0.05", "not below 0.05 on the supplied data"),
    sprintf("refit %.3f on %d df, P = %.3f (%d rows); Table 1 %.3f, P = %.3f", t1$lrt_refit, t1$df_refit, t1$p_refit, t1$rows, t1$lrt_table1, t1$p_table1))
add("J", "Time moving, three-way term: refit with the 72 zeros restored, and with all 110 missing set to 0",
    ifelse(t2$p_same_3dp, "the copy with the 72 zeros restored gives the P of Table 1", "see detail"),
    sprintf("zeros restored: %.3f, P = %.3f (%d rows); all missing 0: %.3f, P = %.3f (%d rows); Table 1 %.3f, P = %.3f",
            t2$lrt_refit, t2$p_refit, t2$rows, t3$lrt_refit, t3$p_refit, t3$rows, t2$lrt_table1, t2$p_table1))

# ---- K. Slot-wise contrasts against Tables S2 and S3 and against the Results --------------------
pairname <- c("clear - medium" = "clear - medium", "clear - dark" = "clear - dark", "medium - dark" = "medium - dark")
stopifnot(all(unique(K$contrast) %in% c("fish - no fish", names(pairname))))
against <- function(resp, cpat, tb) {
  k <- filter(K, response == resp, grepl(cpat, copy))
  j <- inner_join(filter(S23, table == tb), k, by = c("contrast", "within", "slot"), suffix = c("_printed", "_refit"))
  stopifnot(nrow(j) == 198)
  j |> mutate(family = ifelse(contrast == "fish - no fish", "fish against no fish (66)", "colour pairs (132)")) |>
    group_by(family) |>
    summarise(response_refit = resp, copy = unique(k$copy), printed_table = tb, n = n(),
              max_abs_diff_estimate = max(abs(estimate_printed - estimate_refit)),
              max_abs_diff_se = max(abs(se_printed - se_refit)),
              max_abs_diff_p = max(abs(p_value_printed - p_value_refit)),
              correlation_estimates = cor(estimate_printed, estimate_refit),
              same_side_of_0.05 = sum((p_value_printed < 0.05) == (p_value_refit < 0.05)), .groups = "drop")
}
Kcmp <- bind_rows(against("Total distance", "as supplied", "S2"), against("Total distance", "as supplied", "S3"),
                  against("Time spent moving", "as supplied", "S3"), against("Time spent moving", "zeros restored", "S3"),
                  against("Time spent moving", "all 110", "S3"))
out(Kcmp, "reproduction_K_contrasts_against_S2_S3.csv")
kc <- function(r, cpat, tb) filter(Kcmp, response_refit == r, grepl(cpat, copy), printed_table == tb)
s2 <- kc("Total distance", "as supplied", "S2")
add("K", "Table S2 (distance): 198 contrasts refitted on the public dataset",
    ifelse(max(s2$max_abs_diff_estimate) < 0.01 && max(s2$max_abs_diff_se) < 0.01, "reproduced", "not reproduced"),
    sprintf("largest absolute difference: estimate %.3f, SE %.3f, P %.3f; %d of 198 on the same side of 0.05",
            max(s2$max_abs_diff_estimate), max(s2$max_abs_diff_se), max(s2$max_abs_diff_p), sum(s2$same_side_of_0.05)))
s3 <- filter(Kcmp, response_refit == "Time spent moving", printed_table == "S3")
add("K", "Table S3 (captioned time spent moving) against the time-moving contrasts of the refits",
    ifelse(max(s3$correlation_estimates) < 0.9, "not reproduced by any copy", "see detail"),
    paste(sprintf("%s, %s: largest difference in estimate %.2f, correlation %.2f", s3$copy, s3$family, s3$max_abs_diff_estimate, s3$correlation_estimates), collapse = " | "))

# slots at P < 0.05: refits against what the Results report
sig_refit <- K |> filter(p_value < 0.05) |>
  mutate(family = ifelse(contrast == "fish - no fish", "fish against no fish", "colour pairs"),
         item = ifelse(family == "colour pairs", paste0(contrast, " @", hour), hour)) |>
  arrange(slot) |> group_by(response, copy, family, within) |>
  summarise(n_refit = n(), refit_below_0.05 = paste(item, collapse = ", "), .groups = "drop")
sig_rep <- pw |> filter(!is.na(slot)) |>
  mutate(response = recode(response, "distance" = "Total distance", "time moving" = "Time spent moving"),
         family = ifelse(comparison == "fish vs no fish", "fish against no fish", "colour pairs"),
         slot_n = match(slot, hours),
         item = ifelse(family == "colour pairs", paste0(comparison, " @", slot), slot)) |>
  arrange(slot_n) |> group_by(response, family, within) |>
  summarise(n_reported = n(), reported_significant = paste(item, collapse = ", "), .groups = "drop")
grid <- distinct(K, response, copy) |> cross_join(tibble(family = c(rep("fish against no fish", 3), rep("colour pairs", 2)),
                                                         within = c("clear", "medium", "dark", "fish", "no fish")))
Ksig <- grid |> left_join(sig_refit, by = c("response", "copy", "family", "within")) |>
  left_join(sig_rep, by = c("response", "family", "within")) |>
  mutate(across(c(n_refit, n_reported), \(x) coalesce(x, 0L)), across(c(refit_below_0.05, reported_significant), \(x) coalesce(x, "")),
         same_slots = ifelse(family == "fish against no fish", refit_below_0.05 == reported_significant, NA))
out(Ksig, "reproduction_K_significant_slots.csv")
fs <- function(r, cpat) { x <- filter(Ksig, response == r, grepl(cpat, copy), family == "fish against no fish")
  list(all = all(x$same_slots), txt = paste(sprintf("%s: %s", x$within, ifelse(x$refit_below_0.05 == "", "none", x$refit_below_0.05)), collapse = " | ")) }
rep_txt <- function(r) { x <- filter(sig_rep, response == r, family == "fish against no fish") |> arrange(match(within, c("clear", "medium", "dark")))
  paste(sprintf("%s: %s", x$within, x$reported_significant), collapse = " | ") }
add("K", "Distance, fish against no fish: slots below 0.05 in the refit (public dataset) against the Results",
    ifelse(fs("Total distance", "as supplied")$all, "same slots", "different slots"),
    sprintf("refit %s; Results %s", fs("Total distance", "as supplied")$txt, rep_txt("Total distance")))
for (cpat in c("as supplied", "zeros restored", "all 110"))
  add("K", sprintf("Time moving, fish against no fish: slots below 0.05, copy '%s', against the Results", unique(K$copy[grepl(cpat, K$copy) & K$response == "Time spent moving"])),
      ifelse(fs("Time spent moving", cpat)$all, "same slots", "different slots"),
      sprintf("refit %s; Results %s", fs("Time spent moving", cpat)$txt, rep_txt("Time spent moving")))
cp_txt <- function(r, cpat) { x <- filter(Ksig, response == r, grepl(cpat, copy), family == "colour pairs")
  paste(sprintf("[%s] refit: %s; Results: %s", x$within, ifelse(x$refit_below_0.05 == "", "none", x$refit_below_0.05),
                ifelse(x$reported_significant == "", "none with a slot", x$reported_significant)), collapse = " | ") }
add("K", "Distance, colour pairs (Tukey over three pairs within a slot): refit (public dataset) against the Results", "descriptive", cp_txt("Total distance", "as supplied"))
add("K", "Time moving, colour pairs: refit with the 72 zeros restored against the Results", "descriptive", cp_txt("Time spent moving", "zeros restored"))

# The time-moving contrasts that the supplement does not print (logit scale), from the copy that
# reproduces the Results. These are our computations on CC BY data, not a copy of a table.
out(filter(K, response == "Time spent moving", grepl("zeros restored", copy)) |>
      mutate(across(c(estimate, se, ratio), \(x) round(x, 3)), p_value = round(p_value, 4)) |> select(-df),
    "reproduction_K_time_moving_contrasts_zeros_restored.csv")

# ---- L. Distance to the feeder: the backward sequence of Table 1 ---------------------------------
steps <- tribble(~term, ~full, ~reduced,
  "Colour:Fish:Trial", "ColorT*FishT*Trial",                       "ColorT*FishT+ColorT*Trial+FishT*Trial",
  "Colour:Fish",       "ColorT*FishT+ColorT*Trial+FishT*Trial",    "ColorT*Trial+FishT*Trial",
  "Fish:Trial",        "ColorT*Trial+FishT*Trial",                 "FishT+ColorT*Trial",
  "Colour:Trial",      "FishT+ColorT*Trial",                       "FishT+ColorT+Trial",
  "Colour",            "FishT+ColorT+Trial",                       "FishT+Trial",
  "Fish",              "FishT+Trial",                              "Trial",
  "Trial",             "Trial",                                    "1")
feeder_sets <- list("as supplied (36 missing dropped)" = filter(a, !is.na(feeder)),
                    "rows with a distance only (38 dropped)" = filter(a, !is.na(feeder), !is.na(distance)))
L <- bind_rows(lapply(names(feeder_sets), function(nm) bind_rows(lapply(seq_len(nrow(steps)), function(i) {
  f <- fit("feeder", steps$full[i], feeder_sets[[nm]], label = paste("feeder", nm, steps$full[i]))
  r <- fit("feeder", steps$reduced[i], feeder_sets[[nm]], label = paste("feeder", nm, steps$reduced[i]))
  bind_cols(tibble(rows_used = nm, rows = nrow(feeder_sets[[nm]]), term = steps$term[i], model = steps$full[i]), lr(f, r))
})))) |>
  left_join(filter(lrt, response == "Distance to the feeder") |> select(term, lrt_table1 = lrt, df_table1 = df, p_table1 = p_reported), by = "term") |>
  mutate(diff = lrt_refit - lrt_table1, same_side_of_0.05 = (p_refit < 0.05) == (p_table1 < 0.05))
out(L, "reproduction_L_feeder_sequence.csv")
L1 <- filter(L, grepl("as supplied", rows_used))
add("L", "Distance to the feeder: seven likelihood ratio tests of Table 1, refit on the public dataset",
    ifelse(all(L$same_side_of_0.05), "same conclusions, statistics not exact", "see detail"),
    sprintf("largest absolute difference in the statistic %.2f (%s); all seven P on the same side of 0.05 in both row sets: %s; the order of removal is taken from the script, with each term tested at its removal",
            max(abs(L1$diff)), L1$term[which.max(abs(L1$diff))], all(L$same_side_of_0.05)))

# ---- M. R2 and variance components ---------------------------------------------------------------
# Nakagawa's R2 by hand for the normal model (MuMIn, which the script calls, is not in the nix
# shell): marginal = var(fixed part) / total; conditional adds the random-intercept variances.
mTD <- fits[[1]]
vf <- var(as.vector(model.matrix(mTD) %*% fixef(mTD)$cond)); vr <- sum(sapply(VarCorr(mTD)$cond, function(x) x[1])); s2 <- sigma(mTD)^2
M <- bind_rows(V) |> mutate(r2_marginal = NA_real_, r2_conditional = NA_real_)
M$r2_marginal[1] <- vf / (vf + vr + s2); M$r2_conditional[1] <- (vf + vr) / (vf + vr + s2)
M <- M |> mutate(r2_marginal_reported = ifelse(response == "Total distance", TX("r2_marginal_distance"), TX("r2_marginal_time_moving")),
                 r2_conditional_reported = ifelse(response == "Total distance", TX("r2_conditional_distance"), TX("r2_conditional_time_moving")))
out(M, "reproduction_M_variance_r2.csv")
add("M", "R2 of the distance model (marginal, conditional), computed by hand on the refit",
    ifelse(abs(M$r2_marginal[1] - M$r2_marginal_reported[1]) < 0.005 && abs(M$r2_conditional[1] - M$r2_conditional_reported[1]) < 0.005, "reproduced", "see detail"),
    sprintf("refit %.3f and %.3f; reported %.3f and %.3f", M$r2_marginal[1], M$r2_conditional[1], M$r2_marginal_reported[1], M$r2_conditional_reported[1]))
add("M", "R2 of the time-moving model", "not recomputed",
    sprintf("reported %.3f and %.3f; the script uses MuMIn::r.squaredGLMM, not available in the pinned environment", TX("r2_marginal_time_moving"), TX("r2_conditional_time_moving")))
add("M", "Random-intercept SD for arena in the distance model", "descriptive",
    sprintf("arena %.4f, site %.3f, newt %.3f, residual %.3f (log10 units): the arena variance is estimated at zero", M$sd_arena[1], M$sd_site[1], M$sd_newt[1], M$sd_residual[1]))

add("-", "Warnings raised by glmmTMB during the refits", ifelse(length(warns) == 0, "none", sprintf("%d", length(warns))),
    ifelse(length(warns) == 0, "", paste(unique(warns), collapse = " || ")))
S <- bind_rows(summary_rows)
out(S, "reproduction_summary.csv")
print(S, n = Inf, width = 200)
cat(sprintf("\nglmmTMB %s, emmeans %s, %s\n", packageVersion("glmmTMB"), packageVersion("emmeans"), R.version.string))
