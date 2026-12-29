# 01_prepare_scores.R
# Filter the archived scores and attach NYT desk categories.
# Writes data/build/nyt_articles.rds and data/build/transcripts.rds.

source(here::here("R", "config.R"))
source(here::here("R", "scores.R"))

dir.create(build_dir, showWarnings = FALSE)

nyt <- read_nyt()
transcripts <- read_transcripts()

saveRDS(nyt, nyt_file, compress = FALSE)
saveRDS(transcripts, transcript_file, compress = FALSE)

cli::cli_h1("Texts kept after the length filter")
print(dplyr::count(dplyr::bind_rows(dplyr::mutate(nyt, outlet = "NYT"), transcripts), outlet))
