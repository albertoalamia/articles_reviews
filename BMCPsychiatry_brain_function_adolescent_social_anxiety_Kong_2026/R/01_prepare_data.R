# 01_prepare_data.R — Kong et al. 2026, BMC Psychiatry (P004)
#
# Stage <N>: <what is prepared, in one or two sentences>. Nothing is modelled here.
# Input : data/raw/<file>.csv (transcribed or received; see data/raw/EXTRACTION_LOG.md)
# Output: data/derived/<file>.csv (see data/derived/DERIVATION_LOG.md)
#         data/derived/<model>_data.json for CmdStan (stage 4; read by run_model.sh)
# Run   : Rscript BMCPsychiatry_brain_function_adolescent_social_anxiety_Kong_2026/R/01_prepare_data.R
#
# Skeleton: below this header, the lines that start with "#   " are an example of each block, to
# be replaced.

library(dplyr)
library(readr)
library(jsonlite)

# Paths and helpers ----

article_dir <- here::here("BMCPsychiatry_brain_function_adolescent_social_anxiety_Kong_2026")

# Scratch runs redirect the output folder with the environment variable.
derived_dir <- Sys.getenv("P004_DERIVED", file.path(article_dir, "data/derived"))

# Read a CSV of the article folder.
read_raw <- function(relative_path) {
  read_csv(file.path(article_dir, relative_path), show_col_types = FALSE, progress = FALSE)
}

# Read the raw numbers ----

#   table2 <- read_raw("data/raw/table2.csv")

# Tidy names and derived variables ----

# One row per unit of analysis, with the names the models will use.
#   conditions <- table2 %>%
#     transmute(
#       condition = tolower(condition),
#       n = n,
#       mean = mean,
#       sd = sd,
#       se = sd / sqrt(n)
#     ) %>%
#     arrange(condition)

# Checks ----

# What the paper states about its own data, one condition per line.
#   stopifnot(
#     nrow(conditions) == 3,
#     !anyNA(conditions$mean),
#     all(conditions$sd > 0)
#   )

# Write ----

#   write_csv(conditions, file.path(derived_dir, "conditions.csv"))
#   cat("conditions.csv:", nrow(conditions), "rows\n")

# Data for CmdStan ----

# One JSON file per model, named <model>_data.json; the names are those of the Stan data block.
#   stan_data <- list(
#     N = nrow(conditions),
#     y = conditions$mean,
#     se = conditions$se
#   )
#   write_json(
#     stan_data,
#     file.path(derived_dir, "<model>_data.json"),
#     auto_unbox = TRUE,
#     digits = NA
#   )
