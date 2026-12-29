# 02_summarize_transcripts.R
# What are the scores of the CNN, NPR and MSNBC transcripts?
# Prints the numbers in the README. Writes no files.
#
# The NYT is left out on purpose. Speech has no sentence boundaries, so a
# transcript's Flesch score depends on where the transcriber put the periods.

library(dplyr, warn.conflicts = FALSE)

source(here::here("R", "config.R"))
source(here::here("R", "scores.R"))

transcripts <- readRDS(transcript_file)

cli::cli_h1("Scores by outlet")
transcripts |>
  summarize_scores(outlet) |>
  print(width = Inf)

cli::cli_h1("Mean Flesch Reading Ease by year")
transcripts |>
  summarize(flesch = round(mean(flesch_reading_ease), 1), .by = c(outlet, year)) |>
  arrange(year) |>
  tidyr::pivot_wider(names_from = outlet, values_from = flesch) |>
  print(n = Inf)
