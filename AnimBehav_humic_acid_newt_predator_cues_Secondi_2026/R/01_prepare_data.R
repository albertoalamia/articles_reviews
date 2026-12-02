# 01_prepare_data.R — Secondi et al. 2026, Animal Behaviour (P003)
#
# The version before the R style of the root CLAUDE.md (2026-11-29) is in R/legacy/: same
# computations and outputs, kept for reference.
#
# Stage 2: one tidy file of the 1,166 sequences from the authors' public dataset, with the three
# copies of "time spent moving" that the reproduction compares. Nothing is modelled here.
# Stage 3, step S1 of notes/04_analysis_plan.md (section 8): the hours of the run, the spline
# basis, the design matrix of the mean structures M0-M3, the folds of newts, the two observed
# statistics of the posterior predictive condition (T1, T2), and the joint table of time moving
# and distance. sequences.csv is written as before, unchanged.
# Input : data/raw/authors/2026-11-25_zenodo_18200380_dataset.xlsx (unchanged; RECEIVED_LOG.md)
# Output: data/derived/sequences.csv, design_M3.csv, design_columns.csv, folds.csv
#         (see data/derived/DERIVATION_LOG.md)
#         output/tables/stage3_observed_T1_T2.csv, stage3_moving_by_distance.csv
#         JSON for CmdStan is written here at stage 4, not before.
# Run   : Rscript AnimBehav_humic_acid_newt_predator_cues_Secondi_2026/R/01_prepare_data.R

library(dplyr)
library(readr)
library(readxl)

# Paths ----

article_dir <- here::here("AnimBehav_humic_acid_newt_predator_cues_Secondi_2026")
dataset_path <- file.path(article_dir, "data/raw/authors/2026-11-25_zenodo_18200380_dataset.xlsx")

# Scratch runs redirect the output folders with the environment variables.
derived_dir <- Sys.getenv("P003_DERIVED", file.path(article_dir, "data/derived"))
tables_dir <- Sys.getenv("P003_TABLES", file.path(article_dir, "output/tables"))

# Read the authors' dataset ----

dataset <- read_excel(dataset_path, sheet = 1, na = "NA")
names(dataset) <- trimws(names(dataset))

# The paper's name of each slot: 1500 is 15:30-16:00, ..., 1200 is 12:30-13:00.
slot_hours <- sprintf("%02d00", c(15:23, 0:12))

# Tidy names and the three copies of time moving ----

# Distances are in cm and time moving in seconds of 1800, as supplied.
# Copy 2 sets time moving to 0 where the newt was tracked and did not move (72 sequences).
# Copy 3 sets every missing time moving to 0 (the 72 above and the 38 untracked sequences).
sequences <- dataset %>%
  mutate(across(where(is.character), trimws)) %>%
  transmute(
    newt = NewtID,
    site = SiteID,
    arena = Arena,
    test_date = as.Date(Date_Test),
    colour = tolower(sub("^[0-9]\\.", "", Color_Treatment)),
    fish = tolower(Fish_Treatment),
    slot = as.integer(Trial),
    hour = slot_hours[slot],
    distance = D.tot,
    feeder = DF.mean,
    moving = Mov.cum,
    tracked = !is.na(D.tot),
    zero_distance = !is.na(D.tot) & D.tot == 0,
    moving_zeros_restored = ifelse(is.na(Mov.cum) & zero_distance, 0, Mov.cum),
    moving_all_missing_0 = ifelse(is.na(Mov.cum), 0, Mov.cum)
  ) %>%
  arrange(newt, slot)

# Checks ----

sequences_per_newt <- count(sequences, newt)
moving_observed <- sequences$moving[!is.na(sequences$moving)]
stopifnot(
  nrow(sequences) == 1166,
  n_distinct(sequences$newt) == 53,
  all(sequences_per_newt$n == 22),
  sum(is.na(sequences$distance)) == 38,
  sum(is.na(sequences$feeder)) == 36,
  sum(is.na(sequences$moving)) == 110,
  sum(sequences$zero_distance) == 72,
  sum(is.na(sequences$moving_zeros_restored)) == 38,
  !anyNA(sequences$moving_all_missing_0),
  all(moving_observed > 0)
)

