import json
import os
import shutil
import sys
import tempfile
import unittest

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

import extract
import image_steps as steps
import palettes
import variant
from report import Report

SLOTS = {
    "cloak": [(73, 59, 49), (107, 90, 72), (139, 120, 94)],
    "body": [(31, 27, 25), (46, 41, 37), (60, 54, 48)],
    "skin": [(133, 93, 73), (176, 138, 110)],
    "hair": [(53, 33, 24), (74, 50, 34)],
    "metal": [(105, 119, 130), (154, 163, 173)],
}
PALETTE = palettes.Palette("test", SLOTS, (127, 228, 255))
SIZE = (40, 40)


def material(width, height, slot):
    image = np.zeros((height, width, 4), np.uint8)
    image[..., 0] = 128
    image[..., 1] = int(round(palettes.SLOT_INDEX[slot] / 7.0 * 255))
    image[..., 3] = 255
    return image


class ExtractTest(unittest.TestCase):
    def setUp(self):
        self.folder = tempfile.mkdtemp()
        steps.save_png(material(10, 6, "cloak"), os.path.join(self.folder, "arm.png"))
        steps.save_png(material(8, 8, "skin"), os.path.join(self.folder, "head.png"))
        layout = {
            "size": list(SIZE),
            "sprites": [
                {"bone": "arm", "part": "arm", "texture": "res://arm.png", "size": [10, 6], "x": [1, 0], "y": [0, 1], "origin": [10, 20], "z": 0, "order": 1, "shade": [1, 1, 1]},
                {"bone": "head", "part": "head", "texture": "res://head.png", "size": [8, 8], "x": [0, 1], "y": [-1, 0], "origin": [30, 8], "z": 1, "order": 2, "shade": [1, 1, 1]},
            ],
            "cloths": [],
            "hilt": {"from": [12, 30], "to": [20, 30], "z": 2},
        }
        self.layout = os.path.join(self.folder, "layout.json")
        with open(self.layout, "w", encoding="utf-8") as handle:
            json.dump(layout, handle)

    def tearDown(self):
        shutil.rmtree(self.folder)

    def generated(self):
        image = np.zeros((SIZE[1], SIZE[0], 4), np.uint8)
        image[20:26, 10:20] = (*SLOTS["cloak"][1], 255)
        image[20:26, 10:12] = (*SLOTS["cloak"][2], 255)
        image[8:16, 22:30] = (*SLOTS["skin"][1], 255)
        image[29:31, 12:20] = (*SLOTS["metal"][0], 255)
        return image

    def test_label_map_follows_each_part_transform(self):
        instances, size = extract.load_layout(self.layout, self.folder)
        label, u, v = extract.texel_maps(instances, size)
        arm = next(item for item in instances if item.part == "arm")
        head = next(item for item in instances if item.part == "head")
        self.assertEqual(int((label == arm.index).sum()), 60)
        self.assertEqual(int((label == head.index).sum()), 64)
        self.assertEqual(label[8, 29], head.index)
        self.assertAlmostEqual(u[20, 10], 0.5)
        self.assertAlmostEqual(v[20, 10], 0.5)

    def test_parts_take_the_generated_pixels_in_texture_space(self):
        results, stats, _ = extract.extract_parts(self.layout, self.folder, self.generated(), PALETTE, ["arm", "head", "hilt"], part_slots={"arm": ["cloak"], "head": ["skin"], "hilt": ["metal"]}, pivots={"arm": (1.0, 3.0), "head": (4.0, 8.0)}, margin=2)
        self.assertEqual(stats["offset"], [0, 0])
        arm = results["arm"]
        self.assertEqual(arm["color"].shape[:2], (6, 10))
        self.assertEqual(tuple(arm["color"][0, 0, :3]), SLOTS["cloak"][2])
        self.assertEqual(tuple(arm["color"][0, 9, :3]), SLOTS["cloak"][1])
        self.assertEqual(arm["pivot"], (1.0, 3.0))
        head = results["head"]
        self.assertEqual(head["color"].shape[:2], (8, 8))
        self.assertTrue((head["color"][..., 3] == 255).all())
        self.assertEqual(results["hilt"]["known"], 16)
        for data in results.values():
            self.assertEqual(extract.check_part(data["color"], PALETTE), [])

    def test_hidden_texels_are_filled_from_the_part_or_from_code(self):
        color = np.zeros((3, 3, 4), np.uint8)
        color[0, 0] = (*SLOTS["cloak"][0], 255)
        state = np.array([[1, 2, 0], [0, 0, 0], [0, 0, 0]])
        filled, _, hidden = extract.fill_hidden(color, state)
        self.assertEqual(hidden, 1)
        self.assertEqual(tuple(filled[0, 1, :3]), SLOTS["cloak"][0])
        base = np.zeros((3, 3, 4), np.uint8)
        base[0, 1] = (*SLOTS["body"][2], 255)
        from_code, used = extract.fill_from_base(color, state.copy(), base, 0)
        self.assertEqual(used, 1)
        self.assertEqual(tuple(from_code[0, 1, :3]), SLOTS["body"][2])

    def test_material_round_trip_keeps_palette_colors(self):
        color = np.zeros((2, 3, 4), np.uint8)
        color[0, 0] = (*SLOTS["cloak"][0], 255)
        color[0, 1] = (*SLOTS["cloak"][2], 255)
        color[1, 2] = (*SLOTS["skin"][1], 255)
        packed = steps.material_map(color, PALETTE, palettes.SLOT_INDEX)
        back = extract.base_colors(packed, PALETTE)
        self.assertTrue((back == color).all())

    def test_region_keeps_ambiguous_colors_in_the_reference_slot(self):
        reference = np.zeros((6, 6, 4), np.uint8)
        reference[:, :3] = (*SLOTS["cloak"][1], 255)
        reference[:, 3:] = (*SLOTS["hair"][1], 255)
        drawn = np.zeros((6, 6, 4), np.uint8)
        drawn[:, :] = (70, 52, 38, 255)
        drawn[0, 0] = (*SLOTS["metal"][1], 255)
        regions = extract.region_map(reference, PALETTE, list(SLOTS), (6, 6))
        result = extract.quantize_by_region(drawn, PALETTE, list(SLOTS), regions)
        table = PALETTE.lookup()
        self.assertEqual(table[tuple(result[3, 1, :3])][0], "cloak")
        self.assertEqual(table[tuple(result[3, 4, :3])][0], "hair")
        self.assertEqual(table[tuple(result[0, 0, :3])][0], "metal", "a clearly different detail still overrides the region")
        drawn[2, 1] = (*SLOTS["skin"][1], 255)
        result = extract.quantize_by_region(drawn, PALETTE, list(SLOTS), regions)
        self.assertEqual(table[tuple(result[2, 1, :3])][0], "skin", "an unmistakable color still wins over the region")

    def test_metal_stays_off_the_skin_region_unless_declared(self):
        reference = np.zeros((6, 6, 4), np.uint8)
        reference[:, :] = (*SLOTS["skin"][1], 255)
        reference[:, 4:] = (*SLOTS["cloak"][1], 255)
        drawn = np.zeros((6, 6, 4), np.uint8)
        drawn[:, :] = (*SLOTS["metal"][0], 255)
        regions = extract.region_map(reference, PALETTE, list(SLOTS), (6, 6))
        table = PALETTE.lookup()
        rules = extract.body_rules(regions, 6, 3)
        result = extract.quantize_by_region(drawn, PALETTE, list(SLOTS), regions, forbidden=rules)
        self.assertNotEqual(table[tuple(result[2, 1, :3])][0], "metal", "no metal on the face")
        self.assertEqual(table[tuple(result[5, 1, :3])][0], "metal", "a clasp below the neck stays metal")
        self.assertEqual(table[tuple(result[2, 5, :3])][0], "metal", "metal elsewhere stays free")
        declared = extract.body_rules(regions, 6, 3, metal_on_skin=True)
        result = extract.quantize_by_region(drawn, PALETTE, list(SLOTS), regions, forbidden=declared)
        self.assertEqual(table[tuple(result[2, 1, :3])][0], "metal", "a declared metal mask keeps its metal")

    def test_hair_stays_above_the_pelvis_outside_the_hair_region(self):
        reference = np.zeros((8, 4, 4), np.uint8)
        reference[:, :] = (*SLOTS["body"][1], 255)
        reference[:3, :] = (*SLOTS["hair"][1], 255)
        reference[6:, 0] = (*SLOTS["hair"][1], 255)
        drawn = np.zeros((8, 4, 4), np.uint8)
        drawn[:, :] = (*SLOTS["hair"][1], 255)
        regions = extract.region_map(reference, PALETTE, list(SLOTS), (4, 8))
        result = extract.quantize_by_region(drawn, PALETTE, list(SLOTS), regions, forbidden=extract.body_rules(regions, 4.0, 0))
        table = PALETTE.lookup()
        self.assertEqual(table[tuple(result[1, 2, :3])][0], "hair", "hair above the pelvis is kept")
        self.assertNotEqual(table[tuple(result[6, 2, :3])][0], "hair", "no hair on the legs and boots")
        self.assertEqual(table[tuple(result[7, 0, :3])][0], "hair", "a head rolled below the pelvis keeps its hair")

    def test_a_dark_cap_on_a_bald_mannequin_head_goes_to_the_hair_slot(self):
        reference = np.zeros((8, 4, 4), np.uint8)
        reference[:, :] = (*SLOTS["cloak"][1], 255)
        reference[:3, :] = (*SLOTS["skin"][1], 255)
        drawn = np.zeros((8, 4, 4), np.uint8)
        drawn[:, :] = (*SLOTS["cloak"][0], 255)
        drawn[0, :] = (14, 14, 14, 255)
        drawn[1, :] = (*SLOTS["skin"][0], 255)
        drawn[2, 0] = (170, 40, 40, 255)
        regions = extract.region_map(reference, PALETTE, list(SLOTS), (4, 8))
        table = PALETTE.lookup()
        rules = extract.hair_cap_rules(drawn, regions, extract.body_rules(regions, 1.0, 2))
        result = extract.quantize_by_region(drawn, PALETTE, list(SLOTS), regions, forbidden=rules)
        self.assertEqual(table[tuple(result[0, 1, :3])][0], "hair", "the near-black cap on the skull is hair, even below the pelvis row")
        self.assertEqual(table[tuple(result[1, 1, :3])][0], "skin", "the face stays skin")
        self.assertNotEqual(table[tuple(result[2, 0, :3])][0], "hair", "a coloured sash on the neck is not hair")
        self.assertEqual(table[tuple(result[6, 1, :3])][0], "cloak", "the body outside the head is untouched")

    def test_region_map_reaches_pixels_outside_the_reference(self):
        reference = np.zeros((4, 4, 4), np.uint8)
        reference[1, 1] = (*SLOTS["skin"][1], 255)
        regions = extract.region_map(reference, PALETTE, list(SLOTS), (8, 6))
        self.assertTrue((regions == palettes.SLOT_INDEX["skin"]).all())

    def test_denoise_changes_only_tones_of_the_same_slot(self):
        color = np.zeros((5, 5, 4), np.uint8)
        color[..., :3] = SLOTS["cloak"][1]
        color[..., 3] = 255
        color[2, 2, :3] = SLOTS["cloak"][2]
        color[0, 2, :3] = SLOTS["skin"][1]
        cleaned = extract.denoise(color, PALETTE)
        self.assertEqual(tuple(cleaned[2, 2, :3]), SLOTS["cloak"][1])
        self.assertEqual(tuple(cleaned[0, 2, :3]), SLOTS["skin"][1])

    def test_denoise_keeps_the_dark_skin_lines_of_the_face(self):
        color = np.zeros((7, 5, 4), np.uint8)
        color[..., :3] = SLOTS["skin"][1]
        color[..., 3] = 255
        color[2, 2, :3] = SLOTS["skin"][0]
        color[5, 2, :3] = SLOTS["skin"][0]
        protect = extract.face_lines(color, PALETTE, 3)
        cleaned = extract.denoise(color, PALETTE, protect=protect)
        self.assertEqual(tuple(cleaned[2, 2, :3]), SLOTS["skin"][0], "a mouth line in the head survives")
        self.assertEqual(tuple(cleaned[5, 2, :3]), SLOTS["skin"][1], "a speck below the neck is still cleaned")
        self.assertEqual(tuple(extract.denoise(color, PALETTE)[2, 2, :3]), SLOTS["skin"][1], "without protection the line goes")

    def test_variant_rewrites_only_the_extracted_parts(self):
        art = os.path.join(self.folder, "art.tres")
        with open(art, "w", encoding="utf-8") as handle:
            handle.write('[gd_resource type="Resource" script_class="FighterArt" format=3]\n\n'
                         '[ext_resource type="Script" path="res://presentation/fighters/fighter_art.gd" id="1_script"]\n'
                         '[ext_resource type="Texture2D" path="res://assets/characters/test/arm.png" id="t_arm"]\n'
                         '[ext_resource type="Texture2D" path="res://assets/characters/test/arm_n.png" id="n_arm"]\n'
                         '[ext_resource type="Texture2D" path="res://assets/characters/test/leg.png" id="t_leg"]\n'
                         '[ext_resource type="Texture2D" path="res://assets/characters/test/leg_n.png" id="n_leg"]\n\n'
                         '[resource]\nscript = ExtResource("1_script")\n'
                         'textures = {"arm": ExtResource("t_arm"), "leg": ExtResource("t_leg")}\n'
                         'normals = {"arm": ExtResource("n_arm"), "leg": ExtResource("n_leg")}\n'
                         'pivots = {"arm": Vector2(1.00, 3.00), "leg": Vector2(2.00, 2.00)}\n')
        color = np.zeros((2, 2, 4), np.uint8)
        color[..., :3] = SLOTS["metal"][0]
        color[..., 3] = 255
        target = os.path.join(self.folder, "variant")
        results = {"arm": {"color": color, "pivot": (0.5, 1.5)}, "hilt": {"color": color, "pivot": (1.0, 1.0)}}
        variant.write_variant(art, target, results, PALETTE, os.path.join(self.folder, "processed"))
        with open(os.path.join(target, "art.tres"), encoding="utf-8") as handle:
            text = handle.read()
        self.assertIn('"arm": Vector2(0.50, 1.50)', text)
        self.assertIn('"leg": Vector2(2.00, 2.00)', text)
        self.assertIn("res://assets/characters/test/leg.png", text)
        self.assertNotIn("res://assets/characters/test/arm.png", text)
        self.assertIn('"hilt": ExtResource("t_hilt")', text)
        self.assertIn('base_art = ExtResource("base_art")', text)
        report = Report()
        variant.repack(target, os.path.join(self.folder, "processed"), PALETTE, report, extract.check_part)
        self.assertEqual(report.error_count(), 0)


if __name__ == "__main__":
    unittest.main()
