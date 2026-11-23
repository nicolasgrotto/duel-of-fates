"""Combat music level (AT-97): measures, over a real duel recorded by duel_capture.tscn, how far each combat track can
play before swings, hits, blocks, parries and clashes fall below a margin in the 500 Hz - 6 kHz band.

    python tools/audio/music/combat_level.py <capture folder> [--margin 3] [--offsets 5] [--json out.json]

The capture folder holds duel.avi, blades.wav and capture.log. Each track is the in-game sum at full intensity
(base and percussion at 0 dB, tension at -3 dB), looped to the capture length and started at several offsets.
"""
import argparse
import json
import re
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).parent))
from duel_mix import RATE, margin, stereo

MUSIC = Path(__file__).resolve().parents[3] / "assets" / "audio" / "music"
LAYERS = (("base", 0.0), ("percussion", 0.0), ("tension", -3.0))
CLIMAX = ("climax", -3.0)
PRIORITY = ("swing", "hit", "block", "parry", "clash")
PREFIXES = ("arena_", "boss_", "mode_", "side_")
WINDOW = 0.18
LEAD = 0.02


def tracks():
    names = sorted(path.name[: -len("_base.ogg")] for path in MUSIC.glob("*_base.ogg"))
    return [name for name in names if name.startswith(PREFIXES) and (MUSIC / f"{name}_percussion.ogg").exists()]


def full_intensity(name, climax=False):
    total = None
    for layer, gain in LAYERS + ((CLIMAX,) if climax else ()):
        path = MUSIC / f"{name}_{layer}.ogg"
        if not path.exists():
            continue
        audio = stereo(path) * 10 ** (gain / 20)
        if total is None:
            total = audio
        else:
            length = min(len(total), len(audio))
            total = total[:length] + audio[:length]
    return total


def looped(audio, start, length):
    first = round(start * RATE) % len(audio)
    repeats = (first + length) // len(audio) + 1
    return np.concatenate([audio] * repeats)[first:first + length]


def measure(capture, required, offsets):
    log = (capture / "capture.log").read_bytes().replace(b"\x00", b"").decode("utf-8", errors="replace")
    music_db = float(re.search(r"AT95_MUSIC_DB ([\d.-]+)", log)[1])
    sfx = stereo(capture / "duel.avi")
    blades = stereo(capture / "blades.wav") * 10 ** (-3 / 20)
    length = min(len(sfx), len(blades))
    events = [(float(time), label) for time, label in re.findall(r"AT95_EVENT ([\d.]+) (\w+)", log)
              if label in PRIORITY and float(time) + WINDOW < length / RATE]
    report = {"music_bus_db": round(music_db, 2), "margin_db": required, "events": len(events), "tracks": {}}
    for name in tracks():
        row = {}
        for climax in (False, True):
            if climax and not (MUSIC / f"{name}_climax.ogg").exists():
                continue
            worst = lowest_margins(full_intensity(name, climax), events, sfx[:length], blades[:length], music_db, offsets)
            key = "climax_" if climax else ""
            row[key + "min_db"] = {label: round(float(value), 2) for label, value in sorted(worst.items())}
            row[key + "headroom_db"] = round(float(min(worst.values()) - required), 2)
        report["tracks"][name] = row
    return report


def lowest_margins(audio, events, sfx, blades, music_db, offsets):
    worst = {}
    for index in range(offsets):
        music = looped(audio, index * len(audio) / RATE / offsets, len(sfx)) * 10 ** (music_db / 20)
        for time, label in events:
            source = blades if label == "swing" else sfx
            value = margin(source, music, time - LEAD, WINDOW, ((500, 6000),))
            worst[label] = min(worst.get(label, np.inf), value)
    return worst


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("capture", type=Path)
    parser.add_argument("--margin", type=float, default=3.0)
    parser.add_argument("--offsets", type=int, default=5)
    parser.add_argument("--json", type=Path)
    args = parser.parse_args(argv)
    report = measure(args.capture, args.margin, args.offsets)
    for name, row in report["tracks"].items():
        climax = f"  climax {row['climax_headroom_db']:+7.2f} dB" if "climax_headroom_db" in row else ""
        print(f"{name:28s} headroom {row['headroom_db']:+7.2f} dB{climax}  {row['min_db']}")
    if args.json is not None:
        args.json.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
