import re
import sys

import numpy as np
from lexicalrichness import LexicalRichness
from readability import Readability
from readability.exceptions import ReadabilityException


def clean_transcripts(text):
    """Apply minimal normalization to transcript texts.

    * Remove parentheses and their contents, such as (END VIDEO CLIP).
    * Remove transcript breaks, such as a speaker's name followed by a colon.
    * Remove digits.
    * Remove backslashes.
    * Replace dashes and hyphens with spaces.
    * Remove spans between asterisks that contain no spaces.
    * Remove extra white spaces.
    * Convert the text to lowercase.
    """

    # Remove parentheses
    re_parenthesis = re.compile(r"\([^)]*\)")
    text = re_parenthesis.sub("", text).strip()

    # Remove transcript breaks
    re_transcriptbreaks = re.compile(r"[^\.]+:")
    text = re_transcriptbreaks.sub("", text).strip()

    # Remove digits
    re_digits = re.compile(r"[0-9]+")
    text = re_digits.sub("", text).strip()

    # Removes '/'
    text = text.replace("\\", "")

    # Replace dashes/hyphens
    if sys.version_info[0] == 3:
        text = text.replace("–", " ")
        text = text.replace("—", " ")
        text = text.replace("-", " ")
    else:
        text = text.replace("-", " ")

    # Removes Astericks
    re_astericks = re.compile(r"\*\S*\*+")
    text = re_astericks.sub(" ", text).strip()

    # Remove extra whitespaces
    re_extra_whitespaces = re.compile(r"\s+")
    text = re_extra_whitespaces.sub(" ", text).strip()

    return text.lower()


def drop_repeated_lead(text):
    """Remove the first copy of an opening that the NYT archive stores twice.

    Through October 21, 1990 most articles read "LEAD: <opening> <opening> <rest>".
    Only an exact repeat that directly follows the first copy is removed.
    """

    if not text.startswith("LEAD:"):
        return text
    body = text.removeprefix("LEAD:").strip()
    opening = body[:12]
    # Take the longest repeat, so that "Bora Bora is far." is not cut short.
    start = body.rfind(opening)
    while start > 0:
        if body.startswith(body[:start].strip(), start):
            return body[start:]
        start = body.rfind(opening, 0, start + len(opening) - 1)
    return text


def repair_nyt(text):
    """Undo two changes in how the NYT archive stored articles.

    Besides the repeated opening, quotation marks are " from October 22, 1990
    through July 31, 1996 and '' before and after. The scorer counts a " as a word
    but not a ''.
    """

    return drop_repeated_lead(text).replace('"', "''")


def flesch(text):
    r = Readability(text)
    try:
        return r.flesch().score
    except ReadabilityException:
        return np.nan


def fog(text):
    r = Readability(text)
    try:
        return r.gunning_fog().score
    except ReadabilityException:
        return np.nan


def smog(text):
    r = Readability(text)
    try:
        return r.smog().score
    except ReadabilityException:
        return np.nan


def terms(text):
    r = Readability(text)
    try:
        return r.statistics()["num_words"]
    except ZeroDivisionError:
        # statistics() divides by the number of words.
        return np.nan


def uniqueterms(text):
    lex = LexicalRichness(text)
    return lex.terms


def ttr(text):
    lex = LexicalRichness(text)
    if lex.words > 1:
        return lex.ttr
    else:
        return None


def mtld(text):
    lex = LexicalRichness(text)
    if lex.words > 1:
        return lex.mtld(threshold=0.72)
    else:
        return None


def hdd(text):
    lex = LexicalRichness(text)
    if lex.words > 42:
        return lex.hdd(draws=42)
    else:
        return None
