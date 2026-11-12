import json
import os
import re

from PIL import Image, ImageDraw

BODY_BOX = (-48, -112, 48, 16)
FACE_HALF = 12
LABEL_WIDTH = 120
LABEL_HEIGHT = 14
GAP = 2
BACKGROUND = (24, 24, 28)
TEXT = (230, 230, 210)
MISSING = (90, 30, 30)
SCALES = (1, 4, 8)
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
BODY_TYPES = ["slim", "medium", "muscular", "robust"]
DEFAULT_BODY_TYPE = 1
ANATOMY_REFERENCE = re.compile(r'path="res://(data/anatomy/[^"]+\.tres)"')
BODY_TYPE_LINE = re.compile(r"^body_type = ([0-9]+)$", re.MULTILINE)
Q12_ORDER = ["guard", "attack_1", "attack_2", "attack_3", "defense", "hit", "walk_1", "walk_2", "walk_3", "walk_4", "dodge_1", "dodge_2"]


def load_manifest(folder):
    with open(os.path.join(folder, "manifest.json"), encoding="utf-8") as handle:
        return json.load(handle)


def q12_cells(manifest, light):
    rows = {}
    for entry in manifest.get("images", []):
        if entry.get("light") == light:
            rows.setdefault(entry["id"], {})[entry["pose"]] = entry
    return rows


def ev_cells(manifest, light):
    rows = {}
    for character, result in manifest.get("ev", {}).get(light, {}).items():
        rows[character] = result["reached"]
    return rows


def column_order(rows, preferred=None):
    order = list(preferred or [])
    for cells in rows.values():
        for name in cells:
            if name not in order:
                order.append(name)
    return order


def crop(folder, entry, box):
    if not entry or "file" not in entry:
        return None
    image = Image.open(os.path.join(folder, entry["file"])).convert("RGB")
    x, y = entry["feet"]
    left, top, right, bottom = box
    origin = (int(round(x)) + left, int(round(y)) + top)
    return image.crop((origin[0], origin[1], origin[0] + right - left, origin[1] + bottom - top))


def face_crop(folder, entry):
    if not entry or "file" not in entry:
        return None
    image = Image.open(os.path.join(folder, entry["file"])).convert("RGB")
    x, y = (int(round(value)) for value in entry["eye"])
    return image.crop((x - FACE_HALF, y - FACE_HALF, x + FACE_HALF, y + FACE_HALF))


def body_type(character, root=ROOT):
    data = os.path.join(root, "data", "characters", character, f"{character}.tres")
    if not os.path.exists(data):
        return None
    with open(data, encoding="utf-8") as handle:
        found = ANATOMY_REFERENCE.search(handle.read())
    if not found:
        return None
    with open(os.path.join(root, *found.group(1).split("/")), encoding="utf-8") as handle:
        value = BODY_TYPE_LINE.search(handle.read())
    return BODY_TYPES[int(value.group(1)) if value else DEFAULT_BODY_TYPE]


def group_by_body_type(rows, types):
    rank = {name: index for index, name in enumerate(BODY_TYPES)}
    ordered = sorted(rows, key=lambda character: rank.get(types.get(character), len(BODY_TYPES)))
    return {character: rows[character] for character in ordered}


def labels_for(rows, types):
    return {character: f"{character} ({types[character]})" if types.get(character) else character for character in rows}


def grid(tiles, characters, columns, tile_size, scale, labels=None):
    width = LABEL_WIDTH + len(columns) * (tile_size[0] * scale + GAP)
    height = LABEL_HEIGHT + len(characters) * (tile_size[1] * scale + GAP)
    sheet = Image.new("RGB", (width, height), BACKGROUND)
    draw = ImageDraw.Draw(sheet)
    for index, name in enumerate(columns):
        draw.text((LABEL_WIDTH + index * (tile_size[0] * scale + GAP) + 2, 1), name, fill=TEXT)
    for row, character in enumerate(characters):
        top = LABEL_HEIGHT + row * (tile_size[1] * scale + GAP)
        draw.text((4, top + 4), (labels or {}).get(character, character), fill=TEXT)
        for index, name in enumerate(columns):
            left = LABEL_WIDTH + index * (tile_size[0] * scale + GAP)
            tile = tiles.get((character, name))
            if tile is None:
                draw.rectangle((left, top, left + tile_size[0] * scale - 1, top + tile_size[1] * scale - 1), fill=MISSING)
                continue
            sheet.paste(tile.resize((tile_size[0] * scale, tile_size[1] * scale), Image.NEAREST), (left, top))
    return sheet


def build_sheet(folder, rows, columns, box, scale, labels=None):
    tiles = {}
    for character, cells in rows.items():
        for name in columns:
            tile = crop(folder, cells.get(name), box)
            if tile is not None:
                tiles[(character, name)] = tile
    size = (box[2] - box[0], box[3] - box[1])
    return grid(tiles, list(rows), columns, size, scale, labels)


def build_faces(folder, rows, columns, scale):
    tiles = {}
    for character, cells in rows.items():
        for name in columns:
            tile = face_crop(folder, cells.get(name))
            if tile is not None:
                tiles[(character, name)] = tile
    return grid(tiles, list(rows), columns, (FACE_HALF * 2, FACE_HALF * 2), scale)


def write_sheets(folder, ids=None):
    manifest = load_manifest(folder)
    target = os.path.join(folder, "sheets")
    os.makedirs(target, exist_ok=True)
    written = []
    for light in manifest.get("lights", []):
        for kind, rows, preferred in (("q12", q12_cells(manifest, light), Q12_ORDER), ("ev", ev_cells(manifest, light), None)):
            rows = select(rows, ids)
            if not rows:
                continue
            types = {character: body_type(character) for character in rows}
            rows = group_by_body_type(rows, types)
            columns = column_order(rows, preferred)
            path = os.path.join(target, f"{kind}_{light}_x1.png")
            build_sheet(folder, rows, columns, BODY_BOX, 1, labels_for(rows, types)).save(path)
            written.append(path)
            for character in rows:
                for scale in SCALES[1:]:
                    path = os.path.join(target, f"{kind}_{light}_{character}_x{scale}.png")
                    build_sheet(folder, {character: rows[character]}, columns, BODY_BOX, scale).save(path)
                    written.append(path)
    return written


def write_faces(folder, ids=None, scale=8):
    manifest = load_manifest(folder)
    target = os.path.join(folder, "sheets")
    os.makedirs(target, exist_ok=True)
    written = []
    for light in manifest.get("lights", []):
        rows = select(q12_cells(manifest, light), ids)
        if not rows:
            continue
        path = os.path.join(target, f"face_{light}_x{scale}.png")
        build_faces(folder, rows, column_order(rows, Q12_ORDER), scale).save(path)
        written.append(path)
    return written


def select(rows, ids):
    if not ids:
        return rows
    return {character: rows[character] for character in ids if character in rows}

