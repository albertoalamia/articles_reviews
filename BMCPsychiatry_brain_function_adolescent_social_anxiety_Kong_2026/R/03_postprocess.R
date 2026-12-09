# 03_postprocess.R — Kong et al. 2026, BMC Psychiatry (P004)
#
# Stage 4: read the CmdStan draws of one model from $FITS_DIR, check convergence and save small
# summaries. The draws stay on the archive disk: the CSV files are never copied into the
# project tree. Nothing is fitted from R; cmdstanr is loaded for read_cmdstan_csv only.
# Inputs : $FITS_DIR/BMCPsychiatry_brain_function_adolescent_social_anxiety_Kong_2026/<model>/
#          <model>_<chain>.csv (written by run_model.sh)
# Outputs: output/tables/<model>_summary.csv (every variable: summary and convergence measures)
#          output/tables/<model>_draws_subset.rds (draws of the parameters of interest only)
# Run    : Rscript BMCPsychiatry_brain_function_adolescent_social_anxiety_Kong_2026/R/03_postprocess.R
#
# Skeleton: fill model_name and parameters_of_interest; add bayesplot and loo when they are used.

library(cmdstanr)
library(posterior)
library(readr)

# Paths ----

article_name <- "BMCPsychiatry_brain_function_adolescent_social_anxiety_Kong_2026"
article_dir <- here::here(article_name)

# Scratch runs redirect the output folder with the environment variable.
tables_dir <- Sys.getenv("P004_TABLES", file.path(article_dir, "output/tables"))

# The model and the parameters whose draws are kept.
model_name <- "<model>"
parameters_of_interest <- c("<parameter>")

# The draws are on the archive disk, which must be mounted: one folder per model.
fits_dir <- file.path(Sys.getenv("FITS_DIR"), article_name, model_name)
stopifnot(
  nzchar(Sys.getenv("FITS_DIR")),
  dir.exists(fits_dir)
)

# Read the draws ----

# One CSV file per chain, named <model>_<chain>.csv.
draw_files <- list.files(
  fits_dir,
  pattern = paste0("^", model_name, "_[0-9]+\\.csv$"),
  full.names = TRUE
)
stopifnot(length(draw_files) > 0)
fit <- read_cmdstan_csv(draw_files)
draws <- as_draws_df(fit$post_warmup_draws)

# Convergence ----

# R-hat below 1.01 for every variable; constants have no R-hat and are left out.
convergence <- summarise_draws(draws, default_convergence_measures())
stopifnot(all(convergence$rhat < 1.01, na.rm = TRUE))

# Summaries ----

draws_summary <- summarise_draws(draws)
write_csv(draws_summary, file.path(tables_dir, paste0(model_name, "_summary.csv")))

# Draws of the parameters of interest, small enough for the project tree.
draws_subset <- subset_draws(draws, variable = parameters_of_interest)
saveRDS(draws_subset, file.path(tables_dir, paste0(model_name, "_draws_subset.rds")))
