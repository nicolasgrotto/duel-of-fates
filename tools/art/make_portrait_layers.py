"""Layered protagonist portrait: mannequin, provisional layers and slot-coded build.

Commands:
  mannequin    writes the reference bust, the anchors and one mask per layer to art/reference/protagonist/portrait/
  provisional  writes simple coded layers to art/source/protagonist/portrait_provisional/ (magenta background)
  build        reads art/source/protagonist/portrait/ (or --source), writes assets/ui/portraits/protagonist/
  --verify     builds twice and compares hashes
"""
import argparse
import hashlib
import json
import re
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
REFERENCE = ROOT / "art" / "reference" / "protagonist" / "portrait"
SOURCE = ROOT / "art" / "source" / "protagonist" / "portrait"
PROVISIONAL = ROOT / "art" / "source" / "protagonist" / "portrait_provisional"
TARGET = ROOT / "assets" / "ui" / "portraits" / "protagonist"
OUTFITS = ROOT / "data" / "story" / "outfits"
GRID = 64
CANVAS = 1024
SCALE = CANVAS // GRID
MAGENTA = np.array([255.0, 0.0, 255.0])
CHROMA_TOLERANCE = 72.0
MIN_CONTAINMENT = 0.95
SHADE_STEP = 0.125
SLOTS = {"cloak": 0, "body": 1, "trim": 2, "skin": 3, "hair": 4, "metal": 5, "leather": 6, "eyes": 7}
KEY_SKIN = (196, 147, 108)
KEY_HAIR = (90, 61, 38)
OUTFIT_IDS = ["wanderer", "watcher", "pilgrim", "plate", "layered", "scout", "noble", "ash", "duelist", "desert", "sentry"]
HAIR_STYLES = ["hair_short", "hair_mid_wavy", "hair_wavy", "hair_long", "hair_ponytail", "hair_bun", "hair_bob", "hair_long_straight", "hair_braid", "hair_high_ponytail", "hair_side_bangs"]
BEARD_STYLES = ["beard_short", "beard_full", "beard_long", "beard_mustache"]
ANCHORS = {"head_top": [32, 8], "eye_line": [32, 24], "chin": [32, 38], "neck_base": [32, 46], "shoulder_left": [6, 52], "shoulder_right": [58, 52]}


def layer_names():
    return ["base"] + [f"outfit_{name}" for name in OUTFIT_IDS] + HAIR_STYLES + BEARD_STYLES


def outfit_data(name):
    text = (OUTFITS / f"{name}.tres").read_text(encoding="utf-8")
    values = [float(v) for v in re.search(r"colors = PackedColorArray\(([^)]*)\)", text).group(1).split(",")]
    colors = [tuple(round(values[i + c] * 255) for c in range(3)) for i in range(0, len(values), 4)]
    parts = re.search(r"show_parts = PackedStringArray\(([^)]*)\)", text)
    shown = re.findall(r'"([^"]+)"', parts.group(1)) if parts else []
    return colors, shown


def key_slots(layer):
    if layer == "base":
        return {SLOTS["skin"]: KEY_SKIN}
    if layer.startswith("hair_") or layer.startswith("beard_"):
        return {SLOTS["hair"]: KEY_HAIR}
    colors, _ = outfit_data(layer[len("outfit_"):])
    return {SLOTS[name]: colors[SLOTS[name]] for name in ("cloak", "body", "trim", "metal", "leather")}


def grid():
    ys, xs = np.mgrid[0:GRID, 0:GRID]
    return ys + 0.5, xs + 0.5


def ellipse(cx, cy, rx, ry):
    ys, xs = grid()
    return ((xs - cx) / rx) ** 2 + ((ys - cy) / ry) ** 2 <= 1.0


def rect(x0, y0, x1, y1):
    ys, xs = grid()
    return (xs >= x0) & (xs < x1) & (ys >= y0) & (ys < y1)


def shoulders():
    ys, xs = grid()
    half = 10 + (ys - 44) * 2.6
    return (ys >= 44) & (np.abs(xs - 32) <= half)


def head():
    return ellipse(32, 23, 11, 15)


def face():
    return ellipse(32, 26, 8, 12)


