.PHONY: restore analysis scores transcripts nyt_trend nyt_desks nyt_mix political_news manuscript format lint test test_scoring check

restore:
	Rscript -e 'renv::restore(prompt = FALSE)'

analysis: transcripts nyt_trend nyt_desks nyt_mix political_news

scores:
	Rscript scripts/01_prepare_scores.R

transcripts: scores
	Rscript scripts/02_summarize_transcripts.R

nyt_trend: scores
	Rscript scripts/03_plot_nyt_trend.R

nyt_desks: scores
	Rscript scripts/04_compare_nyt_desks.R

nyt_mix: scores
	Rscript scripts/05_compare_nyt_mix.R

political_news: scores
	Rscript scripts/06_measure_political_news.R

manuscript: political_news
	cd ms && latexmk -xelatex -interaction=nonstopmode -halt-on-error main.tex

format:
	Rscript -e 'for (dir in c("R", "scripts", "tests")) styler::style_dir(dir)'

lint:
	Rscript -e 'lints <- lapply(c("R", "scripts", "tests"), lintr::lint_dir); print(lints); quit(status = sum(lengths(lints)) > 0)'

test: analysis
	Rscript -e 'testthat::test_dir("tests/testthat", stop_on_failure = TRUE)'

test_scoring:
	uv run --no-project --with-requirements requirements.txt python -m nltk.downloader -q punkt punkt_tab
	uv run --no-project --with-requirements requirements.txt python scripts/test_data_utils.py

check: lint test
