import glob
import json
import os
import re
import sys

import numpy as np
from PIL import Image

import live

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
sys.path.insert(0, os.path.join(ROOT, "tools", "art", "pipeline"))
import frames as frames_module  # noqa: E402

SKIN, METAL, EYES = 3, 5, 7
SLOTS = 7
GUARD_HEIGHT = (85, 108)
HEAD_RANGE = (13.0, 17.0)
COLOSSUS_HEAD_MAX = 20.0
MIN_EYE_CONTRAST = 25.0
EYE_ANCHOR_LIMIT = 1.0
MAX_DELTA_E = 3.0
COHERENT_FLOOR = 0.691
COVERS = ("hood", "mask")
FLASH_POSE = "hit"


def _text(path):
    with open(path, encoding="utf-8") as handle:
        return handle.read()


def _image(path):
    return np.asarray(Image.open(path).convert("RGBA")).astype(int)


def _slots(image):
    return np.round(image[..., 1] / 255 * SLOTS).astype(int)


def _lab_l(rgb):
    channels = np.array(rgb, float) / 255.0
    channels = np.where(channels > 0.04045, ((channels + 0.055) / 1.055) ** 2.4, channels / 12.92)
    luminance = 0.2126 * channels[0] + 0.7152 * channels[1] + 0.0722 * channels[2]
    return 116 * (luminance ** (1 / 3) if luminance > 0.008856 else 7.787 * luminance + 16 / 116) - 16


def _vector(block, name):
    match = re.search(rf"{name} = Vector2\(([-\d.]+), ([-\d.]+)\)", block)
    return (float(match.group(1)), float(match.group(2))) if match else None


def frames(identifier):
    folder = os.path.join(ROOT, "assets", "characters", f"{identifier}_drawn")
    text = _text(os.path.join(folder, "body_frames.tres"))
    result = {}
    for block in text.split("[sub_resource")[1:]:
        name = re.search(r'id = &"([^"]+)"', block)
        if not name or "pivot =" not in block:
            continue
        result[name.group(1)] = {
            "pivot": _vector(block, "pivot"), "neck": _vector(block, "neck"), "eye": _vector(block, "eye"),
            "eye_visible": "eye_visible = true" in block,
            "image": _image(os.path.join(folder, "frames", f"{name.group(1)}.png")),
        }
    painted = re.search(r"painted_parts = PackedStringArray\(([^)]*)\)", text)
    return result, re.findall(r'"(\w+)"', painted.group(1)) if painted else []


def character(identifier):
    text = _text(os.path.join(ROOT, "data", "characters", identifier, f"{identifier}.tres"))
    values = [float(v) for v in re.search(r"colors = PackedColorArray\(([^)]*)\)", text).group(1).split(",")]
    colors = [tuple(int(round(values[i + k] * 255)) for k in range(3)) for i in range(0, len(values), 4)]
    ramp = re.search(r"ramp = PackedColorArray\(([^)]*)\)", text)
    return {
        "colors": colors, "ramp": bool(ramp and ramp.group(1).strip()),
        "eclipse": "eclipse_eyes = true" in text, "colossus": "families/colossus.tres" in text, "metal_mask": identifier in frames_module.METAL_ON_SKIN,
    }


def _item(name, passed, value, rule, note=""):
    return {"item": name, "passed": None if passed is None else bool(passed), "value": value, "rule": rule, "note": note}


