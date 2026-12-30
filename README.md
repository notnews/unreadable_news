# Unreadable News: Can Americans Read Political News?

Following politics usually means reading about it. This repository asks whether political news in *The New York Times* became easier to read between 1987 and 2006, and whether Americans became better readers. The full account is in the note, [Political News Stayed Hard to Read](ms/main.pdf).

## What we find

**Political news stayed hard to read.** We score articles from the National and Foreign desks with [Flesch Reading Ease](https://en.wikipedia.org/wiki/Flesch%E2%80%93Kincaid_readability_tests), which falls as sentences get longer and words gain syllables. Pick one article at random from 1987 and one from 2006: the later one is easier 53 percent of the time, against 50 percent if nothing had changed. If each reader can follow articles down to some fixed score, the most any reader gained was 5.4 in every 100 articles.

**Americans did not become better readers.** Adults averaged 276 on a federal test of prose literacy in 1992 and 275 in 2003. Scores fell at every level of education we compare.

So we find no sign that the gap between political news and its potential readers closed.

<p align="center"><img alt="Annual reading ease of NYT political news, and average reading scores of adults and 17-year-olds" src="figs/political_news.png" width="75%"></p>

Flesch scores describe the text and do not measure what readers understood. They ignore how a story is told, which affects what people remember ([Trexler 2026](https://doi.org/10.1017/S0007123425101300)). All comparisons are descriptive.

## More about the *Times*

### Foreign and national news are the hardest parts of the paper

Median reading ease runs from 41.8 on the Foreign desk and 46.4 on the National desk to 64.9 in Sports. Soft news averages 55.9 and everything else 48.7. "Everything else" is broad: it includes 32,879 classifieds and 17,862 obituaries. Sports accounts for much of that gap: without the Sports desk, soft news averages 52.2.

<p align="center"><img alt="Median and middle half of reading ease for 25 groups of NYT desks" src="figs/nyt_desks.png" width="75%"></p>

### The archive changed format in 1990 and 1996

The corpus did not store text the same way throughout, and two differences distort the scores:

- **Repeated openings.** Through October 21, 1990, most articles hold their opening paragraph twice. That makes vocabulary look less varied.
- **Quotation marks.** From October 22, 1990 through July 31, 1996, the archive uses `"` instead of `''`. The scorer counts each `"` as a word, which makes articles look easier.

We undo both and rescore the articles they affect. As archived, lexical richness, measured by [MTLD](https://github.com/lsys/lexicalrichness), jumps from 87.0 in August 1990 to 99.0 in November. Repaired, it goes from 97.2 to 99.1. MTLD is roughly how many words a text runs before it starts repeating itself.

<p align="center"><img alt="Monthly means of reading ease, lexical richness and article length at the NYT, as archived and repaired, 1987 to 2007" src="figs/nyt_trend.png" width="75%"></p>

### The whole paper became slightly easier

Between 1987 and 2006, the first and last full years, mean reading ease rose from 49.4 to 52.1 and lexical richness rose 13%, from 98.2 to 110.6. Reading ease has been roughly flat since the mid-1990s. With the mix of desks and lengths fixed, it rose by 1.6 points from 1987 and by 1.0 from 1991. `make nyt_mix` prints the full comparison.

The one-month dip in November 1999 comes from seven lists of marathon results, which have almost no sentences.

## Data

The analysis covers 1,401,022 [*New York Times* articles](https://github.com/notnews/nyt_corpus_extractor) from January 1987 through June 19, 2007. We keep articles of more than 100 words whose length falls strictly between the 1st and 99th percentiles of the archive. Reading scores come from the National Center for Education Statistics and are in [`data/reference/`](data/reference), with their sources in the note.

The repository also holds scores for transcripts from [CNN](https://github.com/notnews/cnn_transcripts), [NPR](https://github.com/zcgzcgzcg1/MediaSum/tree/main/data) and [MSNBC](https://dataverse.harvard.edu/dataset.xhtml?persistentId=doi%3A10.7910%2FDVN%2FUPJDE1). We do not analyze them. Flesch depends on where sentences end, and in a transcript the transcriber decides that, so the scores cannot be compared with the NYT's or safely with each other.

`data/*_textstat.csv.gz` holds one row of scores per text. The original texts behind these scores are not included. `data/nyt_corrected_scores.csv.gz` holds the corrected Flesch, MTLD and word counts of the 713,770 NYT articles we repaired; `row` matches the first column of the archived file. The other columns of the archived file, such as `fog` and `hdd`, are not corrected. In these files the `fog` and `smog` columns are swapped: `fog` holds SMOG and `smog` holds Gunning Fog. The scoring code had the two reversed when it made them. It is now fixed, but the files are unchanged. The analysis uses neither column.

[`data/reference/nyt_desks.csv`](data/reference/nyt_desks.csv) groups 339 spellings of NYT desk names into 25 categories. An article is soft news if its desk or online section is on the lists in [`R/config.R`](R/config.R).

## Reproduce

With R 4.3 or later:

```sh
make restore   # install the package versions in renv.lock
make check     # run the analysis, tests and linter
```

`make manuscript` rebuilds the note and needs a TeX installation with `latexmk` and XeLaTeX. `make analysis` alone runs the five numbered R files in `scripts/`. They print the numbers quoted above and write the three figures. Shared functions are in `R/`.

[`scripts/data_utils.py`](scripts/data_utils.py) is the Python code that cleaned and scored the texts, kept as a record of how the scores were made. `make test_scoring` checks it and needs [uv](https://docs.astral.sh/uv/). [`scripts/rescore_nyt.py`](scripts/rescore_nyt.py) repaired and rescored the NYT articles, and [`scripts/pick_typical_openings.py`](scripts/pick_typical_openings.py) finds typical passages. Both need `nyt.csv`, the text of the corpus as extracted by [nyt_corpus_extractor](https://github.com/notnews/nyt_corpus_extractor), which is not public. The versions in `requirements.txt` matter: other NLTK releases split sentences differently and change the scores. NLTK 3.7 loads its sentence model from a pickle file, which can run code, so `make nltk_data` fetches a fixed copy and checks it. Set `NLTK_DATA=data/build/nltk_data` when you run either script. The cleaner removes digits, parenthetical text and some phrases before colons. The notebooks that called it and plotted the results are in the [history](https://github.com/notnews/unreadable_news/tree/5669eba/scripts).
