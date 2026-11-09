from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "art" / "source" / "backgrounds" / "menu"
TARGET = ROOT / "assets" / "ui" / "menu"
SIZE = (704, 396)
LAYERS = {
    "sky": {"file": "sky_01.png", "tones": 6, "dim": 1.0, "opaque": True},
    "nebula": {"file": "nebula_01.png", "tones": 5, "dim": 0.85, "opaque": False},
    "stars": {"file": "stars_near_01.png", "tones": 4, "dim": 1.0, "opaque": False},
}
ALPHA_CUT = 128


def reduce(image, size):
    rgba = np.asarray(image.convert("RGBA"), dtype=np.float32)
    alpha = rgba[..., 3:4] / 255.0
    premultiplied = Image.fromarray(np.concatenate([rgba[..., :3] * alpha, rgba[..., 3:4]], axis=-1).astype(np.uint8), "RGBA")
    small = np.asarray(premultiplied.resize(size, Image.BOX), dtype=np.float32)
    coverage = small[..., 3:4] / 255.0
    color = np.where(coverage > 0.0, small[..., :3] / np.maximum(coverage, 1e-6), 0.0)
    return color, small[..., 3]


def quantize(color, mask, tones):
    pixels = Image.fromarray(np.clip(color, 0, 255).astype(np.uint8), "RGB")
    palette = pixels.quantize(colors=tones, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
    return np.asarray(palette.convert("RGB"), dtype=np.uint8)


def build(name, spec):
    color, alpha = reduce(Image.open(SOURCE / spec["file"]), SIZE)
    mask = np.ones(alpha.shape, dtype=bool) if spec["opaque"] else alpha >= ALPHA_CUT
    flat = quantize(color * spec["dim"], mask, spec["tones"])
    out = np.zeros((SIZE[1], SIZE[0], 4), dtype=np.uint8)
    out[..., :3] = flat
    out[..., 3] = np.where(mask, 255, 0)
    TARGET.mkdir(parents=True, exist_ok=True)
    Image.fromarray(out, "RGBA").save(TARGET / f"{name}.png")
    return out


ARENA_SOURCE = ROOT / "art" / "source" / "backgrounds" / "arenas"
ARENA_TARGET = ROOT / "assets" / "arenas"
ARENA_SIZE = (1114, 627)
ARENA_LAYERS = {
    "refinery_platform": {
        "abyss": {"file": "refinery/abyss_01.png", "tones": 6, "dim": 1.0, "opaque": True},
        "pillars": {"file": "refinery/pillars_far_01.png", "tones": 5, "dim": 0.9, "opaque": False},
        "supports": {"file": "refinery/supports_mid_01.png", "tones": 6, "dim": 1.0, "opaque": False},
    },
}


def build_arena(arena, name, spec):
    color, alpha = reduce(Image.open(ARENA_SOURCE / spec["file"]), ARENA_SIZE)
    mask = np.ones(alpha.shape, dtype=bool) if spec["opaque"] else alpha >= ALPHA_CUT
    flat = quantize(color * spec["dim"], mask, spec["tones"])
    out = np.zeros((ARENA_SIZE[1], ARENA_SIZE[0], 4), dtype=np.uint8)
    out[..., :3] = flat
    out[..., 3] = np.where(mask, 255, 0)
    folder = ARENA_TARGET / arena
    folder.mkdir(parents=True, exist_ok=True)
    Image.fromarray(out, "RGBA").save(folder / f"{name}.png")
    return out


def main():
    for name, spec in LAYERS.items():
        layer = build(name, spec)
        colors = len({tuple(pixel) for pixel in layer[layer[..., 3] > 0][..., :3]})
        print(f"{name}: {SIZE[0]}x{SIZE[1]}, {colors} cores")
    for arena, layers in ARENA_LAYERS.items():
        for name, spec in layers.items():
            layer = build_arena(arena, name, spec)
            colors = len({tuple(pixel) for pixel in layer[layer[..., 3] > 0][..., :3]})
            print(f"{arena}/{name}: {ARENA_SIZE[0]}x{ARENA_SIZE[1]}, {colors} cores")


if __name__ == "__main__":
    main()
