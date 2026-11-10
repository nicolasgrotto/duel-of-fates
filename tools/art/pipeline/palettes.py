import json
import os
import re

SLOT_NAMES = {"Manto": "cloak", "Corpo": "body", "Acabamento": "trim", "Pele": "skin", "Cabelo": "hair", "Metal": "metal", "Couro": "leather", "Olhos": "eyes"}
SLOT_INDEX = {"cloak": 0, "body": 1, "trim": 2, "skin": 3, "hair": 4, "metal": 5, "leather": 6, "eyes": 7}
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
PALETTE_DOC = os.path.join(ROOT, "docs", "art-briefs", "_palettes.md")
HEX_COLOR = re.compile(r"#([0-9a-fA-F]{6})")
HEADING = re.compile(r"^###\s+(.+?)\s*$")
BLADE_LINE = re.compile(r"Lâmina padrão:\s*`#([0-9a-fA-F]{6})`")


def rgb(hex_value):
    return tuple(int(hex_value[i:i + 2], 16) for i in (0, 2, 4))


class Palette:
    def __init__(self, name, slots, blade=None):
        self.name = name
        self.slots = slots
        self.blade = blade

    def colors(self):
        return [color for slot in sorted(self.slots, key=SLOT_INDEX.get) for color in self.slots[slot]]

    def lookup(self):
        table = {}
        for slot, tones in self.slots.items():
            for tone, color in enumerate(tones):
                table[color] = (slot, tone)
        return table

    def base_color(self, slot):
        tones = self.slots[slot]
        return tones[min(1, len(tones) - 1) if len(tones) <= 3 else len(tones) - 2]

    def shade(self, color):
        slot, _ = self.lookup()[color]
        base = self.base_color(slot)
        ratios = [c / max(b, 1) for c, b in zip(color, base)]
        return min(sum(ratios) / 3.0 * 0.5, 1.0)


def from_document(name, path=PALETTE_DOC):
    title = _title_for(name)
    with open(path, encoding="utf-8") as handle:
        lines = handle.read().splitlines()
    inside = False
    slots = {}
    blade = None
    for line in lines:
        heading = HEADING.match(line)
        if heading:
            if inside:
                break
            inside = _normalize(heading.group(1)) == _normalize(title)
            continue
        if not inside:
            continue
        match = BLADE_LINE.search(line)
        if match:
            blade = rgb(match.group(1))
        if line.startswith("|"):
            cells = [cell.strip() for cell in line.strip("|").split("|")]
            if cells and cells[0] in SLOT_NAMES:
                slots[SLOT_NAMES[cells[0]]] = [rgb(value) for value in HEX_COLOR.findall(cells[1])]
    if not slots:
        raise KeyError(f"palette not found: {name}")
    return Palette(name, slots, blade)


def from_file(path):
    with open(path, encoding="utf-8") as handle:
        data = json.load(handle)
    slots = {slot: [rgb(value.lstrip("#")) for value in tones] for slot, tones in data["slots"].items()}
    blade = rgb(data["blade"].lstrip("#")) if data.get("blade") else None
    return Palette(data["name"], slots, blade)


def load(name):
    if name.endswith(".json"):
        return from_file(name)
    return from_document(name)


def names(path=PALETTE_DOC):
    with open(path, encoding="utf-8") as handle:
        text = handle.read()
    return [match.group(1).strip() for match in re.finditer(r"^###\s+(.+?)\s*$", text, re.M)]


def write_gpl(palette, path):
    os.makedirs(os.path.dirname(path) or ".", exist_ok=True)
    lines = ["GIMP Palette", f"Name: Duel of Fates - {palette.name}", "Columns: 4", "#"]
    for slot in sorted(palette.slots, key=SLOT_INDEX.get):
        for tone, color in enumerate(palette.slots[slot]):
            lines.append(f"{color[0]:3d} {color[1]:3d} {color[2]:3d}\t{slot} {tone}")
    with open(path, "w", encoding="utf-8", newline="\n") as handle:
        handle.write("\n".join(lines) + "\n")


TITLES = {"guardian": "Guardião", "shadow": "Sombra", "bastion": "Bastião", "wasp": "Vespa", "mirror": "Espelho", "lance": "Haste", "ember": "Brasa", "forge": "Forja", "heron": "Garça", "reaper": "Ceifador", "echo": "Eco", "corsair": "Corsária", "lynx": "Lince", "sovereign": "Soberano", "elder": "Ancião", "foretold": "Predestinado", "foretold_eclipse": "Predestinado Eclipse", "awakened_shadow": "Sombra Desperta", "holster": "Coldre"}


def _title_for(name):
    return TITLES.get(name, name)


def _normalize(text):
    return text.split("(")[0].strip().casefold()
