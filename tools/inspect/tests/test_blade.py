import unittest

import numpy as np

import support  # noqa: F401
import blade


class BladeTest(unittest.TestCase):
    def test_axis_frame_measures_along_and_across_the_segment(self):
        along, across, length = blade.axis_frame(np.array([[5.0, 0.0], [5.0, 2.0]]), (0.0, 0.0), (10.0, 0.0))
        self.assertEqual(length, 10.0)
        self.assertEqual(along.tolist(), [0.5, 0.5])
        self.assertEqual(across.tolist(), [0.0, 2.0])

    def test_layer_widths_are_area_over_length_inside_the_band(self):
        along = np.array([0.25, 0.25, 0.25, 0.5, 0.5, 0.5, 0.75, 0.75, 0.75, 0.1])
        across = np.array([-1.0, 0.0, 1.0] * 3 + [0.0])
        core = across == 0.0
        lit = np.ones(along.size, bool)
        colors = np.where(core[:, None], [255, 255, 255], [255, 0, 0])
        widths = blade.layers(colors, along, across, 10.0, core, lit)
        self.assertEqual(widths["length"], 6.0)
        self.assertEqual(widths["core"], 0.5)
        self.assertEqual(widths["color"], 1.0)
        self.assertEqual(widths["lit"], 1.5)
        self.assertEqual(len(widths["profile"]), int(2 * blade.REACH / blade.BIN))


if __name__ == "__main__":
    unittest.main()