def frame_items(identifier):
    shots, painted = frames(identifier)
    data = character(identifier)
    guard = shots["guard"]
    alpha = guard["image"][..., 3] > 0
    height = int(alpha.any(axis=1).sum())
    low, high = GUARD_HEIGHT
    covered = [part for part in COVERS if part in painted]
    head = guard["neck"][1] - int(np.argmax(alpha.any(axis=1)))
    head_max = COLOSSUS_HEAD_MAX if data["colossus"] else HEAD_RANGE[1]
    items = [
        _item("Altura", low <= height <= high, f"{height} px", f"quadro `guard` {low}–{high} px"),
        _item("Cabeça", None if covered else HEAD_RANGE[0] <= head <= head_max, f"{head:.1f} px",
              "D2: 14–16 px ±1 do topo do cabelo à âncora `neck`; Colosso até 19", "rosto coberto" if covered else ""),
    ]
    counts, emissive, offsets, metal, dark = {}, {}, [], 0, []
    for name, shot in shots.items():
        image = shot["image"]
        visible = image[..., 3] > 0
        head_mask = np.zeros(visible.shape, bool)
        head_mask[:int(np.ceil(shot["neck"][1]))] = True
        eye_mask = visible & (_slots(image) == EYES) & head_mask
        skin = visible & (_slots(image) == SKIN) & head_mask
        if shot["eye_visible"]:
            counts[name] = int(eye_mask.sum())
            emissive[name] = int((eye_mask & (image[..., 2] > 0)).sum())
        if eye_mask.any():
            ys, xs = np.nonzero(eye_mask)
            offsets.append(float(np.hypot(xs.mean() + 0.5 - shot["eye"][0], ys.mean() + 0.5 - shot["eye"][1])))
        beside_skin = np.roll(skin, 1, 0) | np.roll(skin, -1, 0) | np.roll(skin, 1, 1) | np.roll(skin, -1, 1)
        metal += int((visible & (_slots(image) == METAL) & head_mask & beside_skin).sum())
        if skin.any():
            tones = image[..., 0][skin]
            dark.append(int((tones == tones.min()).sum()) if tones.min() < tones.max() else 0)
    eye_rgb = tuple(int(min(255, c * 2 * 13 / 255)) for c in data["colors"][EYES])
    contrast = _lab_l(data["colors"][SKIN]) - _lab_l(eye_rgb)
    has_eye = any(counts.values())
    wanted = 2 if data["eclipse"] else None
    sizes = sorted(set(counts.values()))
    if has_eye:
        glow_ok = all(emissive[name] == counts[name] for name in counts) if data["eclipse"] else not any(emissive.values())
        size_ok = sizes == [wanted] if wanted else all(1 <= size <= 2 for size in sizes)
        items.append(_item("Olho", size_ok and glow_ok and (data["eclipse"] or contrast >= MIN_EYE_CONTRAST),
                           f"{sizes} px, ΔL* {contrast:.1f}, {'emissivo' if any(emissive.values()) else 'não emissivo'}",
                           "1×1 ou 2×1, ΔL* ≥ 25, não emissivo; Eclipse: 2×1 emissivo"))
        items.append(_item("Consistência do olho", len(sizes) == 1 and max(offsets) <= EYE_ANCHOR_LIMIT,
                           f"contagens {sizes}, desvio máx. {max(offsets):.2f} px", "mesma contagem nos quadros com rosto; ±1 px da âncora `eye`"))
    else:
        items.append(_item("Olho", None, "sem olho", "1×1 ou 2×1, ΔL* ≥ 25", "rosto coberto ou sem olho declarado"))
        items.append(_item("Consistência do olho", None, "sem olho", "mesma contagem; ±1 px da âncora"))
    items.append(_item("Pele e cabelo", data["ramp"], "rampa no traje" if data["ramp"] else "sem rampa", "D6: rampa de 3 tons por slot"))
    items.append(_item("Rosto limpo", (metal == 0 or data["metal_mask"]) and (covered or all(value >= 1 for value in dark)),
                       f"Metal ao lado da pele na cabeça {metal} px; tom escuro da pele em {sum(1 for value in dark if value)}/{len(dark)} quadros",
                       "0 px de Metal no rosto; boca ou queixo com ≥ 1 px escuro", "máscara metálica declarada" if data["metal_mask"] else ""))
    return items


def _load(path):
    return json.load(open(path, encoding="utf-8")) if os.path.exists(path) else None


