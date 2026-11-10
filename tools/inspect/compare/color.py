import json
import math
import os
import re

import numpy as np
from PIL import Image

import masks
import palettes

SLOTS = ("cloak", "body", "trim", "skin", "hair", "metal", "leather", "eyes")
METAL = SLOTS.index("metal")
EYES = SLOTS.index("eyes")
HEAD_MARGIN = 6
METAL_SKIN_NEIGHBORS = 2
EYE_OFFSET = np.array([6.0, -15.3])
EFFECTS = "data/balance/effects_config"
FRAME_PIVOT = re.compile(r'id = &"(\w+)"\s*\ntexture = [^\n]*\nnormal = [^\n]*\npivot = Vector2\(([-\d.]+), ([-\d.]+)\)')
SNAP_SHIFTS = [np.array(shift, float) for shift in np.ndindex(3, 3, 3, 3)]
SNAP_SHIFTS = sorted((shift - 1 for shift in SNAP_SHIFTS), key=lambda shift: (np.abs(shift).sum(), tuple(shift)))
WHITE = np.array([0.95047, 1.0, 1.08883])
SRGB_TO_XYZ = np.array([[0.4124, 0.3576, 0.1805], [0.2126, 0.7152, 0.0722], [0.0193, 0.1192, 0.9505]])


def lab(rgb):
    linear = np.asarray(rgb, np.float64) / 255.0
    linear = np.where(linear > 0.04045, ((linear + 0.055) / 1.055) ** 2.4, linear / 12.92)
    xyz = linear @ SRGB_TO_XYZ.T / WHITE
    f = np.where(xyz > 216 / 24389, np.cbrt(xyz), (24389 / 27 * xyz + 16) / 116)
    return np.stack([116 * f[..., 1] - 16, 500 * (f[..., 0] - f[..., 1]), 200 * (f[..., 1] - f[..., 2])], -1)


def delta_e(first, second):
    return np.linalg.norm(lab(first) - lab(second), axis=-1)


def texture(data):
    return np.asarray(Image.open(os.path.join(masks.ROOT, data["texture"].replace("res://", ""))).convert("RGBA"), np.uint8)


def snapped_quad(data, size):
    t = data["native_to_texel"]
    to_texel = np.array([[t[0], t[2]], [t[1], t[3]]])
    to_native = np.linalg.inv(to_texel)
    offset = np.array(data["offset"])
    origin = np.floor(to_native @ (-offset - np.array(t[4:6])) + 0.5)
    corner = np.floor(offset + 0.5)
    first = np.floor(origin + to_native @ corner + 0.5)
    second = np.floor(origin + to_native @ (corner + size) + 0.5)
    return first, second


def texels(first, second, size, xs, ys):
    u = (xs + 0.5 - first[0]) / (second[0] - first[0]) * size[0]
    v = (ys + 0.5 - first[1]) / (second[1] - first[1]) * size[1]
    return np.floor(u).astype(int), np.floor(v).astype(int)


def consistency(rendered, texel):
    if not len(texel):
        return 0.0
    code = (texel[:, 0].astype(np.int64) << 16) | (texel[:, 1].astype(np.int64) << 8) | texel[:, 2]
    color = (rendered[:, 0].astype(np.int64) << 16) | (rendered[:, 1].astype(np.int64) << 8) | rendered[:, 2]
    pairs, counts = np.unique(np.stack([code, color], 1), axis=0, return_counts=True)
    best = {}
    for (key, _), count in zip(pairs, counts):
        best[key] = max(best.get(key, 0), count)
    return sum(best.values()) / len(texel)


def _lookup(image, source, first, second, xs, ys):
    size = np.array([source.shape[1], source.shape[0]], float)
    tx, ty = texels(first, second, size, xs, ys)
    inside = (tx >= 0) & (ty >= 0) & (tx < source.shape[1]) & (ty < source.shape[0])
    xs, ys, tx, ty = xs[inside], ys[inside], tx[inside], ty[inside]
    opaque = source[ty, tx, 3] > 0
    xs, ys, tx, ty = xs[opaque], ys[opaque], tx[opaque], ty[opaque]
    return image[ys, xs, :3], source[ty, tx], ys, ty, xs, tx


def sampled(folder, data):
    image = masks.load(folder, data["files"]["frame"])
    source = texture(data)
    ys, xs = np.nonzero(masks.coverage(image))
    size = np.array([source.shape[1], source.shape[0]], float)
    first, second = snapped_quad(data, size)
    best = None
    for shift in SNAP_SHIFTS:
        found = _lookup(image, source, first + shift[:2], second + shift[2:], xs, ys)
        score = (consistency(found[0], found[1]), len(found[0]))
        if best is None or score > best[0]:
            best = (score, found)
    (score, matched), found = best
    return found, {"consistency": round(score, 4), "matched": round(matched / max(len(xs), 1), 4)}


def slot_of(texel):
    return np.clip(np.round(texel[..., 1] / 255.0 * 7).astype(int), 0, 7)


def tone_table(palette):
    table = {}
    for slot, tones in palette.slots.items():
        shades = np.array([palette.shade(tone) for tone in tones])
        table[SLOTS.index(slot)] = (np.array(tones, np.float64), shades)
    return table


def region_delta_e(rendered, texel, palette):
    slots = slot_of(texel)
    shade = texel[:, 0] / 255.0
    result = {}
    for slot, (tones, shades) in tone_table(palette).items():
        chosen = slots == slot
        if slot == EYES or not chosen.any():
            continue
        intended = tones[np.abs(shade[chosen][:, None] - shades[None, :]).argmin(1)]
        values = delta_e(intended, rendered[chosen].astype(np.float64))
        result[SLOTS[slot]] = {"max": round(float(values.max()), 1), "mean": round(float(values.mean()), 1), "pixels": int(chosen.sum())}
    return result


