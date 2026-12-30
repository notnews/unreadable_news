# 02_measure_political_news.R
# Did NYT political news get easier to read, and did Americans read better?
# Writes figs/political_news.png and, in ms/generated/, numbers.tex,
# robustness.tex and adult_reading.tex. Also writes data/build/political_scores.csv,
# which pick_typical_openings.py reads.

library(dplyr, warn.conflicts = FALSE)
library(ggplot2)

source(here::here("R", "config.R"))
source(here::here("R", "scores.R"))
source(here::here("R", "theme.R"))

nyt <- readRDS(nyt_file)
reading <- readr::read_csv(reading_file, show_col_types = FALSE)
adult_reading <- readr::read_csv(education_file, show_col_types = FALSE)
political <- filter(nyt, category %in% political_desks)
dir.create(manuscript_dir, showWarnings = FALSE, recursive = TRUE)
political |>
  select(row, year, flesch = flesch_reading_ease, terms) |>
  readr::write_csv(file.path(build_dir, "political_scores.csv"))

# 1. The change under different choices ----

periods <- list(
  "1987--2000" = c(1987, 2000),
  "1991--2000" = c(1991, 2000),
  "2000--2006" = c(2000, 2006),
  "1987--2006" = c(1987, 2006),
  "1991--2006" = c(1991, 2006)
)

change_in <- function(articles, statistic = mean) {
  purrr::map_dbl(periods, \(years) {
    by_year <- purrr::map_dbl(
      years,
      \(y) statistic(articles$flesch_reading_ease[articles$year == y])
    )
    diff(by_year)
  })
}

change_by_words <- function(articles) {
  purrr::map_dbl(periods, \(years) {
    by_year <- purrr::map_dbl(years, \(y) {
      in_year <- articles[articles$year == y, ]
      weighted.mean(in_year$flesch_reading_ease, in_year$terms)
    })
    diff(by_year)
  })
}

# Average each year with its neighbors, using only full years.
change_in_three_year_means <- function(articles) {
  annual <- tapply(articles$flesch_reading_ease, articles$year, mean)
  purrr::map_dbl(periods, \(years) {
    nearby <- purrr::map(years, \(y) as.character(max(y - 1, 1987):min(y + 1, 2006)))
    diff(purrr::map_dbl(nearby, \(y) mean(annual[y])))
  })
}

change_fixed <- function(articles, groups) {
  purrr::map_dbl(periods, \(y) score_change_fixed_mix(articles, y, groups)$flesch_change)
}

wider_desks <- c(political_desks, "Editorial", "Week in Review")
robustness <- list(
  "National and Foreign desks, mean" = change_in(political),
  "Median" = change_in(political, median),
  "Mean without the top and bottom 5\\%" = change_in(political, \(x) mean(x, trim = 0.05)),
  "10th percentile (hard articles)" = change_in(political, \(x) quantile(x, 0.1)),
  "90th percentile (easy articles)" = change_in(political, \(x) quantile(x, 0.9)),
  "Weighted by words" = change_by_words(political),
  "Averages of adjacent years" = change_in_three_year_means(political),
  "National desk only" = change_in(filter(political, category == "National")),
  "Foreign desk only" = change_in(filter(political, category == "Foreign News")),
  "Same mix of the two desks" = change_fixed(political, "category"),
  "Same mix of desks and lengths" = change_fixed(political, c("category", "terms")),
  "Adding Editorial and Week in Review" = change_in(filter(nyt, category %in% wider_desks)),
  "Online sections U.S., World, Washington" = nyt |>
    filter(grepl("U\\.S\\.|World|Washington", online_section)) |>
    change_in()
)

robustness_table <- robustness |>
  purrr::map(\(x) as.list(sprintf("$%+.1f$", x))) |>
  purrr::map(\(x) setNames(x, names(periods))) |>
  bind_rows(.id = "Version")

cli::cli_h1("Change in Flesch Reading Ease")
print(as.data.frame(robustness_table))

# 2. Direction in every window ----

monthly <- political |>
  mutate(time = year + (as.integer(format(date, "%m")) - 0.5) / 12) |>
  summarize(flesch = mean(flesch_reading_ease), .by = c(year, time)) |>
  arrange(time)

# Share of windows of a given length, one starting each month, with a rising line.
share_rising <- function(n_years) {
  n_months <- 12 * n_years
  starts <- seq_len(nrow(monthly) - n_months + 1)
  slopes <- purrr::map_dbl(starts, \(start) {
    window <- monthly[seq(start, length.out = n_months), ]
    coef(lm(flesch ~ time, window))[["time"]]
  })
  100 * mean(slopes > 0)
}
rising <- purrr::map_dbl(c(three = 3, five = 5, ten = 10), share_rising)
cli::cli_h1("Percent of windows in which political news gets easier")
print(rising)

# 3. Is the change large? ----

