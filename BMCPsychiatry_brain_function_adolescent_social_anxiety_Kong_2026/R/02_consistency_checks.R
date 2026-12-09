# 02_consistency_checks.R — Kong et al. 2026, BMC Psychiatry (P004)
#
# Stage 1 checks: what the paper prints against itself, and against the data if they are public.
# No model is fitted here.
# Inputs : data/raw/text_numbers.csv (columns quantity, value) and one CSV per table
#          (transcribed from the paper, see data/raw/EXTRACTION_LOG.md)
# Outputs: output/tables/consistency_*.csv (one file per block) and
#          output/tables/consistency_summary.csv (one row per check, read by review.qmd)
# Run    : from the nix shell, any working directory inside the repo:
#          Rscript BMCPsychiatry_brain_function_adolescent_social_anxiety_Kong_2026/R/02_consistency_checks.R
#
# Skeleton: below this header, the lines that start with "#   " are an example of each block, to
# be replaced.

library(dplyr)
library(readr)

# Recomputation functions shared by all reviews (tests in lib/tests/).
source(here::here("lib/consistency.R"))

# Paths and helpers ----

article_dir <- here::here("BMCPsychiatry_brain_function_adolescent_social_anxiety_Kong_2026")

# Scratch runs redirect the output folder with the environment variable.
tables_dir <- Sys.getenv("P004_TABLES", file.path(article_dir, "output/tables"))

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

# Numbers transcribed from the paper ----

#   text_numbers <- read_raw("data/raw/text_numbers.csv")

# Value of one quantity transcribed from the text, as a number.
#   text_number <- function(quantity_name) {
#     as.numeric(text_numbers$value[text_numbers$quantity == quantity_name])
#   }

# A. <What is recomputed>: <from what> ----

# Example: the P of a reported change, from its mean, SD and n (paired t).
#   change_recomputed <- t_from_summary(
#     mean_diff = text_number("change_mean"),
#     sd_diff = text_number("change_sd"),
#     n = text_number("change_n")
#   )
#   change_check <- change_recomputed %>%
#     mutate(
#       p_reported = text_number("change_p"),
#       consistent = p_consistent(p_reported, p_two_sided, reported_as = "exact", decimals = 3)
#     )
#   write_table(change_check, "consistency_A_change.csv")

# The verdict and the detail are computed first, then the row is added.
#   change_verdict <- ifelse(change_check$consistent, "consistent", "inconsistent")
#   change_detail <- sprintf(
#     "t(%d) = %.2f, P = %.3f recomputed; P = %.3f reported",
#     change_check$df,
#     change_check$t,
#     change_check$p_two_sided,
#     change_check$p_reported
#   )
#   add_check("A", "P of the change from its mean, SD and n", change_verdict, change_detail)

# Summary of the checks ----

stopifnot(length(check_rows) > 0)
check_summary <- bind_rows(check_rows)
write_table(check_summary, "consistency_summary.csv")

# Print the summary to the console.
print(as.data.frame(check_summary), right = FALSE)
