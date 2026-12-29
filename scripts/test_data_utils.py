"""Check that fog() and smog() return the formulas they are named for."""

import unittest

import numpy as np
from data_utils import fog, smog, terms
from readability import Readability

SENTENCE = "The cat sat on the mat and the dog ran around the house. "


class ReadabilityTests(unittest.TestCase):
    def test_helpers_use_the_named_formulas(self):
        text = SENTENCE * 32
        expected = Readability(text)
        self.assertNotEqual(expected.gunning_fog().score, expected.smog().score)
        self.assertAlmostEqual(fog(text), expected.gunning_fog().score)
        self.assertAlmostEqual(smog(text), expected.smog().score)

    def test_short_passage_has_fog_but_no_smog(self):
        text = SENTENCE * 12
        self.assertAlmostEqual(fog(text), 5.2)
        self.assertTrue(np.isnan(smog(text)))

    def test_text_without_words_has_no_word_count(self):
        self.assertTrue(np.isnan(terms("")))


if __name__ == "__main__":
    unittest.main()
