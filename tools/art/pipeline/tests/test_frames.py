import json
import os
import shutil
import sys
import tempfile
import unittest
from unittest import mock

import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

import frames
import image_steps as steps
import palettes
from report import Report

SLOTS = {
    "cloak": [(73, 59, 49), (107, 90, 72), (139, 120, 94)],
    "body": [(31, 27, 25), (46, 41, 37), (60, 54, 48)],
    "skin": [(133, 93, 73), (176, 138, 110)],
    "leather": [(58, 44, 34)],
}
PALETTE = palettes.Palette("test", SLOTS, (127, 228, 255))
SCALE = 8
MARGIN = 6


def magenta(image, path):
    height, width = image.shape[:2]
    canvas = Image.new("RGB", ((width + MARGIN * 2) * SCALE, (height + MARGIN * 2) * SCALE), (255, 0, 255))
    big = Image.fromarray(image).resize((width * SCALE, height * SCALE), Image.NEAREST)
    canvas.paste(big, (MARGIN * SCALE, MARGIN * SCALE), big)
    canvas.save(path)


def _read(path):
    with open(path, encoding="utf-8") as handle:
        return handle.read()


class FramesTest(unittest.TestCase):
    def setUp(self):
        self.root = tempfile.mkdtemp()
        self.reference = os.path.join(self.root, "reference")
        self.source = os.path.join(self.root, "source")
        os.makedirs(self.reference)
        os.makedirs(self.source)
        os.makedirs(os.path.join(self.root, "assets", "characters", "test"))
        body = np.zeros((20, 12, 4), np.uint8)
        body[2:8, 3:9] = (*SLOTS["skin"][1], 255)
        body[8:15, 2:10] = (*SLOTS["cloak"][1], 255)
        body[8:15, 2:4] = (*SLOTS["cloak"][2], 255)
        body[15:19, 3:5] = (*SLOTS["body"][1], 255)
        body[15:19, 7:9] = (*SLOTS["body"][1], 255)
        steps.save_png(body, os.path.join(self.reference, "guard_body.png"))
        with open(os.path.join(self.reference, "poses.json"), "w", encoding="utf-8") as handle:
            json.dump({"frames": [{"name": "guard", "source": "guard", "anchors": {"pelvis": [6.0, 15.0], "boot_front": [8.0, 19.0], "boot_back": [4.0, 19.0]}}]}, handle)
        bones = {name: {"at": [0, 0], "angle": 0.1 * index} for index, name in enumerate(frames.KEY_BONES)}
        with open(os.path.join(self.reference, "guard_layout.json"), "w", encoding="utf-8") as handle:
            json.dump({"bones": bones}, handle)
        shifted = np.zeros((26, 20, 4), np.uint8)
        shifted[3:23, 4:16] = body
        magenta(shifted, os.path.join(self.source, "body_guard.png"))
        arm = np.zeros((5, 14, 4), np.uint8)
        arm[:, :] = (*SLOTS["cloak"][1], 255)
        arm[:, 1:10:2] = (*SLOTS["cloak"][2], 255)
        arm[0, :] = (*SLOTS["cloak"][0], 255)
        arm[:, 10:] = (*SLOTS["leather"][0], 255)
        magenta(arm, os.path.join(self.source, "arm_forearm.png"))
        with open(os.path.join(self.root, "assets", "characters", "test", "art.tres"), "w", encoding="utf-8") as handle:
            handle.write('[gd_resource type="Resource" script_class="FighterArt" format=3]\n\n'
                         '[ext_resource type="Script" path="res://presentation/fighters/fighter_art.gd" id="1_script"]\n'
                         '[ext_resource type="Texture2D" path="res://assets/characters/test/forearm.png" id="t_forearm"]\n'
                         '[ext_resource type="Texture2D" path="res://assets/characters/test/forearm_n.png" id="n_forearm"]\n\n'
                         '[resource]\nscript = ExtResource("1_script")\n'
                         'textures = {"forearm": ExtResource("t_forearm")}\n'
                         'normals = {"forearm": ExtResource("n_forearm")}\n'
                         'pivots = {"forearm": Vector2(5.00, 5.00)}\n')

    def tearDown(self):
        shutil.rmtree(self.root)

    def test_body_frame_round_trip_matches_the_mannequin(self):
        report = Report()
        built = frames.build("test", self.reference, self.source, self.root, PALETTE, report)
        self.assertEqual(report.error_count(), 0)
        self.assertEqual(len(built), 1)
        self.assertEqual(built[0]["key"], [round(0.1 * index, 5) for index in range(6)])
        self.assertEqual(report.files["guard"]["stats"]["iou"], 1.0)
        frame = steps.load_rgba(os.path.join(self.root, "art", "processed", "test", "drawn", "body_guard_color.png"))
        self.assertEqual(frame.shape[:2], (17, 8))
        self.assertEqual(built[0]["pivot"], (4.0, 13.0))

    def test_size_block_keeps_a_detection_that_matches_the_body_size(self):
        mannequin = steps.load_rgba(os.path.join(self.reference, "guard_body.png"))
        self.assertIsNone(frames.size_block(os.path.join(self.source, "body_guard.png"), mannequin))

    def test_size_block_uses_the_body_size_when_the_detection_is_off(self):
        mannequin = steps.load_rgba(os.path.join(self.reference, "guard_body.png"))
        with mock.patch.object(frames.steps, "detect_block", return_value=(SCALE / 2.0, 0.0, 0.0)):
            block = frames.size_block(os.path.join(self.source, "body_guard.png"), mannequin)
        self.assertAlmostEqual(block, SCALE, delta=0.3)

    def test_costume_frames_are_linked_by_costume_id(self):
        os.makedirs(os.path.join(self.root, "data", "characters", "test"))
        with open(os.path.join(self.root, "data", "characters", "test", "test.tres"), "w", encoding="utf-8") as handle:
            handle.write('[sub_resource type="Resource" id="test_costume_0"]\nid = &"test_plain"\n\n'
                         '[sub_resource type="Resource" id="test_costume_1"]\nid = &"test_open"\nshow_parts = PackedStringArray("collar")\nhide_parts = PackedStringArray("hood", "mask")\n\n'
                         '[resource]\ncostumes = Array[ExtResource("c")]([SubResource("test_costume_0"), SubResource("test_costume_1")])\n')
        entry = frames.costume_entry(self.root, "test", "_c1")
        self.assertEqual(entry, {"id": "test_open", "show": ["collar"], "hide": ["hood", "mask"]})
        frames.build("test", self.reference, self.source, self.root, PALETTE, Report())
        frames.build("test", self.reference, self.source, self.root, PALETTE, Report(), "_c1")
        art = _read(os.path.join(self.root, "assets", "characters", "test_drawn", "art.tres"))
        self.assertIn('costume_frames = {&"test_open": ExtResource("costume_frames_c1")}', art)
        self.assertEqual(art.count("costume_frames_c1\"]"), 1)
        self.assertEqual(frames.link_costume_frames("test", self.root), ["test_open"])
        again = _read(os.path.join(self.root, "assets", "characters", "test_drawn", "art.tres"))
        self.assertEqual(again, art)

    def test_reaction_frames_are_appended_after_the_existing_ones(self):
        report = Report()
        built = frames.build("test", self.reference, self.source, self.root, PALETTE, report)
        target = os.path.join(self.root, "assets", "characters", "test_drawn")
        before = _read(os.path.join(target, "body_frames.tres"))
        extra = dict(built[0], name="pushed")
        frames._append_frames(target, [extra], self.root)
        after = _read(os.path.join(target, "body_frames.tres"))
        self.assertIn('[sub_resource type="Resource" id="f_guard"]', after)
        self.assertIn('id = &"pushed"', after)
        self.assertIn('[SubResource("f_guard"), SubResource("f_pushed")]', after)
        self.assertIn('frames/pushed_n.png" id="n_pushed"]', after)
        self.assertEqual(after.count("[resource]"), 1)
        self.assertTrue(after.startswith(before.split("[ext_resource type=\"Texture2D\"")[0]))
        with self.assertRaises(ValueError):
            frames._append_frames(target, [extra], self.root)

    def test_variant_links_the_frames_and_the_drawn_arm(self):
        frames.build("test", self.reference, self.source, self.root, PALETTE, Report())
        target = os.path.join(self.root, "assets", "characters", "test_drawn")
        with open(os.path.join(target, "art.tres"), encoding="utf-8") as handle:
            text = handle.read()
        self.assertIn('body_frames = ExtResource("body_frames")', text)
        self.assertIn("res://assets/characters/test_drawn/forearm.png", text)
        self.assertIn('"forearm": Vector2(2.50, 2.50)', text)
        with open(os.path.join(target, "body_frames.tres"), encoding="utf-8") as handle:
            frame_set = handle.read()
        self.assertIn("pivot = Vector2(4.00, 13.00)", frame_set)
        self.assertIn("key = PackedFloat32Array(0.0, 0.1, 0.2, 0.3, 0.4, 0.5)", frame_set)
        self.assertIn('painted_parts = PackedStringArray("torso", "head", "hair", "thigh", "shin", "boot", "skirt")', frame_set)
        self.assertNotIn("baked_parts", frame_set)
        self.assertNotIn("painted_cloth", frame_set)

    def test_declared_cloth_follows_the_author_choice_per_accessory(self):
        capes = ["shadow", "awakened_shadow", "mirror", "sovereign"]
        for identifier in capes:
            self.assertEqual(frames.declared_cloth(identifier), {"cape": 0.75})
        self.assertEqual(frames.declared_cloth("ember"), {"sash": 0.5})
        self.assertEqual(frames.declared_cloth("reaper"), {"sash": 0.5})
        self.assertEqual(frames.declared_cloth("heron"), {"scarf": 0.5})
        self.assertEqual(frames.declared_cloth("guardian"), {})
        self.assertEqual(frames.declared_cloth("shadow", os.path.join(self.root, "missing.json")), {})
        self.assertEqual(frames.cloth_line({"sash": 0.5, "cape": 0.75}), 'painted_cloth = {"cape": 0.75, "sash": 0.5}')

    def test_declared_static_parts_join_the_painted_parts(self):
        self.assertEqual(frames.declared_parts("bastion"), ["pad", "knee"])
        self.assertEqual(frames.declared_parts("guardian"), [])
        self.assertEqual(frames.painted_list(["hood"], ["pad", "hood"]), '"torso", "head", "hair", "thigh", "shin", "boot", "skirt", "hood", "pad"')
        self.assertEqual(frames.declared_parts("bastion", os.path.join(self.root, "missing.json")), [])

    def test_painted_parts_add_the_baked_head_covers(self):
        self.assertEqual(frames.painted_list(["hood", "mask"]), '"torso", "head", "hair", "thigh", "shin", "boot", "skirt", "hood", "mask"')
        self.assertEqual(frames.painted_list(), '"torso", "head", "hair", "thigh", "shin", "boot", "skirt"')

    def test_head_covers_of_the_base_art_are_recorded_as_baked(self):
        base = os.path.join(self.root, "base_art.tres")
        with open(base, "w", encoding="utf-8") as handle:
            handle.write('default_parts = PackedStringArray("hood", "hair", "skirt", "cape")' + os.linesep)
        self.assertEqual(frames.baked_parts(base), ["hood"])
        with open(base, "w", encoding="utf-8") as handle:
            handle.write('default_parts = PackedStringArray("hair", "skirt")' + os.linesep)
        self.assertEqual(frames.baked_parts(base), [])
        self.assertEqual(frames.baked_parts(os.path.join(self.root, "missing.tres")), [])

    def test_eye_pixels_take_the_neighbor_color_when_the_base_has_no_eyes(self):
        palette = palettes.Palette("eyes", dict(SLOTS, eyes=[(255, 170, 60)]), (127, 228, 255))
        color = np.zeros((3, 3, 4), dtype=np.uint8)
        color[..., :3] = SLOTS["skin"][0]
        color[..., 3] = 255
        color[1, 1, :3] = (255, 170, 60)
        cleaned = frames.without_eyes(color, palette)
        self.assertEqual(tuple(cleaned[1, 1, :3]), SLOTS["skin"][0])
        self.assertEqual(tuple(cleaned[0, 0, :3]), SLOTS["skin"][0])

    def test_eyes_stay_in_the_head_as_a_dark_non_emissive_eye_slot(self):
        palette = palettes.Palette("eyes", dict(SLOTS, eyes=[(255, 170, 60)]), (127, 228, 255))
        color = np.zeros((12, 5, 4), dtype=np.uint8)
        color[..., :3] = SLOTS["skin"][0]
        color[..., 3] = 255
        color[5:7, 0] = 0
        color[5:7, 4] = 0
        color[2, 2, :3] = (255, 170, 60)
        color[10, 2, :3] = (255, 170, 60)
        kept = frames.eyes_in_head(color, palette, (2.5, 11.0))
        self.assertEqual(tuple(kept[2, 2, :3]), (255, 170, 60))
        self.assertEqual(tuple(kept[10, 2, :3]), SLOTS["skin"][0])
        material = frames.frame_material(kept, palette, False)
        self.assertEqual(int(material[2, 2, 1]), frames.EYE_SLOT_GREEN)
        self.assertEqual(int(material[2, 2, 0]), frames.DARK_EYE_RED)
        self.assertEqual(int(material[2, 2, 2]), 0)
        self.assertNotEqual(int(material[3, 2, 1]), frames.EYE_SLOT_GREEN)

    def test_glyph_width_is_the_same_for_every_frame(self):
        self.assertEqual(frames.glyph_width([0, 3, 1, 2, 2, 0], False), 2)
        self.assertEqual(frames.glyph_width([1, 1, 0, 4], False), 1)
        self.assertEqual(frames.glyph_width([0, 0, 0], False), 0, "no eye in the source, no new eye")
        self.assertEqual(frames.glyph_width([0, 5, 1], True), frames.ECLIPSE_GLYPH_WIDTH)

    def test_the_eye_becomes_a_fixed_glyph_at_the_anchor(self):
        palette = palettes.Palette("eyes", dict(SLOTS, eyes=[(255, 170, 60)]), (127, 228, 255))
        color = np.zeros((12, 7, 4), dtype=np.uint8)
        color[..., :3] = SLOTS["skin"][0]
        color[..., 3] = 255
        color[5:7, 0] = 0
        color[5:7, 6] = 0
        color[1, 1:4, :3] = (255, 170, 60)
        cleared, glyph = frames.with_eye_glyph(color, palette, (3.5, 11.0), (4.0, 2.5), 2)
        self.assertEqual(int(glyph.sum()), 2)
        self.assertTrue(glyph[2, 3] and glyph[2, 4])
        self.assertEqual(int(frames.eye_tones(cleared, palette).sum()), 2, "only the glyph stays in the eye slot")
        material = frames.frame_material(cleared, palette, True, glyph)
        self.assertEqual(int(material[2, 3, 2]), frames.EMISSIVE_EYE_BLUE, "the eclipse glyph is emissive")
        self.assertEqual(int(material[2, 3, 1]), frames.EYE_SLOT_GREEN)
        dark = frames.frame_material(cleared, palette, False, glyph)
        self.assertEqual(int(dark[2, 3, 2]), 0, "outside the eclipse the glyph is dark and not emissive")

    def test_the_frame_set_records_the_emissive_glyph(self):
        target = os.path.join(self.root, "assets", "characters", "glyph_drawn")
        os.makedirs(target, exist_ok=True)
        found = {"neck": (1.0, 2.0), "eye": (2.0, 1.0), "eye_visible": True, "shoulder_front": (3.0, 3.0), "shoulder_back": (1.0, 3.0)}
        entries = [{"name": "guard", "pivot": (1.0, 1.0), "key": [0.0], "foot_drop": 0.0, "anchors": found, "eye_glyph": True},
                   {"name": "hit", "pivot": (1.0, 1.0), "key": [0.0], "foot_drop": 0.0, "anchors": found, "eye_glyph": False}]
        frames._write_frame_set(target, entries, self.root)
        with open(os.path.join(target, "body_frames.tres"), encoding="utf-8") as handle:
            text = handle.read()
        self.assertEqual(text.count("eye_glyph = true"), 1)
        guard = text.index('id = &"guard"')
        self.assertLess(guard, text.index("eye_glyph = true"))
        self.assertLess(text.index("eye_glyph = true"), text.index('id = &"hit"'))

    def test_a_retouched_copy_becomes_the_default_source(self):
        declared = os.path.join(self.root, "retouched.json")
        with open(declared, "w", encoding="utf-8") as handle:
            json.dump({"elder": "pilot_b_d1"}, handle)
        self.assertTrue(frames.source_folder("R", "elder", path=declared).endswith(os.path.join("elder", "pilot_b_d1")))
        self.assertTrue(frames.source_folder("R", "guardian", path=declared).endswith(os.path.join("guardian", "pilot_b")))
        self.assertTrue(frames.source_folder("R", "elder", "_c1", path=declared).endswith(os.path.join("elder", "pilot_b_c1")))

    def test_eclipse_eyes_keep_the_palette_shade(self):
        palette = palettes.Palette("eyes", dict(SLOTS, eyes=[(255, 170, 60)]), (127, 228, 255))
        color = np.zeros((3, 3, 4), dtype=np.uint8)
        color[..., :3] = SLOTS["skin"][0]
        color[..., 3] = 255
        color[1, 1, :3] = (255, 170, 60)
        plain = steps.material_map(color, palette, palettes.SLOT_INDEX)
        self.assertTrue(np.array_equal(frames.frame_material(color, palette, True), plain))

    def test_armless_frame_preserves_pale_cloth_near_the_blade_color(self):
        slots = dict(SLOTS)
        slots["cloak"] = [(117, 125, 144), (185, 188, 199), (249, 249, 250)]
        palette = palettes.Palette("pale", slots, (232, 238, 255))
        mannequin = steps.load_rgba(os.path.join(self.reference, "guard_body.png"))
        for old, new in zip(SLOTS["cloak"], slots["cloak"]):
            mannequin[np.all(mannequin[..., :3] == old, axis=-1), :3] = new
        source = os.path.join(self.source, "pale_body.png")
        magenta(mannequin, source)
        entry = {"anchors": {"pelvis": [6.0, 15.0]}}

        result = frames.body_frame(source, mannequin, entry, palette, block=SCALE)

        self.assertEqual(result["iou"], 1.0)
        self.assertEqual(np.count_nonzero(result["color"][..., 3]), np.count_nonzero(mannequin[..., 3]))
        for color in slots["cloak"][1:]:
            self.assertTrue(np.any(np.all(result["color"][..., :3] == color, axis=-1)))

        extracted, _ = frames.reduce_raw(source, palette, block=SCALE)
        for color in slots["cloak"][1:]:
            self.assertFalse(np.any(np.all(extracted[..., :3] == color, axis=-1)))


if __name__ == "__main__":
    unittest.main()
