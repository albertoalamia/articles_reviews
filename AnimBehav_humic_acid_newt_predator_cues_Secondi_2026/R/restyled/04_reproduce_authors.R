# 04_reproduce_authors.R — Secondi et al. 2026, Animal Behaviour (P003)
#
# Restyled copy of R/04_reproduce_authors.R (R style of the root CLAUDE.md, 2026-11-29): the same
# computations and the same output tables, written one statement per line with named objects.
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
# Run    : Rscript AnimBehav_humic_acid_newt_predator_cues_Secondi_2026/R/restyled/04_reproduce_authors.R
#          (about one minute)

library(dplyr)
library(tidyr)
library(readr)
library(glmmTMB)
library(emmeans)

# Paths and helpers ----

article_dir <- here::here("AnimBehav_humic_acid_newt_predator_cues_Secondi_2026")

# Scratch runs redirect the folders with the environment variables.
derived_dir <- Sys.getenv("P003_DERIVED", file.path(article_dir, "data/derived"))
tables_dir <- Sys.getenv("P003_TABLES", file.path(article_dir, "output/tables"))

# Read a CSV of the article folder.
read_raw <- function(relative_path) {
  read_csv(file.path(article_dir, relative_path), show_col_types = FALSE, progress = FALSE)
}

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

# Numbers transcribed from the paper ----

table1_tests <- read_raw("data/raw/table1_lrt.csv")
text_numbers <- read_raw("data/raw/text_numbers.csv")
reported_pairwise <- read_raw("data/raw/pairwise_significant.csv")
printed_contrasts <- read_raw("data/raw/tableS2_S3_contrasts.csv")

# Value of one quantity transcribed from the text, as a number.
text_number <- function(quantity_name) {
  as.numeric(text_numbers$value[text_numbers$quantity == quantity_name])
}

# The paper's name of each slot: 1500 is 15:30-16:00, ..., 1200 is 12:30-13:00.
slot_hours <- sprintf("%02d00", c(15:23, 0:12))

# The sequences, with the authors' variable names ----

# The authors' names and level order are kept, so that the formulas below are theirs verbatim.
sequences <- read_csv(file.path(derived_dir, "sequences.csv"), show_col_types = FALSE) %>%
  mutate(
    SiteID = factor(site),
    NewtID = factor(newt),
    Arena = factor(arena),
    Trial = factor(slot),
    ColorT = factor(colour, levels = c("clear", "medium", "dark")),
    FishT = factor(fish, levels = c("fish", "no fish"))
  )

# The authors' models ----

random_part <- "(1|Arena)+(1|SiteID/NewtID)"
three_way_part <- "ColorT*FishT*Trial"
two_way_part <- "ColorT*FishT+ColorT*Trial+FishT*Trial"

# Fit one model: response ~ fixed part + the authors' random intercepts.
fit_authors_model <- function(response_name, fixed_part, data, family = gaussian(), label) {
  model_formula <- as.formula(paste(response_name, "~", fixed_part, "+", random_part))
  record_warnings(
    glmmTMB(model_formula, family = family, data = data),
    label
  )
}

# Likelihood ratio test between two nested fits. The log-likelihood at the optimum is taken
# from the optimiser: logLik() returns NA when the Hessian is not positive definite, which
# happens here when a random-intercept variance is estimated at zero.
likelihood_ratio_test <- function(fit_full, fit_reduced) {
  statistic <- 2 * (fit_reduced$fit$objective - fit_full$fit$objective)
  degrees <- length(fit_full$fit$par) - length(fit_reduced$fit$par)
  tibble(
    lrt_refit = statistic,
    df_refit = degrees,
    p_refit = pchisq(statistic, degrees, lower.tail = FALSE)
  )
}

# Did the optimiser converge? Hessian warnings are listed at the end of the summary.
optimiser_converged <- function(model_fit) {
  model_fit$fit$convergence == 0
}

