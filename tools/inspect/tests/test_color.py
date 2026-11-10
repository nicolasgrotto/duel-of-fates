import unittest

import numpy as np

import support  # noqa: F401
import color


class ColorTest(unittest.TestCase):
    def test_white_is_full_lightness_without_hue(self):
        white = color.lab([255, 255, 255])
        self.assertAlmostEqual(float(white[0]), 100.0, delta=0.1)
        self.assertAlmostEqual(float(white[1]), 0.0, delta=0.1)
        self.assertAlmostEqual(float(white[2]), 0.0, delta=0.1)

    def test_delta_e_is_zero_for_the_same_colour_and_full_from_black_to_white(self):
        self.assertAlmostEqual(float(color.delta_e([10, 120, 30], [10, 120, 30])), 0.0)
        self.assertAlmostEqual(float(color.delta_e([0, 0, 0], [255, 255, 255])), 100.0, delta=0.1)

    def test_slot_comes_from_the_green_channel(self):
        texels = np.array([[0, round(slot / 7 * 255), 0] for slot in range(8)], np.uint8)
        self.assertEqual(color.slot_of(texels).tolist(), list(range(8)))

    def test_skin_neighbors_count_the_eight_around(self):
        skin = color.SLOTS.index("skin")
        slots = np.full((3, 3), skin)
        slots[1, 1] = color.METAL
        counts = color.skin_neighbors(slots)
        self.assertEqual(int(counts[1, 1]), 8)
        self.assertEqual(int(counts[0, 0]), 2)

    def test_consistency_drops_when_a_texel_shows_two_colours(self):
        rendered = np.array([[0, 0, 0], [9, 9, 9]])
        self.assertEqual(color.consistency(rendered, np.array([[1, 1, 1], [2, 2, 2]])), 1.0)
        self.assertEqual(color.consistency(rendered, np.array([[1, 1, 1], [1, 1, 1]])), 0.5)
        self.assertEqual(color.consistency(np.zeros((0, 3), int), np.zeros((0, 3), int)), 0.0)

    def test_texels_split_the_quad_evenly(self):
        u, v = color.texels((0.0, 0.0), (4.0, 4.0), (2, 2), np.arange(4), np.arange(4))
        self.assertEqual(u.tolist(), [0, 0, 1, 1])
        self.assertEqual(v.tolist(), [0, 0, 1, 1])

    def test_line_counts_find_doubled_and_dropped_lines(self):
        source = np.full((4, 4, 4), 255, np.uint8)
        rendered = np.array([0, 1, 2, 3, 4])
        texture = np.array([0, 0, 1, 3, 3])
        rows = color.line_counts(rendered, texture, rendered, texture, source)["rows"]
        self.assertEqual(rows, {"texture": 4, "rendered": 5, "doubled": 2, "dropped": 1})

    def test_head_box_wraps_neck_and_eye_with_margin_inside_the_texture(self):
        self.assertEqual(color.head_box(np.array([10.0, 20.0]), np.array([14.0, 8.0])), (4, 2, 20, 20))
        self.assertEqual(color.head_box(np.array([2.0, 5.0]), np.array([3.0, 1.0]))[:2], (0, 0))

    def test_painted_eye_is_the_centre_of_the_eye_slot_pixels(self):
        eye = round(color.EYES / 7 * 255)
        texel = np.array([[0, eye, 0], [0, eye, 0], [0, 0, 0]])
        painted = color.painted_eye(texel, np.array([10, 12, 40]), np.array([20, 20, 50]))
        self.assertEqual(painted.tolist(), [11.5, 20.5])
        self.assertIsNone(color.painted_eye(texel[2:], np.array([40]), np.array([50])))

    def test_eye_offset_is_the_distance_to_the_rig_eye(self):
        self.assertEqual(color.eye_offset(np.array([11.5, 20.5]), [14.5, 24.5]), 5.0)
        self.assertIsNone(color.eye_offset(None, [1.0, 1.0]))


if __name__ == "__main__":
    unittest.main()