# Percent chance that a random article from the later year is easier than a
# random article from the earlier one. No change gives 50.
chance_easier <- function(earlier, later) {
  before <- political$flesch_reading_ease[political$year == earlier]
  after <- political$flesch_reading_ease[political$year == later]
  ranks <- rank(c(after, before))
  n_after <- length(after)
  wins <- sum(ranks[seq_len(n_after)]) - n_after * (n_after + 1) / 2
  100 * wins / n_after / length(before)
}

# Suppose a reader can follow every article that scores at or above some limit.
# Try every limit and return the largest gain in the percent of articles within
# reach, with the limit and the percent in each year.
largest_gain <- function(earlier, later) {
  before <- political$flesch_reading_ease[political$year == earlier]
  after <- political$flesch_reading_ease[political$year == later]
  limits <- sort(unique(c(before, after)))
  within_reach <- function(scores) 100 * (1 - ecdf(scores)(limits))
  gains <- within_reach(after) - within_reach(before)
  best <- which.max(gains)
  c(
    gain = gains[best],
    limit = limits[best],
    before = within_reach(before)[best],
    after = within_reach(after)[best]
  )
}
reach_peak <- largest_gain(1987, 2000)
reach_last <- largest_gain(1987, 2006)
reach_late <- largest_gain(1991, 2006)
cli::cli_h1("Largest gain in the percent of articles within reach")
print(rbind(reach_peak, reach_last, reach_late))

year_share <- 100 * summary(lm(flesch_reading_ease ~ factor(year), political))$r.squared
desk_mean <- function(name) {
  mean(filter(nyt, category == name, year == 2000)$flesch_reading_ease)
}

# 4. Repairs to the archive ----

# The archive changed how it stored articles on this day.
format_change <- as.Date("1990-10-22")
archived <- read_nyt(corrected = FALSE)
archived_political <- filter(archived, category %in% political_desks)
corrected_rows <- readr::read_csv(correction_file, col_types = "iddd")$row

# Mean score in the 60 days from a date minus the mean in the 60 days before it.
jump_at <- function(articles, day, measure) {
  days <- as.integer(articles$date - day)
  scores <- articles[[measure]]
  mean(scores[days >= 0 & days < 60]) - mean(scores[days >= -60 & days < 0])
}

jumps <- c(
  mtld_archived = jump_at(archived, format_change, "mtld"),
  mtld_repaired = jump_at(nyt, format_change, "mtld"),
  political_archived = jump_at(archived_political, format_change, "flesch_reading_ease"),
  political_repaired = jump_at(political, format_change, "flesch_reading_ease")
)
archived_change <- change_in(archived_political)

# Very short foreign items almost vanish when quotation marks change back.
brief_share <- political |>
  filter(category == "Foreign News", date >= "1996-06-01", date < "1996-10-01") |>
  mutate(is_after = date >= "1996-08-01") |>
  summarize(pct = 100 * mean(terms < 200), .by = is_after) |>
  arrange(is_after) |>
  pull(pct)
cli::cli_h1("Jump on October 22, 1990, as archived and repaired")
print(jumps)
cli::cli_h1("Change in political news as archived")
print(archived_change)

# 5. Numbers for the text ----

annual <- political |>
  summarize(
    n = n(),
    flesch = mean(flesch_reading_ease),
    words = mean(terms),
    .by = year
  ) |>
  arrange(year)
cli::cli_h1("Political news by year")
print(as.data.frame(annual))

in_year <- function(column, y) annual[[column]][annual$year == y]
base <- robustness[[1]]
yearly_moves <- abs(diff(annual$flesch[annual$year <= 2006]))
one <- \(x) sprintf("%.1f", x)
count <- \(x) format(x, big.mark = ",")

