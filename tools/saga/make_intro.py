"""Saga intro boards (AT-93): copies the approved 704 x 396 layers of the AT-77 lot to assets/saga/intro/<path>/ and writes
data/cutscenes/intro_<path>.tres from the intro script in content/SAGA.md. Two runs give the same files.

    python tools/saga/make_intro.py [--check]
"""
import argparse
import hashlib
import os
import re
import sys

import numpy as np
from PIL import Image

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
LOT = os.path.join(ROOT, "art", "source", "saga_intro", "g7", "lote_30_11")
ASSETS = os.path.join(ROOT, "assets", "saga", "intro")
CUTSCENES = os.path.join(ROOT, "data", "cutscenes")
SAGA = os.path.join(ROOT, "content", "SAGA.md")
PATHS = ("aurora", "eclipse")
LAYERS = ("far", "middle", "front")
PARALLAX = "0.2, 0.6, 1"
SIZE = (704, 396)
MAX_COLORS = 16
BLADE_LUMINANCE = 0.92
CAMERAS = {
    "aurora": [((-20, 0), (20, -6)), ((16, 0), (-16, 0)), ((0, 8), (0, -8)), ((-12, 4), (12, -4)), ((18, 0), (-6, 0)), ((0, 6), (0, -6))],
    "eclipse": [((-20, 0), (20, -6)), ((0, 8), (0, -8)), ((-18, 0), (18, 0)), ((14, 0), (-14, 0)), ((-16, 0), (8, -4)), ((0, 6), (0, -6))],
}


def durations(path):
    text = open(SAGA, encoding="utf-8").read()
    section = text[text.index(f"#### Intro · intro_{path}"):]
    rows = []
    for line in section.splitlines()[4:]:
        if not line.startswith("|"):
            break
        cells = [cell.strip() for cell in line.strip().strip("|").split("|")]
        rows.append((float(re.match(r"([\d.]+)", cells[5]).group(1)), cells[1].startswith("Letreiro")))
    return rows


def checked(source):
    image = Image.open(source).convert("RGBA")
    if image.size != SIZE:
        raise ValueError(f"{source}: {image.size}, expected {SIZE}")
    pixels = np.asarray(image)
    alpha = pixels[..., 3]
    if not np.isin(alpha, (0, 255)).all():
        raise ValueError(f"{source}: alpha with partial values")
    return image, pixels[alpha == 255][:, :3]


def board_report(path, number):
    colors = set()
    brightest = 0.0
    for layer in LAYERS:
        source = os.path.join(LOT, path, f"{path}_{number}_{layer}_704.png")
        _, opaque = checked(source)
        colors.update(map(tuple, opaque.tolist()))
        if len(opaque):
            luminance = (opaque @ np.array([0.2126, 0.7152, 0.0722])) / 255.0
            brightest = max(brightest, float(luminance.max()))
    if len(colors) > MAX_COLORS:
        raise ValueError(f"{path} {number}: {len(colors)} colors, at most {MAX_COLORS}")
    if brightest > BLADE_LUMINANCE:
        raise ValueError(f"{path} {number}: luminance {brightest:.3f} reaches a blade core")
    return {"colors": len(colors), "brightest": round(brightest, 3)}


def copy_layers(path):
    target = os.path.join(ASSETS, path)
    os.makedirs(target, exist_ok=True)
    written = []
    for number in range(1, len(CAMERAS[path]) + 1):
        for layer in LAYERS:
            image, _ = checked(os.path.join(LOT, path, f"{path}_{number}_{layer}_704.png"))
            output = os.path.join(target, f"{number}_{layer}.png")
            image.save(output, optimize=False)
            written.append(output)
    return written


def cutscene_text(path):
    seconds = durations(path)
    lines = ['[gd_resource type="Resource" script_class="CutsceneData" format=3]', "",
             '[ext_resource type="Script" path="res://data/cutscenes/cutscene_data.gd" id="data"]',
             '[ext_resource type="Script" path="res://data/cutscenes/cutscene_panel.gd" id="panel"]',
             f'[ext_resource type="Resource" path="res://data/audio/saga_intro_{path}_music.tres" id="music"]']
    for number in range(1, len(CAMERAS[path]) + 1):
        for layer in LAYERS:
            lines.append(f'[ext_resource type="Texture2D" path="res://assets/saga/intro/{path}/{number}_{layer}.png" id="p{number}_{layer}"]')
    panels = []
    for index, (start, end) in enumerate(CAMERAS[path]):
        number = index + 1
        layers = ", ".join(f'ExtResource("p{number}_{layer}")' for layer in LAYERS)
        lines += ["", f'[sub_resource type="Resource" id="panel_{number}"]', 'script = ExtResource("panel")',
                  f"layers = Array[Texture2D]([{layers}])", f"parallax = PackedFloat32Array({PARALLAX})",
                  f"camera_from = Vector2({start[0]}, {start[1]})", f"camera_to = Vector2({end[0]}, {end[1]})",
                  f"seconds = {seconds[index][0]}", f'caption_key = "SAGA_INTRO_INTRO_{path.upper()}_{number}"']
        if seconds[index][1]:
            lines.append("title = true")
        panels.append(f'SubResource("panel_{number}")')
    lines += ["", "[resource]", 'script = ExtResource("data")', f'id = &"intro_{path}"',
              f'panels = Array[ExtResource("panel")]([{", ".join(panels)}])', 'music = ExtResource("music")', f"path = {PATHS.index(path)}"]
    return "\n".join(lines) + "\n"


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--check", action="store_true", help="validate the lot without writing")
    args = parser.parse_args(argv)
    digest = hashlib.sha256()
    for path in PATHS:
        for number in range(1, len(CAMERAS[path]) + 1):
            print(path, number, board_report(path, number))
        if args.check:
            continue
        for output in copy_layers(path):
            digest.update(open(output, "rb").read())
        text = cutscene_text(path)
        digest.update(text.encode("utf-8"))
        with open(os.path.join(CUTSCENES, f"intro_{path}.tres"), "w", encoding="utf-8", newline="\n") as handle:
            handle.write(text)
    print("sha256", digest.hexdigest())
    return 0


if __name__ == "__main__":
    sys.exit(main())
