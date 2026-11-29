# 01_prepare_data.R — Secondi et al. 2026, Animal Behaviour (P003)
#
# LEGACY (2026-11-29): superseded by R/01_prepare_data.R, which makes the same computations in the R
# style of the root CLAUDE.md and writes the same outputs. Kept for reference; not run. The
# run command below is the one of the time, when this file was in R/.
#
# Stage 2: one tidy file of the 1,166 sequences from the authors' public dataset, with the three
# copies of "time spent moving" that the reproduction compares. Nothing is modelled here.
# Input : data/raw/authors/2026-11-25_zenodo_18200380_dataset.xlsx (unchanged; RECEIVED_LOG.md)
# Output: data/derived/sequences.csv (see data/derived/DERIVATION_LOG.md)
#         JSON for CmdStan is written here at stage 4, not before.
# Run   : Rscript AnimBehav_humic_acid_newt_predator_cues_Secondi_2026/R/01_prepare_data.R

suppressPackageStartupMessages({ library(dplyr); library(readr); library(readxl) })
art <- here::here("AnimBehav_humic_acid_newt_predator_cues_Secondi_2026")
der <- Sys.getenv("P003_DERIVED", file.path(art, "data/derived"))   # scratch runs redirect this

d <- read_excel(file.path(art, "data/raw/authors/2026-11-25_zenodo_18200380_dataset.xlsx"), sheet = 1, na = "NA")
names(d) <- trimws(names(d))
hours <- sprintf("%02d00", c(15:23, 0:12))          # the paper's name of each slot (1500 = 15:30-16:00)

s <- d |>
  mutate(across(where(is.character), trimws)) |>
  transmute(
    newt = NewtID, site = SiteID, arena = Arena, test_date = as.Date(Date_Test),
    colour = tolower(sub("^[0-9]\\.", "", Color_Treatment)),      # clear, medium, dark
    fish   = tolower(Fish_Treatment),                              # fish, no fish
    slot = as.integer(Trial), hour = hours[slot],
    distance = D.tot, feeder = DF.mean, moving = Mov.cum,          # as supplied (cm, cm, s of 1800)
    tracked       = !is.na(D.tot),
    zero_distance = !is.na(D.tot) & D.tot == 0,
    # copy 2: time moving set to 0 where the newt was tracked and did not move (72 sequences)
    moving_zeros_restored = ifelse(is.na(Mov.cum) & zero_distance, 0, Mov.cum),
    # copy 3: every missing time moving set to 0 (the 72 above and the 38 untracked sequences)
    moving_all_missing_0  = ifelse(is.na(Mov.cum), 0, Mov.cum)) |>
  arrange(newt, slot)

stopifnot(nrow(s) == 1166, n_distinct(s$newt) == 53, all(count(s, newt)$n == 22),
          sum(is.na(s$distance)) == 38, sum(is.na(s$feeder)) == 36, sum(is.na(s$moving)) == 110,
          sum(s$zero_distance) == 72, sum(is.na(s$moving_zeros_restored)) == 38,
          !anyNA(s$moving_all_missing_0), all(s$moving[!is.na(s$moving)] > 0))
write_csv(s, file.path(der, "sequences.csv"))
cat("sequences.csv:", nrow(s), "rows,", n_distinct(s$newt), "newts\n")
