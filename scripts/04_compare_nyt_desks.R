# 04_compare_nyt_desks.R
# Which NYT desks publish the hardest articles, and is soft news easier?
# Writes figs/nyt_desks.png.

library(dplyr, warn.conflicts = FALSE)
library(ggplot2)

source(here::here("R", "config.R"))
source(here::here("R", "scores.R"))
source(here::here("R", "theme.R"))

nyt <- readRDS(nyt_file)

# 1. Soft news against everything else ----

cli::cli_h1("Soft news and other articles")
nyt |>
  summarize_scores(is_soft_news) |>
  print(width = Inf)

cli::cli_h1("Soft news with and without the Sports desk")
nyt |>
  filter(is_soft_news) |>
  mutate(is_sports = category %in% "Sports") |>
  summarize_scores(is_sports) |>
  print(width = Inf)

cli::cli_h1("Largest groups among other articles")
nyt |>
  filter(!is_soft_news) |>
  count(category, sort = TRUE) |>
  print(n = Inf)

# 2. Desks ----

desk_scores <- nyt |>
  filter(!is.na(category)) |>
  summarize(
    n = n(),
    lower = quantile(flesch_reading_ease, 0.25),
    median = median(flesch_reading_ease),
    upper = quantile(flesch_reading_ease, 0.75),
    .by = category
  ) |>
  arrange(median)

cli::cli_h1("Flesch Reading Ease by desk")
print(desk_scores, n = Inf)
cli::cli_inform("{sum(is.na(nyt$category))} articles have no listed desk.")

# 3. Plot ----

desk_plot <- desk_scores |>
  mutate(
    category = forcats::fct_reorder(category, median),
    group = if_else(category %in% soft_desks, "Soft-news desk", "Other desk")
  ) |>
  ggplot(aes(median, category, color = group)) +
  geom_pointrange(aes(xmin = lower, xmax = upper), size = 0.3, linewidth = 0.5) +
  scale_color_manual(
    values = c("Soft-news desk" = accent_color, "Other desk" = muted_color),
    name = NULL
  ) +
  labs(
    x = measure_labels[["flesch_reading_ease"]],
    y = NULL,
    caption = "Points are medians. Lines span the middle half of articles."
  ) +
  theme_paper() +
  theme(legend.position = "top", legend.justification = "left")

save_figure(desk_plot, "nyt_desks", height = 5.5)