# Slot-wise contrasts of a fitted model, with the two emmeans calls of the authors' script:
# fish against no fish within colour and slot, and the three colour pairs (Tukey) within cue
# and slot.
slot_contrasts <- function(model_fit) {
  cue_means <- emmeans(model_fit, ~ FishT | ColorT | Trial)
  cue_contrasts <- as.data.frame(contrast(cue_means, "tukey")) %>%
    transmute(
      contrast = "fish - no fish",
      within = as.character(ColorT),
      slot = as.integer(as.character(Trial)),
      estimate,
      se = SE,
      df,
      ratio = estimate / SE,
      p_value = p.value
    )
  colour_means <- emmeans(model_fit, ~ ColorT | FishT | Trial)
  colour_contrasts <- as.data.frame(contrast(colour_means, "tukey")) %>%
    transmute(
      contrast = as.character(contrast),
      within = as.character(FishT),
      slot = as.integer(as.character(Trial)),
      estimate,
      se = SE,
      df,
      ratio = estimate / SE,
      p_value = p.value
    )
  bind_rows(cue_contrasts, colour_contrasts) %>%
    mutate(hour = slot_hours[slot], .after = slot)
}

# J. The three-way term: distance and time moving, by copy of the data ----

# Distance: as supplied, and with the 38 untracked sequences set to 0.
distance_supplied <- sequences %>%
  filter(!is.na(distance)) %>%
  mutate(y = log10(distance + 1))
distance_untracked_0 <- sequences %>%
  mutate(y = log10(coalesce(distance, 0) + 1))

# Time moving as a proportion of the 1800 s: as supplied, with the 72 zeros restored, and with
# all 110 missing values set to 0.
moving_supplied <- sequences %>%
  filter(!is.na(moving)) %>%
  mutate(y = moving / 1800)
moving_zeros_restored <- sequences %>%
  filter(!is.na(moving_zeros_restored)) %>%
  mutate(y = moving_zeros_restored / 1800)
moving_all_missing_0 <- sequences %>%
  mutate(y = moving_all_missing_0 / 1800)

data_copies <- list(
  list(
    response = "Total distance",
    copy = "as supplied (38 untracked dropped)",
    data = distance_supplied,
    family = gaussian()
  ),
  list(
    response = "Total distance",
    copy = "38 untracked set to 0",
    data = distance_untracked_0,
    family = gaussian()
  ),
  list(
    response = "Time spent moving",
    copy = "as supplied (110 missing dropped)",
    data = moving_supplied,
    family = ordbeta()
  ),
  list(
    response = "Time spent moving",
    copy = "72 zeros restored (38 untracked dropped)",
    data = moving_zeros_restored,
    family = ordbeta()
  ),
  list(
    response = "Time spent moving",
    copy = "all 110 missing set to 0",
    data = moving_all_missing_0,
    family = ordbeta()
  )
)

# Fit the authors' model and the model without the three-way term on one copy of the data.
# Returns the likelihood ratio test of the three-way term next to the one of Table 1, the
# slot-wise contrasts of the full model, the standard deviations of its random intercepts
# (and of the residuals, normal model), and the full fit.
fit_one_copy <- function(data_copy) {
  copy_label <- paste(data_copy$response, data_copy$copy, sep = " | ")
  fit_full <- fit_authors_model(
    "y",
    three_way_part,
    data_copy$data,
    data_copy$family,
    copy_label
  )
  fit_reduced <- fit_authors_model(
    "y",
    two_way_part,
    data_copy$data,
    data_copy$family,
    paste(copy_label, "(no three-way)")
  )

  # The test of the three-way term.
  table1_row <- table1_tests %>%
    filter(
      response == data_copy$response,
      term == "Colour:Fish:Trial",
      source == "Table 1"
    )
  copy_description <- tibble(
    response = data_copy$response,
    copy = data_copy$copy,
    rows = nrow(data_copy$data),
    converged = optimiser_converged(fit_full) && optimiser_converged(fit_reduced)
  )
  copy_test <- likelihood_ratio_test(fit_full, fit_reduced)
  copy_reported <- tibble(
    lrt_table1 = table1_row$lrt,
    p_table1 = table1_row$p_reported
  )
  three_way_row <- bind_cols(copy_description, copy_test, copy_reported)

  # The slot-wise contrasts.
  copy_contrasts <- slot_contrasts(fit_full) %>%
    mutate(response = data_copy$response, copy = data_copy$copy, .before = 1)

  # The variance components.
  variance_parts <- VarCorr(fit_full)$cond
  if (data_copy$family$family == "gaussian") {
    residual_sd <- sigma(fit_full)
  } else {
    residual_sd <- NA_real_
  }
  variance_row <- tibble(
    response = data_copy$response,
    copy = data_copy$copy,
    sd_arena = attr(variance_parts$Arena, "stddev"),
    sd_site = attr(variance_parts$SiteID, "stddev"),
    sd_newt = attr(variance_parts[["NewtID:SiteID"]], "stddev"),
    sd_residual = residual_sd
  )

  list(
    three_way = three_way_row,
    contrasts = copy_contrasts,
    variance = variance_row,
    fit = fit_full
  )
}
copy_results <- lapply(data_copies, fit_one_copy)
three_way_rows <- lapply(copy_results, function(copy_result) copy_result$three_way)
contrast_rows <- lapply(copy_results, function(copy_result) copy_result$contrasts)
variance_rows <- lapply(copy_results, function(copy_result) copy_result$variance)
full_fits <- lapply(copy_results, function(copy_result) copy_result$fit)

