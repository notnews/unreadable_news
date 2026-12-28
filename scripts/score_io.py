"""Read the published score archives and newly computed scores."""

import hashlib
from pathlib import Path

import pandas as pd

ARCHIVE = Path(__file__).with_name("archived_scores.sha256")
LEGACY = {"fog": "smog_index", "smog": "gunning_fog"}
CURRENT = set(LEGACY.values())


def read_scores(path):
    """Use explicit score names and only relabel verified legacy archives."""
    path = Path(path)
    columns = pd.read_csv(path, nrows=0).columns
    scores = set(columns) & (set(LEGACY) | CURRENT)
    if scores == CURRENT:
        return pd.read_csv(path)
    if scores != set(LEGACY):
        raise ValueError(f"Missing or ambiguous readability columns in {path}")

    # The short column names were reversed in these files. The same names
    # elsewhere are insufficient evidence that a reversal is appropriate.
    checksums = {line.split()[0] for line in ARCHIVE.read_text().splitlines()}
    digest = hashlib.sha256()
    with path.open("rb") as source:
        for block in iter(lambda: source.read(1024 * 1024), b""):
            digest.update(block)
    if digest.hexdigest() not in checksums:
        raise ValueError(f"Unverified fog/smog columns in {path}")

    # The NPR/CNN archive contains carriage returns within records.
    return pd.read_csv(path, lineterminator="\n", low_memory=False).rename(
        columns=LEGACY
    )
