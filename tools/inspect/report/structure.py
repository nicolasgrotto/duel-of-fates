import json
import os

from PIL import Image, ImageDraw

import sheets

OVERLAY_POSES = ("guard", "attack_1")
OVERLAY_SCALE = 4
MARKER_RADIUS = 2
POINT_COLORS = {
    "shoulder_front": (255, 80, 80),
    "shoulder_back": (160, 40, 40),
    "elbow_front": (255, 170, 40),
    "elbow_back": (160, 100, 20),
    "hand_front": (80, 220, 80),
    "hand_back": (30, 130, 30),
    "grip_front": (80, 200, 255),
    "grip_back": (30, 110, 170),
    "hilt_from": (255, 255, 255),
    "hilt_to": (255, 255, 255),
    "eye": (255, 60, 255),
}
ANCHOR_COLORS = {
    "anchor_neck": (255, 255, 0),
    "anchor_eye": (0, 255, 255),
    "anchor_shoulder_front": (255, 255, 255),
    "anchor_shoulder_back": (200, 200, 200),
}
LEGEND_HEIGHT = 14


def overlay_tile(folder, entry, scale):
    tile = sheets.crop(folder, entry, sheets.BODY_BOX)
    if tile is None or "points" not in entry:
        return tile
    size = (tile.width * scale, tile.height * scale)
    tile = tile.resize(size, Image.NEAREST)
    draw = ImageDraw.Draw(tile)
    left = round(entry["feet"][0]) + sheets.BODY_BOX[0]
    top = round(entry["feet"][1]) + sheets.BODY_BOX[1]

    def place(name):
        x, y = entry["points"][name]
        return ((x - left) * scale, (y - top) * scale)

    draw.line([place("hilt_from"), place("hilt_to")], fill=POINT_COLORS["hilt_from"], width=1)
    for side in ("front", "back"):
        chain = [place("shoulder_" + side), place("elbow_" + side), place("hand_" + side)]
        draw.line(chain, fill=POINT_COLORS["elbow_" + side], width=1)
    for name, color in POINT_COLORS.items():
        x, y = place(name)
        draw.ellipse((x - MARKER_RADIUS, y - MARKER_RADIUS, x + MARKER_RADIUS, y + MARKER_RADIUS), outline=color)
    for name, color in ANCHOR_COLORS.items():
        if name in entry["points"]:
            x, y = place(name)
            draw.rectangle((x - MARKER_RADIUS, y - MARKER_RADIUS, x + MARKER_RADIUS, y + MARKER_RADIUS), fill=color)
    return tile


def legend(width):
    image = Image.new("RGB", (width, LEGEND_HEIGHT), sheets.BACKGROUND)
    draw = ImageDraw.Draw(image)
    x = 4
    for name, color in POINT_COLORS.items():
        if name == "hilt_to":
            continue
        label = "hilt" if name == "hilt_from" else name
        draw.rectangle((x, 4, x + 6, 10), fill=color)
        draw.text((x + 9, 1), label, fill=sheets.TEXT)
        x += 12 + 6 * len(label)
    return image


def write_overlay(folder, ids=None, poses=OVERLAY_POSES, scale=OVERLAY_SCALE):
    manifest = sheets.load_manifest(folder)
    target = os.path.join(folder, "sheets")
    os.makedirs(target, exist_ok=True)
    written = []
    tile_size = (sheets.BODY_BOX[2] - sheets.BODY_BOX[0], sheets.BODY_BOX[3] - sheets.BODY_BOX[1])
    for light in manifest.get("lights", []):
        rows = sheets.select(sheets.q12_cells(manifest, light), ids)
        if not rows:
            continue
        tiles = {}
        for character, cells in rows.items():
            for pose in poses:
                tile = overlay_tile(folder, cells.get(pose), scale)
                if tile is not None:
                    tiles[(character, pose)] = tile
        grid = sheets.grid(tiles, list(rows), list(poses), (tile_size[0] * scale, tile_size[1] * scale), 1)
        sheet = Image.new("RGB", (grid.width, grid.height + LEGEND_HEIGHT), sheets.BACKGROUND)
        sheet.paste(grid, (0, 0))
        sheet.paste(legend(grid.width), (0, grid.height))
        path = os.path.join(target, f"overlay_{light}_x{scale}.png")
        sheet.save(path)
        written.append(path)
    return written


def layer_rows(manifest, light, ids):
    rows = sheets.select(sheets.q12_cells(manifest, light), ids)
    return {character: cells for character, cells in rows.items() if any("layers" in entry for entry in cells.values())}


def write_layers(folder, ids=None):
    manifest = sheets.load_manifest(folder)
    target = os.path.join(folder, "sheets")
    os.makedirs(target, exist_ok=True)
    written = []
    for light in manifest.get("lights", []):
        rows = layer_rows(manifest, light, ids)
        if not rows:
            continue
        summary = {}
        lines = [f"# Camadas visíveis: {light}", "", "Peças fora da lista permitida do C3 (plano 03, PC.3) enquanto o quadro desenhado aparece.", "",
                 "| Personagem | Fora da lista | Poses com quadro |", "| --- | --- | --- |"]
        for character, cells in rows.items():
            outside = sorted({name for entry in cells.values() for name in entry.get("outside", [])})
            framed = [pose for pose, entry in cells.items() if any(layer["group"] == "frame" for layer in entry.get("layers", []))]
            summary[character] = {"outside": outside, "framed": framed}
            lines.append(f"| {character} | {', '.join(outside) or '—'} | {len(framed)}/{len(cells)} |")
        lines += ["", "## Por pose", ""]
        for character, cells in rows.items():
            lines += [f"### {character}", "", "| Pose | Quadro | Camadas (z total, grupo; * fora da lista) |", "| --- | --- | --- |"]
            for pose in sheets.column_order({character: cells}, sheets.Q12_ORDER):
                entry = cells.get(pose, {})
                layers = ", ".join(f"{layer['node']} {layer['z_total']} {layer['group']}{' *' if layer['outside'] else ''}" for layer in entry.get("layers", []))
                lines.append(f"| {pose} | {entry.get('frame', '-')} | {layers} |")
            lines.append("")
        markdown = os.path.join(target, f"layers_{light}.md")
        with open(markdown, "w", encoding="utf-8", newline="\n") as handle:
            handle.write("\n".join(lines))
        data = os.path.join(target, f"layers_{light}.json")
        with open(data, "w", encoding="utf-8", newline="\n") as handle:
            json.dump(summary, handle, indent="\t", ensure_ascii=False)
            handle.write("\n")
        written += [markdown, data]
    return written