statistic_text <- table1_tests$lrt[table1_tests$source == "Results text"]
three_way_tests <- bind_rows(three_way_rows) %>%
  mutate(
    lrt_text = ifelse(response == "Total distance", statistic_text, NA_real_),
    diff_table1 = lrt_refit - lrt_table1,
    p_same_3dp = abs(round(p_refit, 3) - p_table1) <= 0.0011
  )
refit_contrasts <- bind_rows(contrast_rows)
write_table(three_way_tests, "reproduction_J_three_way_lrt.csv")

# Row of the three-way table for one response and one copy of the data.
three_way_test_of <- function(response_name, copy_pattern) {
  filter(three_way_tests, response == response_name, grepl(copy_pattern, copy))
}
distance_test <- three_way_test_of("Total distance", "as supplied")
moving_test_supplied <- three_way_test_of("Time spent moving", "as supplied")
moving_test_zeros <- three_way_test_of("Time spent moving", "zeros restored")
moving_test_all_0 <- three_way_test_of("Time spent moving", "all 110")

distance_verdict <- ifelse(
  abs(distance_test$lrt_refit - distance_test$lrt_text) < 0.0015,
  "reproduces the text, not Table 1",
  "see detail"
)
distance_detail <- sprintf(
  "refit %.3f on %d df, P = %.4f (%d rows); text %.3f; Table 1 %.3f",
  distance_test$lrt_refit,
  distance_test$df_refit,
  distance_test$p_refit,
  distance_test$rows,
  distance_test$lrt_text,
  distance_test$lrt_table1
)
add_check(
  "J",
  "Distance, three-way term: refit on the public dataset against the Results text and Table 1",
  distance_verdict,
  distance_detail
)

moving_supplied_verdict <- ifelse(
  moving_test_supplied$p_refit < 0.05,
  "below 0.05",
  "not below 0.05 on the supplied data"
)
moving_supplied_detail <- sprintf(
  "refit %.3f on %d df, P = %.3f (%d rows); Table 1 %.3f, P = %.3f",
  moving_test_supplied$lrt_refit,
  moving_test_supplied$df_refit,
  moving_test_supplied$p_refit,
  moving_test_supplied$rows,
  moving_test_supplied$lrt_table1,
  moving_test_supplied$p_table1
)
add_check(
  "J",
  "Time moving, three-way term: refit on the public dataset as supplied",
  moving_supplied_verdict,
  moving_supplied_detail
)

moving_copies_verdict <- ifelse(
  moving_test_zeros$p_same_3dp,
  "the copy with the 72 zeros restored gives the P of Table 1",
  "see detail"
)
moving_copies_detail <- sprintf(
  paste0(
    "zeros restored: %.3f, P = %.3f (%d rows); all missing 0: %.3f, P = %.3f (%d rows); ",
    "Table 1 %.3f, P = %.3f"
  ),
  moving_test_zeros$lrt_refit,
  moving_test_zeros$p_refit,
  moving_test_zeros$rows,
  moving_test_all_0$lrt_refit,
  moving_test_all_0$p_refit,
  moving_test_all_0$rows,
  moving_test_zeros$lrt_table1,
  moving_test_zeros$p_table1
)
add_check(
  "J",
  paste0(
    "Time moving, three-way term: refit with the 72 zeros restored, ",
    "and with all 110 missing set to 0"
  ),
  moving_copies_verdict,
  moving_copies_detail
)

# K. Slot-wise contrasts against Tables S2 and S3 and against the Results ----

# The refit must name the contrasts as the parsed tables do.
allowed_contrasts <- c("fish - no fish", "clear - medium", "clear - dark", "medium - dark")
stopifnot(all(unique(refit_contrasts$contrast) %in% allowed_contrasts))

