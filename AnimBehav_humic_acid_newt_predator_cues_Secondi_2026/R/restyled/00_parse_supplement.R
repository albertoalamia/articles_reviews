# 00_parse_supplement.R — Secondi et al. 2026, Animal Behaviour (P003)
#
# Restyled copy of R/00_parse_supplement.R (R style of the root CLAUDE.md, 2026-11-29): the same
# computations and the same output, written one statement per line with named objects.
#
# Parses Supplementary Tables S2 and S3 (slot-wise contrasts) from the journal's supplement into
# one CSV. The supplement is a class B file (protocol/copyright.md): it is not in the repository,
# and neither is the output of this script, which is a complete copy of two tables. What is
# committed is this parser and the summaries that block I of 02_consistency_checks.R produces.
#
# Input  : paper/ANBEH-D-26-00085_SuppMat/Electronic Supplementary material.docx
#          (local; sha256 in data/raw/EXTRACTION_LOG.md)
# Output : data/raw/tableS2_S3_contrasts.csv (local, gitignored), 396 rows:
#          table, contrast, within, hour, slot, estimate, se, z_ratio, p_value
#          Numbers are kept as printed (character), including trailing zeros and P = 0.000.
# Run    : from the nix shell, any working directory inside the repo:
#          Rscript AnimBehav_humic_acid_newt_predator_cues_Secondi_2026/R/restyled/00_parse_supplement.R
#          An optional argument gives another output path (used for scratch checks).

# Paths ----

article_dir <- here::here("AnimBehav_humic_acid_newt_predator_cues_Secondi_2026")
supplement_dir <- file.path(article_dir, "paper/ANBEH-D-26-00085_SuppMat")
supplement_docx <- file.path(supplement_dir, "Electronic Supplementary material.docx")

# Take the output path from the command line when one is given.
command_args <- commandArgs(trailingOnly = TRUE)
if (length(command_args) >= 1) {
  output_csv <- command_args[1]
} else {
  output_csv <- file.path(article_dir, "data/raw/tableS2_S3_contrasts.csv")
}

if (!file.exists(supplement_docx)) {
  stop(
    "supplement not found: ", supplement_docx,
    "\nIt is not in the repository; see paper/README.md."
  )
}

# Convert the document to plain text ----

# Use the pandoc that ships with Quarto; tables come out one row per line.
supplement_txt <- tempfile(fileext = ".txt")
pandoc_args <- c(
  "pandoc", shQuote(supplement_docx),
  "-t", "plain",
  "--wrap=none",
  "-o", shQuote(supplement_txt)
)
pandoc_status <- system2("quarto", pandoc_args)
if (pandoc_status != 0) {
  stop("quarto pandoc failed")
}
supplement_lines <- readLines(supplement_txt, encoding = "UTF-8", warn = FALSE)

# Replace the non-breaking spaces inside the contrast labels and any typographic minus.
supplement_lines <- gsub(" ", " ", supplement_lines)
supplement_lines <- gsub("−", "-", supplement_lines)

# Locate the two tables ----

# Each table starts at its full caption (the list of captions at the top is shorter).
caption_s2 <- grep("^Table S2\\. .*computed from", supplement_lines)[1]
caption_s3 <- grep("^Table S3\\. .*computed from", supplement_lines)[1]
stopifnot(
  !is.na(caption_s2),
  !is.na(caption_s3),
  caption_s2 < caption_s3
)
lines_s2 <- supplement_lines[caption_s2:(caption_s3 - 1)]
lines_s3 <- supplement_lines[caption_s3:length(supplement_lines)]

# Patterns of a table row ----

# A row holds two halves: the cue contrast (left) and a colour-pair contrast (right).
number_pattern <- "(-?[0-9]+\\.[0-9]+)"
colour_pattern <- "(Clear|Medium|Dark)"
four_numbers <- paste(rep(number_pattern, 4), collapse = "\\s+")
cue_pattern <- paste0(
  "Fish - No fish\\s+", colour_pattern,
  "\\s+([0-9]+)\\s+", four_numbers
)
pair_pattern <- paste0(
  "(?:[0-9]\\.)?", colour_pattern, " - (?:[0-9]\\.)?", colour_pattern,
  "\\s+(Fish|No fish)\\s+([0-9]+)\\s+", four_numbers
)

# Slot number (1 to 22) of a printed hour; midnight is printed as 24.
slot_of_hour <- function(hour_printed) {
  match(as.integer(hour_printed) %% 24, c(15:23, 0:12))
}

# Parse one table, line by line ----

parse_table <- function(table_lines, table_name) {
  parsed_rows <- list()
  for (table_line in table_lines) {
    # Left half: fish against no fish within a colour.
    cue_match <- regmatches(table_line, regexec(cue_pattern, table_line, perl = TRUE))[[1]]
    if (length(cue_match) > 0) {
      cue_row <- data.frame(
        table = table_name,
        contrast = "fish - no fish",
        within = tolower(cue_match[2]),
        hour = cue_match[3],
        slot = slot_of_hour(cue_match[3]),
        estimate = cue_match[4],
        se = cue_match[5],
        z_ratio = cue_match[6],
        p_value = cue_match[7]
      )
      parsed_rows[[length(parsed_rows) + 1]] <- cue_row
    }
    # Right half: a pair of colours within a cue treatment.
    pair_match <- regmatches(table_line, regexec(pair_pattern, table_line, perl = TRUE))[[1]]
    if (length(pair_match) > 0) {
      pair_row <- data.frame(
        table = table_name,
        contrast = tolower(paste(pair_match[2], "-", pair_match[3])),
        within = tolower(pair_match[4]),
        hour = pair_match[5],
        slot = slot_of_hour(pair_match[5]),
        estimate = pair_match[6],
        se = pair_match[7],
        z_ratio = pair_match[8],
        p_value = pair_match[9]
      )
      parsed_rows[[length(parsed_rows) + 1]] <- pair_row
    }
  }
  do.call(rbind, parsed_rows)
}

contrasts_s2 <- parse_table(lines_s2, "S2")
contrasts_s3 <- parse_table(lines_s3, "S3")
contrasts <- rbind(contrasts_s2, contrasts_s3)

# Checks ----

# Each table has 66 cue rows and 132 colour-pair rows.
is_cue_contrast <- contrasts$contrast == "fish - no fish"
rows_by_table <- table(contrasts$table, is_cue_contrast)
stopifnot(
  nrow(contrasts) == 396,
  all(rows_by_table[, "TRUE"] == 66),
  all(rows_by_table[, "FALSE"] == 132),
  !anyNA(contrasts$slot)
)

# Every stratum has the 22 slots once, in the order 15 ... 12.
stratum <- paste(contrasts$table, contrasts$contrast, contrasts$within)
slots_by_stratum <- split(contrasts$slot, stratum)
has_all_slots <- sapply(slots_by_stratum, function(slots) identical(as.integer(slots), 1:22))
stopifnot(
  length(slots_by_stratum) == 18,
  all(has_all_slots)
)

# Write ----

write.csv(contrasts, output_csv, row.names = FALSE, quote = FALSE)
output_md5 <- tools::md5sum(output_csv)
cat(sprintf("%d rows written to %s\nmd5 %s\n", nrow(contrasts), output_csv, output_md5))
