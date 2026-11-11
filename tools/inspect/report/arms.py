import json
import math
import os

import sheets

TICKS_PER_MINUTE = 3600
SIDES = ("front", "back")
SEGMENTS = ("upper_arm", "forearm", "hand")
JOINTED = ("upper_arm", "forearm")
WEAPON_SETUPS = {
    "guardian": "simples, 2 mãos",
    "mirror": "simples, 1 mão",
    "corsair": "1 mão + blaster",
    "lynx": "1 mão + emissor no cabo",
    "holster": "2 mãos + coldre",
    "bastion": "lâmina larga 1,35",
    "forge": "lâmina muito larga 1,8",
    "awakened_shadow": "lâmina larga, Agressor",
    "wasp": "duas lâminas simétricas",
    "ember": "longa + curta",
    "reaper": "bastão",
    "lance": "haste",
}
STATE_GROUPS = {"IDLE": "guarda", "ATTACKING": "golpe", "HEAVY_ATTACK": "golpe", "BLOCKING": "defesa"}
FINISHER_GROUPS = {"finisher_victim": "finalização (vítima)", "finisher_executor": "finalização (executor)"}


def rows(path):
    with open(path, encoding="utf-8") as handle:
        return [json.loads(line) for line in handle if line.strip()]


def stats(values):
    if not values:
        return None
    ordered = sorted(values)
    return {"n": len(ordered), "p50": round(_quantile(ordered, 0.5), 3), "p95": round(_quantile(ordered, 0.95), 3), "max": round(ordered[-1], 3), "min": round(ordered[0], 3)}


def _quantile(ordered, share):
    position = (len(ordered) - 1) * share
    low = math.floor(position)
    high = math.ceil(position)
    return ordered[low] + (ordered[high] - ordered[low]) * (position - low)


def _angle(origin, target):
    return math.atan2(target[1] - origin[1], target[0] - origin[0])


def _wrap(value):
    return (value + math.pi) % (2.0 * math.pi) - math.pi


def _segment_distance(point, start, end):
    dx, dy = end[0] - start[0], end[1] - start[1]
    length = dx * dx + dy * dy
    share = 0.0 if length == 0.0 else max(0.0, min(1.0, ((point[0] - start[0]) * dx + (point[1] - start[1]) * dy) / length))
    return math.hypot(point[0] - start[0] - share * dx, point[1] - start[1] - share * dy)


def _flips(branches):
    flips = 0
    last = 0
    for value in branches:
        if value != 0:
            if last != 0 and value != last:
                flips += 1
            last = value
    return flips


def summarize(runs):
    values = {}

    def add(key, value):
        values.setdefault(key, []).append(value)

    ticks = 0
    flips = {side: 0 for side in SIDES}
    for scenario, data in runs:
        ticks += len(data)
        for side in SIDES:
            flips[side] += _flips([row["elbow"][side] for row in data if "elbow" in row])
        previous = None
        for row in data:
            arms = row.get("arms", {})
            points = row.get("points", {})
            for side in SIDES:
                for segment, entry in arms.get(side, {}).items():
                    if "px" in entry:
                        add(f"thickness_px.{side}.{segment}", entry["px"])
                        add(f"thickness_texels.{side}.{segment}", entry["texels"])
                    for edge in ("before_joint", "past_joint"):
                        if edge in entry:
                            add(f"{edge}.{side}.{segment}", entry[edge])
            frame = arms.get("frame", {})
            for side in SIDES:
                if f"gap_{side}" in frame:
                    add(f"sleeve_gap.{side}", frame[f"gap_{side}"])
                if f"shoulder_{side}" in frame:
                    offset = math.hypot(*frame[f"shoulder_{side}"])
                    add(f"shoulder_offset.{side}", offset)
                    if frame["id"] == "guard" and row["state"] == "IDLE":
                        add(f"shoulder_offset_guard.{side}", offset)
            if "torso_delta" in row:
                add("torso_delta", row["torso_delta"])
            if points:
                group = FINISHER_GROUPS.get(scenario) or STATE_GROUPS.get(row["state"])
                for side in SIDES:
                    distance = _segment_distance(points[f"hand_{side}"], points["hilt_from"], points["hilt_to"])
                    add(f"hand_hilt.{side}.todos", distance)
                    if group:
                        add(f"hand_hilt.{side}.{group}", distance)
                if previous is not None:
                    for side in SIDES:
                        for name, start, end in (("upper_arm", "shoulder_", "elbow_"), ("forearm", "elbow_", "hand_")):
                            before = _angle(previous[start + side], previous[end + side])
                            after = _angle(points[start + side], points[end + side])
                            add(f"angle_jump.{side}.{name}", abs(math.degrees(_wrap(after - before))))
                previous = points
    result = {"ticks": ticks, "elbow_flips_per_minute": {side: round(flips[side] * TICKS_PER_MINUTE / max(ticks, 1), 2) for side in SIDES}}
    for key, data in sorted(values.items()):
        node = result
        parts = key.split(".")
        for part in parts[:-1]:
            node = node.setdefault(part, {})
        node[parts[-1]] = stats(data)
    return result


def _scenario_runs(folder, info):
    return [(scenario, rows(os.path.join(folder, entry["file"]))) for scenario, entry in info["scenarios"].items()]