# Compare the 198 contrasts of one refit with one printed table, by family of contrasts.
compare_with_printed <- function(response_name, copy_pattern, printed_table_name) {
  refit_rows <- refit_contrasts %>%
    filter(response == response_name, grepl(copy_pattern, copy))
  printed_rows <- printed_contrasts %>%
    filter(table == printed_table_name)
  joined_rows <- inner_join(
    printed_rows,
    refit_rows,
    by = c("contrast", "within", "slot"),
    suffix = c("_printed", "_refit")
  )
  stopifnot(nrow(joined_rows) == 198)
  joined_rows %>%
    mutate(
      family = ifelse(
        contrast == "fish - no fish",
        "fish against no fish (66)",
        "colour pairs (132)"
      )
    ) %>%
    group_by(family) %>%
    summarise(
      response_refit = response_name,
      copy = unique(refit_rows$copy),
      printed_table = printed_table_name,
      n = n(),
      max_abs_diff_estimate = max(abs(estimate_printed - estimate_refit)),
      max_abs_diff_se = max(abs(se_printed - se_refit)),
      max_abs_diff_p = max(abs(p_value_printed - p_value_refit)),
      correlation_estimates = cor(estimate_printed, estimate_refit),
      same_side_of_0.05 = sum((p_value_printed < 0.05) == (p_value_refit < 0.05)),
      .groups = "drop"
    )
}
contrast_comparison <- bind_rows(
  compare_with_printed("Total distance", "as supplied", "S2"),
  compare_with_printed("Total distance", "as supplied", "S3"),
  compare_with_printed("Time spent moving", "as supplied", "S3"),
  compare_with_printed("Time spent moving", "zeros restored", "S3"),
  compare_with_printed("Time spent moving", "all 110", "S3")
)
write_table(contrast_comparison, "reproduction_K_contrasts_against_S2_S3.csv")

# Table S2 against the distance refit on the public dataset.
s2_comparison <- contrast_comparison %>%
  filter(
    response_refit == "Total distance",
    grepl("as supplied", copy),
    printed_table == "S2"
  )
s2_largest_estimate <- max(s2_comparison$max_abs_diff_estimate)
s2_largest_se <- max(s2_comparison$max_abs_diff_se)
s2_verdict <- ifelse(
  s2_largest_estimate < 0.01 && s2_largest_se < 0.01,
  "reproduced",
  "not reproduced"
)
s2_detail <- sprintf(
  paste0(
    "largest absolute difference: estimate %.3f, SE %.3f, P %.3f; ",
    "%d of 198 on the same side of 0.05"
  ),
  s2_largest_estimate,
  s2_largest_se,
  max(s2_comparison$max_abs_diff_p),
  sum(s2_comparison$same_side_of_0.05)
)
add_check(
  "K",
  "Table S2 (distance): 198 contrasts refitted on the public dataset",
  s2_verdict,
  s2_detail
)

# Table S3 against the time-moving refits on the three copies.
s3_comparison <- contrast_comparison %>%
  filter(response_refit == "Time spent moving", printed_table == "S3")
s3_verdict <- ifelse(
  max(s3_comparison$correlation_estimates) < 0.9,
  "not reproduced by any copy",
  "see detail"
)
s3_listed <- sprintf(
  "%s, %s: largest difference in estimate %.2f, correlation %.2f",
  s3_comparison$copy,
  s3_comparison$family,
  s3_comparison$max_abs_diff_estimate,
  s3_comparison$correlation_estimates
)
s3_detail <- paste(s3_listed, collapse = " | ")
add_check(
  "K",
  "Table S3 (captioned time spent moving) against the time-moving contrasts of the refits",
  s3_verdict,
  s3_detail
)

# Slots at P < 0.05 in the refits.
refit_significant <- refit_contrasts %>%
  filter(p_value < 0.05) %>%
  mutate(
    family = ifelse(contrast == "fish - no fish", "fish against no fish", "colour pairs"),
    item = ifelse(family == "colour pairs", paste0(contrast, " @", hour), hour)
  ) %>%
  arrange(slot) %>%
  group_by(response, copy, family, within) %>%
  summarise(
    n_refit = n(),
    refit_below_0.05 = paste(item, collapse = ", "),
    .groups = "drop"
  )

