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
# The functions of T1 and T2 are in R/01_functions.R (since 2026-12-03, for stage 4).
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

# Stage 2: the second file the authors' script reads (received 2026-12-17) ----

# The file is local until the authors deposit it (data/raw/authors/RECEIVED_LOG.md). Without it
# this block writes nothing and the rest of the script runs as before. Its tidy copy,
# sequences_second_file.csv, is local too (.gitignore): it holds the authors' values.
second_file_path <- file.path(
  article_dir,
  "data/raw/authors/2026-12-17_VideotrackingData-reprise-time_moving.xlsx"
)

# Read the sheet of the second file and name its columns as in sequences.csv. The arenas are
# spelled "Arena1" there and "Arena 1" in the public dataset: the label takes the public spelling.
read_second_file <- function(file_path) {
  second_dataset <- read_excel(file_path, sheet = 1, na = "NA")
  names(second_dataset) <- trimws(names(second_dataset))
  second_dataset %>%
    mutate(across(where(is.character), trimws)) %>%
    transmute(
      newt = NewtID,
      site = SiteID,
      arena = sub("^Arena", "Arena ", Arena),
      colour = tolower(sub("^[0-9]\\.", "", ColorT)),
      fish = tolower(FishT),
      slot = as.integer(Trial),
      hour = slot_hours[slot],
      distance = as.numeric(D.tot),
      feeder = as.numeric(DF.mean),
      moving = as.numeric(Mov.cum)
    ) %>%
    arrange(newt, slot)
}

if (file.exists(second_file_path)) {
  sequences_second_file <- read_second_file(second_file_path)

  # Same newts, sequences and treatments as the public dataset; the counts of RECEIVED_LOG.md.
  second_file_keys <- c("newt", "site", "arena", "colour", "fish", "slot")
  keys_second_file <- as.data.frame(sequences_second_file[second_file_keys])
  keys_public <- as.data.frame(sequences[second_file_keys])
  stopifnot(
    nrow(sequences_second_file) == 1166,
    identical(keys_second_file, keys_public),
    sum(is.na(sequences_second_file$distance)) == 39,
    sum(is.na(sequences_second_file$feeder)) == 39,
    sum(is.na(sequences_second_file$moving)) == 39,
    sum(sequences_second_file$distance == 0, na.rm = TRUE) == 71,
    sum(sequences_second_file$moving == 0, na.rm = TRUE) == 71
  )
  write_csv(sequences_second_file, file.path(derived_dir, "sequences_second_file.csv"))
  cat("sequences_second_file.csv:", nrow(sequences_second_file), "rows\n")
} else {
  cat("second file of the authors not present: sequences_second_file.csv not written\n")
}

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

# The two statistics, T1 (bimodality_coefficient) and T2 (lag1_autocorrelation), are in
# R/01_functions.R, which stage 4 sources too.
source(file.path(article_dir, "R/01_functions.R"))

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

# Stage 4: data for the Stan programs (plan section 5, step S3) ----

# One JSON file per program and mean structure, in data/derived/stan_data/. The switches
# (prior_only, prior_scale, holdout_fold) are written at their defaults; run_model.sh sets them
# in a copy of the file, so a file here is never changed by a run.
library(jsonlite)

# The constants and functions of stage 3: the 132 cells, the designs, the quadrature.
source(file.path(article_dir, "R/06_functions.R"))
stan_data_dir <- file.path(derived_dir, "stan_data")
dir.create(stan_data_dir, showWarnings = FALSE)

# The design of the 132 cells, columns of M3, rows in the order of cell_grid.
planned_basis <- linear_spline_basis(c(knot_lights_off, knot_lights_on))
grid_design_m3 <- build_design(planned_basis, cell_grid$colour, cell_grid$fish, cell_grid$slot)

# It must be the design of the sequences: each sequence has the row of its cell and slot.
sequence_grid_row <- cell_slot_index(sequences$colour, sequences$fish, sequences$slot)
stopifnot(
  identical(colnames(grid_design_m3), colnames(design_m3)),
  max(abs(grid_design_m3[sequence_grid_row, ] - design_m3)) == 0
)

