# Image for the LinkedIn post on P001 (Bukhari 2026), 1080 x 1350 px.
# Input:  SciRep_emotions_in_working_donkeys_Bukhari_2026/data/raw/table2_conditions.csv
# Output: _outreach/linkedin_P001/donkeys_card_1080x1350.png (folder: P001_CARD_DIR)
# Run from the repository root: Rscript _outreach/linkedin_P001/make_card.R

library(dplyr)
library(readr)
library(ggplot2)

# Settings ----
card_dir <- Sys.getenv("P001_CARD_DIR", here::here("_outreach/linkedin_P001"))
article_dir <- here::here("SciRep_emotions_in_working_donkeys_Bukhari_2026")
brand_blue <- "#1b5e8a"
lucerne_blue <- "#1763a0"
clipper_orange <- "#d9660f"
ink <- "#1f2a33"
muted_ink <- "#56636e"
rest_x <- 470
pixels_per_sd <- 130
# A mitred arrow tip is drawn this far beyond the end of its segment.
tip_overshoot <- 7.7

# Positions are in pixels from the bottom left; text sizes are given in pixels.
text_size <- function(pixels) {
  pixels / .pt
}

# Data ----
conditions <- read_csv(
  file.path(article_dir, "data/raw/table2_conditions.csv"),
  show_col_types = FALSE
)

panels <- tibble(
  outcome = c("SBR", "ET", "RMSSD"),
  panel_title = c(
    "Blink rate",
    "Eye temperature",
    "Heart rate variability"
  ),
  panel_unit = c("blinks per minute", "°C", "RMSSD, ms"),
  digits = c(0, 2, 0),
  panel_top = c(950, 667, 384)
)

control <- conditions %>%
  filter(condition == "control") %>%
  select(outcome, control_mean = mean, control_sd = sd)

panels <- panels %>%
  left_join(control, by = "outcome") %>%
  mutate(rest_label = paste("at rest", sprintf("%.*f", digits, control_mean)))

# One arrow per treatment: change from rest in units of the SD at rest.
arrows <- conditions %>%
  filter(condition != "control") %>%
  select(outcome, condition, treatment_mean = mean) %>%
  left_join(panels, by = "outcome") %>%
  mutate(
    change_in_sd = (treatment_mean - control_mean) / control_sd,
    arrow_end = rest_x + pixels_per_sd * change_in_sd,
    segment_end = arrow_end - tip_overshoot * sign(change_in_sd),
    arrow_y = panel_top - ifelse(condition == "positive", 108, 168),
    condition_label = ifelse(condition == "positive", "Lucerne", "Clippers"),
    value_label = sprintf("%.*f", digits, treatment_mean),
    value_x = arrow_end + 14 * sign(change_in_sd),
    value_hjust = ifelse(change_in_sd > 0, 0, 1)
  )

# The verdict of each panel is computed from the signs of the two changes.
directions <- arrows %>%
  group_by(outcome) %>%
  summarise(same_direction = length(unique(sign(change_in_sd))) == 1)

panels <- panels %>%
  left_join(directions, by = "outcome") %>%
  mutate(
    verdict = ifelse(same_direction, "same direction", "opposite directions")
  )

# The title of the card is true only if the other two measures rise under both treatments.
stopifnot(
  identical(panels$outcome[!panels$same_direction], "SBR"),
  all(arrows$change_in_sd[arrows$outcome != "SBR"] > 0),
  nrow(arrows) == 6
)

# Drawing ----
card <- ggplot() +
  annotate("rect", xmin = 0, xmax = 1080, ymin = 1010, ymax = 1350, fill = brand_blue) +
  annotate(
    "text",
    x = 86,
    y = 1218,
    label = "Two of three measures\nrose in both cases",
    hjust = 0,
    vjust = 0.5,
    lineheight = 1,
    size = text_size(66),
    fontface = "bold",
    family = "Noto Sans",
    colour = "white"
  ) +
  annotate(
    "text",
    x = 86,
    y = 1078,
    label = "Working donkeys eating lucerne or hearing hair clippers,\ncompared with standing quietly (group averages)",
    hjust = 0,
    lineheight = 1.1,
    size = text_size(32),
    family = "Noto Sans",
    colour = "#d7e6f0"
  ) +
  geom_segment(
    data = panels[-1, ],
    aes(x = 86, xend = 994, y = panel_top + 38, yend = panel_top + 38),
    colour = "#dde3e8",
    linewidth = 0.8
  ) +
  geom_text(
    data = panels,
    aes(x = 86, y = panel_top, label = panel_title),
    hjust = 0,
    size = text_size(36),
    fontface = "bold",
    family = "Noto Sans",
    colour = ink
  ) +
  geom_text(
    data = panels,
    aes(x = 994, y = panel_top, label = verdict),
    hjust = 1,
    size = text_size(32),
    fontface = "bold",
    family = "Noto Sans",
    colour = ink
  ) +
  geom_text(
    data = panels,
    aes(x = 86, y = panel_top - 44, label = panel_unit),
    hjust = 0,
    size = text_size(27),
    family = "Noto Sans",
    colour = muted_ink
  ) +
  geom_text(
    data = panels,
    aes(x = rest_x, y = panel_top - 54, label = rest_label),
    size = text_size(27),
    family = "Noto Sans",
    colour = muted_ink
  ) +
  geom_segment(
    data = panels,
    aes(x = rest_x, xend = rest_x, y = panel_top - 76, yend = panel_top - 200),
    colour = "#8a96a0",
    linewidth = 1
  ) +
  geom_segment(
    data = arrows,
    aes(x = rest_x, xend = segment_end, y = arrow_y, yend = arrow_y, colour = condition),
    linewidth = 3.4,
    linejoin = "mitre",
    arrow = arrow(length = unit(20, "pt"), type = "closed", angle = 28)
  ) +
  geom_text(
    data = arrows,
    aes(x = 86, y = arrow_y, label = condition_label),
    hjust = 0,
    size = text_size(32),
    family = "Noto Sans",
    colour = ink
  ) +
  geom_text(
    data = arrows,
    aes(x = value_x, y = arrow_y, label = value_label, hjust = value_hjust),
    size = text_size(34),
    fontface = "bold",
    family = "Noto Sans",
    colour = ink
  ) +
  annotate(
    "text",
    x = 86,
    y = 118,
    label = "Arrow length: change in the average, in standard deviations at rest.\nData: Table 2 of doi.org/10.1038/s41598-026-62753-3",
    hjust = 0,
    lineheight = 1.15,
    size = text_size(24),
    family = "Noto Sans",
    colour = muted_ink
  ) +
  annotate(
    "text",
    x = 86,
    y = 48,
    label = "After Peer Review  |  reviews.telepsichiatria.org",
    hjust = 0,
    size = text_size(28),
    fontface = "bold",
    family = "Noto Sans",
    colour = brand_blue
  ) +
  scale_colour_manual(
    values = c(positive = lucerne_blue, negative = clipper_orange),
    guide = "none"
  ) +
  coord_cartesian(xlim = c(0, 1080), ylim = c(0, 1350), expand = FALSE) +
  theme_void() +
  theme(plot.background = element_rect(fill = "white", colour = NA))

ggsave(
  file.path(card_dir, "donkeys_card_1080x1350.png"),
  plot = card,
  device = ragg::agg_png,
  width = 1080,
  height = 1350,
  units = "px",
  dpi = 72
)
