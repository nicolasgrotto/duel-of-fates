import json
import os

POINTS = ("neck", "eye", "shoulder_front", "shoulder_back")


def parse(options):
    values = {}
    for key, text in options.items():
        if key in POINTS:
            x, y = (float(part) for part in text.split(","))
            values[key] = [round(x, 2), round(y, 2)]
        elif key == "eye_visible":
            values[key] = text in ("1", "true")
    return values


def apply_edit(path, identifier, frame, values):
    data = {}
    if os.path.exists(path):
        with open(path, encoding="utf-8") as handle:
            data = json.load(handle)
    data.setdefault(identifier, {}).setdefault(frame, {}).update(values)
    with open(path, "w", encoding="utf-8", newline="\n") as handle:
        json.dump(data, handle, indent=2, sort_keys=True)
        handle.write("\n")
    return data[identifier][frame]
