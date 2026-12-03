# 01_functions.R — Secondi et al. 2026, Animal Behaviour (P003)
#
# The two statistics of the posterior predictive condition (notes/04_analysis_plan.md, section
# 5, condition 3; made exact in section 7, 2026-11-30). Sourced by R/01_prepare_data.R, which
# computes them on the data (stage 3, S1), and by R/03_postprocess.R, which computes them on the
# replicated datasets (stage 4, S4): the same two functions in both places. Until 2026-12-03
# they were written inside R/01_prepare_data.R; nothing in them has changed.
# Nothing is read, fitted or written when this file is sourced.
# Needs  : dplyr loaded by the caller.

# T1: bimodality coefficient (g1^2 + 1) / (g2 + 3 (n - 1)^2 / ((n - 2) (n - 3))), with g1 the
# sample skewness and g2 the sample excess kurtosis, both with the small-sample correction.
# 5/9 = 0.556 is the value of a uniform distribution; above it, two modes are suggested.
bimodality_coefficient <- function(values) {
  n <- length(values)
  deviations <- values - mean(values)
  second_moment <- mean(deviations^2)
  third_moment <- mean(deviations^3)
  fourth_moment <- mean(deviations^4)
  skewness_raw <- third_moment / second_moment^1.5
  kurtosis_raw <- fourth_moment / second_moment^2 - 3
  skewness <- sqrt(n * (n - 1)) / (n - 2) * skewness_raw
  kurtosis <- (n - 1) / ((n - 2) * (n - 3)) * ((n + 1) * kurtosis_raw + 6)
  (skewness^2 + 1) / (kurtosis + 3 * (n - 1)^2 / ((n - 2) * (n - 3)))
}

# T2: lag-1 autocorrelation of log10(distance + 1) within newt. Each newt's values are centred
# on its own mean; the correlation is taken over all pairs of consecutive tracked hours, pooled
# over newts. The data frame has one row per newt and slot (22 per newt), distance NA if untracked.
lag1_autocorrelation <- function(series) {
  consecutive_pairs <- series %>%
    arrange(newt, slot) %>%
    group_by(newt) %>%
    mutate(
      centred = log10(distance + 1) - mean(log10(distance + 1), na.rm = TRUE),
      centred_next_hour = lead(centred)
    ) %>%
    ungroup() %>%
    filter(!is.na(centred), !is.na(centred_next_hour))
  list(
    value = cor(consecutive_pairs$centred, consecutive_pairs$centred_next_hour),
    pairs = nrow(consecutive_pairs)
  )
}