def line_counts(rows_rendered, rows_texture, columns_rendered, columns_texture, source):
    used_rows = np.nonzero((source[..., 3] > 0).any(axis=1))[0]
    used_columns = np.nonzero((source[..., 3] > 0).any(axis=0))[0]
    return {"rows": _lines(rows_rendered, rows_texture, used_rows), "columns": _lines(columns_rendered, columns_texture, used_columns)}


def _lines(rendered, texture_lines, used):
    pairs = np.unique(np.stack([rendered, texture_lines], 1), axis=0)
    hits = np.bincount(pairs[:, 1], minlength=int(used.max()) + 1)[used]
    return {"texture": int(used.size), "rendered": int(np.unique(rendered).size), "doubled": int((hits > 1).sum()), "dropped": int((hits == 0).sum())}


def _tres(path):
    with open(os.path.join(masks.ROOT, path), encoding="utf-8") as handle:
        return handle.read()


def _art_path(character):
    text = _tres(f"data/characters/{character}/{character}.tres")
    resource = re.search(r'^art = ExtResource\("([^"]+)"\)', text, re.M).group(1)
    return re.search(r'path="res://([^"]+)" id="' + re.escape(resource) + '"', text).group(1)


def _units_per_pixel():
    found = re.search(r"^units_per_pixel = ([0-9.]+)", _tres(EFFECTS + ".tres"), re.M)
    found = found or re.search(r"var units_per_pixel: float = ([0-9.]+)", _tres(EFFECTS + ".gd"))
    return float(found.group(1))


def _pivots(character):
    text = _tres(f"assets/characters/{character}_drawn/body_frames.tres")
    return {name: np.array([float(x), float(y)]) for name, x, y in FRAME_PIVOT.findall(text)}


def reference_heads(character):
    head_size = float(re.search(r'"head": ([0-9.]+)', _tres(_art_path(character))).group(1)) / _units_per_pixel()
    heads = {}
    for name, pivot in _pivots(character).items():
        path = os.path.join(masks.ROOT, "art", "reference", character, "poses", f"{name}_layout.json")
        if not os.path.exists(path):
            continue
        with open(path, encoding="utf-8") as handle:
            layout = json.load(handle)
        bones = layout["bones"]
        neck = np.array(bones["head"]["at"]) - np.array(bones["pelvis"]["at"]) + pivot
        angle = bones["head"]["angle"]
        rotation = np.array([[math.cos(angle), -math.sin(angle)], [math.sin(angle), math.cos(angle)]])
        eye = neck + rotation @ (EYE_OFFSET * np.array([layout["facing"], 1.0]) * head_size)
        heads[name] = (neck, eye)
    return heads


def head_box(neck, eye):
    left = int(math.floor(min(neck[0], eye[0]) - HEAD_MARGIN))
    right = int(math.ceil(max(neck[0], eye[0]) + HEAD_MARGIN))
    return max(left, 0), max(int(math.floor(eye[1] - HEAD_MARGIN)), 0), max(right, 0), max(int(math.ceil(neck[1])), 0)


def skin_neighbors(slots):
    skin = np.pad(slots == SLOTS.index("skin"), 1)
    return sum(np.roll(np.roll(skin, dy, 0), dx, 1) for dy in (-1, 0, 1) for dx in (-1, 0, 1) if dy or dx)[1:-1, 1:-1]


def face_counts(character):
    frames = {}
    for name, (neck, eye) in reference_heads(character).items():
        source = np.asarray(Image.open(os.path.join(masks.ROOT, "assets", "characters", f"{character}_drawn", "frames", f"{name}.png")).convert("RGBA"), np.uint8)
        opaque = source[..., 3] > 0
        slots = np.where(opaque, slot_of(source), -1)
        left, top, right, bottom = head_box(neck, eye)
        crop = slots[top:bottom, left:right]
        inside_skin = ((slots == METAL) & (skin_neighbors(slots) >= METAL_SKIN_NEIGHBORS))[top:bottom, left:right]
        frames[name] = {
            "box": [left, top, right, bottom],
            "slots": {SLOTS[slot]: int((crop == slot).sum()) for slot in range(8) if (crop == slot).any()},
            "metal_in_face": int(inside_skin.sum()),
            "emissive": int(((source[..., 2] > 0) & opaque)[top:bottom, left:right].sum()),
        }
    return frames


def painted_eye(texel, xs, ys):
    eyes = slot_of(texel) == EYES
    if not eyes.any():
        return None
    return np.array([xs[eyes].mean() + 0.5, ys[eyes].mean() + 0.5])


def eye_offset(painted, rig_eye):
    if painted is None or rig_eye is None:
        return None
    return round(float(np.linalg.norm(painted - np.asarray(rig_eye, float))), 2)


def measure(folder, entry):
    data = entry.get("leftovers")
    if not data or "native_to_texel" not in data:
        return None
    (rendered, texel, ys, ty, xs, tx), mapping = sampled(folder, data)
    source = texture(data)
    return {
        "frame": entry.get("frame"),
        "mapping": mapping,
        "delta_e": region_delta_e(rendered, texel, palettes.load(entry["id"])),
        "lines": line_counts(ys, ty, xs, tx, source),
        "eye_offset": eye_offset(painted_eye(texel, xs, ys), entry.get("eye")),
    }