def masks():
    head_area = head()
    return {
        "base": head_area | rect(27, 34, 37, 48) | shoulders(),
        "outfit": (rect(0, 36, GRID, GRID) | ellipse(32, 22, 17, 20)) & ~(ellipse(32, 27, 7, 10) & rect(0, 0, GRID, 29)),
        "hair": (ellipse(32, 20, 17, 18) | rect(16, 0, 48, 20) | rect(14, 20, 50, 60)) & ~(face() & rect(0, 23, GRID, GRID)),
        "beard": rect(19, 26, 45, 50) & ~rect(0, 0, GRID, 27),
    }


def mask_for(layer):
    if layer == "base":
        return masks()["base"]
    if layer.startswith("outfit_"):
        return masks()["outfit"]
    if layer.startswith("hair_"):
        return masks()["hair"]
    return masks()["beard"]


def shaded(shape, color, light=1.0):
    ys, _ = grid()
    tone = np.where(ys < 30, light * 1.12, light)
    out = np.zeros((GRID, GRID, 4), dtype=np.float32)
    for channel in range(3):
        out[..., channel] = np.where(shape, np.clip(color[channel] * tone, 0, 255), 0)
    out[..., 3] = np.where(shape, 255, 0)
    return out


def paint(canvas, shape, color, light=1.0):
    layer = shaded(shape, color, light)
    keep = layer[..., 3] > 0
    canvas[keep] = layer[keep]


def provisional_base():
    canvas = np.zeros((GRID, GRID, 4), dtype=np.float32)
    paint(canvas, shoulders() | rect(27, 34, 37, 48), KEY_SKIN, 0.8)
    paint(canvas, head(), KEY_SKIN)
    paint(canvas, rect(26, 23, 30, 25) | rect(34, 23, 38, 25), KEY_SKIN, 0.35)
    paint(canvas, rect(30, 32, 34, 33), KEY_SKIN, 0.6)
    return canvas


def provisional_outfit(name):
    colors, shown = outfit_data(name)
    canvas = np.zeros((GRID, GRID, 4), dtype=np.float32)
    torso = shoulders() & rect(0, 47, GRID, GRID)
    if "cape" in shown:
        paint(canvas, shoulders() & ~rect(18, 0, 46, GRID), colors[SLOTS["cloak"]])
        paint(canvas, torso & rect(12, 0, 52, GRID), colors[SLOTS["body"]])
    else:
        paint(canvas, torso, colors[SLOTS["body"]])
    paint(canvas, rect(31, 48, 33, GRID), colors[SLOTS["trim"]])
    if "pad" in shown:
        paint(canvas, ellipse(14, 52, 7, 4) | ellipse(50, 52, 7, 4), colors[SLOTS["metal"]])
    if "plate" in shown:
        paint(canvas, rect(22, 50, 42, 60), colors[SLOTS["metal"]], 1.1)
    if "collar" in shown:
        paint(canvas, rect(25, 42, 39, 48), colors[SLOTS["trim"]])
    if "neckerchief" in shown:
        paint(canvas, rect(26, 43, 38, 49), colors[SLOTS["leather"]])
    if "hood" in shown:
        paint(canvas, ellipse(32, 22, 16, 19) & ~ellipse(32, 27, 9, 12), colors[SLOTS["cloak"]], 0.9)
    if "mask" in shown:
        paint(canvas, rect(24, 29, 40, 38) & ellipse(32, 27, 9, 12), colors[SLOTS["leather"]])
    return canvas


