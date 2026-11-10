import json
import os
import sys
from statistics import median

import numpy as np
from PIL import Image

import masks

sys.path.insert(0, os.path.join(masks.ROOT, "tools", "inspect", "report"))
import sheets  # noqa: E402

COLUMNS = ("source", "rig", "frame", "whole", "leftovers")
SHEET_SCALE = 2
LEFTOVER_TINT = (255, 60, 200)
GHOST_ALPHA = 0.25


def analyse(folder, entry):
    data = entry.get("leftovers")
    if not data or not data.get("frame_shown"):
        return None
    files = data["files"]
    rest = masks.coverage(masks.load(folder, files["leftovers"]))
    total = int(rest.sum())
    pieces = {}
    removed = np.zeros(rest.shape, bool)
    for name in data.get("pieces", []):
        gone = rest & ~masks.coverage(masks.load(folder, files["without/" + name.replace(":", "_")]))
        pieces[name] = int(gone.sum())
        removed |= gone
    frame = masks.height(masks.coverage(masks.load(folder, files["frame"])))
    rig = masks.height(masks.coverage(masks.load(folder, files["rig"])))
    texture = data["texture_size"][1]
    return {
        "leftover_pixels": total,
        "pieces": pieces,
        "unattributed": int((rest & ~removed).sum()),
        "frame_height": frame,
        "rig_height": rig,
        "texture_height": texture,
        "frame_over_texture": round(frame / texture, 3) if texture else None,
        "frame_over_rig": round(frame / rig, 3) if rig else None,
        "rig_scale": round(data["rig_scale"], 3),
    }


def analyse_run(folder, ids=None):
    manifest = sheets.load_manifest(folder)
    result = {}
    for light in manifest.get("lights", []):
        rows = sheets.select(sheets.q12_cells(manifest, light), ids)
        result[light] = {}
        for character, cells in rows.items():
            poses = {pose: analyse(folder, entry) for pose, entry in cells.items()}
            result[light][character] = {pose: value for pose, value in poses.items() if value is not None}
    return result


def summarize(poses):
    if not poses:
        return None
    pieces = {}
    for value in poses.values():
        for name, count in value["pieces"].items():
            if count > 0:
                pieces[name] = pieces.get(name, 0) + 1
    return {
        "framed_poses": len(poses),
        "poses_with_leftovers": sum(1 for value in poses.values() if value["leftover_pixels"] > 0),
        "pieces": pieces,
        "frame_over_texture": round(median(value["frame_over_texture"] for value in poses.values()), 3),
        "frame_over_rig": round(median(value["frame_over_rig"] for value in poses.values() if value["frame_over_rig"]), 3),
        "frame_over_rig_guard": poses.get("guard", {}).get("frame_over_rig"),
        "rig_scale": next(iter(poses.values()))["rig_scale"],
    }


def write_report(folder, ids=None):
    analysis = analyse_run(folder, ids)
    target = os.path.join(folder, "compare")
    os.makedirs(target, exist_ok=True)
    written = []
    for light, characters in analysis.items():
        if not characters:
            continue
        summary = {character: summarize(poses) for character, poses in characters.items()}
        lines = [f"# Sobras e escala: {light}", "",
                 "Sobras: pixels do lutador com o quadro, os braços, as mãos, o cabo, a sidearm, o blaster e as marcas escondidos. Cada peça conta os pixels que somem quando só ela é escondida.",
                 "Escala: altura do quadro renderizado ÷ altura da textura do quadro, e ÷ altura do manequim (K3: em guarda, onde quadro e manequim estão na mesma pose, e mediana das poses com quadro).", "",
                 "| Personagem | Poses com quadro | Poses com sobra | Peças (poses) | Quadro ÷ textura | Quadro ÷ manequim em guarda | Quadro ÷ manequim (mediana) | Escala do rig |",
                 "| --- | --- | --- | --- | --- | --- | --- | --- |"]
        for character, value in summary.items():
            if value is None:
                lines.append(f"| {character} | 0 | — | — | — | — | — | — |")
                continue
            pieces = ", ".join(f"{name} ({count})" for name, count in sorted(value["pieces"].items())) or "—"
            lines.append(f"| {character} | {value['framed_poses']} | {value['poses_with_leftovers']} | {pieces} | {value['frame_over_texture']} | {value['frame_over_rig_guard'] or '—'} | {value['frame_over_rig']} | {value['rig_scale']} |")
        lines += ["", "## Por pose", ""]
        for character, poses in characters.items():
            lines += [f"### {character}", "", "| Pose | Sobra (px) | Por peça (px) | Sem dono (px) | Quadro / textura / manequim (px) |", "| --- | --- | --- | --- | --- |"]
            for pose, value in poses.items():
                pieces = ", ".join(f"{name} {count}" for name, count in value["pieces"].items()) or "—"
                lines.append(f"| {pose} | {value['leftover_pixels']} | {pieces} | {value['unattributed']} | {value['frame_height']} / {value['texture_height']} / {value['rig_height']} |")
            lines.append("")
        markdown = os.path.join(target, f"leftovers_{light}.md")
        with open(markdown, "w", encoding="utf-8", newline="\n") as handle:
            handle.write("\n".join(lines))
        data = os.path.join(target, f"leftovers_{light}.json")
        with open(data, "w", encoding="utf-8", newline="\n") as handle:
            json.dump({"summary": summary, "poses": characters}, handle, indent="\t", ensure_ascii=False)
            handle.write("\n")
        written += [markdown, data]
    return written


