import os
import sys

import numpy as np
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
sys.path.insert(0, os.path.join(ROOT, "tools", "art", "pipeline"))
import image_steps  # noqa: E402


def load(folder, relative):
    return np.asarray(Image.open(os.path.join(folder, relative)).convert("RGBA"), np.uint8)


def coverage(image):
    return image[..., 3] > 0


def height(mask):
    rows = np.nonzero(mask.any(axis=1))[0]
    return int(rows[-1] - rows[0] + 1) if rows.size else 0


def source_path(character, frame):
    return os.path.join(ROOT, "art", "source", character, "pilot_b", f"body_{frame}.png")


def reduced_source(character, frame):
    path = source_path(character, frame)
    if not os.path.exists(path):
        return None
    keyed, _ = image_steps.remove_chroma(image_steps.load_rgba(path))
    period, offset_x, offset_y = image_steps.detect_block(keyed)
    reduced = image_steps.reduce_to_grid(keyed, period, offset_x, offset_y)
    rows = np.nonzero(coverage(reduced).any(axis=1))[0]
    columns = np.nonzero(coverage(reduced).any(axis=0))[0]
    if not rows.size:
        return None
    return reduced[rows[0]:rows[-1] + 1, columns[0]:columns[-1] + 1]
