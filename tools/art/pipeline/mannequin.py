import csv
import json
import math
import os

import numpy as np
from PIL import Image

import extract
import image_steps as steps

BODY_PARTS = ("torso", "head", "hair", "skirt", "cape", "thigh", "shin", "boot", "hood", "plate")
ARM_PARTS = ("upper_arm", "forearm", "hand", "hand_open")
MARGIN = 6
PREVIEW_SCALE = 6
BACKGROUND = (96, 96, 104, 255)
BACK_SHADE = 0.68
PILOT_PLAN = {"guard": 1, "attack": 3, "defense": 1, "hit": 1, "walk": 4, "dodge": 2}
REACTION_PLAN = {"force": 1, "force_toward": 1, "held": 1, "shove": 1, "guard_break": 1}


def read_index(folder):
    with open(os.path.join(folder, "poses.csv"), encoding="utf-8") as handle:
        return list(csv.DictReader(handle))


def load_layout(folder, name):
    with open(os.path.join(folder, f"{name}_layout.json"), encoding="utf-8") as handle:
        return json.load(handle)


def select(folder, plan=None):
    plan = plan or PILOT_PLAN
    rows = read_index(folder)
    by_category = {}
    for row in rows:
        by_category.setdefault(row["category"], []).append(row)
    chosen = []
    for category, count in plan.items():
        entries = by_category.get(category, [])
        if not entries:
            continue
        if category == "attack":
            startup = [row for row in entries if row["phase"] == "STARTUP"]
            active = [row for row in entries if row["phase"] == "ACTIVE"]
            recovery = [row for row in entries if row["phase"] == "RECOVERY"]
            picks = [pick for pick in (_middle(startup), active[0] if active else None, _middle(recovery)) if pick is not None]
        elif category == "walk":
            picks = _walk_cycle(folder, entries, count)
        elif category == "hit":
            picks = [_most_recoiled(folder, entries)]
        else:
            picks = [entries[int(round((len(entries) - 1) * (index + 1) / (count + 1)))] for index in range(count)]
        for number, row in enumerate(picks):
            chosen.append({"source": row["name"], "name": f"{category}_{number + 1}" if count > 1 else category, "category": category})
    return chosen


