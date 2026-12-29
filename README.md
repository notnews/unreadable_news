# Unreadable News: How Readable Is American News?

Can people read the news they need to follow politics? This repository measures one part of that question: how hard the text is. It scores articles from [The New York Times](https://github.com/notnews/nytimes-corpus-extractor) and transcripts from [CNN](https://github.com/notnews/cnn_transcripts), [NPR](https://github.com/zcgzcgzcg1/MediaSum/tree/main/data) and [MSNBC](https://dataverse.harvard.edu/dataset.xhtml?persistentId=doi%3A10.7910%2FDVN%2FUPJDE1). The findings below are about the NYT; broadcast transcripts are described separately. All comparisons are descriptive.

The main measure is [Flesch Reading Ease](https://en.wikipedia.org/wiki/Flesch%E2%80%93Kincaid_readability_tests), which falls as sentences get longer and words gain syllables. Higher scores mean easier text. We also report lexical richness, measured by [MTLD](https://github.com/lsys/lexicalrichness): roughly, how many words a text runs before it starts repeating itself. Neither measures what readers understood. Flesch also ignores how a story is told: moving a key fact from the last paragraph to the first leaves the score unchanged, though such choices affect what readers remember ([Trexler 2026](https://doi.org/10.1017/S0007123425101300)).

## What we find

### 1. Foreign and national news are the hardest parts of the NYT

Median reading ease runs from 41.7 on the Foreign desk and 46.4 on the National desk to 64.8 in Sports. Soft news averages 55.9 and everything else 48.6. "Everything else" is broad: it includes 32,879 classifieds and 19,418 obituaries. Sports accounts for much of that gap: without the Sports desk, soft news averages 52.2.

<p align="center"><img alt="Median and middle half of reading ease for 25 groups of NYT desks" src="figs/nyt_desks.png" width="75%"></p>

### 2. NYT scores rose, but much of the rise came in three months

Between 1987 and 2006, the first and last full years, mean reading ease rose from 48.6 to 52.1 and lexical richness rose 27%, from 87.2 to 110.6. Neither was a steady climb. Lexical richness stayed near 87 through August 1990 and reached 99 by November. Reading ease has been roughly flat since the mid-1990s.

Lexical richness stepped up at all ten of the largest desk groups, by 4 to 16 points. That pattern suggests a change in how the archive stored articles, though a paper-wide editorial change could look the same. We have not established which it was, so the 1987&ndash;2006 change should not be read as a change in writing.

<p align="center"><img alt="Monthly means of reading ease, lexical richness and article length at the NYT, 1987 to 2007" src="figs/nyt_trend.png" width="75%"></p>

### 3. The size of the change depends on which articles we compare

Each row answers a different question. The first describes the average article in the paper. The second describes political news. The last two ask how much scores changed among articles from the same desks, or the same desks and lengths. Editors choose the desks and lengths too, so the last two rows describe part of the change and do not correct the first.

| Articles compared | Flesch, 1987&ndash;2006 | Flesch, 1991&ndash;2006 | MTLD, 1987&ndash;2006 | MTLD, 1991&ndash;2006 |
| --- | ---: | ---: | ---: | ---: |
| All articles | +3.5 | +1.4 | +26.9% | +11.4% |
| National and Foreign desks | +1.8 | +0.7 | +22.1% | +4.5% |
| Without classifieds and obituaries | +3.6 | +1.4 | +27.5% | +11.6% |
| Same mix of desks | +2.9 | +1.0 | +23.7% | +8.8% |
| Same mix of desks and lengths | +2.3 | +0.6 | +20.4% | +7.6% |

Flesch columns are changes in points and MTLD columns are percent changes. 1991 is the first full year after the step in late 1990. The scores rose in every row, and by less than half as much when the comparison starts in 1991. The last two rows group articles by desk category, or by desk category and exact word count. Both years give each group the same weight, equal to the smaller of its two article counts. Articles in groups found in only one of the years are left out. The two rows keep 95% and 84% of articles from 1987 and 2006, and 93% and 81% from 1991 and 2006.

## Broadcast transcripts

| Outlet | Mean Flesch score | Mean MTLD |
| --- | ---: | ---: |
| CNN | 68.9 | 85.0 |
| NPR | 65.8 | 92.0 |
| MSNBC | 64.6 | 83.0 |

These scores should not be compared with the NYT's. The programs were made to be heard, and Flesch describes text on a page. Speech also has no sentence boundaries. The transcriber adds them, and Flesch depends on them, so differences between outlets or years can come from the transcription. CNN's mean, for example, went from 65.2 in 2000 to 74.0 in 2010 and 66.0 in 2022, and we do not know how much of that is a change in speech.

## Note

[Political News Stayed Hard to Read](ms/main.pdf) compares *New York Times* political news with federal reading scores. Articles from the National and Foreign desks were about as hard to read in 2006 as in 1987, and average adult reading scores were flat between 1992 and 2003. `make manuscript` rebuilds the note and needs a TeX installation with `latexmk` and XeLaTeX.

## Data

| Outlet | Years | Texts analyzed |
| --- | --- | ---: |
| NYT | January 1987&ndash;June 19, 2007 | 1,432,094 |
| CNN | 2000&ndash;2022 | 284,182 |
| NPR | 2005&ndash;2019 | 46,243 |
| MSNBC | 2003&ndash;2022 | 25,772 |

We keep texts of more than 100 words whose length falls strictly between the 1st and 99th percentiles of their archive. The two MSNBC archives are pooled to set the percentiles. The NPR percentiles come from an archive that also contains CNN transcripts. The MSNBC archives contain about 120 repeated rows, which we keep.

`data/*_textstat.csv.gz` holds one row of scores per text. The original texts behind these scores are not included. In these files the `fog` and `smog` columns are swapped: `fog` holds SMOG and `smog` holds Gunning Fog. The scoring code had the two reversed when it made them. It is now fixed, but the files are unchanged. The analysis uses neither column.

[`data/reference/nyt_desks.csv`](data/reference/nyt_desks.csv) groups 339 spellings of NYT desk names into 25 categories. An article is soft news if its desk or online section is on the lists in [`R/config.R`](R/config.R).

## Reproduce

With R 4.3 or later:

```sh
make restore   # install the package versions in renv.lock
make check     # run the analysis, tests and linter
```

`make analysis` alone runs the six numbered files in `scripts/`. They print the numbers quoted above and write the three figures. Shared functions are in `R/`.

[`scripts/data_utils.py`](scripts/data_utils.py) is the Python code that cleaned and scored the texts, kept as a record of how the scores were made. `make test_scoring` checks it and needs [uv](https://docs.astral.sh/uv/). The cleaner removes digits, parenthetical text and some phrases before colons. The notebooks that called it and plotted the results are in the [history](https://github.com/notnews/unreadable_news/tree/5669eba/scripts).
