"""Run from the repository root with python scripts/test_readability.py."""

import json
import tempfile
import unittest
from pathlib import Path

import numpy as np
from data_utils import fog, smog
from readability import Readability
from score_io import ARCHIVE, read_scores

ROOT = Path(__file__).resolve().parents[1]
SENTENCE = "The cat sat on the mat and the dog ran around the house. "


class ReadabilityTests(unittest.TestCase):
    def test_helpers_use_the_named_formulas(self):
        text = SENTENCE * 32
        expected = Readability(text)
        self.assertNotEqual(
            expected.gunning_fog().score, expected.smog().score
        )
        self.assertAlmostEqual(fog(text), expected.gunning_fog().score)
        self.assertAlmostEqual(smog(text), expected.smog().score)

    def test_short_passage_has_fog_but_no_smog(self):
        text = SENTENCE * 12
        self.assertAlmostEqual(fog(text), 5.2)
        self.assertTrue(np.isnan(smog(text)))

    def test_explicit_and_unverified_schemas(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "example.csv"
            path.write_text("gunning_fog,smog_index\n10,13\n")
            self.assertEqual(read_scores(path).iloc[0].tolist(), [10, 13])
            for header in ("fog,smog", "fog,mtld", "gunning_fog,smog"):
                path.write_text(header + "\n10,13\n")
                with self.assertRaises(ValueError):
                    read_scores(path)

    def test_notebook_columns(self):
        writers = 0
        for path in (ROOT / "scripts").glob("01*.ipynb"):
            for cell in json.loads(path.read_text())["cells"]:
                src = "".join(cell["source"])
                if ".apply(fog)" in src:
                    self.assertIn("gunning_fog=lambda", src)
                    self.assertIn("smog_index=lambda", src)
                    writers += 1
        self.assertGreater(writers, 0)
        for path in (ROOT / "scripts").glob("02*.ipynb"):
            cells = json.loads(path.read_text())["cells"]
            src = "\n".join("".join(cell["source"]) for cell in cells)
            if "_readability_index" in src:
                self.assertIn("read_scores(", src)
                self.assertIn("x='gunning_fog'", src)
                self.assertIn("label2='Gunning Fog'", src)

    def test_archive_formulas(self):
        for line in ARCHIVE.read_text().splitlines():
            _, name = line.split()
            with self.subTest(archive=name):
                scores = read_scores(ROOT / name)
                self.assertNotIn("fog", scores)
                self.assertNotIn("smog", scores)
                self.assert_formula_identities(scores)
                if name.endswith("nyt_1987_2007_textstat.csv.gz"):
                    self.assert_nyt_sample(scores)

    def assert_nyt_sample(self, scores):
        low, high = scores.terms.quantile([0.01, 0.99])
        articles = scores.loc[
            (scores.terms > max(100, low)) & (scores.terms < high)
        ]
        self.assertEqual(len(articles), 1432094)
        self.assertEqual(articles.gunning_fog.count(), 1432094)
        self.assertEqual(articles.smog_index.count(), 683611)
        means = articles.gunning_fog.groupby(articles.date.str[:4]).mean()
        self.assertAlmostEqual(means["1987"], 15.25, places=2)
        self.assertAlmostEqual(means["2007"], 14.36, places=2)

    def assert_formula_identities(self, scores):
        # Default SMOG samples 30 sentences. Inverting its formula must
        # recover a whole number of polysyllabic words.
        sample = scores.smog_index.dropna()
        self.assertGreater(len(sample), 0)
        poly = ((sample - 3.1291) / 1.043) ** 2
        np.testing.assert_allclose(poly, poly.round(), atol=1e-6, rtol=0)

        # Flesch and Fog share a sentence-length term. Eliminate it to get
        # 846 * syllables - 1015 * complex words, also an integer.
        words = scores.terms
        fog = scores.gunning_fog
        ease = scores.flesch_reading_ease
        self.assertTrue(fog.notna().equals(words >= 100))
        self.assertTrue(fog.notna().equals(ease.notna()))
        counts = (10 * words * (206.835 - ease - 1.015 * fog / 0.4)).dropna()
        self.assertGreater(len(counts), 0)
        np.testing.assert_allclose(counts, counts.round(), atol=1e-6, rtol=0)


if __name__ == "__main__":
    unittest.main()
