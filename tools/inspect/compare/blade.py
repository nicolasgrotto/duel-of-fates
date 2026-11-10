import os

import numpy as np

import masks
import extract  # noqa: E402
import image_steps  # noqa: E402
import palettes  # noqa: E402

CORE_LEVEL = extract.WHITE_LEVEL
BAND = (0.2, 0.8)
REACH = 12.0
BIN = 0.5
LIT = 24
COLOR_LEVEL = 0.5
SOURCE_IMAGE = "idle_01.png"
POSE = "guard"


def axis_frame(points, first, second):
    direction = np.array(second, float) - np.array(first, float)
    length = float(np.linalg.norm(direction))
    unit = direction / length
    normal = np.array([-unit[1], unit[0]])
    offset = points - np.array(first, float)
    return offset @ unit / length, offset @ normal, length


def layers(colors, along, across, length, core, lit, area=1.0):
    band = (along >= BAND[0]) & (along <= BAND[1]) & (np.abs(across) <= REACH)
    span = length * (BAND[1] - BAND[0])
    bins = np.arange(-REACH, REACH + BIN, BIN)
    brightness = colors.max(axis=-1) / 255.0
    index = np.digitize(across[band], bins)
    profile = [round(float(brightness[band][index == step].mean()), 3) if (index == step).any() else 0.0 for step in range(1, len(bins))]
    colored = lit & ~core & (brightness >= COLOR_LEVEL)
    return {
        "length": round(span, 1),
        "core": round(float((core & band).sum()) * area / span, 2),
        "color": round(float((colored & band).sum()) * area / span, 2),
        "lit": round(float((lit & band).sum()) * area / span, 2),
        "profile": profile,
    }


def _measure(image, to_native, first, second, clear):
    scale, origin = to_native
    ys, xs = np.mgrid[0:image.shape[0], 0:image.shape[1]]
    points = (np.stack([xs.ravel() + 0.5, ys.ravel() + 0.5], 1) - origin) / scale
    colors = image.reshape(-1, 3)
    along, across, length = axis_frame(points, first, second)
    core = colors.min(axis=-1) >= CORE_LEVEL
    lit = np.abs(colors - clear).max(axis=-1) >= LIT
    return layers(colors, along, across, length, core, lit, 1.0 / scale ** 2)


def game(folder, entry):
    data = entry.get("blade")
    if not data or not data["segments"]:
        return None
    first, second = data["segments"][0]
    native = masks.load(folder, data["file"])[..., :3].astype(np.int64)
    screen = masks.load(folder, data["screen_file"])[..., :3].astype(np.int64)
    scale, _, origin_x, origin_y = data["native_to_screen"]
    return {
        "glow": data["glow"],
        "blades": len(data["segments"]),
        "native": _measure(native, (1.0, np.zeros(2)), first, second, np.array(data["clear"], np.int64)),
        "screen": _measure(screen, (scale, np.array([origin_x, origin_y])), first, second, screen[0, 0]),
    }


def frame_height(character):
    path = os.path.join(masks.ROOT, "assets", "characters", f"{character}_drawn", "frames", "guard.png")
    return masks.height(masks.coverage(masks.load(os.path.dirname(path), os.path.basename(path))))


def source(character):
    path = os.path.join(masks.ROOT, "art", "source", character, SOURCE_IMAGE)
    if not os.path.exists(path):
        return None
    keyed, _ = image_steps.remove_chroma(image_steps.load_rgba(path))
    period, offset_x, offset_y = image_steps.detect_block(keyed)
    reduced = image_steps.reduce_to_grid(keyed, period, offset_x, offset_y)
    body, _ = extract.body_only(reduced, palettes.load(character))
    blade = (reduced[..., 3] > 0) & (body[..., 3] == 0)
    ys, xs = np.nonzero(blade)
    if xs.size < 2:
        return None
    points = np.stack([xs + 0.5, ys + 0.5], 1)
    center = points.mean(axis=0)
    _, _, axes = np.linalg.svd(points - center, full_matrices=False)
    extent = (points - center) @ axes[0]
    first, second = center + axes[0] * extent.min(), center + axes[0] * extent.max()
    colors = reduced[ys, xs, :3].astype(np.int64)
    along, across, length = axis_frame(points, first, second)
    core = colors.min(axis=-1) >= CORE_LEVEL
    result = layers(colors, along, across, length, core, np.ones(len(colors), bool))
    to_game = frame_height(character) / masks.height(body[..., 3] > 0)
    result["to_game"] = round(to_game, 3)
    for name in ("core", "color", "lit"):
        result[name + "_in_game_pixels"] = round(result[name] * to_game, 2)
    return result
