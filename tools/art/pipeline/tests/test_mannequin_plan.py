import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

import mannequin

REACTION_ROWS = [
    ("force", "STAGGERED", 8),
    ("force_toward", "STAGGERED", 8),
    ("held", "HELD", 20),
    ("shove", "STAGGERED", 6),
    ("guard_break", "STUNNED", 10),
]


class ReactionPlanTest(unittest.TestCase):
    def test_reaction_plan_keeps_one_pose_per_category_named_after_it(self):
        with tempfile.TemporaryDirectory() as folder:
            with open(os.path.join(folder, "poses.csv"), "w", encoding="utf-8", newline="\n") as handle:
                handle.write("name,category,state,phase,phase_ticks,state_ticks\n")
                for name, state, ticks in REACTION_ROWS:
                    handle.write(f"{name},{name},{state},NONE,0,{ticks}\n")
            chosen = mannequin.select(folder, mannequin.REACTION_PLAN)
        self.assertEqual([pick["name"] for pick in chosen], [row[0] for row in REACTION_ROWS])
        self.assertEqual([pick["source"] for pick in chosen], [row[0] for row in REACTION_ROWS])
        self.assertEqual([pick["category"] for pick in chosen], [row[0] for row in REACTION_ROWS])

    def test_reaction_plan_does_not_reuse_the_standard_pose_names(self):
        self.assertFalse(set(mannequin.REACTION_PLAN) & set(mannequin.PILOT_PLAN))


if __name__ == "__main__":
    unittest.main()
