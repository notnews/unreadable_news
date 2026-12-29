# Expected values come from the pandas notebooks this analysis replaced, run on
# the same archives, so they share no code with the readers tested here.

source(here::here("R", "config.R"))
source(here::here("R", "scores.R"))

nyt <- readRDS(nyt_file)
transcripts <- readRDS(transcript_file)

test_that("the length filter keeps the same texts as the notebooks", {
  expect_equal(nrow(nyt), 1432094)
  expect_equal(sum(transcripts$outlet == "CNN"), 284182)
  expect_equal(sum(transcripts$outlet == "NPR"), 46243)
  expect_equal(sum(transcripts$outlet == "MSNBC"), 25772)
})

test_that("outlet means match the notebooks", {
  means <- summarize_scores(transcripts, outlet)
  means <- means[match(c("CNN", "NPR", "MSNBC"), means$outlet), ]
  expect_equal(round(means$flesch_reading_ease_mean, 3), c(68.907, 65.838, 64.625))
  expect_equal(round(means$mtld_mean, 3), c(85.014, 91.984, 82.983))
  expect_equal(round(mean(nyt$flesch_reading_ease), 3), 51.057)
  expect_equal(round(mean(nyt$mtld), 3), 101.607)
})

test_that("annual means match the notebooks", {
  annual <- summarize_scores(nyt, year)
  annual <- annual[match(c(1987, 2006, 2007), annual$year), ]
  expect_equal(annual$n, c(94274, 67859, 31409))
  expect_equal(round(annual$flesch_reading_ease_mean, 3), c(48.605, 52.138, 51.785))
  expect_equal(round(annual$mtld_mean, 3), c(87.207, 110.634, 110.733))
})

# The notebooks left out these three desk names. Without them, soft news matches.
test_that("desk categories and soft news match the notebooks", {
  added <- c("Business/Financial Desk", "Arts & Leisure Desk", "Metropolitan desk")
  soft <- dplyr::filter(
    nyt,
    is_soft_news & !(news_desk %in% added & !online_section %in% soft_sections)
  )
  expect_equal(nrow(soft), 476606)
  expect_equal(round(mean(soft$flesch_reading_ease), 3), 55.870)
  desks <- summarize_scores(nyt, category)
  desks <- desks[match(c("National", "Foreign News", "Classifieds"), desks$category), ]
  expect_equal(desks$n, c(129820, 114027, 32879))
  expect_equal(round(desks$flesch_reading_ease_mean, 3), c(46.378, 42.182, 50.342))
})

test_that("each desk name has one category", {
  desks <- readr::read_csv(desk_file, col_types = "cc", trim_ws = FALSE)
  expect_false(anyDuplicated(desks$news_desk) > 0)
  expect_setequal(setdiff(soft_desks, desks$category), character())
})

test_that("few articles have a desk name that no category covers", {
  unlisted <- dplyr::count(dplyr::filter(nyt, is.na(category), !is.na(news_desk)), news_desk)
  expect_lt(max(unlisted$n), 200)
})

test_that("a fixed mix reproduces the desk-and-length comparison in PR #3", {
  change <- score_change_fixed_mix(nyt, c(1987, 2006), c("news_desk", "terms"))
  expect_equal(round(change$flesch_change, 2), 1.79)
  expect_equal(round(change$mtld_pct_change, 1), 17.6)
  expect_equal(change$coverage_pct, 100 * (52893 + 34920) / (94274 + 67859))
})

test_that("a fixed mix removes a change that comes only from the mix", {
  scores <- tibble::tibble(
    year = rep(c(1, 2), each = 4),
    desk = c("a", "a", "a", "b", "a", "b", "b", "b"),
    flesch_reading_ease = c(40, 40, 40, 60, 40, 60, 60, 60),
    mtld = flesch_reading_ease
  )
  expect_equal(score_change(scores, c(1, 2))$flesch_change, 10)
  expect_equal(score_change_fixed_mix(scores, c(1, 2), "desk")$flesch_change, 0)
})

test_that("a fixed mix weights each group by its smaller count", {
  # Desk a: 3 and 2 articles, up 10. Desk b: 1 and 4, up 40. Desk c: one year only.
  scores <- tibble::tibble(
    year = rep(c(1, 2), c(5, 6)),
    desk = c("a", "a", "a", "b", "c", "a", "a", "b", "b", "b", "b"),
    flesch_reading_ease = c(20, 20, 20, 20, 90, 30, 30, 60, 60, 60, 60),
    mtld = flesch_reading_ease
  )
  change <- score_change_fixed_mix(scores, c(1, 2), "desk")
  expect_equal(change$flesch_change, (2 * 10 + 1 * 40) / 3)
  expect_equal(change$mtld_pct_change, 100)
  expect_equal(change$coverage_pct, 100 * 10 / 11)
})

test_that("the README table matches the analysis", {
  change <- score_change_fixed_mix(nyt, c(1987, 2006), c("category", "terms"))
  row <- sprintf("| %+.1f |", change$flesch_change)
  readme <- readLines(here::here("README.md"))
  line <- grep("^\\| Same mix of desks and lengths", readme, value = TRUE)
  expect_match(line, row, fixed = TRUE)
  expect_match(line, sprintf("| %+.1f%% |", change$mtld_pct_change), fixed = TRUE)
})

test_that("political news gets easier to 2000 and harder after, at both desks", {
  for (desk in political_desks) {
    articles <- dplyr::filter(nyt, category == desk)
    expect_gt(score_change(articles, c(1987, 2000))$flesch_change, 0)
    expect_gt(score_change(articles, c(1991, 2000))$flesch_change, 0)
    expect_lt(score_change(articles, c(2000, 2006))$flesch_change, 0)
  }
})

test_that("adult reading fell at every education level but not on average", {
  adults <- readr::read_csv(education_file, show_col_types = FALSE)
  change <- adults$score_2003 - adults$score_1992
  error <- sqrt(adults$se_1992^2 + adults$se_2003^2)
  is_total <- adults$education == "All adults"
  expect_true(all(change[!is_total] < -1.96 * error[!is_total]))
  expect_lt(abs(change[is_total]), 1.96 * error[is_total])
})
