import glob
import json
import os
import re
from collections import Counter

import numpy as np
from PIL import Image

import anchors
import extract
import image_steps as steps
import palettes as palette_module
import variant

KEY_BONES = ("torso", "head", "thigh_front", "shin_front", "thigh_back", "shin_back")
BODY_SLOTS = ("cloak", "body", "trim", "skin", "hair", "metal", "leather", "eyes")
ARM_PARTS = {"upper_arm": ("cloak", "body", "trim", "leather"), "forearm": ("cloak", "body", "trim", "leather", "skin"), "hand": ("skin", "leather", "body"), "hand_open": ("skin", "leather", "body")}
BODY_PARTS = ("torso", "head", "hair", "thigh", "shin", "boot", "skirt")
FRAME_BEVEL_STRENGTH = 0.3
HEAD_COVERS = ("hood", "mask")
PAINTED_PARTS = ("torso", "head", "hair", "thigh", "shin", "boot", "skirt")
DECLARED_PAINTED = os.path.join(os.path.dirname(os.path.abspath(__file__)), "painted_parts.json")
DECLARED_CLOTH = os.path.join(os.path.dirname(os.path.abspath(__file__)), "painted_cloth.json")
ANCHOR_CORRECTIONS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "anchor_corrections.json")
RETOUCHED_SOURCES = os.path.join(os.path.dirname(os.path.abspath(__file__)), "retouched_sources.json")
SOURCE_FOLDER = "pilot_b"
NEWLINE = "\n"
REACTION_FOLDER = "reactions"
BLOCK_TOLERANCE = 0.05
REACTION_FRAMES = {"force": "pushed", "force_toward": "pulled", "held": "held", "shove": "shoved", "guard_break": "broken"}
ARM_COVERAGE = 0.5
ARM_THICKNESS_MARGIN = 3
GRIP_PART = "hand"
DARK_EYE_SHADE = 0.05
METAL_ON_SKIN = ("echo", "mirror", "awakened_shadow")
HAIR_CAP = ("reaper",)
ECLIPSE_GLYPH_WIDTH = 2
DARK_GLYPH_MAX = 2
EMISSIVE_EYE_RED = 173
EMISSIVE_EYE_BLUE = 255
DARK_EYE_RED = int(round(DARK_EYE_SHADE * 255))
EYE_SLOT_GREEN = int(round(palette_module.SLOT_INDEX["eyes"] / 7.0 * 255))


def reduce_raw(path, palette, block=None, *, strip_blade=True):
    source = steps.load_rgba(path)
    keyed, _ = steps.remove_chroma(source)
    period, offset_x, offset_y = steps.detect_block(keyed) if block is None else (block, 0.0, 0.0)
    reduced = steps.reduce_to_grid(keyed, period, offset_x, offset_y)
    if strip_blade:
        reduced, _ = extract.body_only(reduced, palette)
    return reduced, period


def clean(color, palette, protect=None):
    cleaned, _ = steps.remove_orphans(extract.denoise(color, palette, protect=protect))
    return cleaned


def reduce(path, palette, slots, block=None):
    body, period = reduce_raw(path, palette, block)
    return clean(extract.quantize_part(body, palette, slots), palette), period


def align(color, mannequin):
    size = (mannequin.shape[1], mannequin.shape[0])
    offset, score = extract.global_offset(color, mannequin[..., 3] > 0, size)
    return extract.place(color, size, offset), offset, score


def body_frame(path, mannequin, entry, palette, block=None):
    raw, period = reduce_raw(path, palette, block, strip_blade=False)
    aligned, offset, score = align(raw, mannequin)
    size = (mannequin.shape[1], mannequin.shape[0])
    regions = extract.region_map(mannequin, palette, BODY_SLOTS, size)
    pelvis = entry["anchors"]["pelvis"]
    neck_row = anchors.neck_row(mannequin[..., 3] > 0, (pelvis[0], pelvis[1]))
    rules = extract.body_rules(regions, pelvis[1], neck_row, palette.name in METAL_ON_SKIN)
    if palette.name in HAIR_CAP:
        rules = extract.hair_cap_rules(aligned, regions, rules)
    quantized = extract.quantize_by_region(aligned, palette, BODY_SLOTS, regions, forbidden=rules)
    placed = clean(quantized, palette, extract.face_lines(quantized, palette, neck_row))
    cropped, pivot = extract.crop(placed, (pelvis[0], pelvis[1]))
    return {"color": cropped, "pivot": pivot, "iou": round(float(score), 3), "offset": list(offset), "block": period, "forced": block}


