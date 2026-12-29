# 01_prepare_scores.R
# Filter the archived NYT scores and attach desk categories.
# Writes data/build/nyt_articles.rds.

source(here::here("R", "config.R"))
source(here::here("R", "scores.R"))

dir.create(build_dir, showWarnings = FALSE)
nyt <- read_nyt()
saveRDS(nyt, nyt_file, compress = FALSE)
cli::cli_alert_success("Kept {nrow(nyt)} articles after the length filter")
