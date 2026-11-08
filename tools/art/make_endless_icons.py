from pathlib import Path
import re

import numpy as np
from PIL import Image, ImageDraw

from painter import rim

ROOT = Path(__file__).resolve().parents[2]
SIZE = 24
FOLDER = ROOT / "assets/ui/endless"
TONES = {
    "room_combat": "accent", "room_elite": "eclipse", "room_rest": "aurora", "room_event": "accent", "room_boss": "eclipse",
    "up_blade": "accent", "up_cadence": "accent", "up_capacity": "accent", "up_cooling": "accent",
    "up_deflection": "accent", "up_dodge": "accent", "up_health": "accent", "up_power": "accent",
    "up_spin": "accent", "up_riposte": "accent", "up_mercy": "accent", "up_siphon": "accent", "up_reach": "accent",
    "event_recruit": "aurora", "event_power": "aurora", "event_blood_pact": "eclipse", "event_depot": "aurora",
    "event_spring": "aurora", "event_training": "aurora",
    "mod_fragile": "eclipse", "mod_haste": "eclipse", "mod_heat": "eclipse",
    "boss_colossus": "eclipse", "boss_operator": "eclipse", "boss_wanderer": "eclipse",
}


def glyph(icon_id):
    image = Image.new("L", (SIZE, SIZE))
    draw = ImageDraw.Draw(image)

    def line(points, width=3):
        draw.line(points, fill=255, width=width, joint="curve")

    def polygon(points):
        draw.polygon(points, fill=255)

    def box(bounds):
        draw.rectangle(bounds, fill=255)

    def ring(bounds, width=3):
        draw.ellipse(bounds, outline=255, width=width)

    def disc(bounds):
        draw.ellipse(bounds, fill=255)

    if icon_id == "room_combat":
        line([(4, 20), (19, 5)])
        line([(4, 5), (19, 20)])
        line([(15, 3), (21, 9)], 2)
        line([(3, 15), (9, 21)], 2)
    elif icon_id == "room_elite":
        polygon([(12, 2), (15, 9), (22, 9), (16, 14), (18, 21), (12, 17), (6, 21), (8, 14), (2, 9), (9, 9)])
    elif icon_id == "room_rest":
        polygon([(12, 3), (18, 12), (15, 20), (9, 20), (6, 12)])
        line([(4, 21), (20, 21)], 2)
    elif icon_id == "room_event":
        ring((4, 2, 20, 18))
        box((11, 9, 13, 13))
        box((11, 19, 13, 22))
    elif icon_id == "room_boss":
        polygon([(3, 8), (8, 13), (12, 4), (16, 13), (21, 8), (19, 19), (5, 19)])
        line([(5, 21), (19, 21)], 2)
    elif icon_id == "up_blade":
        line([(4, 20), (19, 5)], 4)
        line([(3, 15), (9, 21)], 2)
    elif icon_id == "up_cadence":
        for x in (4, 10, 16):
            line([(x, 6), (x + 5, 12), (x, 18)], 2)
    elif icon_id == "up_capacity":
        box((6, 5, 17, 20))
        box((9, 2, 14, 4))
        box((9, 13, 14, 17))
    elif icon_id == "up_cooling":
        for angle in (0, 60, 120):
            vector = np.array([np.cos(np.radians(angle)), np.sin(np.radians(angle))]) * 9
            line([(12 - vector[0], 12 - vector[1]), (12 + vector[0], 12 + vector[1])], 2)
        disc((10, 10, 14, 14))
    elif icon_id == "up_deflection":
        line([(3, 5), (12, 2), (21, 5), (20, 14), (12, 21), (4, 14), (3, 5)], 2)
        line([(7, 15), (12, 9), (17, 15)], 2)
    elif icon_id == "up_dodge":
        line([(2, 7), (9, 7)], 2)
        line([(2, 13), (8, 13)], 2)
        line([(2, 19), (9, 19)], 2)
        line([(12, 4), (20, 12), (12, 20)])
    elif icon_id == "up_health":
        polygon([(12, 21), (3, 11), (4, 5), (9, 3), (12, 7), (15, 3), (20, 5), (21, 11)])
    elif icon_id == "up_power":
        ring((3, 3, 21, 21), 2)
        polygon([(13, 3), (7, 13), (12, 13), (10, 21), (17, 10), (12, 10)])
    elif icon_id == "up_spin":
        draw.arc((3, 3, 21, 21), 40, 330, fill=255, width=3)
        polygon([(17, 1), (23, 7), (16, 9)])
        line([(9, 15), (15, 9)], 2)
    elif icon_id == "up_riposte":
        line([(3, 5), (12, 2), (21, 5), (20, 14), (12, 21), (4, 14), (3, 5)], 2)
        line([(7, 17), (17, 7)], 3)
    elif icon_id == "up_mercy":
        line([(12, 2), (12, 15)], 4)
        line([(6, 17), (18, 17)], 3)
        box((3, 20, 21, 22))
    elif icon_id == "up_siphon":
        polygon([(8, 4), (13, 12), (13, 15), (10, 18), (6, 18), (3, 15), (3, 12)])
        line([(11, 21), (21, 3)], 3)
    elif icon_id == "up_reach":
        line([(3, 20), (15, 8)], 4)
        line([(15, 3), (21, 3), (21, 9)], 2)
        line([(16, 8), (21, 3)], 2)
    elif icon_id == "event_recruit":
        disc((4, 3, 10, 9))
        box((3, 10, 11, 20))
        disc((14, 3, 20, 9))
        box((13, 10, 21, 20))
    elif icon_id == "event_power":
        polygon([(12, 1), (14, 9), (22, 12), (14, 15), (12, 23), (10, 15), (2, 12), (10, 9)])
    elif icon_id == "event_blood_pact":
        polygon([(12, 2), (18, 12), (18, 16), (14, 21), (10, 21), (6, 16), (6, 12)])
        line([(3, 3), (21, 21)], 2)
    elif icon_id == "event_depot":
        box((3, 8, 21, 20))
        line([(3, 8), (12, 3), (21, 8)], 2)
        box((10, 11, 13, 17))
    elif icon_id == "event_spring":
        polygon([(12, 2), (19, 13), (16, 20), (8, 20), (5, 13)])
        box((11, 8, 13, 16))
        box((8, 11, 16, 13))
    elif icon_id == "event_training":
        line([(3, 20), (10, 13), (14, 16), (21, 5)])
        polygon([(16, 3), (22, 3), (22, 9)])
    elif icon_id == "mod_fragile":
        box((4, 6, 20, 19))
        line([(9, 6), (12, 12), (9, 19)], 2)
        line([(16, 6), (13, 12), (17, 19)], 2)
    elif icon_id == "mod_haste":
        polygon([(4, 4), (12, 12), (4, 20)])
        polygon([(12, 4), (20, 12), (12, 20)])
    elif icon_id == "mod_heat":
        polygon([(12, 2), (18, 10), (17, 17), (12, 21), (7, 17), (6, 10), (10, 12)])
    elif icon_id == "boss_colossus":
        box((6, 3, 17, 10))
        box((3, 11, 20, 18))
        box((5, 19, 9, 22))
        box((14, 19, 18, 22))
    elif icon_id == "boss_operator":
        disc((8, 2, 15, 9))
        box((7, 10, 16, 21))
        ring((15, 12, 23, 20), 2)
        ring((0, 12, 8, 20), 2)
    elif icon_id == "boss_wanderer":
        disc((9, 2, 15, 8))
        polygon([(7, 9), (16, 9), (19, 21), (4, 21)])
        line([(18, 3), (22, 1)], 2)
        line([(17, 14), (23, 2)], 2)
    else:
        raise ValueError(icon_id)
    return np.asarray(image) > 0


def main():
    palette_source = (ROOT / "ui/ui_palette.gd").read_text(encoding="utf-8")
    palette = {name: tuple(bytes.fromhex(value)) for name, value in re.findall(r'var (\w+): Color = Color\("#([0-9a-fA-F]{6})"\)', palette_source)}
    FOLDER.mkdir(parents=True, exist_ok=True)
    for icon_id, tone in TONES.items():
        mask = glyph(icon_id)
        edge = rim(mask.astype(float)) > 0
        pixels = np.zeros((SIZE, SIZE, 4), dtype=np.uint8)
        pixels[mask] = (*palette[tone], 255)
        pixels[edge] = (*palette["background"], 255)
        pixels[mask & ~edge & (np.indices(mask.shape)[0] < 9)] = (*palette["text"], 255)
        Image.fromarray(pixels).save(FOLDER / f"{icon_id}.png", optimize=True)


if __name__ == "__main__":
    main()
