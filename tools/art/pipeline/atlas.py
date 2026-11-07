import json
import os

import numpy as np
from PIL import Image

from image_steps import save_png

DEFAULT_WIDTH = 256
DEFAULT_PADDING = 1


def build_atlas(paths, output_png, output_json, width=DEFAULT_WIDTH, padding=DEFAULT_PADDING):
    images = []
    for path in sorted(paths):
        images.append((os.path.splitext(os.path.basename(path))[0], np.asarray(Image.open(path).convert("RGBA"), np.uint8)))
    images.sort(key=lambda item: (-item[1].shape[0], item[0]))
    placed = {}
    x = y = shelf = 0
    for name, image in images:
        if image.shape[1] > width:
            raise ValueError(f"{name} is wider than the atlas")
        if x + image.shape[1] > width:
            x = 0
            y += shelf + padding
            shelf = 0
        placed[name] = (x, y, image.shape[1], image.shape[0])
        x += image.shape[1] + padding
        shelf = max(shelf, image.shape[0])
    total = y + shelf
    sheet = np.zeros((total, width, 4), np.uint8)
    lookup = dict(images)
    for name, (px, py, w, h) in placed.items():
        sheet[py:py + h, px:px + w] = lookup[name]
    save_png(sheet, output_png)
    with open(output_json, "w", encoding="utf-8", newline="\n") as handle:
        json.dump({"width": width, "height": total, "frames": {name: list(placed[name]) for name in sorted(placed)}}, handle, indent=1, sort_keys=True)
        handle.write("\n")
    return placed


def build_spritesheet(paths, output_png, columns):
    frames = [np.asarray(Image.open(path).convert("RGBA"), np.uint8) for path in paths]
    if not frames:
        raise ValueError("no frames")
    height, width = frames[0].shape[:2]
    for path, frame in zip(paths, frames):
        if frame.shape[:2] != (height, width):
            raise ValueError(f"{path} has a different size")
    rows = (len(frames) + columns - 1) // columns
    sheet = np.zeros((rows * height, columns * width, 4), np.uint8)
    for index, frame in enumerate(frames):
        row, column = index // columns, index % columns
        sheet[row * height:(row + 1) * height, column * width:(column + 1) * width] = frame
    save_png(sheet, output_png)
