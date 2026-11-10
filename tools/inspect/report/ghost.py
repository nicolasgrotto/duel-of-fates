import csv
import json
import os
import sys

import numpy as np
from PIL import Image, ImageDraw

import sheets

sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "compare"))
import masks  # noqa: E402

ANSWERS = ("neutral_body", "two_instances", "frame_and_mannequin", "layer_problem")
COLUMNS = ("scenario", "tick", "state", "frame", "state_category", "frame_category", "key_distance", "with_frame", "mannequin", "swap", "held", "rigs", "layer_changes", "extras") + ANSWERS + ("renders",)
TILE = (112, 136)
SHEET_ROWS = 8
SHEET_SCALE = 2
FRAME_TINT = (150, 150, 160)
EXTRA_TINT = (255, 60, 200)
OVERLAP_TINT = (255, 170, 40)
EFFECT_TINT = (90, 200, 255)
LEGEND_HEIGHT = 14
LEGEND = "overlay: cinza = quadro; magenta = rig fora do quadro; laranja = rig sobre o quadro; azul = efeitos"


def rows(path):
    with open(path, encoding="utf-8") as handle:
        return [json.loads(line) for line in handle if line.strip()]


def flat(scenario, row):
    record = {name: row.get(name, "") for name in COLUMNS}
    record["scenario"] = scenario
    for name in ("with_frame", "mannequin", "rigs", "layer_changes"):
        record[name] = " ".join(row.get(name, []))
    record["extras"] = " ".join(f"{extra['node']}={extra['class']}" for extra in row.get("extras", []))
    for answer in ANSWERS:
        record[answer] = int(row["answers"][answer])
    record["renders"] = " ".join(row.get("renders", {}).values())
    return record


def pixels(folder, renders):
    frame = masks.coverage(masks.load(folder, renders["frame"]))
    rig = masks.coverage(masks.load(folder, renders["rig"]))
    effects = masks.coverage(masks.load(folder, renders["effects"]))
    return {"frame": int(frame.sum()), "rig": int(rig.sum()), "rig_outside_frame": int((rig & ~frame).sum()), "rig_over_frame": int((rig & frame).sum()), "effects": int(effects.sum())}


def write(folder, ids=None):
    manifest = sheets.load_manifest(folder)
    target = os.path.join(folder, "ghost")
    os.makedirs(target, exist_ok=True)
    written = []
    for light, characters in manifest.get("ghost", {}).items():
        summary = {}
        for character, result in characters.items():
            if ids and character not in ids:
                continue
            table = os.path.join(target, f"{light}_{character}.csv")
            totals = {answer: 0 for answer in ANSWERS}
            classes = {}
            rendered = []
            ticks = 0
            with open(table, "w", encoding="utf-8", newline="") as handle:
                writer = csv.DictWriter(handle, fieldnames=COLUMNS)
                writer.writeheader()
                for scenario, info in result["scenarios"].items():
                    for row in rows(os.path.join(folder, info["file"])):
                        ticks += 1
                        writer.writerow(flat(scenario, row))
                        for answer in ANSWERS:
                            totals[answer] += int(row["answers"][answer])
                        for extra in row["extras"]:
                            classes[extra["class"]] = classes.get(extra["class"], 0) + 1
                        if "renders" in row:
                            rendered.append({"scenario": scenario, "tick": row["tick"], "files": row["renders"], "pixels": pixels(folder, row["renders"]), "answers": row["answers"]})
            summary[character] = {"ticks": ticks, "answers": totals, "classes": classes, "renders": rendered, "synthetic": result["synthetic"]}
            written.append(table)
        if not summary:
            continue
        data = os.path.join(target, f"ghost_{light}.json")
        with open(data, "w", encoding="utf-8", newline="\n") as handle:
            json.dump(summary, handle, indent="\t", ensure_ascii=False)
            handle.write("\n")
        markdown = os.path.join(target, f"ghost_{light}.md")
        with open(markdown, "w", encoding="utf-8", newline="\n") as handle:
            handle.write(_markdown(light, summary))
        written += [data, markdown]
        for character, value in summary.items():
            if value["renders"]:
                path = os.path.join(target, f"renders_{light}_{character}_x{SHEET_SCALE}.png")
                render_sheet(folder, value["renders"][:SHEET_ROWS]).save(path)
                written.append(path)
    return written