# Slots the Results report as significant.
reported_significant <- reported_pairwise %>%
  filter(!is.na(slot)) %>%
  mutate(
    response = recode(
      response,
      "distance" = "Total distance",
      "time moving" = "Time spent moving"
    ),
    family = ifelse(comparison == "fish vs no fish", "fish against no fish", "colour pairs"),
    slot_number = match(slot, slot_hours),
    item = ifelse(family == "colour pairs", paste0(comparison, " @", slot), slot)
  ) %>%
  arrange(slot_number) %>%
  group_by(response, family, within) %>%
  summarise(
    n_reported = n(),
    reported_significant = paste(item, collapse = ", "),
    .groups = "drop"
  )

# One row per response, copy and stratum, refit next to the Results.
strata <- tibble(
  family = c(rep("fish against no fish", 3), rep("colour pairs", 2)),
  within = c("clear", "medium", "dark", "fish", "no fish")
)
significant_slots <- refit_contrasts %>%
  distinct(response, copy) %>%
  cross_join(strata) %>%
  left_join(refit_significant, by = c("response", "copy", "family", "within")) %>%
  left_join(reported_significant, by = c("response", "family", "within")) %>%
  mutate(
    across(c(n_refit, n_reported), function(count) coalesce(count, 0L)),
    across(c(refit_below_0.05, reported_significant), function(slots) coalesce(slots, "")),
    same_slots = ifelse(
      family == "fish against no fish",
      refit_below_0.05 == reported_significant,
      NA
    )
  )
write_table(significant_slots, "reproduction_K_significant_slots.csv")

# Fish against no fish in one refit: are the slots those of the Results, and which are they.
refit_cue_slots <- function(response_name, copy_pattern) {
  cue_rows <- significant_slots %>%
    filter(
      response == response_name,
      grepl(copy_pattern, copy),
      family == "fish against no fish"
    )
  slots_or_none <- ifelse(cue_rows$refit_below_0.05 == "", "none", cue_rows$refit_below_0.05)
  slots_listed <- sprintf("%s: %s", cue_rows$within, slots_or_none)
  list(
    same_slots = all(cue_rows$same_slots),
    text = paste(slots_listed, collapse = " | ")
  )
}

# Fish against no fish in the Results, by water colour.
reported_cue_slots <- function(response_name) {
  cue_rows <- reported_significant %>%
    filter(response == response_name, family == "fish against no fish") %>%
    arrange(match(within, c("clear", "medium", "dark")))
  slots_listed <- sprintf("%s: %s", cue_rows$within, cue_rows$reported_significant)
  paste(slots_listed, collapse = " | ")
}

distance_cue_slots <- refit_cue_slots("Total distance", "as supplied")
distance_slots_verdict <- ifelse(distance_cue_slots$same_slots, "same slots", "different slots")
distance_slots_detail <- sprintf(
  "refit %s; Results %s",
  distance_cue_slots$text,
  reported_cue_slots("Total distance")
)
add_check(
  "K",
  paste0(
    "Distance, fish against no fish: slots below 0.05 in the refit (public dataset) ",
    "against the Results"
  ),
  distance_slots_verdict,
  distance_slots_detail
)

for (copy_pattern in c("as supplied", "zeros restored", "all 110")) {
  is_this_copy <- grepl(copy_pattern, refit_contrasts$copy) &
    refit_contrasts$response == "Time spent moving"
  copy_name <- unique(refit_contrasts$copy[is_this_copy])
  moving_cue_slots <- refit_cue_slots("Time spent moving", copy_pattern)
  moving_slots_title <- sprintf(
    "Time moving, fish against no fish: slots below 0.05, copy '%s', against the Results",
    copy_name
  )
  moving_slots_verdict <- ifelse(moving_cue_slots$same_slots, "same slots", "different slots")
  moving_slots_detail <- sprintf(
    "refit %s; Results %s",
    moving_cue_slots$text,
    reported_cue_slots("Time spent moving")
  )
  add_check("K", moving_slots_title, moving_slots_verdict, moving_slots_detail)
}

