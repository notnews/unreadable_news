# Unreadable News: How Readable is American News?

Is the language of the news a barrier to becoming politically informed? We estimate the readability of news from [The New York Times](https://github.com/notnews/nytimes-corpus-extractor), [CNN](https://github.com/notnews/cnn_transcripts), [NPR](https://github.com/zcgzcgzcg1/MediaSum/tree/main/data), and [MSNBC](https://dataverse.harvard.edu/dataset.xhtml?persistentId=doi%3A10.7910%2FDVN%2FUPJDE1).

### NYT articles score lowest on reading ease

The average NYT article has a lower Flesch Reading Ease score and greater lexical diversity than the average transcript from CNN, NPR or MSNBC. Over time, NYT articles got longer and slightly easier to read by this measure.

Flesch combines two averages, words per sentence and syllables per word. Moving a paragraph from the beginning of a story to the end leaves both averages unchanged. That distinction matters when readers have little time. [Trexler (2026)](https://doi.org/10.1017/S0007123425101300) found that where policy information appeared affected what readers recalled under time pressure. We have no direct measure of what readers understood or how much schooling they needed.

### Data and Methods

The archive contains 1,845,814 NYT article records from January 1987 through June 19, 2007. Of these, 1,432,094 meet the word-count criteria below.

<p align="center"><img width="60%" src="figs/data_coverage/nyt_monthyear.png"></p>

At a finer resolution, we can compare article counts in the Sunday newspaper and weekday editions. Below is a plot for two full years of NYT data coverage:

<p align="center"><img width="60%" src="figs/data_coverage/nyt_dowmonth_1987.png"></p>

<p align="center"><img width="60%" src="figs/data_coverage/nyt_dowmonth_2006.png"></p>

Before computing readability and lexical richness scores, we drop articles over the 99th percentile in text length and below the 1st percentile in text length or articles with fewer than 100 words, whichever is lower. We use the [Python package py-readability-metrics](https://pypi.org/project/py-readability-metrics/) to estimate where each article lies on the Flesch Reading Ease scale, Flesch-Kincaid Grade Level Scale, The Fog Scale, and the SMOG scale, along with the number of words, and such. We also use the [Python package LexicalRichness](https://pypi.org/project/lexicalrichness/) to estimate lexical richness.


### What we find

1. The average NYT article got longer over time. Its readability and lexical richness also increased.

    * Average length increased from 568 words in 1987 to 675 words in the first part of 2007.
      <details>
        <summary><em>Figure notes</em></summary>
         <em>Each marker is an average of NYT articles for each month-year. The red line is a LOWESS (locally weighted scatterplot smoothing) with a generous smoothing          bandwidth.</em>
      </details>

    <p align="center"><img width="55%" src="figs/nyt_wordcount.png"></p>

    * Word count and the number of unique words per article move together over time. Does this mean the lexical richness of NYT articles has remained steady over time?
      <details>
        <summary><em>Figure notes</em></summary>
        <em>Each marker is an annual average of NYT articles. Both lines are indexed to 1987—the first year of our sample—so that each subsequent marker shows the percentage change since 1987.</em>
      </details>    
    <p align="center"><img width="55%" src="figs/nyt_words_uniquewords.png"></p>

2. Our main measure of readability is the [Flesch Reading-Ease measure](https://en.wikipedia.org/wiki/Flesch%E2%80%93Kincaid_readability_tests). This measure is inversely related to the average number of syllables per word and the average number of words per sentence. A higher score indicates greater ease of reading. 

    * Average Flesch Reading Ease rose from 48.60 in 1987 to 52.06 in 2000 and 52.14 in 2006, the last full year. The average through June 19, 2007 was 51.78.
      <details>
        <summary><em>Figure notes</em></summary>
        <em>Each marker is an average of NYT articles for each month-year. NYT articles with word count in the top and bottom one percentile are dropped. The red line is a LOWESS (locally weighted scatterplot smoothing) with a generous smoothing bandwidth.</em>
      </details>
      
    <p align="center"><img width="55%" src="figs/nyt_readability_flesch_ease.png"></p>
    
    * We get similar findings using the [SMOG](https://en.wikipedia.org/wiki/SMOG) (Simple Measure of Gobbledygook) readability index. This measure depends on the number of sentences and polysyllabic words. The higher the number, the less readable the text. 
      <details>
        <summary><em>Figure notes</em></summary>
        <em>Each marker is an annual average of NYT articles. NYT articles with word count in the top and bottom one percentile are dropped. Both lines are indexed to 1987—the first year of our sample—so that each subsequent marker indicates annual percentage change since the base year of 1987.</em>
      </details>    
      
    <p align="center"><img width="55%" src="figs/nyt_readability_index.png"></p>

3. Our main measure for the lexical richness (also called [lexical diversity](https://en.wikipedia.org/wiki/Lexical_diversity)) of the average NYT article is the MTLD ([Measure of Lexical Diversity (McCarthy 2005, McCarthy and Jarvis 2010)](https://github.com/lsys/lexicalrichness)). 
MTLD measures lexical richness using the mean length of sequential words in a text that can maintain a minimal level of type-token ratio (TTR, also known as text-type ratio). This ratio is simply the number of unique words divided by total words. A higher value indicates greater lexical richness.

    * In NYT, average lexical richness increased by over 40% in 21 years.
      <details>
        <summary>Figure notes</summary>
        <em>Each marker is an average of NYT articles for each month-year. NYT articles with word count in the top and bottom one percentile are dropped. The red line is a LOWESS (locally weighted scatterplot smoothing) with a generous smoothing bandwidth.</em>
      </details>    
      
    <p align="center"><img width="55%" src="figs/nyt_lexicalrichness_mtld.png"></p>

    * An alternative measure is simply the TTR (type-token ratio). The benefit of this measure is that it's intuitive. Both suggest an increase in lexical richness.
      <details>
        <summary><em>Figure notes</em></summary>
        <em>Each marker is an annual average of NYT articles. NYT articles with word count in the top and bottom one percentile are dropped. Both lines are indexed to 1987—the first year of our sample—so that each subsequent marker shows the percentage change since 1987.</em>
      </details>    
      
    <p align="center"><img width="55%" src="figs/nyt_lexicalrichness_index.png"></p>

4. We compare NYT articles with transcripts from CNN (2000&ndash;2022), NPR (2005&ndash;2019) and MSNBC (2003&ndash;2022). The mean Flesch score was 51.06 for the NYT and 68.91 for CNN, a difference of 17.85 points. The outlets cover different years and use different formats. The bars show means and the lines extend one standard deviation above and below each mean.

    Each retained record counts once. We use the archived scores and keep records with more than 100 words and word counts strictly between the 1st and 99th percentiles. We calculate these percentiles separately for the NYT and CNN archives. For NPR we use the combined NPR and CNN archive to set the cutoffs before selecting NPR transcripts. For MSNBC we pool both archives to set the cutoffs, then keep transcripts from 2003 onward. The 25,772 MSNBC records include 122 repeated rows that differ only in their file index. Counting each distinct row once changes mean reading ease from 64.625 to 64.617.

<p align="center">
  <img alt="Mean Flesch Reading Ease by outlet" src="figs/readability_nyt_cnn_npr_msnbc.png" width="48%">
&nbsp; &nbsp; &nbsp; &nbsp;
  <img alt="Mean lexical richness by outlet" src="figs/lexicalrichness_nyt_cnn_npr_msnbc.png" width="48%">
</p>


5. We use the NYT news desk and online section to identify *soft news*, including arts, sports and travel. We call the remaining group *other articles*. It includes 32,879 classifieds and 19,418 obituaries as well as political coverage. The mean Flesch score was 55.87 for soft news and 48.66 for other articles. Looking separately at the National and Foreign desks gives means of 46.38 and 42.18.

<p align="center">
  <img alt="Median reading ease was 48.59 for other articles and 56.07 for soft news." src="figs/nyt_boxplot_read.png" width="65%">
</p>

The two groups overlap substantially in lexical richness. The median MTLD was 98.00 for other articles and 101.79 for soft news.

<p align="center">
  <img alt="The two groups overlap in lexical richness." src="figs/nyt_boxplot_lex.png" width="65%">
</p>

Even the median NYT soft news article (56.07) scores lower on reading ease than the median transcript from CNN (69.09), NPR (66.11) or MSNBC (64.98). The figure below includes all NYT articles in the analysis. In each box plot the line marks the median and the box spans the middle half of scores. Whiskers extend to the most extreme scores within 1.5 interquartile ranges of the box. More extreme observations are hidden.

<p align="center">
  <img alt="Distribution of Flesch Reading Ease for NYT articles and CNN, NPR and MSNBC transcripts." src="figs/boxplot_read_nyt_cnn_npr_msnbc.png" width="65%">
</p>

### Did the mix of NYT articles change?

Between 1987 and 2006, the first and last full years, average reading ease rose 3.53 points and average lexical richness rose 26.9%. Comparing articles from the same desk with exactly the same word count gives smaller increases of 1.79 points and 17.6%.

The 9,253 combinations of desk name and word count present in both years cover 52,893 of 94,274 retained articles in 1987 and 34,920 of 67,859 in 2006. Among those articles alone, before weighting, reading ease rose 2.96 points and lexical richness rose 21.5%.

We averaged scores separately by year for each combination. We gave each combination the same weight in both years, equal to its smaller article count. The weights sum to 28,540 in each year. The 17.6% increase compares the two weighted means of lexical richness, 90.00 in 1987 and 105.81 in 2006.

### Reproducing the comparisons

Run the [outlet](scripts/03_nyt_cnn_npr_msnbc.ipynb) and [NYT](scripts/04_nyt_hard_news.ipynb) notebooks from the scripts directory using pandas 2 or later, NumPy, Matplotlib and seaborn 0.13 or later. The NYT notebook includes the full desk and section lists. Both notebooks use the archived scores. The [text cleaner](scripts/data_utils.py) used for NYT articles removes digits, parenthetical text and some phrases before colons. To assess the effect of these omissions on the scores we would need to rescore the original articles.
