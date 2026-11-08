import os
import shutil
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

import variant


def write(root, relative, text):
    path = os.path.join(root, *relative.split("/"))
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8", newline="\n") as handle:
        handle.write(text)
    return path


class BaseArtTest(unittest.TestCase):
    def setUp(self):
        self.root = tempfile.mkdtemp()

    def tearDown(self):
        shutil.rmtree(self.root)

    def test_borrowed_art_comes_from_character_data(self):
        original = write(self.root, "assets/characters/guardian/art.tres", "[resource]\n")
        write(self.root, "data/characters/holster/holster.tres", '[ext_resource type="Resource" path="res://assets/characters/guardian/art.tres" id="10_art"]\n')
        self.assertEqual(variant.base_art_path(self.root, "holster"), original)

    def test_drawn_variant_resolves_to_its_original_art(self):
        original = write(self.root, "assets/characters/guardian/art.tres", "[resource]\n")
        write(self.root, "assets/characters/guardian_drawn/art.tres", '[ext_resource type="Resource" path="res://assets/characters/guardian/art.tres" id="base_art"]\n')
        write(self.root, "data/characters/guardian/guardian.tres", '[ext_resource type="Resource" path="res://assets/characters/guardian_drawn/art.tres" id="10_art"]\n')
        self.assertEqual(variant.base_art_path(self.root, "guardian"), original)

    def test_missing_data_keeps_the_folder_named_after_the_id(self):
        expected = os.path.join(self.root, "assets", "characters", "nobody", "art.tres")
        self.assertEqual(variant.base_art_path(self.root, "nobody"), expected)


if __name__ == "__main__":
    unittest.main()
