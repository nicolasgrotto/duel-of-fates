import unittest

import support  # noqa: F401
import arms


def tick(state, elbow, shoulder, hand, hilt=((0.0, 0.0), (0.0, 10.0))):
    points = {
        "shoulder_front": shoulder, "elbow_front": elbow, "hand_front": hand,
        "shoulder_back": shoulder, "elbow_back": elbow, "hand_back": hand,
        "hilt_from": hilt[0], "hilt_to": hilt[1],
    }
    return {"state": state, "points": points, "elbow": {"front": 1, "back": 1}, "torso_delta": 0.0, "arms": {}}


class ArmsTest(unittest.TestCase):
    def test_stats_interpolate_quantiles(self):
        result = arms.stats([0.0, 10.0, 20.0, 30.0, 40.0])
        self.assertEqual(result["p50"], 20.0)
        self.assertEqual(result["p95"], 38.0)
        self.assertEqual(result["max"], 40.0)
        self.assertIsNone(arms.stats([]))

    def test_elbow_flips_ignore_straight_ticks(self):
        self.assertEqual(arms._flips([1, 0, 1, -1, 0, -1, 1]), 2)

    def test_hand_distance_is_to_the_closest_point_of_the_hilt(self):
        self.assertEqual(arms._segment_distance((3.0, 5.0), (0.0, 0.0), (0.0, 10.0)), 3.0)
        self.assertEqual(arms._segment_distance((0.0, 14.0), (0.0, 0.0), (0.0, 10.0)), 4.0)

    def test_angle_jumps_wrap_and_stay_inside_one_scenario(self):
        first = tick("IDLE", (10.0, 0.0), (0.0, 0.0), (20.0, 0.0))
        second = tick("IDLE", (0.0, 10.0), (0.0, 0.0), (0.0, 20.0))
        result = arms.summarize([("a", [first, second]), ("b", [first])])
        self.assertEqual(result["angle_jump"]["front"]["upper_arm"]["n"], 1)
        self.assertEqual(result["angle_jump"]["front"]["upper_arm"]["max"], 90.0)
        self.assertEqual(result["hand_hilt"]["front"]["guarda"]["max"], 20.0)


if __name__ == "__main__":
    unittest.main()
