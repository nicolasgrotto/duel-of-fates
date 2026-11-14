import glob
import os
import re
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

import variant

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", "..", ".."))
DIMS = re.compile(r"^dims = (\{[^}]*\})", re.MULTILINE)


def dims_of(path):
    with open(path, encoding="utf-8") as handle:
        return DIMS.search(handle.read()).group(1)


class LimbLengthTest(unittest.TestCase):
    def test_drawn_sets_keep_the_limb_lengths_of_the_art_the_pipeline_reads(self):
        drawn = sorted(glob.glob(os.path.join(ROOT, "assets", "characters", "*_drawn", "art.tres")))
        self.assertGreaterEqual(len(drawn), 18)
        for path in drawn:
            identifier = os.path.basename(os.path.dirname(path))[: -len("_drawn")]
            base = variant.base_art_path(ROOT, identifier)
            self.assertEqual(dims_of(path), dims_of(base), identifier)


if __name__ == "__main__":
    unittest.main()
