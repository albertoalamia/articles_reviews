# 01_prepare_data.R — Kong et al. 2026, BMC Psychiatry (P004)
#
# Stage 2: regional values for the 91 participants, rebuilt from what the paper prints. The
# order of the participants on each regional measure, with their group, is exact (the ROC curves
# of Fig. 3, data/derived/fig3_roc_sequences.csv). The values given to that order are an
# assumption: two spacings are written, so that every later result can be shown under both.
# Nothing is modelled here. A participant cannot be followed from one region to another: each
# region has its own order, and the figure does not link them.
# Input : data/derived/fig3_roc_sequences.csv (tools/digitise_roc.py of the repository)
#         data/raw/table8_motion.csv (group means and SDs of the six regional values, n = 88)
# Output: data/derived/region_values_reconstructed.csv (see data/derived/DERIVATION_LOG.md)
#         No JSON for CmdStan yet: stage 4 adds it once the plan is written.
# Run   : Rscript BMCPsychiatry_brain_function_adolescent_social_anxiety_Kong_2026/R/01_prepare_data.R

library(dplyr)
library(readr)

# Paths and helpers ----

article_dir <- here::here("BMCPsychiatry_brain_function_adolescent_social_anxiety_Kong_2026")

# Scratch runs redirect the output folder with the environment variable.
derived_dir <- Sys.getenv("P004_DERIVED", file.path(article_dir, "data/derived"))

# Read a CSV of the article folder.
read_raw <- function(relative_path) {
  read_csv(file.path(article_dir, relative_path), show_col_types = FALSE, progress = FALSE)
}

# Read the inputs ----

# The sequences come from the same folder the outputs go to (a scratch run reads its own).
sequences <- read_csv(
  file.path(derived_dir, "fig3_roc_sequences.csv"),
  show_col_types = FALSE,
  progress = FALSE
)
table8 <- read_raw("data/raw/table8_motion.csv")

n_patients <- 55
n_controls <- 36
n_all <- n_patients + n_controls

stopifnot(
  nrow(sequences) == 6 * n_all,
  all(sequences$group %in% c("SAD", "HC")),
  nrow(table8) == 6
)

# Values for the ranks ----

# Value at a cumulative probability under a mixture of two normal distributions, 55 parts with
# the mean and SD of the patients and 36 parts with those of the controls.
mixture_quantile <- function(probability, mean_sad, sd_sad, mean_hc, sd_hc) {
  distance_from_target <- function(value) {
    cumulative_sad <- pnorm(value, mean_sad, sd_sad)
    cumulative_hc <- pnorm(value, mean_hc, sd_hc)
    (n_patients * cumulative_sad + n_controls * cumulative_hc) / n_all - probability
  }
  lower_end <- min(mean_sad, mean_hc) - 10 * max(sd_sad, sd_hc)
  upper_end <- max(mean_sad, mean_hc) + 10 * max(sd_sad, sd_hc)
  root <- uniroot(distance_from_target, lower = lower_end, upper = upper_end, tol = 1e-10)
  root$root
}

# The two spacings for one region. The cumulative probability of the participant ranked r from
# the highest value is (91 - r + 0.5) / 91.
#   value_mixture     : the quantile of the two-normal mixture built from the group means and
#                       SDs of Table 8 (88 of the 91 participants), on the paper's z-score scale.
#   value_normal_score: the standard normal quantile, which uses the order and nothing else.
values_for_region <- function(region_summary) {
  region_sequence <- sequences %>%
    filter(
      region == region_summary$region,
      measure == region_summary$measure
    ) %>%
    arrange(rank_from_highest)
  probabilities <- (n_all - region_sequence$rank_from_highest + 0.5) / n_all
  mixture_values <- vapply(
    probabilities,
    mixture_quantile,
    numeric(1),
    mean_sad = region_summary$sad_mean,
    sd_sad = region_summary$sad_sd,
    mean_hc = region_summary$hc_mean,
    sd_hc = region_summary$hc_sd
  )
  region_sequence %>%
    mutate(
      value_mixture = mixture_values,
      value_normal_score = qnorm(probabilities)
    )
}

region_summaries <- split(table8, seq_len(nrow(table8)))
region_values_list <- lapply(region_summaries, values_for_region)
region_values <- bind_rows(region_values_list)

# Checks ----

group_counts <- region_values %>%
  count(region, measure, group)

stopifnot(
  nrow(region_values) == 6 * n_all,
  all(group_counts$n[group_counts$group == "SAD"] == n_patients),
  all(group_counts$n[group_counts$group == "HC"] == n_controls),
  !anyNA(region_values$value_mixture),
  all(diff(region_values$value_mixture[region_values$region == "Cerebellum_6_R"]) < 0)
)

# Write ----

region_values_rounded <- region_values %>%
  mutate(
    value_mixture = round(value_mixture, 6),
    value_normal_score = round(value_normal_score, 6)
  )
write_csv(region_values_rounded, file.path(derived_dir, "region_values_reconstructed.csv"))
cat("region_values_reconstructed.csv:", nrow(region_values_rounded), "rows\n")
