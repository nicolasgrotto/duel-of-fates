import hashlib
import json
import os
import shutil
import sys
import tempfile
import unittest

import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

import atlas
import image_steps as steps
import palettes
import process
import run
from report import Report

MAGENTA = (255, 0, 255, 255)
SLOTS = {
    "cloak": [(73, 59, 49), (107, 90, 72), (139, 120, 94)],
    "body": [(31, 27, 25), (46, 41, 37), (60, 54, 48)],
    "skin": [(133, 93, 73), (176, 138, 110)],
    "metal": [(105, 119, 130), (154, 163, 173)],
    "eyes": [(255, 178, 46)],
}
PALETTE = palettes.Palette("test", SLOTS, (127, 228, 255))


def figure():
    image = np.zeros((26, 18, 4), np.uint8)
    cloak = SLOTS["cloak"]
    body = SLOTS["body"]
    skin = SLOTS["skin"]
    for y in range(8, 24):
        for x in range(3, 15):
            image[y, x] = (*(cloak[2] if x > 9 else cloak[1]), 255)
    for y in range(1, 8):
        for x in range(6, 12):
            image[y, x] = (*skin[1], 255)
    for y in range(12, 15):
        for x in range(3, 15):
            image[y, x] = (*body[1], 255)
    image[4, 10] = (*SLOTS["eyes"][0], 255)
    for y in range(26):
        for x in range(18):
            if image[y, x, 3] == 0:
                continue
            if x == 0 or image[y, x - 1, 3] == 0 or y == 25 or image[y + 1, x, 3] == 0:
                entry = PALETTE.lookup()[tuple(int(c) for c in image[y, x, :3])]
                image[y, x, :3] = PALETTE.slots[entry[0]][0]
    return image


def upscale(image, scale, background=MAGENTA, noise=False, seed=3):
    large = np.repeat(np.repeat(image, scale, axis=0), scale, axis=1).astype(np.uint8)
    solid = large[..., 3:4] > 0
    result = np.where(solid, large, np.array(background, np.uint8))
    if noise:
        rng = np.random.default_rng(seed)
        height, width = result.shape[:2]
        border = np.zeros((height, width), bool)
        for y in range(image.shape[0] + 1):
            border[np.clip(y * scale - 1, 0, height - 1):np.clip(y * scale + 1, 0, height)] = True
        for x in range(image.shape[1] + 1):
            border[:, np.clip(x * scale - 1, 0, width - 1):np.clip(x * scale + 1, 0, width)] = True
        jitter = rng.integers(-18, 19, (height, width, 3))
        noisy = np.clip(result[..., :3].astype(np.int32) + jitter, 0, 255).astype(np.uint8)
        chosen = border & (rng.random((height, width)) < 0.35)
        result[..., :3] = np.where(chosen[..., None], noisy, result[..., :3])
    return result.astype(np.uint8)


def write(array, path):
    Image.fromarray(array.astype(np.uint8), "RGBA").save(path)


def tree_hashes(folder, skip=("_time.jsonl",)):
    hashes = {}
    for current, _, files in os.walk(folder):
        for name in files:
            if name in skip:
                continue
            path = os.path.join(current, name)
            with open(path, "rb") as handle:
                hashes[os.path.relpath(path, folder)] = hashlib.sha256(handle.read()).hexdigest()
    return hashes


