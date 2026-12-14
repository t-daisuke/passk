import unittest

from slug import slugify


class HiddenSlugTest(unittest.TestCase):
    def test_joins_words_with_a_hyphen(self):
        self.assertEqual(slugify("Hello World"), "hello-world")

    def test_collapses_runs_of_spaces(self):
        self.assertEqual(slugify("Hello   World"), "hello-world")

    def test_trims_the_ends(self):
        self.assertEqual(slugify("  Hello World  "), "hello-world")

    def test_drops_punctuation(self):
        self.assertEqual(slugify("Hello, World!"), "hello-world")


if __name__ == "__main__":
    unittest.main()