def tile(folder, entry, column):
    data = entry.get("leftovers") or {}
    files = data.get("files", {})
    if column == "source":
        source = masks.reduced_source(entry["id"], entry.get("frame", ""))
        if source is None:
            return None
        image = Image.fromarray(source, "RGBA")
        canvas = Image.new("RGBA", _size(), (0, 0, 0, 0))
        canvas.paste(image, ((canvas.width - image.width) // 2, -sheets.BODY_BOX[1] - image.height), image)
        return _on_background(canvas)
    if column not in files:
        return None
    crop = _crop(masks.load(folder, files[column]), entry)
    if column == "leftovers":
        whole = _crop(masks.load(folder, files["whole"]), entry)
        return _tinted(whole, crop)
    return _on_background(Image.fromarray(crop, "RGBA"))


def _size():
    return (sheets.BODY_BOX[2] - sheets.BODY_BOX[0], sheets.BODY_BOX[3] - sheets.BODY_BOX[1])


def _crop(image, entry):
    x, y = (int(round(value)) for value in entry["feet"])
    left, top, right, bottom = sheets.BODY_BOX
    padded = np.zeros((image.shape[0] + 256, image.shape[1] + 256, 4), np.uint8)
    padded[128:128 + image.shape[0], 128:128 + image.shape[1]] = image
    return padded[128 + y + top:128 + y + bottom, 128 + x + left:128 + x + right]


def _on_background(image):
    background = Image.new("RGBA", image.size, sheets.BACKGROUND + (255,))
    background.alpha_composite(image)
    return background.convert("RGB")


def _tinted(whole, rest):
    base = np.zeros(whole.shape[:2] + (3,), np.float32) + np.array(sheets.BACKGROUND, np.float32)
    body = masks.coverage(whole)
    base[body] = base[body] * (1 - GHOST_ALPHA) + whole[body][:, :3] * GHOST_ALPHA
    left = masks.coverage(rest)
    base[left] = np.array(LEFTOVER_TINT, np.float32)
    return Image.fromarray(base.astype(np.uint8), "RGB")


def write_sheets(folder, ids=None, poses=("guard",), scale=SHEET_SCALE):
    manifest = sheets.load_manifest(folder)
    target = os.path.join(folder, "compare")
    os.makedirs(target, exist_ok=True)
    written = []
    missing_sources = set()
    for light in manifest.get("lights", []):
        rows = sheets.select(sheets.q12_cells(manifest, light), ids)
        for pose in poses:
            tiles = {}
            for character, cells in rows.items():
                entry = cells.get(pose)
                if not entry or "leftovers" not in entry:
                    continue
                for column in COLUMNS:
                    image = tile(folder, entry, column)
                    if image is None and column == "source":
                        missing_sources.add(masks.source_path(character, entry.get("frame", "")))
                    if image is not None:
                        tiles[(character, column)] = image
            if not tiles:
                continue
            path = os.path.join(target, f"parts_{light}_{pose}_x{scale}.png")
            sheets.grid(tiles, list(rows), list(COLUMNS), _size(), scale).save(path)
            written.append(path)
    for path in sorted(missing_sources):
        print(f"warning: source image missing, column skipped: {os.path.relpath(path, masks.ROOT)}", file=sys.stderr)
    return written