# Colour pairs in one refit next to those of the Results, by cue treatment.
colour_pairs_text <- function(response_name, copy_pattern) {
  pair_rows <- significant_slots %>%
    filter(
      response == response_name,
      grepl(copy_pattern, copy),
      family == "colour pairs"
    )
  refit_or_none <- ifelse(pair_rows$refit_below_0.05 == "", "none", pair_rows$refit_below_0.05)
  reported_or_none <- ifelse(
    pair_rows$reported_significant == "",
    "none with a slot",
    pair_rows$reported_significant
  )
  pairs_listed <- sprintf(
    "[%s] refit: %s; Results: %s",
    pair_rows$within,
    refit_or_none,
    reported_or_none
  )
  paste(pairs_listed, collapse = " | ")
}
add_check(
  "K",
  paste0(
    "Distance, colour pairs (Tukey over three pairs within a slot): ",
    "refit (public dataset) against the Results"
  ),
  "descriptive",
  colour_pairs_text("Total distance", "as supplied")
)
add_check(
  "K",
  "Time moving, colour pairs: refit with the 72 zeros restored against the Results",
  "descriptive",
  colour_pairs_text("Time spent moving", "zeros restored")
)

# The time-moving contrasts that the supplement does not print (logit scale), from the copy
# that reproduces the Results. These are our computations on CC BY data, not a copy of a table.
moving_contrasts <- refit_contrasts %>%
  filter(response == "Time spent moving", grepl("zeros restored", copy)) %>%
  mutate(
    across(c(estimate, se, ratio), function(value) round(value, 3)),
    p_value = round(p_value, 4)
  ) %>%
  select(-df)
write_table(moving_contrasts, "reproduction_K_time_moving_contrasts_zeros_restored.csv")

# L. Distance to the feeder: the backward sequence of Table 1 ----

# Each term is tested when it is removed; the order of removal is the one of the script.
feeder_steps <- tribble(
  ~term,               ~full,                                   ~reduced,
  "Colour:Fish:Trial", "ColorT*FishT*Trial",                    two_way_part,
  "Colour:Fish",       "ColorT*FishT+ColorT*Trial+FishT*Trial", "ColorT*Trial+FishT*Trial",
  "Fish:Trial",        "ColorT*Trial+FishT*Trial",              "FishT+ColorT*Trial",
  "Colour:Trial",      "FishT+ColorT*Trial",                    "FishT+ColorT+Trial",
  "Colour",            "FishT+ColorT+Trial",                    "FishT+Trial",
  "Fish",              "FishT+Trial",                           "Trial",
  "Trial",             "Trial",                                 "1"
)

# Two sets of rows: all those with a distance to the feeder, and those that also have a distance.
feeder_supplied <- sequences %>%
  filter(!is.na(feeder))
feeder_with_distance <- sequences %>%
  filter(!is.na(feeder), !is.na(distance))
feeder_sets <- list(
  "as supplied (36 missing dropped)" = feeder_supplied,
  "rows with a distance only (38 dropped)" = feeder_with_distance
)

# Test one term of the sequence on one set of rows: fit the model with and without it.
test_feeder_step <- function(step, rows_used) {
  feeder_data <- feeder_sets[[rows_used]]
  fit_full <- fit_authors_model(
    "feeder",
    feeder_steps$full[step],
    feeder_data,
    label = paste("feeder", rows_used, feeder_steps$full[step])
  )
  fit_reduced <- fit_authors_model(
    "feeder",
    feeder_steps$reduced[step],
    feeder_data,
    label = paste("feeder", rows_used, feeder_steps$reduced[step])
  )
  step_description <- tibble(
    rows_used = rows_used,
    rows = nrow(feeder_data),
    term = feeder_steps$term[step],
    model = feeder_steps$full[step]
  )
  step_test <- likelihood_ratio_test(fit_full, fit_reduced)
  bind_cols(step_description, step_test)
}

# Test the seven terms, in the order of removal, on one set of rows.
test_feeder_set <- function(rows_used) {
  step_rows <- lapply(seq_len(nrow(feeder_steps)), test_feeder_step, rows_used = rows_used)
  bind_rows(step_rows)
}
feeder_rows <- lapply(names(feeder_sets), test_feeder_set)

feeder_table1 <- table1_tests %>%
  filter(response == "Distance to the feeder") %>%
  select(term, lrt_table1 = lrt, df_table1 = df, p_table1 = p_reported)
feeder_tests <- bind_rows(feeder_rows) %>%
  left_join(feeder_table1, by = "term") %>%
  mutate(
    diff = lrt_refit - lrt_table1,
    same_side_of_0.05 = (p_refit < 0.05) == (p_table1 < 0.05)
  )
write_table(feeder_tests, "reproduction_L_feeder_sequence.csv")

feeder_tests_supplied <- feeder_tests %>%
  filter(grepl("as supplied", rows_used))