def _markdown(light, summary):
    lines = [f"# Duplicação corporal (ghost): {light}", "",
             "Respostas por tick: corpo neutro (quadro de guarda num estado que não é guarda), duas instâncias do lutador, quadro e manequim juntos, troca de camada fora da troca do braço de trás.", "",
             "| Personagem | Ticks | Corpo neutro | Duas instâncias | Quadro e manequim juntos | Ordem ou camada | Classes (ocorrências) | Renders separados |",
             "| --- | --- | --- | --- | --- | --- | --- | --- |"]
    for character, value in summary.items():
        answers = value["answers"]
        classes = ", ".join(f"{name} {count}" for name, count in sorted(value["classes"].items())) or "—"
        label = f"{character} (sintético)" if value["synthetic"] else character
        lines.append(f"| {label} | {value['ticks']} | {answers['neutral_body']} | {answers['two_instances']} | {answers['frame_and_mannequin']} | {answers['layer_problem']} | {classes} | {len(value['renders'])} |")
    lines += ["", "## Renders separados (pixels)", "", "| Personagem | Roteiro | Tick | Quadro | Rig | Rig fora do quadro | Rig sobre o quadro | Efeitos |", "| --- | --- | --- | --- | --- | --- | --- | --- |"]
    for character, value in summary.items():
        for render in value["renders"]:
            count = render["pixels"]
            lines.append(f"| {character} | {render['scenario']} | {render['tick']} | {count['frame']} | {count['rig']} | {count['rig_outside_frame']} | {count['rig_over_frame']} | {count['effects']} |")
    return "\n".join(lines) + "\n"


def _crop(images):
    union = np.zeros(images[0].shape[:2], bool)
    for image in images:
        union |= masks.coverage(image)
    ys, xs = np.nonzero(union)
    center = (int((xs.min() + xs.max()) / 2), int((ys.min() + ys.max()) / 2)) if xs.size else (images[0].shape[1] // 2, images[0].shape[0] // 2)
    left, top = center[0] - TILE[0] // 2, center[1] - TILE[1] // 2
    padded = [np.pad(image, ((TILE[1], TILE[1]), (TILE[0], TILE[0]), (0, 0))) for image in images]
    return [image[top + TILE[1]:top + 2 * TILE[1], left + TILE[0]:left + 2 * TILE[0]] for image in padded]


def _composite(image):
    canvas = Image.new("RGBA", (image.shape[1], image.shape[0]), sheets.BACKGROUND + (255,))
    canvas.alpha_composite(Image.fromarray(image, "RGBA"))
    return canvas.convert("RGB")


def _overlay(frame, rig, effects):
    output = np.zeros(frame.shape[:2] + (3,), np.uint8) + np.array(sheets.BACKGROUND, np.uint8)
    frame_mask, rig_mask, effect_mask = masks.coverage(frame), masks.coverage(rig), masks.coverage(effects)
    output[effect_mask] = EFFECT_TINT
    output[frame_mask] = FRAME_TINT
    output[rig_mask & ~frame_mask] = EXTRA_TINT
    output[rig_mask & frame_mask] = OVERLAP_TINT
    return Image.fromarray(output, "RGB")


def render_sheet(folder, renders):
    columns = ("frame", "rig", "effects", "overlay")
    tiles = {}
    names = []
    for render in renders:
        name = f"{render['scenario']} {render['tick']}"
        names.append(name)
        frame, rig, effects = _crop([masks.load(folder, render["files"][kind]) for kind in ("frame", "rig", "effects")])
        tiles[(name, "frame")] = _composite(frame)
        tiles[(name, "rig")] = _composite(rig)
        tiles[(name, "effects")] = _composite(effects)
        tiles[(name, "overlay")] = _overlay(frame, rig, effects)
    grid = sheets.grid(tiles, names, list(columns), TILE, SHEET_SCALE)
    sheet = Image.new("RGB", (grid.width, grid.height + LEGEND_HEIGHT), sheets.BACKGROUND)
    sheet.paste(grid, (0, 0))
    ImageDraw.Draw(sheet).text((4, grid.height + 1), LEGEND, fill=sheets.TEXT)
    return sheet