HAIR_SHAPES = {
    "hair_short": lambda: ellipse(32, 17, 12, 9) & ~rect(0, 19, GRID, GRID),
    "hair_mid_wavy": lambda: (ellipse(32, 18, 13, 10) | rect(19, 18, 23, 34) | rect(41, 18, 45, 34)) & ~(face() & rect(0, 21, GRID, GRID)),
    "hair_wavy": lambda: (ellipse(32, 18, 14, 11) | rect(17, 18, 22, 42) | rect(42, 18, 47, 42)) & ~(face() & rect(0, 21, GRID, GRID)),
    "hair_long": lambda: (ellipse(32, 18, 14, 11) | rect(17, 18, 22, 56) | rect(42, 18, 47, 56)) & ~(face() & rect(0, 21, GRID, GRID)),
    "hair_ponytail": lambda: (ellipse(32, 17, 12, 9) | rect(43, 16, 48, 40)) & ~rect(0, 19, 43, GRID),
    "hair_bun": lambda: ellipse(32, 17, 12, 9) & ~rect(0, 19, GRID, GRID) | ellipse(32, 7, 5, 4),
    "hair_bob": lambda: (ellipse(32, 18, 14, 11) | rect(18, 18, 22, 36) | rect(42, 18, 46, 36)) & ~(face() & rect(0, 21, GRID, GRID)),
    "hair_long_straight": lambda: (ellipse(32, 18, 13, 10) | rect(18, 18, 21, 58) | rect(43, 18, 46, 58)) & ~(face() & rect(0, 21, GRID, GRID)),
    "hair_braid": lambda: (ellipse(32, 17, 12, 9) & ~rect(0, 19, GRID, GRID)) | rect(44, 18, 47, 50),
    "hair_high_ponytail": lambda: (ellipse(32, 17, 12, 9) & ~rect(0, 19, GRID, GRID)) | ellipse(40, 6, 5, 3) | rect(43, 6, 47, 30),
    "hair_side_bangs": lambda: (ellipse(32, 17, 12, 9) & ~rect(0, 19, GRID, GRID)) | (rect(21, 17, 31, 23) & head()),
}
BEARD_SHAPES = {
    "beard_short": lambda: ellipse(32, 31, 10, 9) & ~ellipse(32, 27, 6, 7) & rect(0, 28, GRID, GRID),
    "beard_full": lambda: ellipse(32, 32, 11, 11) & ~ellipse(32, 26, 6, 6) & rect(0, 27, GRID, GRID),
    "beard_long": lambda: (ellipse(32, 33, 11, 11) | ellipse(32, 42, 7, 7)) & ~ellipse(32, 26, 6, 6) & rect(0, 27, GRID, GRID),
    "beard_mustache": lambda: rect(28, 30, 36, 32),
}


def provisional(layer):
    if layer == "base":
        canvas = provisional_base()
    elif layer.startswith("outfit_"):
        canvas = provisional_outfit(layer[len("outfit_"):])
    else:
        shape = HAIR_SHAPES.get(layer) or BEARD_SHAPES[layer]
        canvas = np.zeros((GRID, GRID, 4), dtype=np.float32)
        paint(canvas, shape(), KEY_HAIR)
    big = np.repeat(np.repeat(canvas, SCALE, axis=0), SCALE, axis=1)
    out = np.zeros((CANVAS, CANVAS, 3), dtype=np.uint8)
    out[...] = MAGENTA.astype(np.uint8)
    solid = big[..., 3] > 0
    out[solid] = np.clip(big[solid][:, :3], 0, 255).astype(np.uint8)
    return out


def keyed(path):
    image = Image.open(path).convert("RGB")
    if image.width != image.height:
        raise ValueError(f"{path.name}: canvas {image.width}x{image.height}, expected a square")
    if image.size != (CANVAS, CANVAS):
        image = image.resize((CANVAS, CANVAS), Image.Resampling.NEAREST)
    rgb = np.asarray(image, dtype=np.float32)
    solid = np.linalg.norm(rgb - MAGENTA, axis=-1) >= CHROMA_TOLERANCE
    return rgb, solid


def shrink(rgb, solid):
    blocks = solid.reshape(GRID, SCALE, GRID, SCALE)
    coverage = blocks.mean(axis=(1, 3))
    weights = blocks[..., None].astype(np.float32)
    total = (rgb.reshape(GRID, SCALE, GRID, SCALE, 3) * weights).sum(axis=(1, 3))
    color = total / np.maximum(blocks.sum(axis=(1, 3))[..., None], 1)
    return color, coverage >= 0.5


def encode(color, solid, slots):
    keys = list(slots.items())
    out = np.zeros((GRID, GRID, 4), dtype=np.uint8)
    for y, x in zip(*np.nonzero(solid)):
        pixel = color[y, x]
        best = None
        for slot, key in keys:
            base = np.array(key, dtype=np.float32)
            factor = float(np.clip(np.dot(pixel, base) / max(np.dot(base, base), 1.0), 0.2, 2.0))
            residual = float(np.linalg.norm(pixel - base * factor))
            if best is None or residual < best[0]:
                best = (residual, slot, factor)
        _, slot, factor = best
        red = round(factor * 0.5 / SHADE_STEP) * SHADE_STEP
        out[y, x] = (round(min(red, 1.0) * 255), round(slot / 7 * 255), 0, 255)
    return out


