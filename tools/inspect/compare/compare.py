import json
import os
import sys

import numpy as np
from PIL import Image

import masks

sys.path.insert(0, os.path.join(masks.ROOT, "tools", "inspect", "report"))
import sheets  # noqa: E402

DIFF_TINT = (255, 40, 40)
DIFF_SHADE = 0.35
MATCHED_KEYS = ("seed", "grid", "resolutions")


def images_by_key(manifest):
    return {(entry["light"], entry["id"], entry["pose"]): entry["file"] for entry in manifest.get("images", []) if "file" in entry}


def diff_image(before, after):
    changed = np.any(before != after, axis=-1)
    gray = after[..., :3].mean(axis=-1, keepdims=True) * DIFF_SHADE
    output = np.repeat(gray, 3, axis=-1)
    output[changed] = DIFF_TINT
    return changed, Image.fromarray(output.astype(np.uint8), "RGB")


def write_diff(before_folder, after_folder, target):
    before = sheets.load_manifest(before_folder)
    after = sheets.load_manifest(after_folder)
    os.makedirs(target, exist_ok=True)
    mismatched = [key for key in MATCHED_KEYS if before.get(key) != after.get(key)]
    for key in mismatched:
        print(f"warning: runs differ in {key}: {before.get(key)} != {after.get(key)}", file=sys.stderr)
    old = images_by_key(before)
    new = images_by_key(after)
    rows = []
    for key in sorted(set(old) & set(new)):
        first = masks.load(before_folder, old[key])
        second = masks.load(after_folder, new[key])
        if first.shape != second.shape:
            rows.append({"key": key, "changed": None, "note": f"size {first.shape[1]}x{first.shape[0]} -> {second.shape[1]}x{second.shape[0]}"})
            continue
        changed, image = diff_image(first, second)
        count = int(changed.sum())
        row = {"key": key, "changed": count}
        if count:
            path = os.path.join(target, *key[:2], key[2] + ".png")
            os.makedirs(os.path.dirname(path), exist_ok=True)
            image.save(path)
            row["diff"] = os.path.relpath(path, target).replace(os.sep, "/")
        rows.append(row)
    summary = {
        "before": {"folder": os.path.relpath(before_folder, masks.ROOT).replace(os.sep, "/"), "sha": before.get("sha")},
        "after": {"folder": os.path.relpath(after_folder, masks.ROOT).replace(os.sep, "/"), "sha": after.get("sha")},
        "mismatched": mismatched,
        "compared": len(rows),
        "identical": sum(1 for row in rows if row["changed"] == 0),
        "only_before": ["/".join(key) for key in sorted(set(old) - set(new))],
        "only_after": ["/".join(key) for key in sorted(set(new) - set(old))],
        "images": [dict(row, key="/".join(row["key"])) for row in rows],
    }
    lines = [f"# Antes × depois", "", f"- Antes: `{summary['before']['folder']}` ({summary['before']['sha']})", f"- Depois: `{summary['after']['folder']}` ({summary['after']['sha']})",
             f"- Comparadas: {summary['compared']}; iguais: {summary['identical']}; só antes: {len(summary['only_before'])}; só depois: {len(summary['only_after'])}",
             f"- Diferenças de configuração: {', '.join(mismatched) or 'nenhuma'}", "", "| Imagem | Pixels diferentes | Diff |", "| --- | --- | --- |"]
    for row in summary["images"]:
        if row["changed"] != 0:
            lines.append(f"| {row['key']} | {row['changed'] if row['changed'] is not None else row['note']} | {row.get('diff', '—')} |")
    markdown = os.path.join(target, "diff.md")
    with open(markdown, "w", encoding="utf-8", newline="\n") as handle:
        handle.write("\n".join(lines) + "\n")
    data = os.path.join(target, "diff.json")
    with open(data, "w", encoding="utf-8", newline="\n") as handle:
        json.dump(summary, handle, indent="\t", ensure_ascii=False)
        handle.write("\n")
    return [markdown, data]
