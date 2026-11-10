import json
import os
import sys

import sheets

MIN_CONSISTENCY = 0.98

sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "compare"))
import blade  # noqa: E402
import color  # noqa: E402


def colour_section(folder, cells):
    poses = {pose: color.measure(folder, entry) for pose, entry in cells.items()}
    poses = {pose: value for pose, value in poses.items() if value is not None}
    excluded = sorted(pose for pose, value in poses.items() if value["mapping"]["consistency"] < MIN_CONSISTENCY)
    poses = {pose: value for pose, value in poses.items() if pose not in excluded}
    if not poses:
        return None
    regions = {}
    for value in poses.values():
        for region, data in value["delta_e"].items():
            best = regions.setdefault(region, {"max": 0.0, "pose": None})
            if data["max"] > best["max"]:
                regions[region] = {"max": data["max"], "pose": value["frame"]}
    rows = [value["lines"]["rows"] for value in poses.values()]
    return {
        "poses": poses,
        "delta_e_max": regions,
        "mapping_min": min(value["mapping"]["consistency"] for value in poses.values()),
        "excluded": excluded,
        "rows": {"doubled": sum(row["doubled"] for row in rows), "dropped": sum(row["dropped"] for row in rows), "poses": len(rows)},
        "eye_offset": {pose: value["eye_offset"] for pose, value in poses.items() if value.get("eye_offset") is not None},
    }


def face_section(character):
    frames = color.face_counts(character)
    return {
        "frames": frames,
        "metal_frames": sum(1 for frame in frames.values() if frame["metal_in_face"] > 0),
        "emissive": sum(frame["emissive"] for frame in frames.values()),
        "total": len(frames),
    }


def blade_section(folder, cells, character):
    entry = cells.get(blade.POSE)
    measured = blade.game(folder, entry) if entry else None
    if measured is None:
        return None
    measured["source"] = blade.source(character)
    return measured


def collect(folder, ids=None):
    manifest = sheets.load_manifest(folder)
    result = {}
    for light in manifest.get("lights", []):
        rows = sheets.select(sheets.q12_cells(manifest, light), ids)
        result[light] = {}
        for character, cells in rows.items():
            result[light][character] = {
                "color": colour_section(folder, cells),
                "face": face_section(character),
                "blade": blade_section(folder, cells, character),
            }
    return result


def _blade_cells(value):
    if value is None:
        return "— | — | —"
    return f"{value['native']['core']} | {value['native']['color']} | {value['native']['lit']}"


def markdown(light, characters, glow=None):
    lines = [f"# Medidas: {light}", "", "## ΔE76 máximo por região (paleta × render) e linhas", "",
             "| Personagem | Pele | Acabamento | Corpo | Manto | Cabelo | Metal | Coerência do mapeamento | Linhas dobradas / perdidas (poses) | Poses excluídas (mapeamento < 0,98) |",
             "| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |"]
    for character, value in characters.items():
        data = value["color"]
        if data is None:
            continue
        regions = data["delta_e_max"]
        cells = " | ".join(str(regions.get(name, {}).get("max", "—")) for name in ("skin", "trim", "body", "cloak", "hair", "metal"))
        lines.append(f"| {character} | {cells} | {data['mapping_min']} | {data['rows']['doubled']} / {data['rows']['dropped']} ({data['rows']['poses']}) | {', '.join(data['excluded']) or '—'} |")
    lines += ["", "## Rosto nas texturas (cabeça do rig de referência)", "", "| Personagem | Quadros com Metal no rosto | Pixels emissivos (B > 0) |", "| --- | --- | --- |"]
    for character, value in characters.items():
        face = value["face"]
        lines.append(f"| {character} | {face['metal_frames']}/{face['total']} | {face['emissive']} |")
    eyes = {character: value["color"]["eye_offset"] for character, value in characters.items() if value["color"] and value["color"]["eye_offset"]}
    if eyes:
        lines += ["", "## Olho pintado × ponto do círculo dos olhos (A6, distância em pixels da grade)", "",
                  "| Personagem | Guarda | Máximo (pose) | Por pose |", "| --- | --- | --- | --- |"]
        for character, offsets in eyes.items():
            worst = max(offsets, key=offsets.get)
            listed = ", ".join(f"{pose} {value}" for pose, value in offsets.items())
            lines.append(f"| {character} | {offsets.get('guard', '—')} | {offsets[worst]} ({worst}) | {listed} |")
    blades = {character: value["blade"] for character, value in characters.items() if value["blade"]}
    if blades:
        lines += ["", "## Lâmina em guarda (largura em pixels da grade: área ÷ comprimento)", "",
                  "| Personagem | Núcleo | Cor | Acesa | Glow nesta execução | Com glow, na janela: núcleo, cor, acesa | Fonte: núcleo, cor, acesa (px do jogo) |",
                  "| --- | --- | --- | --- | --- | --- | --- |"]
        for character, value in blades.items():
            source = value["source"]
            source_cells = f"{source['core_in_game_pixels']}, {source['color_in_game_pixels']}, {source['lit_in_game_pixels']}" if source else "sem fonte"
            other = (glow or {}).get(character, {}).get("blade")
            other_cells = f"{other['screen']['core']}, {other['screen']['color']}, {other['screen']['lit']}" if other else "—"
            lines.append(f"| {character} | {_blade_cells(value)} | {'sim' if value['glow'] else 'não'} | {other_cells} | {source_cells} |")
    return "\n".join(lines) + "\n"


def write(folder, ids=None, glow_folder=None):
    result = collect(folder, ids)
    glow = None
    if glow_folder:
        glow_result = collect(glow_folder, ids)
        glow = next(iter(glow_result.values()), {})
    target = os.path.join(folder, "measures")
    os.makedirs(target, exist_ok=True)
    written = []
    for light, characters in result.items():
        data = os.path.join(target, f"measures_{light}.json")
        with open(data, "w", encoding="utf-8", newline="\n") as handle:
            json.dump(characters, handle, indent="\t", ensure_ascii=False, default=_plain)
            handle.write("\n")
        text = os.path.join(target, f"measures_{light}.md")
        with open(text, "w", encoding="utf-8", newline="\n") as handle:
            handle.write(markdown(light, characters, glow))
        written += [data, text]
    return written


def _plain(value):
    if hasattr(value, "item"):
        return value.item()
    raise TypeError(type(value))
