from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
PORTRAIT_SOURCE = ROOT / "art" / "source" / "portraits"
ICON_SOURCE = ROOT / "art" / "source" / "icons"
PORTRAIT_TARGET = ROOT / "assets" / "ui" / "portraits"
ICON_TARGET = ROOT / "assets" / "ui" / "powers16"
PORTRAITS = ["guardian", "shadow", "bastion", "wasp", "mirror", "lance", "ember", "forge", "heron", "reaper", "echo", "corsair", "lynx", "sovereign", "elder", "foretold", "foretold_eclipse", "awakened_shadow", "holster"]
ICONS = ["absorption", "arsenal", "barrier", "choke", "drain", "focus", "fracture", "freeze", "heal", "higher_instinct", "lightning", "mass_telekinesis", "mind_twist", "pull", "repulse", "sanctuary", "singularity", "storm", "supreme_push", "throw", "wrath"]
MAGENTA = np.array([255.0, 0.0, 255.0])
CHROMA_TOLERANCE = 72.0
PORTRAIT_SIZE = 64
PORTRAIT_TONES = 24
ICON_SIZE = 16
ICON_INNER = 14
ICON_TONES = 6
OUTLINE = (5, 7, 13, 255)


def keyed(path):
    rgba = np.asarray(Image.open(path).convert("RGBA"), dtype=np.float32)
    distance = np.linalg.norm(rgba[..., :3] - MAGENTA, axis=-1)
    rgba[..., 3] = np.where(distance < CHROMA_TOLERANCE, 0.0, rgba[..., 3])
    return rgba


def crop(rgba):
    ys, xs = np.nonzero(rgba[..., 3] > 0)
    return rgba[ys.min():ys.max() + 1, xs.min():xs.max() + 1]


def shrink(rgba, size):
    alpha = rgba[..., 3:4] / 255.0
    premultiplied = np.concatenate([rgba[..., :3] * alpha, rgba[..., 3:4]], axis=-1).astype(np.uint8)
    small = np.asarray(Image.fromarray(premultiplied, "RGBA").resize(size, Image.BOX), dtype=np.float32)
    coverage = small[..., 3:4] / 255.0
    color = np.where(coverage > 0.0, small[..., :3] / np.maximum(coverage, 1e-6), 0.0)
    return color, small[..., 3] >= 128.0


def flatten(color, mask, tones):
    pixels = Image.fromarray(np.clip(color, 0, 255).astype(np.uint8), "RGB")
    reduced = np.asarray(pixels.quantize(colors=tones, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).convert("RGB"))
    out = np.zeros((mask.shape[0], mask.shape[1], 4), dtype=np.uint8)
    out[..., :3] = reduced
    out[..., 3] = np.where(mask, 255, 0)
    return out


def portrait(identifier):
    source = crop(keyed(PORTRAIT_SOURCE / f"{identifier}.png"))
    height, width = source.shape[:2]
    side = max(height, width)
    square = np.zeros((side, side, 4), dtype=np.float32)
    square[side - height:, (side - width) // 2:(side - width) // 2 + width] = source
    color, mask = shrink(square, (PORTRAIT_SIZE, PORTRAIT_SIZE))
    return flatten(color, mask, PORTRAIT_TONES)


def outline(image):
    solid = image[..., 3] > 0
    ring = np.zeros_like(solid)
    for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
        ring |= np.roll(np.roll(solid, dy, axis=0), dx, axis=1)
    ring &= ~solid
    result = image.copy()
    result[ring] = OUTLINE
    return result


def icon(identifier):
    source = crop(keyed(ICON_SOURCE / f"{identifier}.png"))
    height, width = source.shape[:2]
    scale = ICON_INNER / max(height, width)
    size = (max(1, round(width * scale)), max(1, round(height * scale)))
    color, mask = shrink(source, size)
    small = flatten(color, mask, ICON_TONES)
    canvas = np.zeros((ICON_SIZE, ICON_SIZE, 4), dtype=np.uint8)
    top = (ICON_SIZE - size[1]) // 2
    left = (ICON_SIZE - size[0]) // 2
    canvas[top:top + size[1], left:left + size[0]] = small
    return outline(canvas)


def main():
    PORTRAIT_TARGET.mkdir(parents=True, exist_ok=True)
    ICON_TARGET.mkdir(parents=True, exist_ok=True)
    for identifier in PORTRAITS:
        Image.fromarray(portrait(identifier), "RGBA").save(PORTRAIT_TARGET / f"{identifier}.png")
    for identifier in ICONS:
        Image.fromarray(icon(identifier), "RGBA").save(ICON_TARGET / f"{identifier}.png")
    print(f"{len(PORTRAITS)} retratos {PORTRAIT_SIZE}x{PORTRAIT_SIZE}, {len(ICONS)} ícones {ICON_SIZE}x{ICON_SIZE}")


if __name__ == "__main__":
    main()
