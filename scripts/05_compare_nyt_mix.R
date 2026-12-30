# 05_compare_nyt_mix.R
# How does the change in NYT scores depend on which articles are compared?
# Prints the comparison quoted in the README. Writes no files.

library(dplyr, warn.conflicts = FALSE)

source(here::here("R", "config.R"))
source(here::here("R", "scores.R"))

nyt <- readRDS(nyt_file)

# 1. Versions of the change ----

# 1987 and 2006 are the first and last full years. 1991 is the first full year
# after the archive changed format in October 1990.
periods <- list("1987 to 2006" = c(1987, 2006), "1991 to 2006" = c(1991, 2006))

changes_over <- function(years) {
  bind_rows(
    "All articles" = score_change(nyt, years),
    "National and Foreign desks" = nyt |>
      filter(category %in% c("National", "Foreign News")) |>
      score_change(years),
    "Without classifieds and obituaries" = nyt |>
      filter(!category %in% c("Classifieds", "Obits")) |>
      score_change(years),
    "Same mix of desks" = score_change_fixed_mix(nyt, years, "category"),
    "Same mix of desks and lengths" = score_change_fixed_mix(nyt, years, c("category", "terms")),
    .id = "articles"
  )
}

# 2. Print ----

cli::cli_h1("Change in NYT scores")
periods |>
  purrr::map(changes_over) |>
  purrr::list_rbind(names_to = "period") |>
  mutate(across(where(is.numeric), \(x) round(x, 1))) |>
  as.data.frame() |>
  print()
