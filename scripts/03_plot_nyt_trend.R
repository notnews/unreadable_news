# 03_plot_nyt_trend.R
# How did NYT articles change from January 1987 through June 19, 2007?
# Writes figs/nyt_trend.png.

library(dplyr, warn.conflicts = FALSE)
library(ggplot2)

source(here::here("R", "config.R"))
source(here::here("R", "scores.R"))
source(here::here("R", "theme.R"))

nyt <- readRDS(nyt_file)

# 1. Annual means ----

cli::cli_h1("Annual means")
nyt |>
  summarize(n = n(), across(names(measure_labels), mean), .by = year) |>
  arrange(year) |>
  print(n = Inf)

# 2. Monthly means, as archived and repaired ----

versions <- c(repaired = "Repaired", archived = "As archived")
monthly_means <- bind_rows(
  repaired = nyt,
  archived = read_nyt(corrected = FALSE),
  .id = "version"
) |>
  mutate(
    month = as.Date(format(date, "%Y-%m-01")),
    version = factor(versions[version], levels = versions)
  ) |>
  summarize(across(names(measure_labels), mean), .by = c(version, month)) |>
  arrange(version, month)

cli::cli_h1("Lexical richness around October 22, 1990")
monthly_means |>
  filter(between(month, as.Date("1990-06-01"), as.Date("1991-03-01"))) |>
  select(version, month, mtld) |>
  tidyr::pivot_wider(names_from = version, values_from = mtld) |>
  print()

# 3. Plot ----

# Leave the monthly means unsmoothed: a smoother would hide the jump.
trend_plot <- monthly_means |>
  tidyr::pivot_longer(names(measure_labels), names_to = "measure") |>
  mutate(measure = factor(measure_labels[measure], levels = measure_labels)) |>
  ggplot(aes(month, value, color = version)) +
  geom_vline(
    xintercept = as.Date(c("1990-10-22", "1996-08-01")),
    color = "grey80",
    linewidth = 0.4
  ) +
  # Draw the archived line first so that the repaired one sits on top.
  geom_line(data = \(x) filter(x, version == "As archived"), linewidth = 0.4) +
  geom_line(data = \(x) filter(x, version == "Repaired"), linewidth = 0.4) +
  facet_wrap(~measure, ncol = 1, scales = "free_y") +
  scale_color_manual(
    values = c("Repaired" = accent_color, "As archived" = muted_color),
    breaks = unname(versions),
    name = NULL
  ) +
  scale_x_date(date_breaks = "4 years", date_labels = "%Y") +
  labs(
    x = NULL,
    y = NULL,
    caption = "Monthly means. Vertical lines mark October 22, 1990 and August 1, 1996."
  ) +
  theme_paper() +
  theme(legend.position = "top", legend.justification = "left")

save_figure(trend_plot, "nyt_trend", height = 6)
