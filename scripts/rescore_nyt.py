"""Rescore the NYT articles that the archive stored inconsistently.

Reads nyt.csv, the text of the archive, from standard input and writes the
corrected scores of every article that repair_nyt() changes. `row` is the
article's position in nyt.csv and the first column of the archived scores.

7z x -so nyt.7z nyt.csv | python scripts/rescore_nyt.py nyt_corrected.csv.gz
"""

import argparse
import csv
import gzip
import sys
import threading
from multiprocessing import Pool

import data_utils
from readability import Readability
from readability.exceptions import ReadabilityException

# Bounds the articles waiting in memory while the archive is read.
MAX_WAITING = 4000


def score(article):
    row, text = article
    text = data_utils.clean_transcripts(data_utils.repair_nyt(text))
    result = Readability(text)
    try:
        flesch = result.flesch().score
    except ReadabilityException:
        flesch = None
    try:
        terms = result.statistics()["num_words"]
    except ZeroDivisionError:
        terms = None
    return row, flesch, data_utils.mtld(text), terms


def read_changed(file, every, waiting):
    reader = csv.reader(file)
    body = next(reader).index("Body")
    for row, article in enumerate(reader):
        text = article[body]
        if row % every == 0 and data_utils.repair_nyt(text) != text:
            waiting.acquire()
            yield row, text


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output")
    parser.add_argument("--every", type=int, default=1, help="check one row in N")
    parser.add_argument("--workers", type=int, default=8)
    args = parser.parse_args()

    csv.field_size_limit(10**9)
    sys.stdin.reconfigure(encoding="utf-8", errors="replace", newline="")
    waiting = threading.Semaphore(MAX_WAITING)
    with gzip.open(args.output, "wt", newline="") as file, Pool(args.workers) as pool:
        writer = csv.writer(file)
        writer.writerow(["row", "flesch_reading_ease", "mtld", "terms"])
        changed = read_changed(sys.stdin, args.every, waiting)
        for scores in pool.imap(score, changed, chunksize=20):
            waiting.release()
            writer.writerow(scores)


if __name__ == "__main__":
    main()
