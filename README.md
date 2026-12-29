# Unreadable News: Can Americans Read Political News?

Following politics usually means reading about it. This repository asks whether political news in *The New York Times* became easier to read between 1987 and 2006, and whether Americans became better readers. The full account is in the note, [Political News Stayed Hard to Read](ms/main.pdf).

## What we find

**Political news stayed hard to read.** We score articles from the National and Foreign desks with [Flesch Reading Ease](https://en.wikipedia.org/wiki/Flesch%E2%80%93Kincaid_readability_tests), which falls as sentences get longer and words gain syllables. Pick one article at random from 1987 and one from 2006: the later one is easier 55 percent of the time, against 50 percent if nothing had changed. If each reader can follow articles down to some fixed score, the most any reader gained was 8.5 in every 100 articles. Counting from 1991, the largest gain is 3.4.

**Americans did not become better readers.** Adults averaged 276 on a federal test of prose literacy in 1992 and 275 in 2003. Scores fell at every level of education we compare.

So we find no sign that the gap between political news and its potential readers closed.

<p align="center"><img alt="Annual reading ease of NYT political news, and average reading scores of adults and 17-year-olds" src="figs/political_news.png" width="75%"></p>

Flesch scores describe the text and do not measure what readers understood. They ignore how a story is told, which affects what people remember ([Trexler 2026](https://doi.org/10.1017/S0007123425101300)). All comparisons are descriptive.

## More about the *Times*

### Foreign and national news are the hardest parts of the paper

Median reading ease runs from 41.7 on the Foreign desk and 46.4 on the National desk to 64.8 in Sports. Soft news averages 55.9 and everything else 48.6. "Everything else" is broad: it includes 32,879 classifieds and 19,418 obituaries. Sports accounts for much of that gap: without the Sports desk, soft news averages 52.2.

<p align="center"><img alt="Median and middle half of reading ease for 25 groups of NYT desks" src="figs/nyt_desks.png" width="75%"></p>

### Part of the change may come from the archive

Between 1987 and 2006, the first and last full years, mean reading ease rose from 48.6 to 52.1 and lexical richness, measured by [MTLD](https://github.com/lsys/lexicalrichness), rose 27%, from 87.2 to 110.6. MTLD is roughly how many words a text runs before it starts repeating itself. Neither was a steady climb. Lexical richness stayed near 87 through August 1990 and reached 99 by November. Reading ease has been roughly flat since the mid-1990s.

Lexical richness stepped up at all ten of the largest desk groups, by 4 to 16 points. That pattern suggests a change in how the archive stored articles, though a paper-wide editorial change could look the same. We have not established which it was, so the 1987&ndash;2006 change should not be read as a change in writing.

<p align="center"><img alt="Monthly means of reading ease, lexical richness and article length at the NYT, 1987 to 2007" src="figs/nyt_trend.png" width="75%"></p>

Across all articles, the mean score rose by 3.5 points from 1987 to 2006 but by only 1.4 from 1991, the first full year after the step. It rose less with the mix of desks and lengths fixed, by 2.3 and 0.6. `make nyt_mix` prints the full comparison.

## Data

The analysis covers 1,432,094 [*New York Times* articles](https://github.com/notnews/nytimes-corpus-extractor) from January 1987 through June 19, 2007. We keep articles of more than 100 words whose length falls strictly between the 1st and 99th percentiles of the archive. Reading scores come from the National Center for Education Statistics and are in [`data/reference/`](data/reference), with their sources in the note.

The repository also holds scores for transcripts from [CNN](https://github.com/notnews/cnn_transcripts), [NPR](https://github.com/zcgzcgzcg1/MediaSum/tree/main/data) and [MSNBC](https://dataverse.harvard.edu/dataset.xhtml?persistentId=doi%3A10.7910%2FDVN%2FUPJDE1). We do not analyze them. Flesch depends on where sentences end, and in a transcript the transcriber decides that, so the scores cannot be compared with the NYT's or safely with each other.

`data/*_textstat.csv.gz` holds one row of scores per text. The original texts behind these scores are not included. In these files the `fog` and `smog` columns are swapped: `fog` holds SMOG and `smog` holds Gunning Fog. The scoring code had the two reversed when it made them. It is now fixed, but the files are unchanged. The analysis uses neither column.

[`data/reference/nyt_desks.csv`](data/reference/nyt_desks.csv) groups 339 spellings of NYT desk names into 25 categories. An article is soft news if its desk or online section is on the lists in [`R/config.R`](R/config.R).

## Reproduce

With R 4.3 or later:

```sh
make restore   # install the package versions in renv.lock
make check     # run the analysis, tests and linter
```

`make manuscript` rebuilds the note and needs a TeX installation with `latexmk` and XeLaTeX. `make analysis` alone runs the five numbered files in `scripts/`. They print the numbers quoted above and write the three figures. Shared functions are in `R/`.

[`scripts/data_utils.py`](scripts/data_utils.py) is the Python code that cleaned and scored the texts, kept as a record of how the scores were made. `make test_scoring` checks it and needs [uv](https://docs.astral.sh/uv/). The cleaner removes digits, parenthetical text and some phrases before colons. The notebooks that called it and plotted the results are in the [history](https://github.com/notnews/unreadable_news/tree/5669eba/scripts).
