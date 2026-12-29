# 02_compare_outlets.R
# Is the NYT harder to read than broadcast news transcripts?
# Writes figs/outlets.png.

library(dplyr, warn.conflicts = FALSE)
library(ggplot2)

source(here::here("R", "config.R"))
source(here::here("R", "scores.R"))
source(here::here("R", "theme.R"))

# 1. Combine outlets ----

scores <- readRDS(nyt_file) |>
  mutate(outlet = "NYT") |>
  bind_rows(readRDS(transcript_file)) |>
  select(outlet, year, flesch_reading_ease, mtld)

# 2. Summarize ----

cli::cli_h1("Scores by outlet")
scores |>
  summarize_scores(outlet) |>
  print(width = Inf)

# 3. Plot the middle half of texts ----

outlet_quartiles <- scores |>
  tidyr::pivot_longer(c(flesch_reading_ease, mtld), names_to = "measure") |>
  summarize(
    lower = quantile(value, 0.25),
    median = median(value),
    upper = quantile(value, 0.75),
    .by = c(outlet, measure)
  ) |>
  mutate(
    outlet = factor(outlet, levels = rev(outlets)),
    measure = measure_labels[measure]
  )

outlet_plot <- outlet_quartiles |>
  ggplot(aes(median, outlet, color = outlet == "NYT")) +
  geom_pointrange(aes(xmin = lower, xmax = upper), size = 0.4, linewidth = 0.6) +
  facet_wrap(~measure, scales = "free_x") +
  scale_color_manual(values = c(muted_color, accent_color), guide = "none") +
  labs(
    x = NULL,
    y = NULL,
    caption = "Points are medians. Lines span the middle half of articles or transcripts."
  ) +
  theme_paper()

save_figure(outlet_plot, "outlets", height = 2.6)
