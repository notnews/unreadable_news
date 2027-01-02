.PHONY: restore analysis scores nyt_trend nyt_desks nyt_mix political_news manuscript format lint test nltk_data test_scoring check

restore:
	Rscript -e 'renv::restore(prompt = FALSE)'

analysis: nyt_trend nyt_desks nyt_mix political_news

scores:
	Rscript scripts/01_prepare_scores.R

nyt_trend: scores
	Rscript scripts/03_plot_nyt_trend.R

nyt_desks: scores
	Rscript scripts/04_compare_nyt_desks.R

nyt_mix: scores
	Rscript scripts/05_compare_nyt_mix.R

political_news: scores
	Rscript scripts/02_measure_political_news.R

manuscript: political_news
	cd ms && latexmk -xelatex -interaction=nonstopmode -halt-on-error main.tex

format:
	Rscript -e 'for (dir in c("R", "scripts", "tests")) styler::style_dir(dir)'

lint:
	Rscript -e 'lints <- lapply(c("R", "scripts", "tests"), lintr::lint_dir); print(lints); quit(status = sum(lengths(lints)) > 0)'

test: analysis
	Rscript -e 'testthat::test_dir("tests/testthat", stop_on_failure = TRUE)'

# NLTK 3.7 reproduces the archived scores but loads this model with pickle, which
# can run code. Fetch it from a fixed commit and check it before use.
punkt = data/build/nltk_data/tokenizers/punkt.zip
punkt_url = https://raw.githubusercontent.com/nltk/nltk_data/1d3c34b4cfd6059986bf4bc604e5929335ab92ff/packages/tokenizers/punkt.zip
punkt_sha256 = 51c3078994aeaf650bfc8e028be4fb42b4a0d177d41c012b6a983979653660ec

nltk_data:
	mkdir -p $(dir $(punkt))
	test -f $(punkt) || curl -sSfL -o $(punkt) $(punkt_url)
	echo "$(punkt_sha256)  $(punkt)" | shasum -a 256 -c - || { rm -f $(punkt); exit 1; }
	@# NLTK prefers an unpacked copy anywhere on its path to a zipped one here.
	unzip -qo $(punkt) -d $(dir $(punkt))

test_scoring: nltk_data
	NLTK_DATA=$(CURDIR)/data/build/nltk_data uv run --no-project --python 3.14 --with-requirements requirements.txt python scripts/test_data_utils.py

check: lint test
