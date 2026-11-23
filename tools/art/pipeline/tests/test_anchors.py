import json
import os
import tempfile
import sys
import unittest

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

import anchors
import frames


def silhouette():
    material = np.zeros((40, 20, 4), np.uint8)
    material[2:10, 6:15, 3] = 255
    material[10:12, 9:12, 3] = 255
    material[12:30, 4:16, 3] = 255
    material[30:40, 6:14, 3] = 255
    return material


class AnchorTest(unittest.TestCase):
    def test_neck_sits_on_the_narrowest_row_between_head_and_torso(self):
        found = anchors.neck(anchors.opaque(silhouette()), (10.0, 32.0))
        self.assertEqual(found, (10.5, 10.5))

    def test_shoulders_sit_below_the_neck_on_the_torso(self):
        mask = anchors.opaque(silhouette())
        front, back = anchors.shoulders(mask, anchors.neck(mask, (10.0, 32.0)))
        self.assertGreater(front[1], 10.5)
        self.assertEqual(front[1], back[1])
        self.assertGreater(front[0], back[0])
        self.assertTrue(4 <= back[0] and front[0] <= 16)

    def test_without_an_eye_in_the_source_the_eye_is_estimated_inside_the_head(self):
        found = anchors.detect(silhouette(), (10.0, 32.0))
        self.assertFalse(found["eye_visible"])
        self.assertLess(found["eye"][1], found["neck"][1])
        self.assertEqual(anchors.problems(silhouette(), found), [])

    def test_a_source_eye_is_kept_and_marked_visible(self):
        found = anchors.detect(silhouette(), (10.0, 32.0), (12.0, 5.0))
        self.assertTrue(found["eye_visible"])
        self.assertEqual(found["eye"], (12.0, 5.0))

    def test_validation_reports_points_off_the_body(self):
        found = anchors.detect(silhouette(), (10.0, 32.0), (0.5, 38.0))
        self.assertIn("eye_outside", anchors.problems(silhouette(), found))
        self.assertIn("eye_below_neck", anchors.problems(silhouette(), found))

    def test_source_points_map_through_the_grid_the_placement_and_the_crop(self):
        mapped = anchors.source_to_frame((25.0, 45.0), (10.0, 5.0, 5.0), (1, -1), (2.0, 3.0))
        self.assertEqual(mapped, (1.0, 0.0))

    def test_small_eye_components_survive_and_large_tone_patches_do_not(self):
        mask = np.zeros((30, 30), bool)
        mask[2:4, 2:4] = True
        mask[10:30, 10:30] = True
        sizes = sorted(len(pixels) for pixels in anchors.components(mask))
        self.assertEqual(sizes, [4, 400])

    def test_anchor_lines_follow_the_foot_drop_and_replace_old_ones(self):
        text = "\n".join(['id = &"guard"', "foot_drop = 1.0", "neck = Vector2(0.00, 0.00)", "", 'id = &"walk_1"', "foot_drop = 2.0", ""])
        found = anchors.detect(silhouette(), (10.0, 32.0))
        updated = frames.with_anchor_lines(text, {"guard": found}).split("\n")
        self.assertEqual(updated[2], f"neck = Vector2({found['neck'][0]:.2f}, {found['neck'][1]:.2f})")
        self.assertEqual(sum(1 for line in updated if line.startswith("neck = ")), 1)
        self.assertEqual(updated[6], "eye_visible = false")
        self.assertEqual(updated[-2:], ["foot_drop = 2.0", ""])

    def test_a_manual_correction_wins_over_the_detection(self):
        found = anchors.detect(silhouette(), (10.0, 32.0))
        fixed = anchors.corrected(found, {"neck": [9.0, 11.0], "eye_visible": True})
        self.assertEqual(fixed["neck"], (9.0, 11.0))
        self.assertTrue(fixed["eye_visible"])
        self.assertEqual(fixed["shoulder_front"], found["shoulder_front"])

    def test_corrections_are_read_per_character_from_the_versioned_file(self):
        with tempfile.TemporaryDirectory() as folder:
            path = os.path.join(folder, "anchor_corrections.json")
            with open(path, "w", encoding="utf-8") as handle:
                json.dump({"elder": {"guard": {"neck": [1, 2]}}}, handle)
            self.assertEqual(frames.anchor_corrections("elder", path), {"guard": {"neck": [1, 2]}})
            self.assertEqual(frames.anchor_corrections("guardian", path), {})
        with open(frames.ANCHOR_CORRECTIONS, encoding="utf-8") as handle:
            self.assertIn("mirror", json.load(handle))

    def test_rebuilding_keeps_the_corrections_in_the_frame_set(self):
        found = anchors.corrected(anchors.detect(silhouette(), (10.0, 32.0)), {"neck": [9.0, 11.0]})
        lines = anchors.line(found)
        self.assertIn("neck = Vector2(9.00, 11.00)", lines)


if __name__ == "__main__":
    unittest.main()
