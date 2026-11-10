import json
import os
from statistics import median

import sheets

TICKS_PER_SECOND = 60
RIG = "rig"


def rows(path):
    with open(path, encoding="utf-8") as handle:
        return [json.loads(line) for line in handle if line.strip()]


def changes(values):
    return sum(1 for before, after in zip(values, values[1:]) if before != after)


def summarize(data):
    seconds = len(data) / TICKS_PER_SECOND
    frames = [row["frame"] for row in data]
    drawn = [row for row in data if row["frame"] != RIG]
    live = [row["live"] for row in drawn]
    distances = [entry["key_distance"] for entry in live if "key_distance" in entry]
    torso = [entry["torso_delta"] for entry in live if "torso_delta" in entry]
    shown = [frame for frame in frames if frame != RIG]
    return {
        "ticks": len(data),
        "drawn_share": round(len(drawn) / max(len(data), 1), 3),
        "swaps_per_second": round(changes([frame == RIG for frame in frames]) / seconds, 2),
        "frame_changes_per_second": round(changes(shown) / seconds, 2),
        "elbow_flips_per_second": {side: round(changes([row["live"]["elbow"][side] for row in data]) / seconds, 2) for side in ("front", "back")},
        "category_mismatch": sum(1 for entry in live if entry.get("frame_category") != entry["state_category"]),
        "key_distance": {"median": round(median(distances), 4), "max": max(distances)} if distances else None,
        "torso_delta": {"median": round(median(torso), 2), "max": max(torso)} if torso else None,
        "outside_ticks": sum(1 for row in data if row["live"]["outside"]),
        "pieces_with_frame": round(sum(len(entry["pieces"]) for entry in live) / max(len(live), 1), 2),
    }


def write(folder, ids=None):
    manifest = sheets.load_manifest(folder)
    target = os.path.join(folder, "live")
    os.makedirs(target, exist_ok=True)
    written = []
    for light, characters in manifest.get("live", {}).items():
        summary = {}
        for character, info in characters.items():
            if ids and character not in ids:
                continue
            summary[character] = summarize(rows(os.path.join(folder, info["file"])))
            summary[character]["sha256"] = info["sha256"]
        if not summary:
            continue
        lines = [f"# Métricas vivas (IA20): {light}", "",
                 "| Personagem | Ticks | Quadro desenhado | Trocas quadro ↔ manequim /s | Trocas de quadro /s | Viradas do cotovelo /s (frente, trás) | Categoria ≠ estado (ticks) | Distância à chave (mediana, máx.) | Δtronco ° (mediana, máx.) | Ticks com sobras | Peças do manequim com o quadro |",
                 "| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |"]
        for character, value in summary.items():
            distance = f"{value['key_distance']['median']}, {value['key_distance']['max']}" if value["key_distance"] else "—"
            torso = f"{value['torso_delta']['median']}, {value['torso_delta']['max']}" if value["torso_delta"] else "—"
            elbow = value["elbow_flips_per_second"]
            lines.append(f"| {character} | {value['ticks']} | {value['drawn_share']:.0%} | {value['swaps_per_second']} | {value['frame_changes_per_second']} | {elbow['front']}, {elbow['back']} | {value['category_mismatch']} | {distance} | {torso} | {value['outside_ticks']} | {value['pieces_with_frame']} |")
        markdown = os.path.join(target, f"live_{light}.md")
        with open(markdown, "w", encoding="utf-8", newline="\n") as handle:
            handle.write("\n".join(lines) + "\n")
        data = os.path.join(target, f"live_{light}.json")
        with open(data, "w", encoding="utf-8", newline="\n") as handle:
            json.dump(summary, handle, indent="\t", ensure_ascii=False)
            handle.write("\n")
        written += [markdown, data]
    return written
