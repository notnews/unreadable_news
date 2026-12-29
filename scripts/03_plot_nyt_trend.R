# 03_plot_nyt_trend.R
# How did NYT articles change from January 1987 through June 19, 2007?
# Writes figs/nyt_trend.png.

library(dplyr, warn.conflicts = FALSE)
library(ggplot2)

source(here::here("R", "config.R"))
source(here::here("R", "theme.R"))

nyt <- readRDS(nyt_file)

# 1. Annual means ----

cli::cli_h1("Annual means")
nyt |>
  summarize(n = n(), across(names(measure_labels), mean), .by = year) |>
  arrange(year) |>
  print(n = Inf)

# 2. Monthly means ----

monthly_means <- nyt |>
  mutate(month = as.Date(format(date, "%Y-%m-01"))) |>
  summarize(across(names(measure_labels), mean), .by = month) |>
  arrange(month)

cli::cli_h1("Lexical richness steps up in late 1990")
monthly_means |>
  filter(between(month, as.Date("1990-06-01"), as.Date("1991-03-01"))) |>
  print()

# 3. The late-1990 step by desk ----

# A step at every desk at once points away from a change in the mix of articles.
cli::cli_h1("Mean lexical richness before and after the step, ten largest desk groups")
nyt |>
  filter(!is.na(category), between(date, as.Date("1990-06-01"), as.Date("1991-01-31"))) |>
  mutate(period = case_when(
    date < as.Date("1990-09-01") ~ "june_to_august",
    date >= as.Date("1990-11-01") ~ "november_to_january"
  )) |>
  filter(!is.na(period)) |>
  summarize(n = n(), mtld = mean(mtld), .by = c(category, period)) |>
  tidyr::pivot_wider(names_from = period, values_from = c(n, mtld)) |>
  mutate(change = mtld_november_to_january - mtld_june_to_august) |>
  slice_max(n_june_to_august, n = 10) |>
  print(width = Inf)

# 4. Plot ----

# Leave the monthly means unsmoothed: a smoother hides the step in late 1990.
trend_plot <- monthly_means |>
  tidyr::pivot_longer(-month, names_to = "measure") |>
  mutate(measure = factor(measure_labels[measure], levels = measure_labels)) |>
  ggplot(aes(month, value)) +
  annotate(
    "rect",
    xmin = as.Date("1990-08-01"),
    xmax = as.Date("1990-11-01"),
    ymin = -Inf,
    ymax = Inf,
    fill = "grey85"
  ) +
  geom_line(color = accent_color, linewidth = 0.4) +
  facet_wrap(~measure, ncol = 1, scales = "free_y") +
  scale_x_date(date_breaks = "4 years", date_labels = "%Y") +
  labs(
    x = NULL,
    y = NULL,
    caption = "Monthly means. The shaded band marks August to November 1990."
  ) +
  theme_paper()

save_figure(trend_plot, "nyt_trend", height = 6)
