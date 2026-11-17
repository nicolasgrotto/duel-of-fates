import json
import os
import tempfile
import unittest

import support  # noqa: F401
import standard


class StandardTest(unittest.TestCase):
    def test_the_guardian_frames_pass_every_frame_item(self):
        items = standard.frame_items("guardian")
        self.assertEqual([item["item"] for item in items if item["passed"] is False], [])
        self.assertEqual({item["item"] for item in items}, {"Altura", "Cabeça", "Olho", "Consistência do olho", "Pele e cabelo", "Rosto limpo"})

    def test_capture_items_without_runs_stay_open(self):
        with tempfile.TemporaryDirectory() as folder:
            items = standard.capture_items("guardian", folder)
        self.assertTrue(all(item["passed"] is None for item in items))

    def test_leftover_summary_drives_scale_and_layers(self):
        with tempfile.TemporaryDirectory() as folder:
            os.makedirs(os.path.join(folder, "run", "compare"))
            with open(os.path.join(folder, "run", "compare", "leftovers_neutral.json"), "w", encoding="utf-8") as handle:
                json.dump({"summary": {"guardian": {"frame_over_texture": 1.0, "poses_with_leftovers": 2}}}, handle)
            items = {item["item"]: item for item in standard.capture_items("guardian", folder, leftovers_run="run")}
        self.assertTrue(items["Escala"]["passed"])
        self.assertFalse(items["Camadas"]["passed"])


if __name__ == "__main__":
    unittest.main()
