import os
import re

import image_steps as steps
import palettes as palette_module

PIVOT_LINE = re.compile(r'^pivots = \{(.*)\}$', re.MULTILINE)
NEWLINE = chr(10)
DICT_LINE = "^{key} = \\{{(.*)\\}}$"


BASE_REFERENCE = re.compile(r'path="res://([^"]+)" id="base_art"')
ART_REFERENCE = re.compile(r'path="res://(assets/characters/[^"]+/art\.tres)"')


def base_art_path(root, identifier):
    data = os.path.join(root, "data", "characters", identifier, f"{identifier}.tres")
    if os.path.exists(data):
        with open(data, encoding="utf-8") as handle:
            found = ART_REFERENCE.search(handle.read())
        if found:
            return original_art(root, os.path.join(root, *found.group(1).split("/")))
    return os.path.join(root, "assets", "characters", identifier, "art.tres")


def original_art(root, art_path):
    seen = set()
    while os.path.exists(art_path) and art_path not in seen:
        seen.add(art_path)
        with open(art_path, encoding="utf-8") as handle:
            found = BASE_REFERENCE.search(handle.read())
        if not found:
            break
        art_path = os.path.join(root, *found.group(1).split("/"))
    return art_path


def read_pivots(art_text):
    line = PIVOT_LINE.search(art_text).group(1)
    return {name: (float(x), float(y)) for name, x, y in re.findall(r'"(\w+)": Vector2\(([-0-9.]+), ([-0-9.]+)\)', line)}


def write_variant(base_art, target_folder, results, palette, processed_folder, bevel=2, root=None):
    root = root or palette_module.ROOT
    os.makedirs(target_folder, exist_ok=True)
    os.makedirs(processed_folder, exist_ok=True)
    with open(base_art, encoding="utf-8") as handle:
        text = handle.read()
    resource_folder = "res://" + os.path.relpath(target_folder, root).replace(os.sep, "/")
    for part, data in sorted(results.items()):
        color = data["color"]
        steps.save_png(color, os.path.join(processed_folder, f"{part}_color.png"))
        steps.save_png(steps.material_map(color, palette, palette_module.SLOT_INDEX), os.path.join(target_folder, f"{part}.png"))
        steps.save_png(steps.bevel_normal(color[..., 3], bevel), os.path.join(target_folder, f"{part}_n.png"))
        text = _point_texture(text, part, f"{resource_folder}/{part}.png", f"{resource_folder}/{part}_n.png")
        text = _set_pivot(text, part, data["pivot"])
    text = re.sub(r'\[gd_resource type="Resource" script_class="FighterArt" format=3( uid="[^"]*")?\]', '[gd_resource type="Resource" script_class="FighterArt" format=3]', text)
    text = _link_base(text, "res://" + os.path.relpath(base_art, root).replace(os.sep, "/"))
    with open(os.path.join(target_folder, "art.tres"), "w", encoding="utf-8", newline="\n") as handle:
        handle.write(text)


def _link_base(text, base_path):
    if 'id="base_art"' in text:
        return text
    reference = f'[ext_resource type="Resource" path="{base_path}" id="base_art"]'
    text = text.replace(NEWLINE + "[resource]", reference + NEWLINE * 2 + "[resource]", 1)
    script_line = 'script = ExtResource("1_script")'
    return text.replace(script_line, script_line + NEWLINE + 'base_art = ExtResource("base_art")', 1)


def _point_texture(text, part, texture_path, normal_path):
    for prefix, path in (("t", texture_path), ("n", normal_path)):
        identifier = f"{prefix}_{part}"
        pattern = re.compile(r'^\[ext_resource type="Texture2D"( uid="[^"]*")? path="[^"]*" id="' + identifier + r'"\]$', re.MULTILINE)
        line = f'[ext_resource type="Texture2D" path="{path}" id="{identifier}"]'
        if pattern.search(text):
            text = pattern.sub(line, text)
        else:
            text = text.replace("\n[resource]", line + "\n\n[resource]", 1)
            key = "textures" if prefix == "t" else "normals"
            text = _add_entry(text, key, f'"{part}": ExtResource("{identifier}")')
    return text


def _add_entry(text, key, entry):
    pattern = re.compile(DICT_LINE.format(key=key), re.MULTILINE)
    match = pattern.search(text)
    return text[:match.start(1)] + match.group(1) + ", " + entry + text[match.end(1):]


def _set_pivot(text, part, pivot):
    value = f'"{part}": Vector2({pivot[0]:.2f}, {pivot[1]:.2f})'
    existing = re.compile(r'"' + part + r'": Vector2\([-0-9.]+, [-0-9.]+\)')
    line = PIVOT_LINE.search(text)
    if existing.search(line.group(0)):
        replaced = existing.sub(value, line.group(0))
        return text[:line.start()] + replaced + text[line.end():]
    return _add_entry(text, "pivots", value)


def repack(target_folder, processed_folder, palette, report, check, bevel=2):
    for name in sorted(os.listdir(processed_folder)):
        if not name.endswith("_color.png"):
            continue
        part = name[:-len("_color.png")]
        color = steps.load_rgba(os.path.join(processed_folder, name))
        current = os.path.join(target_folder, f"{part}.png")
        if os.path.exists(current):
            previous = steps.load_rgba(current)
            if previous.shape[:2] != color.shape[:2]:
                report.error(part, "wrong_size", f"tamanho {color.shape[1]}x{color.shape[0]}, a peça no jogo tem {previous.shape[1]}x{previous.shape[0]}")
                continue
        problems = check(color, palette)
        for code, message, x, y in problems:
            report.error(part, code, message, x, y)
        if problems:
            continue
        steps.save_png(steps.material_map(color, palette, palette_module.SLOT_INDEX), current)
        steps.save_png(steps.bevel_normal(color[..., 3], bevel), os.path.join(target_folder, f"{part}_n.png"))
        report.stat(part, "repacked", 1)