def _middle(entries):
    return entries[len(entries) // 2] if entries else None


def _stride(layout):
    bones = layout["bones"]
    return bones["thigh_front"]["angle"] - bones["thigh_back"]["angle"]


def _walk_cycle(folder, entries, count):
    strides = [_stride(load_layout(folder, row["name"])) for row in entries]
    settled = list(range(len(entries) // 3, len(entries)))
    widest = max(settled, key=lambda index: strides[index])
    narrowest = min(settled, key=lambda index: strides[index])
    first, second = sorted((widest, narrowest))
    picks = [first, (first + second) // 2, second, min(second + (second - first) // 2, len(entries) - 1)]
    return [entries[index] for index in picks[:count]]


def _most_recoiled(folder, entries):
    return min(entries, key=lambda row: load_layout(folder, row["name"])["bones"]["torso"]["angle"] * load_layout(folder, row["name"])["facing"])


def render(layout_path, root, palette, parts=BODY_PARTS):
    instances, size = extract.load_layout(layout_path, root)
    shown = [item for item in instances if item.part in parts]
    label, texel_u, texel_v = extract.texel_maps(shown, size)
    colors = {}
    image = np.zeros((size[1], size[0], 4), np.uint8)
    keep = {item.index for item in shown}
    with open(layout_path, encoding="utf-8") as handle:
        layout = json.load(handle)
    shades = [entry["shade"][0] for entry in layout["sprites"]] + [1.0] * len(layout["cloths"])
    for item in instances:
        if item.index not in keep:
            continue
        if item.part not in colors:
            colors[item.part] = extract.base_colors(steps.load_rgba(item.texture_path), palette)
        mask = label == item.index
        ys, xs = np.nonzero(mask)
        columns = np.clip(np.floor(texel_u[ys, xs]).astype(int), 0, item.size[0] - 1)
        rows = np.clip(np.floor(texel_v[ys, xs]).astype(int), 0, item.size[1] - 1)
        texels = colors[item.part][rows, columns].astype(float)
        shade = shades[item.index] if item.index < len(shades) else 1.0
        texels[:, :3] *= shade if shade < 1.0 else 1.0
        image[ys, xs] = texels.astype(np.uint8)
    return image, layout


def anchors(layout, origin):
    bones = layout["bones"]
    hilt = layout["hilt"]
    def local(point):
        return [round(point[0] - origin[0], 2), round(point[1] - origin[1], 2)]
    return {
        "pelvis": local(bones["pelvis"]["at"]),
        "shoulder_front": local(bones["shoulder_front"]["at"]),
        "shoulder_back": local(bones["shoulder_back"]["at"]),
        "hand_front": local(bones["hand_front"]["at"]),
        "hand_back": local(bones["hand_back"]["at"]),
        "hilt_from": local(hilt["from"]),
        "hilt_to": local(hilt["to"]),
        "boot_front": local(bones["boot_front"]["at"]),
        "boot_back": local(bones["boot_back"]["at"]),
        "torso_angle": round(bones["torso"]["angle"], 4),
    }


def export(pose_folder, root, palette, output, plan=None):
    os.makedirs(output, exist_ok=True)
    manifest = {"frames": []}
    for pick in select(pose_folder, plan):
        layout_path = os.path.join(pose_folder, f"{pick['source']}_layout.json")
        body, layout = render(layout_path, root, palette)
        full, _ = render(layout_path, root, palette, BODY_PARTS + ARM_PARTS)
        solid = full[..., 3] > 0
        ys, xs = np.nonzero(solid)
        left, top = int(xs.min()) - MARGIN, int(ys.min()) - MARGIN
        right, bottom = int(xs.max()) + MARGIN + 1, int(ys.max()) + MARGIN + 1
        crop_body = body[top:bottom, left:right]
        crop_full = full[top:bottom, left:right]
        steps.save_png(crop_body, os.path.join(output, f"{pick['name']}_body.png"))
        steps.save_png(crop_full, os.path.join(output, f"{pick['name']}_full.png"))
        _preview(crop_body, os.path.join(output, f"{pick['name']}_body_x{PREVIEW_SCALE}.png"))
        _preview(crop_full, os.path.join(output, f"{pick['name']}_full_x{PREVIEW_SCALE}.png"))
        with open(os.path.join(output, f"{pick['name']}_layout.json"), "w", encoding="utf-8", newline=chr(10)) as handle:
            json.dump(layout, handle, indent=1, sort_keys=True)
        entry = dict(pick)
        entry["size"] = [right - left, bottom - top]
        entry["origin"] = [left, top]
        entry["anchors"] = anchors(layout, (left, top))
        entry["state"] = layout.get("state")
        entry["phase"] = layout.get("phase")
        manifest["frames"].append(entry)
    with open(os.path.join(output, "poses.json"), "w", encoding="utf-8", newline="\n") as handle:
        json.dump(manifest, handle, indent=1, sort_keys=True)
        handle.write("\n")
    return manifest


def arm_reference(art_folder, palette, output):
    os.makedirs(output, exist_ok=True)
    pieces = []
    for part in ARM_PARTS:
        path = os.path.join(art_folder, f"{part}.png")
        if os.path.exists(path):
            pieces.append((part, extract.base_colors(steps.load_rgba(path), palette)))
    width = sum(piece.shape[1] for _, piece in pieces) + MARGIN * (len(pieces) + 1)
    height = max(piece.shape[0] for _, piece in pieces) + MARGIN * 2
    sheet = np.zeros((height, width, 4), np.uint8)
    x = MARGIN
    sizes = {}
    for part, piece in pieces:
        sheet[MARGIN:MARGIN + piece.shape[0], x:x + piece.shape[1]] = piece
        sizes[part] = [piece.shape[1], piece.shape[0]]
        x += piece.shape[1] + MARGIN
    steps.save_png(sheet, os.path.join(output, "arms.png"))
    _preview(sheet, os.path.join(output, f"arms_x{PREVIEW_SCALE}.png"))
    return sizes


def _preview(image, path):
    canvas = Image.new("RGBA", (image.shape[1], image.shape[0]), BACKGROUND)
    canvas.alpha_composite(Image.fromarray(image))
    canvas.resize((image.shape[1] * PREVIEW_SCALE, image.shape[0] * PREVIEW_SCALE), Image.NEAREST).save(path)