numbers <- c(
  ArticlesAll = count(nrow(nyt)),
  ArticlesPolitical = count(nrow(political)),
  ArticlesFirst = count(in_year("n", 1987)),
  ArticlesLast = count(in_year("n", 2006)),
  WordsFirst = sprintf("%.0f", in_year("words", 1987)),
  WordsLast = sprintf("%.0f", in_year("words", 2006)),
  FleschFirst = one(in_year("flesch", 1987)),
  FleschLow = one(min(annual$flesch)),
  FleschPeak = one(in_year("flesch", 2000)),
  FleschLast = one(in_year("flesch", 2006)),
  FleschNinetySix = one(in_year("flesch", 1996)),
  Rise = one(base[["1987--2000"]]),
  RiseLate = one(base[["1991--2000"]]),
  Fall = one(-base[["2000--2006"]]),
  Net = one(base[["1987--2006"]]),
  NetLate = one(base[["1991--2006"]]),
  # At a fixed number of syllables per word, one Flesch point is 1/1.015 words
  # per sentence.
  RiseWords = one(base[["1987--2000"]] / 1.015),
  FallWords = one(-base[["2000--2006"]] / 1.015),
  EasierPeak = sprintf("%.0f", chance_easier(1987, 2000)),
  EasierLast = sprintf("%.0f", chance_easier(1987, 2006)),
  ReachPeak = one(reach_peak[["gain"]]),
  ReachLast = one(reach_last[["gain"]]),
  ReachLate = one(reach_late[["gain"]]),
  ReachLastCeiling = ceiling(reach_last[["gain"]]),
  ReachLastBefore = one(reach_last[["before"]]),
  ReachLastAfter = one(reach_last[["after"]]),
  YearShare = one(year_share),
  DeskGap = one(desk_mean("National") - desk_mean("Foreign News")),
  SportsGap = one(desk_mean("Sports") - desk_mean("Foreign News")),
  MoveMean = one(mean(yearly_moves)),
  MoveMax = one(max(yearly_moves)),
  Versions = length(robustness),
  NetLow = one(min(purrr::map_dbl(robustness, "1987--2006"))),
  NetHigh = one(max(purrr::map_dbl(robustness, "1987--2006"))),
  NetLateLow = one(min(purrr::map_dbl(robustness, "1991--2006"))),
  NetLateHigh = one(max(purrr::map_dbl(robustness, "1991--2006"))),
  FallLow = one(min(-purrr::map_dbl(robustness, "2000--2006"))),
  FallHigh = one(max(-purrr::map_dbl(robustness, "2000--2006"))),
  RisingThree = sprintf("%.0f", rising[["three"]]),
  RisingFive = sprintf("%.0f", rising[["five"]]),
  RisingTen = sprintf("%.0f", rising[["ten"]]),
  FleschNinetyOne = one(in_year("flesch", 1991)),
  Repaired = count(sum(nyt$row %in% corrected_rows)),
  RepairedPolitical = count(sum(political$row %in% corrected_rows)),
  RichnessJumpArchived = one(jumps[["mtld_archived"]]),
  RichnessJumpRepaired = one(jumps[["mtld_repaired"]]),
  EaseJumpArchived = one(jumps[["political_archived"]]),
  EaseJumpRepaired = one(jumps[["political_repaired"]]),
  BriefsBefore = sprintf("%.0f", brief_share[1]),
  BriefsAfter = sprintf("%.0f", brief_share[2]),
  NetMix = one(robustness[["Same mix of desks and lengths"]][["1987--2006"]]),
  NetMixLate = one(robustness[["Same mix of desks and lengths"]][["1991--2006"]]),
  NetArchived = one(archived_change[["1987--2006"]]),
  NetLateArchived = one(archived_change[["1991--2006"]])
)
writeLines(
  sprintf("\\newcommand{\\num%s}{%s}", names(numbers), numbers),
  file.path(manuscript_dir, "numbers.tex")
)

# 6. Tables ----

write_table <- function(table, name, align) {
  knitr::kable(table, "latex", booktabs = TRUE, escape = FALSE, align = align, linesep = "") |>
    as.character() |>
    writeLines(file.path(manuscript_dir, name))
}
write_table(robustness_table, "robustness.tex", c("l", rep("r", length(periods))))

adult_reading |>
  transmute(
    Education = education,
    "1992" = sprintf("%d (%.1f)", as.integer(score_1992), se_1992),
    "2003" = sprintf("%d (%.1f)", as.integer(score_2003), se_2003),
    Change = sprintf("$%+d$", as.integer(score_2003 - score_1992))
  ) |>
  write_table("adult_reading.tex", c("l", "r", "r", "r"))

# 7. Figure ----

panels <- c(
  text = "Ease of NYT political news (Flesch, higher is easier)",
  readers = "Reading scores (0 to 500, higher is better)"
)
text_points <- transmute(
  annual,
  year,
  value = flesch,
  panel = panels[["text"]],
  series = "NYT"
)
reading_points <- transmute(
  reading,
  year,
  value = score,
  low = score - 1.96 * se,
  high = score + 1.96 * se,
  panel = panels[["readers"]],
  series = population
)
points <- bind_rows(text_points, reading_points) |>
  mutate(panel = factor(panel, levels = panels))
labels <- filter(points, year == max(year), .by = series) |>
  filter(series != "NYT")

political_plot <- ggplot(points, aes(year, value, group = series)) +
  geom_line(color = accent_color, linewidth = 0.5) +
  geom_linerange(aes(ymin = low, ymax = high), color = accent_color, na.rm = TRUE) +
  geom_point(color = accent_color, size = 1.4) +
  geom_text(aes(label = series), data = labels, hjust = 0, nudge_x = 0.4, size = 3.2) +
  facet_wrap(~panel, ncol = 1, scales = "free_y") +
  scale_x_continuous(breaks = seq(1988, 2006, 3), limits = c(1987, 2008)) +
  labs(x = NULL, y = NULL) +
  theme_paper()

save_figure(political_plot, "political_news", height = 5)