# Write ----

write_csv(sequences, file.path(derived_dir, "sequences.csv"))
cat("sequences.csv:", nrow(sequences), "rows,", n_distinct(sequences$newt), "newts\n")

# Stage 3: hours of the run and spline basis ----

# t = slot - 1: hours from the start of the first sequence (15:30). The knots are the two light
# changes of the Methods: lights off at 23:30 (t = 8), lights on at 04:30 (t = 13).
knot_lights_off <- 8
knot_lights_on <- 13
hours_of_run <- sequences$slot - 1

# One spline term above a knot: (t - knot) where positive, 0 otherwise.
hinge <- function(hours, knot) {
  pmax(hours - knot, 0)
}

# b(t) = (1, t, (t - 8)+, (t - 13)+), one row per sequence.
basis <- cbind(
  1,
  hours_of_run,
  hinge(hours_of_run, knot_lights_off),
  hinge(hours_of_run, knot_lights_on)
)

# Stage 3: design matrix of M3, of which M0-M2 are subsets of columns ----

# Indicators of the colour and of the cue, one value per sequence.
is_clear <- as.numeric(sequences$colour == "clear")
is_medium <- as.numeric(sequences$colour == "medium")
is_dark <- as.numeric(sequences$colour == "dark")
has_cue <- as.numeric(sequences$fish == "fish")

# The four basis columns multiplied by an indicator, named <block>_0 to <block>_3.
basis_block <- function(indicator, block_name) {
  block <- basis * indicator
  colnames(block) <- paste0(block_name, "_", 0:3)
  block
}

# alpha_c: the time curve without cue, per colour. gamma: the cue effect in clear water.
# delta_c: how the cue effect in medium and in dark water differs from that in clear water.
design_m3 <- cbind(
  basis_block(is_clear, "alpha_clear"),
  basis_block(is_medium, "alpha_medium"),
  basis_block(is_dark, "alpha_dark"),
  basis_block(has_cue, "gamma"),
  basis_block(has_cue * is_medium, "delta_medium"),
  basis_block(has_cue * is_dark, "delta_dark")
)

# Which columns each mean structure uses. M2 takes only the first element of each delta.
term_names <- c(
  "level at 15:30",
  "slope per hour, evening",
  "change of slope at lights off",
  "change of slope at lights on"
)
design_columns <- tibble(
  column = colnames(design_m3),
  block = sub("_[0-3]$", "", column),
  element = as.integer(sub("^.*_", "", column)),
  term = term_names[element + 1],
  in_M0 = grepl("^alpha", block),
  in_M1 = in_M0 | block == "gamma",
  in_M2 = in_M1 | (grepl("^delta", block) & element == 0),
  in_M3 = TRUE
)

# The plan's numbers of parameters, and no column that is a combination of the others among the
# sequences with a distance.
design_tracked <- design_m3[sequences$tracked, ]
stopifnot(
  sum(design_columns$in_M0) == 12,
  sum(design_columns$in_M1) == 16,
  sum(design_columns$in_M2) == 18,
  sum(design_columns$in_M3) == 24,
  qr(design_tracked)$rank == 24
)

design_rows <- sequences %>%
  transmute(newt, slot, t = slot - 1) %>%
  bind_cols(as_tibble(design_m3))

# Stage 3: folds of newts ----

# 10 folds, stratified by cell. The six cells hold 8 or 9 newts, so a fold cannot hold every
# cell: each fold takes at most one newt of a cell. The newts are shuffled within their cell,
# the cells are laid end to end, and the folds are dealt in turn, in a random order of the folds.
newts <- sequences %>%
  distinct(newt, colour, fish) %>%
  mutate(
    colour = factor(colour, levels = c("clear", "medium", "dark")),
    fish = factor(fish, levels = c("no fish", "fish"))
  ) %>%
  arrange(colour, fish, newt)

