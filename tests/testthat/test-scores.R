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

test_that("desk categories and soft news match the notebooks", {
  soft <- nyt[nyt$is_soft_news, ]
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
