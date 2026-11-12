import os
import tempfile
import unittest

import numpy as np
from PIL import Image

import support  # noqa: F401
import ghost
import leftovers
import live
import sheets


def _tick(frame, frame_category="guard", distance=0.1, outside=(), pieces=()):
    entry = {"state_category": "guard", "elbow": {"front": 0, "back": 0}, "outside": list(outside)}
    if frame != live.RIG:
        entry.update({"frame_category": frame_category, "key_distance": distance, "torso_delta": 1.0, "pieces": list(pieces)})
    return {"frame": frame, "live": entry}


class LiveTest(unittest.TestCase):
    def test_changes_count_each_switch(self):
        self.assertEqual(live.changes(["a", "a", "b", "b", "a"]), 2)

    def test_summary_measures_swaps_shares_and_mismatches(self):
        data = [
            _tick("guard", distance=0.1),
            _tick("guard", distance=0.2, pieces=("head:beard", "cloth:cape")),
            _tick(live.RIG),
            _tick(live.RIG, outside=("head:beard",)),
            _tick("guard", distance=0.3),
            _tick("attack_1", frame_category="attack", distance=0.4),
        ]
        summary = live.summarize(data)
        self.assertEqual(summary["ticks"], 6)
        self.assertEqual(summary["drawn_share"], 0.667)
        self.assertEqual(summary["swaps_per_second"], 20.0)
        self.assertEqual(summary["frame_changes_per_second"], 10.0)
        self.assertEqual(summary["category_mismatch"], 1)
        self.assertEqual(summary["key_distance"], {"median": 0.25, "max": 0.4})
        self.assertEqual(summary["outside_ticks"], 1)
        self.assertEqual(summary["pieces_with_frame"], 0.5)


class LeftoversTest(unittest.TestCase):
    def test_summary_counts_poses_and_pieces_and_takes_medians(self):
        poses = {
            "guard": {"pieces": {"head:beard": 10, "cloth:cape": 0}, "leftover_pixels": 5, "frame_over_texture": 1.04, "frame_over_rig": 1.05, "rig_scale": 1.04},
            "walk_1": {"pieces": {"head:beard": 3}, "leftover_pixels": 0, "frame_over_texture": 1.0, "frame_over_rig": None, "rig_scale": 1.04},
        }
        summary = leftovers.summarize(poses)
        self.assertEqual(summary["framed_poses"], 2)
        self.assertEqual(summary["poses_with_leftovers"], 1)
        self.assertEqual(summary["pieces"], {"head:beard": 2})
        self.assertEqual(summary["frame_over_texture"], 1.02)
        self.assertEqual(summary["frame_over_rig_guard"], 1.05)
        self.assertIsNone(leftovers.summarize({}))


class GhostTest(unittest.TestCase):
    def test_flat_row_joins_lists_and_answers(self):
        answers = {answer: answer == "two_instances" for answer in ghost.ANSWERS}
        row = {"tick": 3, "with_frame": ["head:beard", "cloth:cape"], "extras": [{"node": "head:beard", "class": "rig_piece"}], "answers": answers, "renders": {"frame": "f.png", "rig": "r.png"}}
        record = ghost.flat("parry", row)
        self.assertEqual(record["scenario"], "parry")
        self.assertEqual(record["with_frame"], "head:beard cloth:cape")
        self.assertEqual(record["extras"], "head:beard=rig_piece")
        self.assertEqual(record["two_instances"], 1)
        self.assertEqual(record["neutral_body"], 0)
        self.assertEqual(record["renders"], "f.png r.png")

    def test_pixels_split_rig_over_and_outside_the_frame(self):
        frame = np.zeros((4, 4, 4), np.uint8)
        frame[:2, :, 3] = 255
        rig = np.zeros((4, 4, 4), np.uint8)
        rig[1:3, :2, 3] = 255
        effects = np.zeros((4, 4, 4), np.uint8)
        with tempfile.TemporaryDirectory() as folder:
            for name, image in (("frame", frame), ("rig", rig), ("effects", effects)):
                Image.fromarray(image, "RGBA").save(os.path.join(folder, name + ".png"))
            counts = ghost.pixels(folder, {name: name + ".png" for name in ("frame", "rig", "effects")})
        self.assertEqual(counts, {"frame": 8, "rig": 4, "rig_outside_frame": 2, "rig_over_frame": 2, "effects": 0})



class BodyTypeSheetTest(unittest.TestCase):
    def test_body_type_comes_from_the_anatomy_profile(self):
        self.assertEqual(sheets.body_type("heron"), "slim")
        self.assertEqual(sheets.body_type("guardian"), "medium")
        self.assertEqual(sheets.body_type("awakened_shadow"), "muscular")
        self.assertEqual(sheets.body_type("bastion"), "robust")
        self.assertEqual(sheets.body_type("foretold_eclipse"), "medium")
        self.assertIsNone(sheets.body_type("no_such_fighter"))

    def test_rows_group_by_body_type_keeping_the_order_inside_each_type(self):
        rows = {"bastion": 1, "guardian": 2, "heron": 3, "shadow": 4, "unknown": 5}
        types = {"bastion": "robust", "guardian": "medium", "heron": "slim", "shadow": "medium"}
        self.assertEqual(list(sheets.group_by_body_type(rows, types)), ["heron", "guardian", "shadow", "bastion", "unknown"])
        self.assertEqual(sheets.labels_for({"heron": 0, "unknown": 0}, types), {"heron": "heron (slim)", "unknown": "unknown"})


if __name__ == "__main__":
    unittest.main()