def capture_items(identifier, inspect_root, leftovers_run=None, arms_run=None, ghost_run=None, live_run=None):
    items = []
    summary = _load(os.path.join(inspect_root, leftovers_run, "compare", "leftovers_neutral.json")) if leftovers_run else None
    entry = summary["summary"].get(identifier) if summary else None
    items.append(_item("Escala", entry["frame_over_texture"] == 1.0 if entry else None, f"quadro ÷ textura {entry['frame_over_texture']}" if entry else "não medido", "1 texel = 1 px (±0)"))
    items.append(_item("Camadas", entry["poses_with_leftovers"] == 0 if entry else None, f"{entry['poses_with_leftovers']} poses com sobras" if entry else "não medido", "0 sobras (`leftovers`)"))
    color = _load(os.path.join(inspect_root, leftovers_run, "measures", "measures_neutral.json")) if leftovers_run else None
    poses = color.get(identifier, {}).get("color", {}).get("poses", {}) if color else {}
    means = [region["mean"] for pose, cell in poses.items() if pose != FLASH_POSE for region in cell.get("delta_e", {}).values()]
    items.append(_item("Matiz", max(means) <= MAX_DELTA_E if means else None, f"ΔE médio máx. {max(means):.2f}" if means else "não medido", "ΔE ≤ 3 na neutra, sem o quadro `hit`"))
    report = _load(os.path.join(inspect_root, arms_run, "arms", f"{identifier}.json")) if arms_run else None
    ev = report["ev"] if report else None
    if ev:
        thickness = all(ev["thickness_px"][side][part]["p50"] == ev["thickness_texels"][side][part]["p50"] for side in ("front", "back") for part in ("upper_arm", "forearm"))
        sleeve = max(ev["sleeve_gap"][side]["max"] for side in ("front", "back"))
        grip = max(ev["hand_hilt"]["front"][state]["p95"] for state in ("guarda", "golpe", "defesa"))
        items.append(_item("Proporção", thickness, "espessura renderizada = perfil" if thickness else "espessura difere do perfil", "espessura do braço pelo perfil anatômico"))
        items.append(_item("Ombro", sleeve <= 0.0, f"folga da manga máx. {sleeve:.2f} px", "braço nunca acima da manga; ombro vivo × âncora ≤ 1 px", "a raiz do braço × âncora é conferida pelo `test_visual_contract` (task 54)"))
        items.append(_item("Empunhadura", grip <= 1.0, f"mão-cabo p95 {grip:.2f} px", "mão-cabo 0 px (±1)"))
    else:
        for name in ("Proporção", "Ombro", "Empunhadura"):
            items.append(_item(name, None, "não medido", "captura com set=arms"))
    flags, ticks = 0, 0
    for path in glob.glob(os.path.join(inspect_root, ghost_run or "-", "neutral", identifier, "ghost", "*.jsonl")):
        for row in live.rows(path):
            ticks += 1
            flags += int(row["answers"]["two_instances"]) + int(row["answers"]["frame_and_mannequin"])
    vivid = os.path.join(inspect_root, live_run or "-", "neutral", identifier, "live.jsonl")
    share = live.summarize(live.rows(vivid))["drawn_share"] if os.path.exists(vivid) else None
    measured = ticks > 0 and share is not None
    items.append(_item("Representação", (flags == 0 and share >= COHERENT_FLOOR) if measured else None,
                       f"{flags} ticks com duas representações em {ticks}; corpo desenhado {share:.1%}" if measured else "não medido",
                       "0 ticks com duas representações (EV); % coerente ≥ 69,1% (D9)"))
    return items


def write(inspect_root, identifier, runs):
    items = frame_items(identifier) + capture_items(identifier, inspect_root, **runs)
    target = os.path.join(inspect_root, "standard")
    os.makedirs(target, exist_ok=True)
    status = {True: "passa", False: "**reprova**", None: "—"}
    lines = [f"# Padrão de personagem novo (plano 03 §5.4): {identifier}", "",
             "Execuções: " + ", ".join(f"{key} `{value}`" for key, value in runs.items() if value), "",
             "| Item | Resultado | Medida | Critério | Nota |", "| --- | --- | --- | --- | --- |"]
    lines += [f"| {item['item']} | {status[item['passed']]} | {item['value']} | {item['rule']} | {item['note']} |" for item in items]
    failed = [item["item"] for item in items if item["passed"] is False]
    open_items = [item["item"] for item in items if item["passed"] is None]
    lines += ["", f"Reprovados: {', '.join(failed) or 'nenhum'}. Sem medida ou pendentes: {', '.join(open_items) or 'nenhum'}."]
    markdown = os.path.join(target, f"{identifier}.md")
    with open(markdown, "w", encoding="utf-8", newline="\n") as handle:
        handle.write("\n".join(lines) + "\n")
    data = os.path.join(target, f"{identifier}.json")
    with open(data, "w", encoding="utf-8", newline="\n") as handle:
        json.dump({"character": identifier, "runs": runs, "items": items, "failed": failed, "open": open_items}, handle, indent="\t", ensure_ascii=False)
        handle.write("\n")
    return [markdown, data]
