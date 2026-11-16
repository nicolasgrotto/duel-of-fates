"""Rampa relativa por slot (protótipo D6, task 71): python tools/art/pipeline/ramps.py heron,wasp,elder,foretold,shadow"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
IDS = sys.argv[1].split(",")
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import palettes  # noqa: E402

RAMP_SLOTS = ("cloak", "body", "trim", "skin", "hair", "metal", "leather")
KNOTS = 3


def position(palette, tone):
    return round(palette.shade(tone) * 255) / 255.0


def ramp_values(palette):
    values = []
    for slot in sorted(palettes.SLOT_INDEX, key=palettes.SLOT_INDEX.get):
        tones = palette.slots.get(slot, [])
        if slot not in RAMP_SLOTS or not tones:
            values += [0.0] * (KNOTS * 4)
            continue
        base = palette.base_color(slot)
        ordered = sorted(tones, key=lambda tone: position(palette, tone))
        while len(ordered) < KNOTS:
            ordered.append(ordered[-1])
        for tone in ordered[:KNOTS]:
            values += [round(c / max(b, 1), 4) for c, b in zip(tone, base)] + [round(position(palette, tone), 6)]
    return values


def main():
    for identifier in IDS:
        palette = palettes.load(identifier)
        values = ramp_values(palette)
        line = "ramp = PackedColorArray(" + ", ".join(f"{v:g}" for v in values) + ")"
        path = os.path.join(ROOT, "data", "characters", identifier, f"{identifier}.tres")
        text = open(path, encoding="utf-8").read()
        text = re.sub(r"\nramp = PackedColorArray\([^)]*\)", "", text)
        count = 0

        def add(match):
            nonlocal count
            count += 1
            return match.group(0) + "\n" + line

        text = re.sub(r"^colors = PackedColorArray\([^)]*\)", add, text, flags=re.M)
        open(path, "w", encoding="utf-8", newline="\n").write(text)
        print(identifier, "trajes", count)


main()