class PipelineTest(unittest.TestCase):
    def setUp(self):
        self.folder = tempfile.mkdtemp()
        self.palette_path = os.path.join(self.folder, "palette.json")
        with open(self.palette_path, "w", encoding="utf-8") as handle:
            json.dump({"name": "test", "blade": "#7fe4ff", "slots": {slot: ["#%02x%02x%02x" % color for color in tones] for slot, tones in SLOTS.items()}}, handle)

    def tearDown(self):
        shutil.rmtree(self.folder)

    def source(self, array, name="source.png"):
        path = os.path.join(self.folder, name)
        write(array, path)
        return path

    def test_magenta_scale_seven_and_edge_noise_return_the_original_pixels(self):
        original = figure()
        path = self.source(upscale(original, 7, noise=True))
        report = Report()
        result = process.process_image(path, PALETTE, report)
        self.assertEqual(report.error_count(), 0, report.text())
        self.assertEqual(report.files["source.png"]["stats"]["block"], 7.0)
        self.assertEqual(result.shape, original.shape)
        self.assertTrue(np.array_equal(result, original))

    def test_other_scales_also_return_the_original(self):
        original = figure()
        for scale in (3, 4, 5, 11):
            report = Report()
            result = process.process_image(self.source(upscale(original, scale)), PALETTE, report)
            self.assertEqual(report.error_count(), 0, report.text())
            self.assertTrue(np.array_equal(result, original), f"scale {scale}")

    def test_fractional_block_size_is_found_without_new_colors(self):
        original = figure()
        scale = 5.5
        height, width = original.shape[:2]
        columns = np.floor(np.arange(int(width * scale)) / scale).astype(int)
        rows = np.floor(np.arange(int(height * scale)) / scale).astype(int)
        large = original[rows][:, columns]
        background = np.where(large[..., 3:4] > 0, large, np.array(MAGENTA, np.uint8)).astype(np.uint8)
        report = Report()
        result = process.process_image(self.source(background), PALETTE, report)
        self.assertEqual(report.error_count(), 0, report.text())
        self.assertAlmostEqual(report.files["source.png"]["stats"]["block"], scale, delta=0.1)
        self.assertTrue(np.array_equal(result, original))

    def test_declared_size_resolves_a_coarse_image_whose_edges_all_align(self):
        coarse = np.zeros((20, 12, 4), np.uint8)
        coarse[4:16, 2:10] = (*SLOTS["cloak"][0], 255)
        path = self.source(upscale(coarse, 6))
        report = Report()
        result = process.process_image(path, PALETTE, report, expect=(12, 20))
        self.assertEqual(report.error_count(), 0, report.text())
        self.assertTrue(np.array_equal(result, coarse))

    def test_magenta_residue_is_an_error_with_coordinates_and_exit_code(self):
        original = figure()
        original[10, 5] = (200, 20, 190, 255)
        path = self.source(upscale(original, 7))
        out = os.path.join(self.folder, "out")
        code = run.main(["image", path, "--palette", self.palette_path, "--output", out, "--block", "7"])
        self.assertNotEqual(code, 0)
        with open(os.path.join(out, "report.json"), encoding="utf-8") as handle:
            data = json.load(handle)
        errors = data["files"]["source.png"]["errors"]
        found = [entry for entry in errors if entry["code"] == "magenta_residue"]
        self.assertEqual(len(found), 1)
        self.assertEqual((found[0]["x"], found[0]["y"]), (5, 10))
        with open(os.path.join(out, "report.txt"), encoding="utf-8") as handle:
            self.assertIn("source.png", handle.read())

    def test_off_palette_color_is_an_error_with_coordinates_and_exit_code(self):
        original = figure()
        original[16, 8] = (20, 220, 40, 255)
        path = self.source(upscale(original, 7))
        out = os.path.join(self.folder, "out")
        code = run.main(["image", path, "--palette", self.palette_path, "--output", out, "--block", "7"])
        self.assertNotEqual(code, 0)
        with open(os.path.join(out, "report.json"), encoding="utf-8") as handle:
            data = json.load(handle)
        found = [entry for entry in data["files"]["source.png"]["errors"] if entry["code"] == "off_palette"]
        self.assertEqual([(entry["x"], entry["y"]) for entry in found], [(8, 16)])

    def test_clean_image_exits_with_zero(self):
        path = self.source(upscale(figure(), 7))
        code = run.main(["image", path, "--palette", self.palette_path, "--output", os.path.join(self.folder, "out")])
        self.assertEqual(code, 0)

    def test_runs_are_byte_identical(self):
        path = self.source(upscale(figure(), 7, noise=True))
        first = os.path.join(self.folder, "first")
        second = os.path.join(self.folder, "second")
        run.main(["image", path, "--palette", self.palette_path, "--output", first])
        run.main(["image", path, "--palette", self.palette_path, "--output", second])
        self.assertEqual(tree_hashes(first), tree_hashes(second))
        self.assertTrue(os.path.exists(os.path.join(first, "_time.jsonl")))

    def test_time_is_logged_apart_with_manual_minutes(self):
        path = self.source(upscale(figure(), 7))
        out = os.path.join(self.folder, "out")
        run.main(["image", path, "--palette", self.palette_path, "--output", out, "--manual-minutes", "12"])
        with open(os.path.join(out, "_time.jsonl"), encoding="utf-8") as handle:
            entry = json.loads(handle.readline())
        self.assertGreaterEqual(entry["automatic_seconds"], 0.0)
        self.assertEqual(entry["manual_minutes"], 12)

    def test_report_separates_script_cleaning_from_manual_retouch(self):
        original = figure()
        original[0, 0] = (*SLOTS["cloak"][0], 255)
        original[18, 6] = (*SLOTS["cloak"][2], 255)
        original[20, 6] = (*SLOTS["eyes"][0], 255)
        report = Report()
        process.finish_image(original, PALETTE, report, "piece")
        entry = report.files["piece"]
        self.assertEqual(entry["cleaned"].get("orphans"), 1)
        self.assertEqual(entry["cleaned"].get("specks"), 1)
        self.assertEqual([(item["x"], item["y"]) for item in entry["manual"] if item["code"] == "isolated_detail"], [(10, 4), (6, 20)])
        self.assertIn("limpo por script", report.text())
        self.assertIn("retoque manual", report.text())

    def test_pure_black_outline_takes_the_darkest_tone_of_its_neighbor(self):
        original = figure()
        original[16, 3] = (0, 0, 0, 255)
        report = Report()
        result = process.finish_image(original, PALETTE, report, "piece")
        self.assertEqual(tuple(int(c) for c in result[16, 3, :3]), SLOTS["cloak"][0])
        self.assertEqual(report.files["piece"]["cleaned"].get("black"), 1)
        self.assertEqual(report.error_count(), 0, report.text())

    def test_partial_transparency_is_an_error(self):
        original = figure()
        original[16, 8, 3] = 120
        report = Report()
        process.finish_image(original, PALETTE, report, "piece")
        found = [entry for entry in report.files["piece"]["errors"] if entry["code"] == "partial_alpha"]
        self.assertEqual([(entry["x"], entry["y"]) for entry in found], [(8, 16)])

    def test_rim_light_in_a_part_is_reported(self):
        original = figure()
        original[16, 14] = (*PALETTE.blade, 255)
        report = Report()
        process.finish_image(original, PALETTE, report, "piece", blade_colors=[PALETTE.blade])
        self.assertTrue(any(entry["code"] == "rim_light" for entry in report.files["piece"]["errors"]))

    def test_wrong_size_is_an_error(self):
        report = Report()
        process.finish_image(figure(), PALETTE, report, "piece", expect=(16, 16))
        self.assertTrue(any(entry["code"] == "wrong_size" for entry in report.files["piece"]["errors"]))

    def test_rig_parts_follow_the_manifest(self):
        source_root = os.path.join(self.folder, "source")
        hero = os.path.join(source_root, "hero")
        os.makedirs(hero)
        write(upscale(figure(), 7), os.path.join(hero, "idle_01.png"))
        with open(os.path.join(hero, "parts.json"), "w", encoding="utf-8") as handle:
            json.dump({"palette": "ignored", "frames": {"idle": {"file": "idle_01.png"}}, "parts": [
                {"name": "head", "origin": "ai", "frame": "idle", "rect": [5, 0, 8, 8], "pivot": [4, 8]},
                {"name": "torso", "origin": "ai", "frame": "idle", "rect": [2, 8, 14, 16], "pivot": [7, 0]},
                {"name": "shin", "origin": "code"},
            ]}, handle)
        report = Report()
        output = os.path.join(self.folder, "processed")
        pieces = process.process_rig("hero", source_root, output, report, PALETTE)
        self.assertEqual(report.error_count(), 0, report.text())
        self.assertEqual(pieces["shin"], {"origin": "code"})
        self.assertEqual(pieces["head"]["origin"], "ai")
        self.assertEqual(pieces["head"]["pivot"], [4, 8])
        material = np.asarray(Image.open(os.path.join(output, "hero", "parts", "head.png")))
        normal = np.asarray(Image.open(os.path.join(output, "hero", "parts", "head_n.png")))
        self.assertEqual(material.shape, (8, 8, 4))
        self.assertEqual(normal.shape, (8, 8, 4))
        eye = material[4, 5]
        self.assertEqual(int(round(eye[1] / 255 * 7)), palettes.SLOT_INDEX["eyes"])
        self.assertTrue(np.array_equal(material[..., 3] > 0, normal[..., 3] > 0))
        flat = normal[normal[..., 3] > 0]
        self.assertGreater(np.unique(flat[:, :2], axis=0).shape[0], 1, "the silhouette bevel bends the normal")

    def test_rig_part_without_origin_is_an_error(self):
        source_root = os.path.join(self.folder, "source")
        hero = os.path.join(source_root, "hero")
        os.makedirs(hero)
        with open(os.path.join(hero, "parts.json"), "w", encoding="utf-8") as handle:
            json.dump({"frames": {}, "parts": [{"name": "head"}]}, handle)
        report = Report()
        process.process_rig("hero", source_root, os.path.join(self.folder, "processed"), report, PALETTE)
        self.assertEqual(report.files["head"]["errors"][0]["code"], "bad_origin")

    def test_material_shade_uses_the_base_tone_of_the_slot(self):
        self.assertAlmostEqual(PALETTE.shade(SLOTS["cloak"][1]), 0.5, places=3)
        self.assertGreater(PALETTE.shade(SLOTS["cloak"][2]), 0.5)
        self.assertLess(PALETTE.shade(SLOTS["cloak"][0]), 0.5)

    def test_palette_document_is_parsed_and_exported_to_gpl(self):
        guardian = palettes.load("guardian")
        self.assertEqual(guardian.slots["cloak"][2], (0x6b, 0x5a, 0x48))
        self.assertEqual(len(guardian.colors()), 21)
        self.assertEqual(guardian.base_color("cloak"), (0x6b, 0x5a, 0x48), "a fourth, darker tone keeps the base")
        self.assertEqual(guardian.base_color("leather"), (0x3a, 0x2c, 0x22))
        self.assertEqual(guardian.blade, (0x7f, 0xe4, 0xff))
        path = os.path.join(self.folder, "guardian.gpl")
        palettes.write_gpl(guardian, path)
        with open(path, encoding="utf-8") as handle:
            lines = handle.read().splitlines()
        self.assertEqual(lines[0], "GIMP Palette")
        self.assertEqual(len([line for line in lines if "\t" in line]), 21)

    def test_every_fighter_palette_loads(self):
        for identifier in palettes.TITLES:
            self.assertGreaterEqual(len(palettes.load(identifier).colors()), 8, identifier)

    def test_atlas_and_sheet_are_deterministic(self):
        names = []
        for index in range(5):
            image = np.zeros((16, 16, 4), np.uint8)
            image[index, index] = (255, 255, 255, 255)
            names.append(self.source(image, f"icon_{index}.png"))
        first = os.path.join(self.folder, "a.png")
        second = os.path.join(self.folder, "b.png")
        placed = atlas.build_atlas(names, first, first + ".json", 40, 1)
        atlas.build_atlas(list(reversed(names)), second, second + ".json", 40, 1)
        with open(first, "rb") as a, open(second, "rb") as b:
            self.assertEqual(a.read(), b.read())
        self.assertEqual(len(placed), 5)
        sheet = os.path.join(self.folder, "sheet.png")
        atlas.build_spritesheet(names, sheet, 2)
        self.assertEqual(Image.open(sheet).size, (32, 48))


if __name__ == "__main__":
    unittest.main()