# The priors are set on the values of each broken line at the start of the run, at the two
# knots and at the end (plan section 5, v1.6): the four basis rows at those hours turn the four
# coefficients of a line into its four values.
knot_hours <- c(0, knot_lights_off, knot_lights_on, 21)
basis_at_knots <- planned_basis[knot_hours + 1, ]

# Kind of each value, for its prior: 1 a value of the curve of a colour, 2 a value of a cue
# term (gamma, delta).
column_term <- 1 + !grepl("^alpha", design_columns$block)

# The matrix that turns the coefficients of a mean structure into the knot values, block by
# block: a line with its four coefficients gets the four basis rows; a term with its level
# alone (delta under M2) is its own value.
knot_design_matrix <- function(columns_used) {
  blocks_used <- design_columns$block[columns_used]
  knot_design <- matrix(0, sum(columns_used), sum(columns_used))
  for (block_name in unique(blocks_used)) {
    in_block <- which(blocks_used == block_name)
    if (length(in_block) == 4) {
      knot_design[in_block, in_block] <- basis_at_knots
    } else {
      stopifnot(length(in_block) == 1)
      knot_design[in_block, in_block] <- 1
    }
  }
  knot_design
}

# The zero part of step C for the 132 cells: intercept, medium, dark, cue, t / 10.
zero_grid_design <- cbind(
  intercept = 1,
  medium = as.numeric(cell_grid$colour == "medium"),
  dark = as.numeric(cell_grid$colour == "dark"),
  cue = as.numeric(cell_grid$fish == "fish"),
  t10 = (cell_grid$slot - 1) / 10
)

# The six cells in the order of cell_grid: colour and cue of each.
six_cells <- cell_grid %>%
  filter(slot == 1) %>%
  select(cell, colour, fish)

# The design of ln g (step D) for the six cells: one g per colour (M0), colour plus cue (M1),
# one per cell (M2, M3), one in all (sensitivity of plan section 5). g_term: 1 a level,
# 2 the shift with the cue.
active_mean_design <- function(structure) {
  colour_columns <- cbind(
    clear = as.numeric(six_cells$colour == "clear"),
    medium = as.numeric(six_cells$colour == "medium"),
    dark = as.numeric(six_cells$colour == "dark")
  )
  if (structure == "common") {
    design <- matrix(1, 6, 1)
    terms <- 1
  } else if (structure == "M0") {
    design <- colour_columns
    terms <- c(1, 1, 1)
  } else if (structure == "M1") {
    design <- cbind(colour_columns, cue = as.numeric(six_cells$fish == "fish"))
    terms <- c(1, 1, 1, 2)
  } else {
    design <- diag(6)
    terms <- rep(1, 6)
  }
  list(design = unname(design), terms = terms)
}

# Newts in the order of the folds file, one row of distances per newt, one column per slot.
newt_table <- folds %>%
  arrange(newt) %>%
  mutate(cell = match(paste(colour, fish), paste(six_cells$colour, six_cells$fish)))
distance_wide <- matrix(NA_real_, nrow(newt_table), 22)
distance_wide[cbind(match(sequences$newt, newt_table$newt), sequences$slot)] <- sequences$distance
tracked_wide <- !is.na(distance_wide)
distance_filled <- ifelse(tracked_wide, distance_wide, -1)
stopifnot(
  sum(tracked_wide) == 1128,
  sum(distance_filled == 0) == 72,
  !anyNA(newt_table$cell),
  all(count(newt_table, cell)$n %in% c(8, 9)),
  all(six_cells$colour[newt_table$cell] == newt_table$colour),
  all(six_cells$fish[newt_table$cell] == newt_table$fish)
)

