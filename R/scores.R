# Read the archived scores and summarize them.

# `extra_columns` is a character vector, named where a column should be renamed.
# trim_ws is off because desk names are matched exactly as archived.
read_scores <- function(file, extra_columns) {
  readr::read_csv(
    file.path(score_dir, file),
    # The first column has no name; it is the article's row in the archive.
    col_select = dplyr::all_of(
      c(row = "...1", extra_columns, "flesch_reading_ease", "mtld", "terms")
    ),
    col_types = readr::cols(
      ...1 = "i",
      flesch_reading_ease = "d",
      mtld = "d",
      terms = "d",
      .default = "c"
    ),
    trim_ws = FALSE,
    name_repair = "unique_quiet"
  )
}

# Very short and very long texts make the scores erratic. Keep texts of more
# than 100 words that fall strictly between the 1st and 99th percentiles.
drop_extreme_lengths <- function(scores) {
  cutoffs <- quantile(scores$terms, c(0.01, 0.99), na.rm = TRUE)
  dplyr::filter(scores, terms > max(100, cutoffs[[1]]), terms < cutoffs[[2]])
}

# Replace the scores of articles that the archive stored inconsistently. Through
# October 21, 1990 most articles hold their opening paragraph twice. From then
# through July 1996 they use a quotation mark that the scorer counts as a word.
correct_scores <- function(scores) {
  corrected <- readr::read_csv(correction_file, col_types = "iddd")
  dplyr::rows_update(scores, corrected, by = "row", unmatched = "ignore")
}

# `corrected = FALSE` gives the scores as archived.
read_nyt <- function(corrected = TRUE) {
  desks <- readr::read_csv(desk_file, col_types = "cc", trim_ws = FALSE)

  scores <- read_scores(
    "nyt_1987_2007_textstat.csv.gz",
    c(news_desk = "News Desk", online_section = "Online Section", "date")
  )
  if (corrected) {
    scores <- correct_scores(scores)
  }

  scores |>
    drop_extreme_lengths() |>
    dplyr::left_join(desks, by = "news_desk", relationship = "many-to-one") |>
    dplyr::mutate(
      date = as.Date(stringr::str_sub(date, 1, 8), format = "%Y%m%d"),
      year = as.integer(format(date, "%Y")),
      is_soft_news = category %in% soft_desks | online_section %in% soft_sections
    )
}

# Counts, means and medians of the two main measures by group.
summarize_scores <- function(scores, ...) {
  dplyr::summarize(
    scores,
    n = dplyr::n(),
    dplyr::across(
      c(flesch_reading_ease, mtld),
      list(mean = mean, median = median)
    ),
    .by = c(...)
  )
}

# Change in mean scores between two years.
score_change <- function(scores, years) {
  means <- scores |>
    dplyr::filter(year %in% years) |>
    dplyr::summarize(
      dplyr::across(c(flesch_reading_ease, mtld), mean),
      .by = year
    )
  start <- means[means$year == years[1], ]
  end <- means[means$year == years[2], ]
  tibble::tibble(
    flesch_change = end$flesch_reading_ease - start$flesch_reading_ease,
    mtld_pct_change = 100 * (end$mtld / start$mtld - 1),
    coverage_pct = 100
  )
}

# The same change with the mix of groups held fixed. Each group counts equally in
# both years, weighted by its smaller number of articles. Articles whose group is
# missing in either year drop out; coverage_pct is the share that remains.
score_change_fixed_mix <- function(scores, years, groups) {
  pair <- dplyr::filter(scores, year %in% years)
  matched <- pair |>
    dplyr::filter(dplyr::if_all(dplyr::all_of(groups), \(x) !is.na(x))) |>
    dplyr::summarize(
      n = dplyr::n(),
      dplyr::across(c(flesch_reading_ease, mtld), mean),
      .by = c(dplyr::all_of(groups), year)
    ) |>
    dplyr::mutate(n_years = dplyr::n(), weight = min(n), .by = dplyr::all_of(groups)) |>
    dplyr::filter(n_years == 2)

  matched |>
    dplyr::summarize(
      dplyr::across(c(flesch_reading_ease, mtld), \(x) weighted.mean(x, weight)),
      .by = year
    ) |>
    score_change(years) |>
    dplyr::mutate(coverage_pct = 100 * sum(matched$n) / nrow(pair))
}
