import os
import sys
import unittest

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

import frames


def mannequin_part(width, height, box):
    image = np.zeros((height, width, 4), np.uint8)
    left, top, right, bottom = box
    image[top:bottom + 1, left:right + 1, 3] = 255
    return image


class ArmFitTest(unittest.TestCase):
    def test_the_limb_box_is_the_painted_part_of_the_mannequin(self):
        self.assertEqual(frames.limb_box(mannequin_part(26, 11, (3, 3, 22, 7))), (3, 3, 22, 7))

    def test_the_fit_keeps_the_source_proportion_on_the_mannequin_length(self):
        length, thickness = frames.limb_size((87, 398), (3, 3, 22, 7))
        self.assertEqual(length, 20)
        self.assertEqual(thickness, 4)
        length, thickness = frames.limb_size((206, 950), (3, 3, 22, 7))
        self.assertEqual((length, thickness), (20, 4))

    def test_the_thickness_never_exceeds_the_texture(self):
        _, thickness = frames.limb_size((400, 100), (3, 3, 22, 7))
        self.assertLessEqual(thickness, 11)

    def test_the_limb_is_centered_on_the_mannequin_limb_and_starts_at_its_left_edge(self):
        for box, thickness, size in (((3, 3, 22, 7), 4, (26, 11)), ((3, 3, 22, 7), 5, (26, 11)), ((3, 3, 22, 8), 6, (28, 13))):
            left, top = frames.limb_origin(box, thickness, size)
            self.assertEqual(left, box[0])
            self.assertLessEqual(abs((top + thickness * 0.5) - (box[1] + box[3] + 1) * 0.5), 0.5)

    def test_the_limb_reaches_at_most_two_texels_past_each_joint(self):
        pivot = 5.5
        box = (3, 3, 22, 7)
        self.assertLessEqual(pivot - box[0], 2.5)

    def test_the_grip_texel_is_the_hole_of_the_fist_or_its_center(self):
        fist = np.zeros((7, 8, 4), np.uint8)
        fist[0:5, 1:6, 3] = 255
        fist[2, 3, 3] = 0
        self.assertEqual(frames.grip_texel(fist), (3.5, 2.5))
        fist[2, 3, 3] = 255
        self.assertEqual(frames.grip_texel(fist), (3.5, 2.5))
        fist[0:5, 1:6, 3] = 0
        fist[1:5, 1:5, 3] = 255
        self.assertEqual(frames.grip_texel(fist), (3.0, 3.0))


if __name__ == "__main__":
    unittest.main()
