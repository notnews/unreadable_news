# Paths, labels and the soft-news definition shared by every script.

score_dir <- here::here("data")
desk_file <- here::here("data", "reference", "nyt_desks.csv")
reading_file <- here::here("data", "reference", "reading_scores.csv")
education_file <- here::here("data", "reference", "adult_reading_by_education.csv")
build_dir <- here::here("data", "build")
figure_dir <- here::here("figs")
manuscript_dir <- here::here("ms", "generated")

# Scores of the articles that scripts/rescore_nyt.py repaired.
correction_file <- here::here("data", "nyt_corrected_scores.csv.gz")

nyt_file <- file.path(build_dir, "nyt_articles.rds")

measure_labels <- c(
  flesch_reading_ease = "Flesch Reading Ease (higher is easier)",
  mtld = "Lexical richness (MTLD)",
  terms = "Words per article"
)

# An article is soft news if either its desk or its online section is listed.
soft_desks <- c(
  "Arts", "Books", "Cars", "Dining", "Gen Soft", "Health", "Leisure", "Living",
  "Personal Finance", "Real Estate", "Sports", "Style", "Travel"
)
soft_sections <- c(
  "Arts", "Automobiles", "Books", "Dining and Wine", "Home and Garden",
  "Movies", "Sports", "Style", "Theater", "Travel"
)

# Desks that cover government and public affairs.
political_desks <- c("National", "Foreign News")
