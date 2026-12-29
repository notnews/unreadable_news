# Read the archived score files. Each reader returns one row per article or
# transcript with flesch_reading_ease, mtld, terms and year.

# `extra_columns` is a character vector, named where a column should be renamed.
# trim_ws is off because desk names are matched exactly as archived.
read_scores <- function(file, extra_columns) {
  readr::read_csv(
    file.path(score_dir, file),
    col_select = dplyr::all_of(c(extra_columns, "flesch_reading_ease", "mtld", "terms")),
    col_types = readr::cols(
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

extract_year <- function(date) {
  as.integer(stringr::str_extract(date, "(19|20)\\d{2}"))
}

read_nyt <- function() {
  desks <- readr::read_csv(desk_file, col_types = "cc", trim_ws = FALSE)

  read_scores(
    "nyt_1987_2007_textstat.csv.gz",
    c(news_desk = "News Desk", online_section = "Online Section", "date")
  ) |>
    drop_extreme_lengths() |>
    dplyr::left_join(desks, by = "news_desk", relationship = "many-to-one") |>
    dplyr::mutate(
      date = as.Date(stringr::str_sub(date, 1, 8), format = "%Y%m%d"),
      year = as.integer(format(date, "%Y")),
      is_soft_news = category %in% soft_desks | online_section %in% soft_sections
    )
}

read_cnn <- function() {
  read_scores("cnn_2000_2021_textstat.csv.gz", "year") |>
    drop_extreme_lengths() |>
    # One transcript is dated 3007.
    dplyr::mutate(year = dplyr::if_else(year == "3007.0", 2007L, as.integer(as.numeric(year))))
}

# The archive mixes NPR and CNN transcripts, and the length cutoffs come from
# both. CNN has its own, fuller archive, so only NPR is kept from this one.
read_npr <- function() {
  read_scores("npr_cnn_textstat.csv.gz", c("id", "date")) |>
    drop_extreme_lengths() |>
    dplyr::filter(stringr::str_starts(id, "NPR")) |>
    dplyr::mutate(year = extract_year(date))
}

# The two archives write dates differently, so take only the year. The single
# record before 2003 is a misdated transcript.
read_msnbc <- function() {
  dplyr::bind_rows(
    read_scores("msnbc2003_2014_textstat.csv.gz", c(date = "Date")),
    read_scores("msnbc2010_2021_textstat.csv.gz", c(date = "air_date"))
  ) |>
    drop_extreme_lengths() |>
    dplyr::mutate(year = extract_year(date)) |>
    dplyr::filter(year >= 2003)
}

read_transcripts <- function() {
  list(CNN = read_cnn(), NPR = read_npr(), MSNBC = read_msnbc()) |>
    dplyr::bind_rows(.id = "outlet") |>
    dplyr::select(outlet, year, flesch_reading_ease, mtld, terms)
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