all_same_side <- all(feeder_tests$same_side_of_0.05)
largest_difference <- max(abs(feeder_tests_supplied$diff))
term_of_largest <- feeder_tests_supplied$term[which.max(abs(feeder_tests_supplied$diff))]
feeder_verdict <- ifelse(all_same_side, "same conclusions, statistics not exact", "see detail")
feeder_detail <- sprintf(
  paste0(
    "largest absolute difference in the statistic %.2f (%s); all seven P on the same side ",
    "of 0.05 in both row sets: %s; the order of removal is taken from the script, ",
    "with each term tested at its removal"
  ),
  largest_difference,
  term_of_largest,
  all_same_side
)
add_check(
  "L",
  "Distance to the feeder: seven likelihood ratio tests of Table 1, refit on the public dataset",
  feeder_verdict,
  feeder_detail
)

# M. R2 and variance components ----

# Nakagawa's R2 by hand for the normal model (MuMIn, which the script calls, is not in the nix
# shell): marginal = var(fixed part) / total; conditional adds the random-intercept variances.
fit_distance <- full_fits[[1]]
fixed_prediction <- as.vector(model.matrix(fit_distance) %*% fixef(fit_distance)$cond)
variance_fixed <- var(fixed_prediction)
random_variances <- sapply(
  VarCorr(fit_distance)$cond,
  function(variance_matrix) variance_matrix[1]
)
variance_random <- sum(random_variances)
variance_residual <- sigma(fit_distance)^2
variance_total <- variance_fixed + variance_random + variance_residual

variance_r2 <- bind_rows(variance_rows) %>%
  mutate(r2_marginal = NA_real_, r2_conditional = NA_real_)
variance_r2$r2_marginal[1] <- variance_fixed / variance_total
variance_r2$r2_conditional[1] <- (variance_fixed + variance_random) / variance_total
variance_r2 <- variance_r2 %>%
  mutate(
    r2_marginal_reported = ifelse(
      response == "Total distance",
      text_number("r2_marginal_distance"),
      text_number("r2_marginal_time_moving")
    ),
    r2_conditional_reported = ifelse(
      response == "Total distance",
      text_number("r2_conditional_distance"),
      text_number("r2_conditional_time_moving")
    )
  )
write_table(variance_r2, "reproduction_M_variance_r2.csv")

marginal_differs_by <- abs(variance_r2$r2_marginal[1] - variance_r2$r2_marginal_reported[1])
conditional_differs_by <- abs(
  variance_r2$r2_conditional[1] - variance_r2$r2_conditional_reported[1]
)
r2_verdict <- ifelse(
  marginal_differs_by < 0.005 && conditional_differs_by < 0.005,
  "reproduced",
  "see detail"
)
r2_detail <- sprintf(
  "refit %.3f and %.3f; reported %.3f and %.3f",
  variance_r2$r2_marginal[1],
  variance_r2$r2_conditional[1],
  variance_r2$r2_marginal_reported[1],
  variance_r2$r2_conditional_reported[1]
)
add_check(
  "M",
  "R2 of the distance model (marginal, conditional), computed by hand on the refit",
  r2_verdict,
  r2_detail
)

r2_moving_detail <- sprintf(
  paste0(
    "reported %.3f and %.3f; the script uses MuMIn::r.squaredGLMM, ",
    "not available in the pinned environment"
  ),
  text_number("r2_marginal_time_moving"),
  text_number("r2_conditional_time_moving")
)
add_check("M", "R2 of the time-moving model", "not recomputed", r2_moving_detail)

arena_detail <- sprintf(
  paste0(
    "arena %.4f, site %.3f, newt %.3f, residual %.3f (log10 units): ",
    "the arena variance is estimated at zero"
  ),
  variance_r2$sd_arena[1],
  variance_r2$sd_site[1],
  variance_r2$sd_newt[1],
  variance_r2$sd_residual[1]
)
add_check(
  "M",
  "Random-intercept SD for arena in the distance model",
  "descriptive",
  arena_detail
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
  "Warnings raised by glmmTMB during the refits",
  warnings_result,
  warnings_detail
)

check_summary <- bind_rows(check_rows)
write_table(check_summary, "reproduction_summary.csv")
print(check_summary, n = Inf, width = 200)

versions_line <- sprintf(
  "\nglmmTMB %s, emmeans %s, %s\n",
  packageVersion("glmmTMB"),
  packageVersion("emmeans"),
  R.version.string
)
cat(versions_line)