def base_has_eyes(base_art):
    head = os.path.join(os.path.dirname(base_art), "head.png")
    if not os.path.exists(head):
        return True
    material = steps.load_rgba(head)
    return bool(((material[..., 3] > 0) & (material[..., 1] >= 250)).any())


def without_eyes(color, palette, keep=None):
    eyes = palette.slots.get("eyes", [])
    alpha = color[..., 3] > 0
    mask = np.zeros(alpha.shape, dtype=bool)
    for tone in eyes:
        mask |= alpha & np.all(color[..., :3] == np.array(tone[:3], dtype=color.dtype), axis=-1)
    if keep is not None:
        mask &= ~keep
    result = color.copy()
    height, width = alpha.shape
    for y, x in zip(*np.nonzero(mask)):
        around = [tuple(color[y + dy, x + dx]) for dy in (-1, 0, 1) for dx in (-1, 0, 1) if (dy or dx) and 0 <= y + dy < height and 0 <= x + dx < width and alpha[y + dy, x + dx] and not mask[y + dy, x + dx]]
        if around:
            result[y, x] = Counter(around).most_common(1)[0][0]
    return result


def eyes_in_head(color, palette, pivot, neck_row=None):
    alpha = color[..., 3] > 0
    if not alpha.any():
        return color
    return without_eyes(color, palette, head_mask(color, pivot, neck_row))


def head_mask(color, pivot, neck_row=None):
    alpha = color[..., 3] > 0
    head = np.zeros(alpha.shape, dtype=bool)
    if alpha.any():
        row = anchors.neck_row(alpha, pivot) if neck_row is None else neck_row
        head[:row + 1] = True
    return head


def eye_tones(color, palette):
    mask = np.zeros(color.shape[:2], dtype=bool)
    for tone in palette.slots.get("eyes", []):
        mask |= (color[..., 3] > 0) & np.all(color[..., :3] == np.array(tone[:3], dtype=color.dtype), axis=-1)
    return mask


def head_eye_count(color, palette, pivot, neck_row=None):
    return int((eye_tones(color, palette) & head_mask(color, pivot, neck_row)).sum())


