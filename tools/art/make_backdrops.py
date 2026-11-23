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


def quantize_visible(color, mask, tones):
    visible = np.clip(color[mask], 0, 255).astype(np.uint8)
    sample = Image.fromarray(visible.reshape(1, -1, 3), "RGB")
    palette = sample.quantize(colors=tones, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
    pixels = Image.fromarray(np.clip(color, 0, 255).astype(np.uint8), "RGB")
    return np.asarray(pixels.quantize(palette=palette, dither=Image.Dither.NONE).convert("RGB"), dtype=np.uint8)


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
DRAWN_ARENAS = {
    "flooded_sanctuary": ("mid_02", "near_01"),
    "crystal_mine": ("mid_01", "near_01"),
    "neon_rooftop": ("mid_02", "near_02"),
    "orbital_ring": ("mid_01", "near_01"),
    "luminous_forest": ("mid_01", "near_01"),
    "glass_salt_flats": ("mid_01", "near_01"),
    "skyborne_deck": ("mid_01", "near_01"),
    "snowbound_peak": ("mid_01", "near_01"),
    "eclipse_citadel": ("mid_01", "near_01"),
    "magma_forge": ("mid_01", "near_01"),
    "training_platform": ("mid_01", "near_01"),
}
DRAWN_SIZE = (1037, 583)
DRAWN_EXTEND = 300
DRAWN_SPECS = {
    "mid": {"tones": 5, "dim": 1.0, "opaque": False, "visible_palette": True, "luma": 58.0, "size": DRAWN_SIZE, "extend_top": DRAWN_EXTEND},
    "near": {"tones": 6, "dim": 1.0, "opaque": False, "visible_palette": True, "luma": 52.0, "size": DRAWN_SIZE, "extend_top": DRAWN_EXTEND},
}
DRAWN_LUMA = {"magma_forge": {"mid": 30.0, "near": 28.0}}
for drawn_arena, files in DRAWN_ARENAS.items():
    ARENA_LAYERS[drawn_arena] = {name: dict(DRAWN_SPECS[name], file=f"{drawn_arena}/{file}.png") for name, file in zip(DRAWN_SPECS, files)}
    for name, luma in DRAWN_LUMA.get(drawn_arena, {}).items():
        ARENA_LAYERS[drawn_arena][name]["luma"] = luma


LUMA = np.array([0.2126, 0.7152, 0.0722])
MAX_GAIN = 3.0


def lifted(color, mask, target):
    mean = float((color[mask] @ LUMA).mean())
    return color * min(max(target / max(mean, 1.0), 1.0), MAX_GAIN)


def build_arena(arena, name, spec):
    size = spec.get("size", ARENA_SIZE)
    color, alpha = reduce(Image.open(ARENA_SOURCE / spec["file"]), size)
    mask = np.ones(alpha.shape, dtype=bool) if spec["opaque"] else alpha >= ALPHA_CUT
    if "luma" in spec:
        color = lifted(color, mask, spec["luma"])
    reduce_tones = quantize_visible if spec.get("visible_palette") else quantize
    flat = reduce_tones(color * spec["dim"], mask, spec["tones"])
    out = np.zeros((size[1], size[0], 4), dtype=np.uint8)
    out[..., :3] = flat
    out[..., 3] = np.where(mask, 255, 0)
    if spec.get("extend_top"):
        out = np.concatenate([np.repeat(out[:1], spec["extend_top"], axis=0), out], axis=0)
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
            print(f"{arena}/{name}: {layer.shape[1]}x{layer.shape[0]}, {colors} cores")


if __name__ == "__main__":
    main()
