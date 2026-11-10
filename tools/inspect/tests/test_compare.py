import unittest

import numpy as np

import support  # noqa: F401
import compare
import masks


class MasksTest(unittest.TestCase):
    def test_coverage_is_the_alpha(self):
        image = np.zeros((2, 2, 4), np.uint8)
        image[0, 1, 3] = 1
        self.assertEqual(masks.coverage(image).tolist(), [[False, True], [False, False]])

    def test_height_spans_the_covered_rows(self):
        mask = np.zeros((8, 3), bool)
        mask[2, 1] = True
        mask[5, 0] = True
        self.assertEqual(masks.height(mask), 4)
        self.assertEqual(masks.height(np.zeros((4, 4), bool)), 0)


class CompareTest(unittest.TestCase):
    def test_images_pair_by_light_character_and_pose(self):
        manifest = {"images": [
            {"light": "neutral", "id": "forge", "pose": "guard", "file": "neutral/forge/guard.png"},
            {"light": "neutral", "id": "forge", "pose": "walk_1"},
        ]}
        self.assertEqual(compare.images_by_key(manifest), {("neutral", "forge", "guard"): "neutral/forge/guard.png"})

    def test_diff_marks_only_the_changed_pixels(self):
        before = np.full((2, 2, 4), 200, np.uint8)
        after = before.copy()
        after[1, 0, 1] = 10
        changed, image = compare.diff_image(before, after)
        output = np.asarray(image)
        self.assertEqual(int(changed.sum()), 1)
        self.assertEqual(tuple(int(value) for value in output[1, 0]), compare.DIFF_TINT)
        self.assertEqual(tuple(int(value) for value in output[0, 0]), (70, 70, 70))


if __name__ == "__main__":
    unittest.main()