def glyph_width(counts, eclipse):
    if eclipse:
        return ECLIPSE_GLYPH_WIDTH
    seen = sorted(count for count in counts if count > 0)
    if not seen:
        return 0
    return int(np.clip(seen[len(seen) // 2], 1, DARK_GLYPH_MAX))


def with_eye_glyph(color, palette, pivot, eye, width, neck_row=None):
    head = head_mask(color, pivot, neck_row)
    cleared = without_eyes(color, palette, ~head)
    glyph = np.zeros(head.shape, dtype=bool)
    tones = palette.slots.get("eyes", [])
    if width <= 0 or not tones:
        return cleared, glyph
    y = int(np.floor(eye[1]))
    start = int(round(eye[0] - width * 0.5))
    for x in range(start, start + width):
        if 0 <= y < color.shape[0] and 0 <= x < color.shape[1] and head[y, x] and cleared[y, x, 3] > 0:
            cleared[y, x, :3] = tones[0][:3]
            glyph[y, x] = True
    return cleared, glyph


def dark_eyes(material):
    eyes = (material[..., 3] > 0) & (material[..., 1] == EYE_SLOT_GREEN)
    result = material.copy()
    result[eyes, 0] = DARK_EYE_RED
    result[eyes, 2] = 0
    return result


def frame_material(color, palette, eyes_from_base, glyph=None):
    material = steps.material_map(color, palette, palette_module.SLOT_INDEX)
    if not eyes_from_base:
        return dark_eyes(material)
    if glyph is not None:
        material[glyph, 0] = EMISSIVE_EYE_RED
        material[glyph, 2] = EMISSIVE_EYE_BLUE
    return material


def arm_part(path, palette, part, block=None, fit=None):
    if fit is not None:
        return fitted_part(path, palette, part, fit)
    color, period = reduce(path, palette, ARM_PARTS[part], block)
    cropped, _ = extract.crop(color, (0.0, 0.0))
    half = cropped.shape[0] * 0.5
    return {"color": cropped, "pivot": (half, half), "block": period}


def fitted_part(path, palette, part, fit):
    size, pivot, box = fit
    keyed, _ = steps.remove_chroma(steps.load_rgba(path))
    ys, xs = np.nonzero(keyed[..., 3] > 0)
    crop = keyed[ys.min():ys.max() + 1, xs.min():xs.max() + 1].astype(np.float32)
    length, thickness = limb_size(crop.shape, box)
    length, thickness = min(length, size[0] - box[0]), min(thickness, size[1])
    alpha = crop[..., 3:] / 255.0
    premultiplied = np.concatenate([crop[..., :3] * alpha, alpha], axis=-1)
    image = Image.fromarray(np.clip(premultiplied * np.array([1.0, 1.0, 1.0, 255.0]), 0, 255).astype(np.uint8), "RGBA")
    small = np.asarray(image.resize((length, thickness), Image.BOX), np.float32)
    coverage = small[..., 3] / 255.0
    rgba = np.zeros(small.shape, np.uint8)
    solid = coverage >= ARM_COVERAGE
    rgba[solid, :3] = np.clip(small[solid, :3] / coverage[solid, None], 0, 255).astype(np.uint8)
    rgba[solid, 3] = 255
    limb = clean(extract.quantize_part(rgba, palette, ARM_PARTS[part]), palette)
    limb, _ = steps.darken_shadow_outline(limb, palette)
    color = np.zeros((size[1], size[0], 4), np.uint8)
    left, top = limb_origin(box, thickness, size)
    color[top:top + thickness, left:left + length] = limb[:size[1] - top, :size[0] - left]
    if part == GRIP_PART:
        pivot = grip_texel(color)
    return {"color": color, "pivot": pivot, "block": round((xs.max() - xs.min() + 1) / length, 2), "thickness": thickness}


def grip_texel(color):
    solid = color[..., 3] > 0
    ys, xs = np.nonzero(solid)
    top, bottom, left, right = ys.min(), ys.max(), xs.min(), xs.max()
    holes = [(y, x) for y in range(top + 1, bottom) for x in range(left + 1, right) if not solid[y, x] and solid[y, :x].any() and solid[y, x + 1:].any() and solid[:y, x].any() and solid[y + 1:, x].any()]
    points = holes if holes else list(zip(ys, xs))
    return (round(float(np.mean([x for _, x in points])) + 0.5, 2), round(float(np.mean([y for y, _ in points])) + 0.5, 2))


def limb_size(source_shape, box):
    left, top, right, bottom = box
    length = right - left + 1
    thickness = max(1, int(round(source_shape[0] * length / source_shape[1])))
    return length, min(thickness, bottom - top + 1 + ARM_THICKNESS_MARGIN * 2)


def limb_origin(box, thickness, size):
    left, top, right, bottom = box
    center = (top + bottom + 1) * 0.5
    return left, int(np.clip(round(center - thickness * 0.5), 0, size[1] - thickness))


def limb_box(image):
    solid = image[..., 3] > 0
    ys, xs = np.nonzero(solid)
    return int(xs.min()), int(ys.min()), int(xs.max()), int(ys.max())


def arm_fits(base_folder, base_art):
    with open(base_art, encoding="utf-8") as handle:
        pivots = variant.read_pivots(handle.read())
    fits = {}
    for part in ARM_PARTS:
        path = os.path.join(base_folder, f"{part}.png")
        if os.path.exists(path) and part in pivots:
            base = steps.load_rgba(path)
            fits[part] = ((base.shape[1], base.shape[0]), pivots[part], limb_box(base))
    return fits


def foot_drop(entry):
    anchors = entry["anchors"]
    return round(max(anchors["boot_front"][1], anchors["boot_back"][1]) - anchors["pelvis"][1], 2)


def frame_key(reference, name):
    with open(os.path.join(reference, f"{name}_layout.json"), encoding="utf-8") as handle:
        bones = json.load(handle)["bones"]
    return [round(bones[name]["angle"], 5) for name in KEY_BONES]


def build(identifier, reference, source, root, palette, report, suffix=""):
    with open(os.path.join(reference, "poses.json"), encoding="utf-8") as handle:
        manifest = json.load(handle)
    target = os.path.join(root, "assets", "characters", f"{identifier}_drawn{suffix}")
    processed = os.path.join(root, "art", "processed", identifier, "drawn" + suffix)
    frames_folder = os.path.join(target, "frames")
    os.makedirs(frames_folder, exist_ok=True)
    os.makedirs(processed, exist_ok=True)
    frames = []
    base_art = variant.base_art_path(root, identifier)
    eyes = base_has_eyes(base_art)
    fixes = anchor_corrections(identifier + suffix)
    present = []
    for entry in manifest["frames"]:
        path = os.path.join(source, f"body_{entry['name']}.png")
        if not os.path.exists(path):
            report.error(entry["name"], "missing_image", f"falta {os.path.basename(path)}")
            continue
        present.append(entry)
    prepared = prepared_frames(present, reference, source, palette, eyes, fixes, sized=True)
    for entry in present:
        data = prepared[entry["name"]]
        for code in data["issues"]:
            report.error(entry["name"], code, f"âncora: {code}")
        for code, message, x, y in extract.check_part(data["color"], palette):
            report.error(entry["name"], code, message, x, y)
        report.stat(entry["name"], "iou", data["iou"])
        report.stat(entry["name"], "block", data["block"])
        report.stat(entry["name"], "size", f"{data['color'].shape[1]}x{data['color'].shape[0]}")
        report.stat(entry["name"], "eye_glyph", data["glyph"])
        steps.save_png(data["color"], os.path.join(processed, f"body_{entry['name']}_color.png"))
        steps.save_png(data["material"], os.path.join(frames_folder, f"{entry['name']}.png"))
        steps.save_png(steps.bevel_normal(data["color"][..., 3], strength=FRAME_BEVEL_STRENGTH), os.path.join(frames_folder, f"{entry['name']}_n.png"))
        frames.append({"name": entry["name"], "pivot": data["pivot"], "key": frame_key(reference, entry["name"]), "foot_drop": foot_drop(entry), "anchors": data["anchors"], "eye_glyph": eyes and data["glyph"] > 0})
    arms = {}
    fits = arm_fits(os.path.dirname(base_art), base_art) if os.path.exists(base_art) else {}
    for part in ARM_PARTS:
        path = os.path.join(source, f"arm_{part}.png")
        if os.path.exists(path):
            arms[part] = arm_part(path, palette, part, fit=fits.get(part))
            report.stat(part, "size", f"{arms[part]['color'].shape[1]}x{arms[part]['color'].shape[0]}")
    variant.write_variant(base_art, target, arms, palette, processed, root=root)
    hidden = costume_entry(root, identifier, suffix)["hide"] if suffix else []
    baked = [part for part in baked_parts(base_art) if part not in hidden]
    declared = [part for part in declared_parts(identifier) if part not in hidden] + (declared_parts(identifier + suffix) if suffix else [])
    cloth = (declared_cloth(identifier + suffix) or declared_cloth(identifier)) if suffix else declared_cloth(identifier)
    _write_frame_set(target, frames, root, baked, declared, cloth)
    _link_frames(os.path.join(target, "art.tres"), target, root)
    link_costume_frames(identifier, root)
    return frames


def costume_entry(root, identifier, suffix):
    index = int(suffix.lstrip("_c"))
    path = os.path.join(root, "data", "characters", identifier, f"{identifier}.tres")
    with open(path, encoding="utf-8") as handle:
        text = handle.read()
    listed = re.search(r"^costumes = .*?\(\[(.*?)\]\)", text, re.M).group(1)
    resource = re.findall(r'SubResource\("([^"]+)"\)', listed)[index]
    block = text[text.index(f'[sub_resource type="Resource" id="{resource}"]'):]
    block = block[:block.index("\n\n")] if "\n\n" in block else block
    found = {"id": re.search(r'^id = &"([^"]+)"', block, re.M).group(1), "show": [], "hide": []}
    for key in ("show", "hide"):
        match = re.search(rf"^{key}_parts = PackedStringArray\((.*?)\)", block, re.M)
        if match:
            found[key] = re.findall(r'"([^"]+)"', match.group(1))
    return found


def link_costume_frames(identifier, root):
    art_path = os.path.join(root, "assets", "characters", f"{identifier}_drawn", "art.tres")
    if not os.path.exists(art_path):
        return []
    with open(art_path, encoding="utf-8") as handle:
        text = handle.read()
    text = re.sub(r'\[ext_resource type="Resource" path="[^"]+" id="costume_frames_c\d+"\]\n', "", text)
    text = re.sub(r"\ncostume_frames = [^\n]*", "", text)
    entries = []
    for folder in sorted(glob.glob(os.path.join(root, "assets", "characters", f"{identifier}_drawn_c*"))):
        suffix = os.path.basename(folder)[len(f"{identifier}_drawn"):]
        if not os.path.exists(os.path.join(folder, "body_frames.tres")):
            continue
        resource = "res://" + os.path.relpath(os.path.join(folder, "body_frames.tres"), root).replace(os.sep, "/")
        entries.append((costume_entry(root, identifier, suffix)["id"], suffix.lstrip("_"), resource))
    if entries:
        references = "".join(f'[ext_resource type="Resource" path="{path}" id="costume_frames_{tag}"]' + NEWLINE for _, tag, path in entries)
        text = text.replace(NEWLINE + "[resource]", references + NEWLINE + "[resource]", 1)
        items = ", ".join(f'&"{costume}": ExtResource("costume_frames_{tag}")' for costume, tag, _ in entries)
        text = text.replace('body_frames = ExtResource("body_frames")', 'body_frames = ExtResource("body_frames")' + NEWLINE + f"costume_frames = {{{items}}}", 1)
    with open(art_path, "w", encoding="utf-8", newline=NEWLINE) as handle:
        handle.write(text)
    return [costume for costume, _, _ in entries]


def present_entries(reference, source):
    with open(os.path.join(reference, "poses.json"), encoding="utf-8") as handle:
        manifest = json.load(handle)
    return [entry for entry in manifest["frames"] if os.path.exists(os.path.join(source, f"body_{entry['name']}.png"))]


def base_glyph_width(identifier, root, palette, eyes_from_base):
    if eyes_from_base:
        return glyph_width([], True)
    reference = os.path.join(root, "art", "reference", identifier, "poses")
    source = source_folder(root, identifier)
    counts = []
    for entry in present_entries(reference, source):
        mannequin = steps.load_rgba(os.path.join(reference, f"{entry['name']}_body.png"))
        data = body_frame(os.path.join(source, f"body_{entry['name']}.png"), mannequin, entry, palette)
        found, _ = find_anchors(os.path.join(source, f"body_{entry['name']}.png"), entry, data, palette, anchor_corrections(identifier).get(entry["name"]))
        neck_row = int(np.floor(found["neck"][1]))
        color = eyes_in_head(data["color"], palette, data["pivot"], neck_row)
        counts.append(head_eye_count(color, palette, data["pivot"], neck_row))
    return glyph_width(counts, False)


def add_reactions(identifier, root, palette, report):
    reference = os.path.join(root, "art", "reference", identifier, "poses_reactions")
    source = os.path.join(root, "art", "source", identifier, REACTION_FOLDER)
    present = present_entries(reference, source) if os.path.isdir(source) else []
    if not present:
        return []
    target = os.path.join(root, "assets", "characters", f"{identifier}_drawn")
    processed = os.path.join(root, "art", "processed", identifier, "drawn")
    frames_folder = os.path.join(target, "frames")
    os.makedirs(processed, exist_ok=True)
    eyes = base_has_eyes(variant.base_art_path(root, identifier))
    width = base_glyph_width(identifier, root, palette, eyes)
    prepared = prepared_frames(present, reference, source, palette, eyes, anchor_corrections(identifier), width, sized=True)
    frames = []
    for entry in present:
        data = prepared[entry["name"]]
        name = REACTION_FRAMES[entry["name"]]
        for code in data["issues"]:
            report.error(name, code, f"âncora: {code}")
        for code, message, x, y in extract.check_part(data["color"], palette):
            report.error(name, code, message, x, y)
        report.stat(name, "iou", data["iou"])
        report.stat(name, "block", data["block"])
        report.stat(name, "size", f"{data['color'].shape[1]}x{data['color'].shape[0]}")
        report.stat(name, "eye_glyph", data["glyph"])
        steps.save_png(data["color"], os.path.join(processed, f"body_{name}_color.png"))
        steps.save_png(data["material"], os.path.join(frames_folder, f"{name}.png"))
        steps.save_png(steps.bevel_normal(data["color"][..., 3], strength=FRAME_BEVEL_STRENGTH), os.path.join(frames_folder, f"{name}_n.png"))
        frames.append({"name": name, "pivot": data["pivot"], "key": frame_key(reference, entry["name"]), "foot_drop": foot_drop(entry), "anchors": data["anchors"], "eye_glyph": eyes and data["glyph"] > 0})
    _append_frames(target, frames, root)
    return frames


def _frame_lines(folder, frame):
    key = ", ".join(f"{value}" for value in frame["key"])
    lines = [f'[sub_resource type="Resource" id="f_{frame["name"]}"]', 'script = ExtResource("frame_script")', f'id = &"{frame["name"]}"', f'texture = ExtResource("t_{frame["name"]}")', f'normal = ExtResource("n_{frame["name"]}")', f'pivot = Vector2({frame["pivot"][0]:.2f}, {frame["pivot"][1]:.2f})', f"key = PackedFloat32Array({key})", f'foot_drop = {frame.get("foot_drop", 0.0)}']
    if "anchors" in frame:
        lines += anchors.line(frame["anchors"])
    if frame.get("eye_glyph"):
        lines.append("eye_glyph = true")
    return lines


def _append_frames(target, frames, root):
    folder = "res://" + os.path.relpath(target, root).replace(os.sep, "/")
    path = os.path.join(target, "body_frames.tres")
    with open(path, encoding="utf-8") as handle:
        text = handle.read()
    for frame in frames:
        if f'id="f_{frame["name"]}"' in text:
            raise ValueError(f"{frame['name']} já está em {path}")
    textures = "".join(_texture_lines(folder, frame) for frame in frames)
    last = text.rindex("[ext_resource ")
    end = text.index(NEWLINE, last) + 1
    text = text[:end] + textures + text[end:]
    blocks = "".join(NEWLINE.join(_frame_lines(folder, frame)) + NEWLINE * 2 for frame in frames)
    text = text.replace(NEWLINE + "[resource]" + NEWLINE, NEWLINE + blocks + "[resource]" + NEWLINE, 1)
    refs = "".join(f', SubResource("f_{frame["name"]}")' for frame in frames)
    marker = text.index("frames = Array[")
    close = text.index("])", marker)
    text = text[:close] + refs + text[close:]
    with open(path, "w", encoding="utf-8", newline=NEWLINE) as handle:
        handle.write(text)


def _texture_lines(folder, frame):
    name = frame["name"]
    return (f'[ext_resource type="Texture2D" path="{folder}/frames/{name}.png" id="t_{name}"]' + NEWLINE
            + f'[ext_resource type="Texture2D" path="{folder}/frames/{name}_n.png" id="n_{name}"]' + NEWLINE)



def size_block(path, mannequin):
    keyed, _ = steps.remove_chroma(steps.load_rgba(path))
    detected = steps.detect_block(keyed)[0]
    source_rows, source_columns = np.where(keyed[..., 3] > 0)
    rows, columns = np.where(mannequin[..., 3] > 0)
    height = (np.ptp(source_rows) + 1) / (np.ptp(rows) + 1)
    width = (np.ptp(source_columns) + 1) / (np.ptp(columns) + 1)
    estimate = (height + width) / 2.0
    return None if abs(detected - estimate) <= BLOCK_TOLERANCE * estimate else round(float(estimate), 2)


def prepared_frames(entries, reference, source, palette, eyes_from_base, fixes, width=None, sized=False):
    prepared = {}
    for entry in entries:
        name = entry["name"]
        path = os.path.join(source, f"body_{name}.png")
        mannequin = steps.load_rgba(os.path.join(reference, f"{name}_body.png"))
        data = body_frame(path, mannequin, entry, palette, size_block(path, mannequin) if sized else None)
        data["anchors"], data["issues"] = find_anchors(path, entry, data, palette, fixes.get(name))
        data["neck_row"] = int(np.floor(data["anchors"]["neck"][1]))
        if not eyes_from_base:
            data["color"] = eyes_in_head(data["color"], palette, data["pivot"], data["neck_row"])
        data["source_eyes"] = head_eye_count(data["color"], palette, data["pivot"], data["neck_row"])
        prepared[name] = data
    if width is None:
        width = glyph_width([data["source_eyes"] for data in prepared.values()], eyes_from_base)
    for data in prepared.values():
        visible = data["anchors"]["eye_visible"]
        data["color"], glyph = with_eye_glyph(data["color"], palette, data["pivot"], data["anchors"]["eye"], width if visible else 0, data["neck_row"])
        data["glyph"] = int(glyph.sum())
        data["material"] = frame_material(data["color"], palette, eyes_from_base, glyph)
    return prepared


def find_anchors(path, entry, data, palette, correction=None):
    material = steps.material_map(data["color"], palette, palette_module.SLOT_INDEX)
    keyed, _ = steps.remove_chroma(steps.load_rgba(path))
    origin = anchors.frame_origin(entry, data["pivot"])
    neck_point = tuple((correction or {}).get("neck") or anchors.neck(anchors.opaque(material), data["pivot"]))
    eye = anchors.source_eye(keyed, palette.slots.get("eyes", []), anchors.grid_of(keyed, data.get("forced")), data["offset"], origin, neck_point)
    found = anchors.corrected(anchors.detect(material, data["pivot"], eye), correction or {})
    return found, anchors.problems(material, found, entry["anchors"].get("torso_angle", 0.0))


def source_folder(root, identifier, suffix="", path=RETOUCHED_SOURCES):
    folder = SOURCE_FOLDER
    if not suffix and os.path.exists(path):
        with open(path, encoding="utf-8") as handle:
            folder = json.load(handle).get(identifier, SOURCE_FOLDER)
    return os.path.join(root, "art", "source", identifier, folder + suffix)


def anchor_corrections(identifier, path=ANCHOR_CORRECTIONS):
    if not os.path.exists(path):
        return {}
    with open(path, encoding="utf-8") as handle:
        return json.load(handle).get(identifier, {})


def refresh_anchors(identifier, reference, source, root, palette, suffix=""):
    target = os.path.join(root, "assets", "characters", f"{identifier}_drawn{suffix}")
    tres = os.path.join(target, "body_frames.tres")
    with open(tres, encoding="utf-8") as handle:
        text = handle.read()
    entries = anchors.manifest_entries(reference)
    eyes = base_has_eyes(variant.base_art_path(root, identifier))
    fixes = anchor_corrections(identifier + suffix)
    found_by_name = {}
    issues_by_name = {}
    mismatched = []
    present = [dict(entry, name=name) for name, entry in entries.items() if os.path.exists(os.path.join(source, f"body_{name}.png"))]
    prepared = prepared_frames(present, reference, source, palette, eyes, fixes, sized=True)
    for name in entries:
        if f'id = &"{name}"' not in text or name not in prepared:
            continue
        data = prepared[name]
        current = steps.load_rgba(os.path.join(target, "frames", f"{name}.png"))
        if current.shape != data["material"].shape or not np.array_equal(current, data["material"]):
            mismatched.append(name)
            continue
        found_by_name[name], issues_by_name[name] = data["anchors"], data["issues"]
    with open(tres, "w", encoding="utf-8", newline="\n") as handle:
        handle.write(with_anchor_lines(text, found_by_name))
    return found_by_name, issues_by_name, mismatched


def with_anchor_lines(text, found_by_name):
    lines = text.split("\n")
    output = []
    current = None
    for line in lines:
        if line.startswith("id = &\""):
            current = line[len("id = &\""):-1]
        if current in found_by_name and any(line.startswith(name + " = ") for name in anchors.NAMES + ("eye_visible",)):
            continue
        output.append(line)
        if line.startswith("foot_drop = ") and current in found_by_name:
            output.extend(anchors.line(found_by_name[current]))
    return "\n".join(output)


def baked_parts(base_art):
    if not os.path.exists(base_art):
        return []
    with open(base_art, encoding="utf-8") as handle:
        for line in handle:
            if line.startswith("default_parts = "):
                return [part for part in HEAD_COVERS if f'"{part}"' in line]
    return []


def declared_parts(identifier, path=DECLARED_PAINTED):
    if not os.path.exists(path):
        return []
    with open(path, encoding="utf-8") as handle:
        return json.load(handle).get(identifier, [])


def declared_cloth(identifier, path=DECLARED_CLOTH):
    if not os.path.exists(path):
        return {}
    with open(path, encoding="utf-8") as handle:
        return json.load(handle).get(identifier, {})


def cloth_line(cloth):
    items = ", ".join(f'"{name}": {cloth[name]}' for name in sorted(cloth))
    return f"painted_cloth = {{{items}}}"


def painted_list(baked=(), declared=()):
    painted = list(PAINTED_PARTS)
    for part in list(baked) + list(declared):
        if part not in painted:
            painted.append(part)
    return ", ".join(f'"{part}"' for part in painted)


def _write_frame_set(target, frames, root, baked=(), declared=(), cloth=None):
    folder = "res://" + os.path.relpath(target, root).replace(os.sep, "/")
    lines = ['[gd_resource type="Resource" script_class="BodyFrameSet" format=3]', "", '[ext_resource type="Script" path="res://presentation/fighters/body_frame_set.gd" id="set_script"]', '[ext_resource type="Script" path="res://presentation/fighters/body_frame.gd" id="frame_script"]']
    for frame in frames:
        lines.append(f'[ext_resource type="Texture2D" path="{folder}/frames/{frame["name"]}.png" id="t_{frame["name"]}"]')
        lines.append(f'[ext_resource type="Texture2D" path="{folder}/frames/{frame["name"]}_n.png" id="n_{frame["name"]}"]')
    for frame in frames:
        key = ", ".join(f"{value}" for value in frame["key"])
        lines += ["", f'[sub_resource type="Resource" id="f_{frame["name"]}"]', 'script = ExtResource("frame_script")', f'id = &"{frame["name"]}"', f'texture = ExtResource("t_{frame["name"]}")', f'normal = ExtResource("n_{frame["name"]}")', f'pivot = Vector2({frame["pivot"][0]:.2f}, {frame["pivot"][1]:.2f})', f"key = PackedFloat32Array({key})", f'foot_drop = {frame.get("foot_drop", 0.0)}']
        if "anchors" in frame:
            lines += anchors.line(frame["anchors"])
        if frame.get("eye_glyph"):
            lines.append("eye_glyph = true")
    items = ", ".join(f'SubResource("f_{frame["name"]}")' for frame in frames)
    lines += ["", "[resource]", 'script = ExtResource("set_script")', f'frames = Array[ExtResource("frame_script")]([{items}])']
    lines.append(f"painted_parts = PackedStringArray({painted_list(baked, declared)})")
    if cloth:
        lines.append(cloth_line(cloth))
    with open(os.path.join(target, "body_frames.tres"), "w", encoding="utf-8", newline="\n") as handle:
        handle.write("\n".join(lines) + "\n")


def _link_frames(art_path, target, root):
    folder = "res://" + os.path.relpath(target, root).replace(os.sep, "/")
    with open(art_path, encoding="utf-8") as handle:
        text = handle.read()
    if 'id="body_frames"' not in text:
        text = text.replace("\n[resource]", f'[ext_resource type="Resource" path="{folder}/body_frames.tres" id="body_frames"]\n\n[resource]', 1)
        text = text.replace('script = ExtResource("1_script")', 'script = ExtResource("1_script")\nbody_frames = ExtResource("body_frames")', 1)
    with open(art_path, "w", encoding="utf-8", newline="\n") as handle:
        handle.write(text)
