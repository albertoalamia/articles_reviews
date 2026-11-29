# 01_prepare_data.R — Secondi et al. 2026, Animal Behaviour (P003)
#
# Restyled copy of R/01_prepare_data.R (R style of the root CLAUDE.md, 2026-11-29): the same
# computations and the same output, written one statement per line with named objects.
#
# Stage 2: one tidy file of the 1,166 sequences from the authors' public dataset, with the three
# copies of "time spent moving" that the reproduction compares. Nothing is modelled here.
# Input : data/raw/authors/2026-11-25_zenodo_18200380_dataset.xlsx (unchanged; RECEIVED_LOG.md)
# Output: data/derived/sequences.csv (see data/derived/DERIVATION_LOG.md)
#         JSON for CmdStan is written here at stage 4, not before.
# Run   : Rscript AnimBehav_humic_acid_newt_predator_cues_Secondi_2026/R/restyled/01_prepare_data.R

library(dplyr)
library(readr)
library(readxl)

# Paths ----

article_dir <- here::here("AnimBehav_humic_acid_newt_predator_cues_Secondi_2026")
dataset_path <- file.path(article_dir, "data/raw/authors/2026-11-25_zenodo_18200380_dataset.xlsx")

# Scratch runs redirect the output folder with the environment variable.
derived_dir <- Sys.getenv("P003_DERIVED", file.path(article_dir, "data/derived"))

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
