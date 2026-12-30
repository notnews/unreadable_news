"""Print the openings of typical political articles from three years.

Reads nyt.csv, the text of the archive, from standard input. In each year, a
typical article is from the National or Foreign desk, has 500 to 1,000 words and
scores within half a Flesch point of the year's mean. Its opening is the first
whole sentences that reach 60 words, up to 110. Openings are ranked by how close
their words per sentence and syllables per word come to the average typical
article. Roundups of short items are left out.

7z x -so nyt.7z nyt.csv |
    python scripts/pick_typical_openings.py data/build/political_scores.csv
"""

import csv
import statistics
import sys

import data_utils
import nltk
from readability import Readability

YEARS = ("1987", "2000", "2006")
N_SHOWN = 3


def read_typical(path):
    """Return the year of each typical article, by row."""
    with open(path, newline="") as file:
        scores = [row for row in csv.DictReader(file) if row["year"] in YEARS]
    means = {
        year: statistics.mean(
            float(row["flesch"]) for row in scores if row["year"] == year
        )
        for year in YEARS
    }
    return {
        int(row["row"]): row["year"]
        for row in scores
        if abs(float(row["flesch"]) - means[row["year"]]) < 0.5
        and 500 <= float(row["terms"]) <= 1000
    }


def measure(text):
    """Return words per sentence and syllables per word."""
    text = data_utils.clean_transcripts(text)
    words = Readability(text).statistics()
    return words["avg_words_per_sentence"], words["avg_syllables_per_word"]


def cut_opening(text):
    opening = ""
    for sentence in nltk.sent_tokenize(text):
        opening = f"{opening} {sentence}".strip()
        if len(opening.split()) >= 60:
            break
    return opening if 60 <= len(opening.split()) <= 110 else None


def main(scores_path):
    csv.field_size_limit(10**9)
    sys.stdin.reconfigure(encoding="utf-8", errors="replace", newline="")
    typical = read_typical(scores_path)
    articles = {year: [] for year in YEARS}
    reader = csv.reader(sys.stdin)
    header = next(reader)
    for row, values in enumerate(reader):
        if row in typical:
            article = dict(zip(header, values))
            if "Briefing" not in article["Headline"]:
                articles[typical[row]].append(article)

    for year, in_year in articles.items():
        texts = [data_utils.repair_nyt(article["Body"]) for article in in_year]
        measures = list(zip(*(measure(text) for text in texts)))
        centers = [statistics.mean(values) for values in measures]
        spreads = [statistics.stdev(values) for values in measures]
        ranked = []
        for article, text in zip(in_year, texts):
            opening = cut_opening(text)
            if opening:
                distance = sum(
                    ((value - center) / spread) ** 2
                    for value, center, spread in zip(measure(opening), centers, spreads)
                )
                ranked.append((distance, article, opening))
        ranked.sort(key=lambda item: item[0])
        print(f"\n{year}: {centers[0]:.1f} words per sentence, {len(in_year)} articles")
        for _, article, opening in ranked[:N_SHOWN]:
            date = article["Publication Date"][:8]
            print(
                f"\n[{date}, {article['News Desk']}] {article['Headline']}\n{opening}"
            )


if __name__ == "__main__":
    main(sys.argv[1])
