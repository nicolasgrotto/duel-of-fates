import json
import os
import tempfile
import unittest

import support  # noqa: F401
import anchor_edit


class AnchorEditTest(unittest.TestCase):
    def test_parse_reads_points_and_visibility(self):
        values = anchor_edit.parse({"neck": "12.5,14", "eye_visible": "0", "ignored": "1"})
        self.assertEqual(values, {"neck": [12.5, 14.0], "eye_visible": False})

    def test_an_edit_merges_into_the_frame_and_keeps_other_entries(self):
        with tempfile.TemporaryDirectory() as folder:
            path = os.path.join(folder, "anchor_corrections.json")
            anchor_edit.apply_edit(path, "elder", "guard", {"neck": [1.0, 2.0]})
            anchor_edit.apply_edit(path, "elder", "guard", {"eye_visible": True})
            anchor_edit.apply_edit(path, "heron", "dodge_1", {"eye": [3.0, 4.0]})
            with open(path, encoding="utf-8") as handle:
                data = json.load(handle)
        self.assertEqual(data["elder"]["guard"], {"neck": [1.0, 2.0], "eye_visible": True})
        self.assertEqual(data["heron"]["dodge_1"], {"eye": [3.0, 4.0]})


if __name__ == "__main__":
    unittest.main()