def build_layer(path, layer):
    rgb, solid = keyed(path)
    color, small = shrink(rgb, solid)
    image = encode(color, small, key_slots(layer))
    allowed = mask_for(layer)
    drawn = image[..., 3] > 0
    inside = float((drawn & allowed).sum()) / max(int(drawn.sum()), 1)
    union = float((drawn | allowed).sum())
    iou = float((drawn & allowed).sum()) / max(union, 1.0)
    return image, inside, iou


def build(source, target):
    target.mkdir(parents=True, exist_ok=True)
    report = {}
    failures = []
    for layer in layer_names():
        path = source / f"{layer}.png"
        if not path.exists():
            failures.append(f"{layer}: fonte ausente")
            continue
        image, inside, iou = build_layer(path, layer)
        if inside < MIN_CONTAINMENT:
            failures.append(f"{layer}: {inside:.3f} dentro da máscara (mínimo {MIN_CONTAINMENT})")
        Image.fromarray(image, "RGBA").save(target / f"{layer}.png")
        report[layer] = {"inside": round(inside, 4), "iou": round(iou, 4), "sha256": hashlib.sha256(image.tobytes()).hexdigest()}
    return report, failures


def write_mannequin():
    REFERENCE.mkdir(parents=True, exist_ok=True)
    base = provisional_base()
    neutral = np.zeros((GRID, GRID, 4), dtype=np.uint8)
    lum = base[..., :3].mean(axis=-1)
    neutral[..., 0] = neutral[..., 1] = neutral[..., 2] = np.clip(lum, 0, 255).astype(np.uint8)
    neutral[..., 3] = base[..., 3].astype(np.uint8)
    Image.fromarray(np.repeat(np.repeat(neutral, SCALE, axis=0), SCALE, axis=1), "RGBA").save(REFERENCE / "bust_1024.png")
    Image.fromarray(neutral, "RGBA").save(REFERENCE / "bust_64.png")
    for name, area in masks().items():
        image = np.where(area, 255, 0).astype(np.uint8)
        Image.fromarray(image, "L").save(REFERENCE / f"mask_{name}_64.png")
        Image.fromarray(np.repeat(np.repeat(image, SCALE, axis=0), SCALE, axis=1), "L").save(REFERENCE / f"mask_{name}_1024.png")
    layout = {
        "grid": GRID, "canvas": CANVAS, "scale": SCALE, "background": "#FF00FF",
        "anchors_grid": ANCHORS, "anchors_canvas": {k: [v[0] * SCALE, v[1] * SCALE] for k, v in ANCHORS.items()},
        "order": ["base", "beard", "outfit", "hair"],
        "layers": layer_names(),
        "keys": {"skin": "#%02x%02x%02x" % KEY_SKIN, "hair": "#%02x%02x%02x" % KEY_HAIR, "outfit": "colors of data/story/outfits/<id>.tres: cloak, body, trim, metal, leather"},
        "masks": {name: f"mask_{name}_64.png" for name in masks()},
        "min_inside_mask": MIN_CONTAINMENT,
    }
    (REFERENCE / "layout.json").write_text(json.dumps(layout, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")


def write_provisional():
    PROVISIONAL.mkdir(parents=True, exist_ok=True)
    for layer in layer_names():
        Image.fromarray(provisional(layer), "RGB").save(PROVISIONAL / f"{layer}.png")


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("command", choices=["mannequin", "provisional", "build"])
    parser.add_argument("--source", type=Path, default=SOURCE)
    parser.add_argument("--target", type=Path, default=TARGET)
    parser.add_argument("--verify", action="store_true")
    args = parser.parse_args()
    if args.command == "mannequin":
        write_mannequin()
        print(f"manequim em {REFERENCE}")
        return
    if args.command == "provisional":
        write_provisional()
        print(f"{len(layer_names())} camadas provisórias em {PROVISIONAL}")
        return
    report, failures = build(args.source, args.target)
    if args.verify:
        again, _ = build(args.source, args.target)
        if {k: v["sha256"] for k, v in again.items()} != {k: v["sha256"] for k, v in report.items()}:
            failures.append("duas execuções diferentes")
    (args.target / "manifest.json").write_text(json.dumps(report, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    for line in failures:
        print("ERRO", line)
    print(f"{len(report)} camadas em {args.target}; {len(failures)} erro(s)")
    raise SystemExit(1 if failures else 0)


if __name__ == "__main__":
    main()