def write(folder, ids=None, live_folder=None):
    manifest = sheets.load_manifest(folder)
    target = os.path.join(folder, "arms")
    os.makedirs(target, exist_ok=True)
    written = []
    live_manifest = sheets.load_manifest(live_folder) if live_folder else {}
    for light, characters in manifest.get("arms", {}).items():
        table = {}
        for character, info in characters.items():
            if ids and character not in ids:
                continue
            entry = {"character": character, "light": light, "sha": manifest.get("sha", ""), "setup": WEAPON_SETUPS.get(character, ""),
                     "commands": {"ev": manifest.get("launcher", ""), "report": f"python tools/inspect/run.py arms out={os.path.basename(folder)}" + (f" live={os.path.basename(live_folder)}" if live_folder else "")},
                     "ev": summarize(_scenario_runs(folder, info))}
            live_info = live_manifest.get("live", {}).get(light, {}).get(character)
            if live_info:
                entry["ia20"] = summarize([("ia20", [_flatten(row) for row in rows(os.path.join(live_folder, live_info["file"]))])])
                entry["commands"]["ia20"] = live_manifest.get("launcher", "")
                entry["ia20_sha256"] = live_info["sha256"]
            path = os.path.join(target, f"{character}.json")
            with open(path, "w", encoding="utf-8", newline="\n") as handle:
                json.dump(entry, handle, indent="\t", ensure_ascii=False)
                handle.write("\n")
            written.append(path)
            table[character] = entry
        if table:
            path = os.path.join(target, f"arms_{light}.md")
            with open(path, "w", encoding="utf-8", newline="\n") as handle:
                handle.write(_markdown(light, table))
            written.append(path)
    return written


def _flatten(row):
    flat = dict(row["live"])
    flat["state"] = row["f0"][0]
    flat["arms"] = row.get("arms", {})
    return flat


def _cell(node, *path):
    for part in path:
        if not isinstance(node, dict) or part not in node:
            return "—"
        node = node[part]
    if node is None:
        return "—"
    return f"{node['p50']} / {node['p95']} / {node['max']}"


def _value(node, *path):
    for part in path:
        if not isinstance(node, dict) or part not in node:
            return "—"
        node = node[part]
    return "—" if node is None else node


def _markdown(light, table):
    lines = [f"# Rodada 1: braços, juntas e empunhaduras (EV): {light}", "",
             "Pixels da grade nativa. Células: p50 / p95 / máx. Espessura: mediana do segmento na coluna do meio. Folga da manga: ponto mais alto do braço − ombro pintado (ombro do layout de referência do quadro); negativo = acima do ombro pintado. Mão-cabo: distância do osso da mão ao segmento do cabo.", "",
             "| Personagem | Espessura braço (frente, trás) | Espessura antebraço (frente, trás) | Folga da manga frente | Além do cotovelo (braço, frente) | Além do punho (antebraço, frente) | Salto angular braço frente ° | Viradas do cotovelo /min (frente, trás) | Mão-cabo frente | Mão-cabo trás | Δtronco ° | Ombro × pintado frente | Ombro × pintado em guarda (frente) |",
             "| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |"]
    for character, entry in table.items():
        ev = entry["ev"]
        lines.append("| " + " | ".join([
            character,
            f"{_value(ev, 'thickness_px', 'front', 'upper_arm', 'p50')}, {_value(ev, 'thickness_px', 'back', 'upper_arm', 'p50')}",
            f"{_value(ev, 'thickness_px', 'front', 'forearm', 'p50')}, {_value(ev, 'thickness_px', 'back', 'forearm', 'p50')}",
            _cell(ev, "sleeve_gap", "front"),
            _cell(ev, "past_joint", "front", "upper_arm"),
            _cell(ev, "past_joint", "front", "forearm"),
            _cell(ev, "angle_jump", "front", "upper_arm"),
            f"{ev['elbow_flips_per_minute']['front']}, {ev['elbow_flips_per_minute']['back']}",
            _cell(ev, "hand_hilt", "front", "todos"),
            _cell(ev, "hand_hilt", "back", "todos"),
            _cell(ev, "torso_delta"),
            _cell(ev, "shoulder_offset", "front"),
            _cell(ev, "shoulder_offset_guard", "front"),
        ]) + " |")
    pa = [(character, entry) for character, entry in table.items() if entry["setup"]]
    if pa:
        lines += ["", "## Mão-cabo por configuração do PA (p50 / p95 / máx)", "", "| Personagem | Configuração | Mão | Guarda | Golpe | Defesa | Finalização (vítima) | Finalização (executor) |", "| --- | --- | --- | --- | --- | --- | --- | --- |"]
        for character, entry in pa:
            for side in SIDES:
                lines.append("| " + " | ".join([character, entry["setup"], side] + [_cell(entry["ev"], "hand_hilt", side, group) for group in ("guarda", "golpe", "defesa", "finalização (vítima)", "finalização (executor)")]) + " |")
    deep = [(character, entry) for character, entry in table.items() if "ia20" in entry]
    if deep:
        lines += ["", "## IA20 (P6 em profundidade)", "", "| Personagem | Viradas do cotovelo /min (frente, trás) | Salto angular braço frente ° | Salto angular antebraço frente ° | Δtronco ° | Folga da manga frente | Ombro × pintado frente | Mão-cabo frente |", "| --- | --- | --- | --- | --- | --- | --- | --- |"]
        for character, entry in deep:
            ia = entry["ia20"]
            lines.append("| " + " | ".join([character, f"{ia['elbow_flips_per_minute']['front']}, {ia['elbow_flips_per_minute']['back']}", _cell(ia, "angle_jump", "front", "upper_arm"), _cell(ia, "angle_jump", "front", "forearm"), _cell(ia, "torso_delta"), _cell(ia, "sleeve_gap", "front"), _cell(ia, "shoulder_offset", "front"), _cell(ia, "hand_hilt", "front", "todos")]) + " |")
    return "\n".join(lines) + "\n"
