"""Check that fog() and smog() return the formulas they are named for."""

import unittest

import numpy as np
from data_utils import drop_repeated_lead, fog, repair_nyt, smog, terms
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

    def test_repeated_lead_is_kept_once(self):
        stored = "LEAD: He went barefoot. He went barefoot. Troops came."
        self.assertEqual(drop_repeated_lead(stored), "He went barefoot. Troops came.")

    def test_repeat_inside_the_lead_does_not_cut_it_short(self):
        lead = "Pago Pago Harbor. Pago Pago Harbor is far."
        self.assertEqual(
            drop_repeated_lead(f"LEAD: {lead} {lead} End."), f"{lead} End."
        )

    def test_text_without_an_exact_repeat_is_unchanged(self):
        for text in ("LEAD: One thing. Another thing.", "Same words. Same words."):
            self.assertEqual(drop_repeated_lead(text), text)

    def test_quotation_mark_style_does_not_change_the_word_count(self):
        quoted = 'He said "we are done" and left. ' * 20
        self.assertEqual(terms(repair_nyt(quoted)), terms(quoted.replace('"', "''")))
        self.assertLess(terms(repair_nyt(quoted)), terms(quoted))


if __name__ == "__main__":
    unittest.main()