number_of_folds <- 10
set.seed(20261129)
fold_order <- sample(number_of_folds)
shuffle_key <- runif(nrow(newts))
newts_shuffled <- newts %>%
  mutate(shuffle_key = shuffle_key) %>%
  arrange(colour, fish, shuffle_key)
dealt_position <- (seq_len(nrow(newts_shuffled)) - 1) %% number_of_folds + 1
folds <- newts_shuffled %>%
  mutate(fold = fold_order[dealt_position]) %>%
  select(newt, colour, fish, fold) %>%
  arrange(fold, colour, fish, newt)

# Folds of 5 or 6 newts; no fold with two newts of one cell; every newt in one fold.
fold_sizes <- count(folds, fold)
newts_per_cell_and_fold <- count(folds, fold, colour, fish)
cells_per_fold <- count(newts_per_cell_and_fold, fold)
stopifnot(
  nrow(folds) == 53,
  n_distinct(folds$newt) == 53,
  nrow(fold_sizes) == number_of_folds,
  all(fold_sizes$n %in% c(5, 6)),
  all(newts_per_cell_and_fold$n == 1),
  all(cells_per_fold$n >= 5)
)

# Stage 3: observed T1 and T2 (plan section 5, condition 3), before any fit ----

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

non_zero_log_distance <- log10(sequences$distance[sequences$tracked & !sequences$zero_distance])
observed_t1 <- bimodality_coefficient(non_zero_log_distance)
observed_t2 <- lag1_autocorrelation(sequences)
observed_statistics <- tibble(
  statistic = c("T1", "T2"),
  definition = c(
    "bimodality coefficient of log10(distance), sequences with distance above 0",
    "lag-1 autocorrelation of log10(distance + 1) within newt, centred on the newt's mean"
  ),
  value = c(observed_t1, observed_t2$value),
  n = c(length(non_zero_log_distance), observed_t2$pairs),
  n_is = c("sequences", "pairs of consecutive tracked hours")
)

# Stage 3: time moving against distance, no model (owed since stage 1) ----

# Bands of distance (cm) and of time moving (share of the 1,800 s), sequences with a distance.
# Time moving is not supplied for any of the 72 sequences with distance 0.
distance_breaks <- c(-Inf, 0, 10, 100, 1000, Inf)
distance_labels <- c("0", "above 0 to 10", "above 10 to 100", "above 100 to 1000", "above 1000")
moving_breaks <- c(0, 0.10, 0.50, 0.90, 1)
moving_labels <- c("up to 10 %", "above 10 to 50 %", "above 50 to 90 %", "above 90 %")
moving_by_distance <- sequences %>%
  filter(tracked) %>%
  mutate(
    distance_band = cut(distance, distance_breaks, labels = distance_labels),
    moving_band = cut(moving / 1800, moving_breaks, labels = moving_labels),
    moving_band = ifelse(is.na(moving_band), "not supplied", as.character(moving_band)),
    moving_band = factor(moving_band, levels = c("not supplied", moving_labels))
  ) %>%
  count(distance_band, moving_band, name = "sequences", .drop = FALSE) %>%
  group_by(distance_band) %>%
  mutate(share_of_distance_band = sequences / sum(sequences)) %>%
  ungroup()
stopifnot(sum(moving_by_distance$sequences) == 1128)

# Stage 3: write ----

write_csv(design_rows, file.path(derived_dir, "design_M3.csv"))
write_csv(design_columns, file.path(derived_dir, "design_columns.csv"))
write_csv(folds, file.path(derived_dir, "folds.csv"))
write_csv(observed_statistics, file.path(tables_dir, "stage3_observed_T1_T2.csv"))
write_csv(moving_by_distance, file.path(tables_dir, "stage3_moving_by_distance.csv"))

cat("design_M3.csv:", nrow(design_rows), "rows,", ncol(design_m3), "columns of the design\n")
cat("folds.csv: sizes", paste(fold_sizes$n, collapse = " "), "\n")
print(observed_statistics, width = 200)
print(moving_by_distance, n = Inf)