# What every program reads, whatever the mean structure.
common_data <- list(
  J = nrow(newt_table),
  T = 22,
  cell = newt_table$cell,
  tracked = tracked_wide * 1,
  distance = distance_filled,
  fold = newt_table$fold,
  holdout_fold = 0,
  prior_only = 0,
  prior_scale = 1
)
quadrature_data <- list(
  n_nodes = quadrature_nodes,
  node = quadrature$nodes,
  weight = quadrature$weights
)

# The data of one run: program B, C or D; mean structure M0 to M3; g_structure for D only.
stan_data <- function(program, structure, g_structure = structure) {
  columns_used <- structure_columns(colnames(grid_design_m3), structure)
  mean_data <- list(
    K = sum(columns_used),
    X = unname(grid_design_m3[, columns_used, drop = FALSE]),
    knot_design = unname(knot_design_matrix(columns_used)),
    term = column_term[columns_used]
  )
  run_data <- c(common_data, mean_data)
  if (program == "C") {
    run_data <- c(run_data, list(Z = unname(zero_grid_design)), quadrature_data)
  }
  if (program == "D") {
    active_mean <- active_mean_design(g_structure)
    # I() keeps g_term an array in the JSON when it has one element.
    active_mean_data <- list(
      K_g = length(active_mean$terms),
      X_g = active_mean$design,
      g_term = I(active_mean$terms)
    )
    run_data <- c(run_data, active_mean_data, quadrature_data)
  }
  run_data
}

# The runs of plan section 5: B under M3; C and D under M0-M3; D with one g (sensitivity).
program_files <- c(
  B = "normal_spline_ar1",
  C = "twopart_lognormal_spline_ar1",
  D = "hmm2_spline_transitions"
)
stan_runs <- tibble(
  program = c("B", rep("C", 4), rep("D", 5)),
  structure = c("M3", paste0("M", 0:3), paste0("M", 0:3), "M3"),
  g_structure = c(rep(NA, 5), paste0("M", 0:3), "common"),
  suffix = c("M3", paste0("M", 0:3), paste0("M", 0:3), "M3_gcommon")
)
for (run_number in seq_len(nrow(stan_runs))) {
  run <- stan_runs[run_number, ]
  run_data <- stan_data(run$program, run$structure, run$g_structure)
  file_name <- paste0(program_files[run$program], "_", run$suffix, ".json")
  write_json(
    run_data,
    file.path(stan_data_dir, file_name),
    auto_unbox = TRUE,
    digits = NA,
    matrix = "rowmajor"
  )
}

# Check on one row (plan section 7, 2026-12-23) ----

# The sequence of newt s11 at slot 5 has a distance of 0 in the public dataset and no distance
# in the second file of the authors (stage 2, block U). One more data file for step C under M3,
# in which that sequence is untracked and nothing else differs. R/07_check_row_s11.R reads
# the run made on it.
check_newt <- "s11"
check_slot <- 5
check_newt_row <- match(check_newt, newt_table$newt)
stopifnot(
  !is.na(check_newt_row),
  distance_wide[check_newt_row, check_slot] == 0
)
tracked_without_row <- tracked_wide
tracked_without_row[check_newt_row, check_slot] <- FALSE
distance_without_row <- distance_filled
distance_without_row[check_newt_row, check_slot] <- -1
check_data <- stan_data("C", "M3")
check_data$tracked <- tracked_without_row * 1
check_data$distance <- distance_without_row
stopifnot(
  sum(check_data$tracked) == 1127,
  sum(check_data$distance == 0) == 71
)
write_json(
  check_data,
  file.path(stan_data_dir, "twopart_lognormal_spline_ar1_M3_s11.json"),
  auto_unbox = TRUE,
  digits = NA,
  matrix = "rowmajor"
)

# The newts in the order of the Stan data, for the post-processing.
write_csv(newt_table, file.path(derived_dir, "stan_newts.csv"))
cat(
  "stan_data/:",
  nrow(stan_runs),
  "JSON files and 1 for the check on one row;",
  nrow(newt_table),
  "newts in stan_newts.csv\n"
)
