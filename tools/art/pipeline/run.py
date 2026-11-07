"""Converts source images to the game's grid, palette and rig formats.

    python tools/art/pipeline/run.py image art/source/guardian/idle_01.png --palette guardian
    python tools/art/pipeline/run.py rig guardian
    python tools/art/pipeline/run.py atlas art/processed/icons --output art/processed/icons_atlas.png
    python tools/art/pipeline/run.py sheet a.png b.png --columns 2 --output sheet.png
    python tools/art/pipeline/run.py gpl guardian
    python tools/art/pipeline/run.py reference guardian

Exit code 0 means no errors. Errors are listed per file, with coordinates, in report.txt and report.json.
"""
import argparse
import glob
import os
import subprocess
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import atlas
import image_steps as steps
import palettes
import process
from report import Report, log_time

ROOT = palettes.ROOT
DEFAULT_GODOT = "C:/Users/nickg/Downloads/Godot_v4.7.2-stable_win64_console.exe"


def parse_size(text):
    width, height = text.lower().split("x")
    return int(width), int(height)


def run_image(args):
    palette = palettes.load(args.palette)
    output = args.output or os.path.join(ROOT, "art", "processed", palette.name)
    os.makedirs(output, exist_ok=True)
    report = Report()
    for path in args.inputs:
        image = process.process_image(path, palette, report, block=args.block, chroma_tolerance=args.tolerance, max_distance=args.max_distance, expect=parse_size(args.expect) if args.expect else None, allow_partial=args.allow_partial, outline=not args.no_outline)
        steps.save_png(image, os.path.join(output, os.path.splitext(os.path.basename(path))[0] + ".png"))
    return report, output


def run_rig(args):
    source = args.source or os.path.join(ROOT, "art", "source")
    output = args.output or os.path.join(ROOT, "art", "processed")
    report = Report()
    process.process_rig(args.id, source, output, report)
    return report, os.path.join(output, args.id)


def run_atlas(args):
    paths = sorted(glob.glob(os.path.join(args.folder, "*.png")))
    output = args.output
    atlas.build_atlas(paths, output, os.path.splitext(output)[0] + ".json", args.width, args.padding)
    return Report(), os.path.dirname(output) or "."


def run_sheet(args):
    atlas.build_spritesheet(args.inputs, args.output, args.columns)
    return Report(), os.path.dirname(args.output) or "."


def run_gpl(args):
    output = args.output or os.path.join(ROOT, "art", "palettes")
    selected = args.ids or list(palettes.TITLES)
    for identifier in selected:
        palettes.write_gpl(palettes.load(identifier), os.path.join(output, f"{os.path.basename(identifier)}.gpl"))
    return Report(), output


def run_reference(args):
    godot = args.godot or os.environ.get("GODOT", DEFAULT_GODOT)
    output = args.output or os.path.join(ROOT, "art", "reference", args.id)
    os.makedirs(output, exist_ok=True)
    code = subprocess.call([godot, "--path", ROOT, "--resolution", "640x360", "res://tools/art/pipeline/reference_export.tscn", "--", args.id, os.path.abspath(output)])
    if code != 0:
        raise SystemExit(code)
    return Report(), output


def build_parser():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    commands = parser.add_subparsers(dest="command", required=True)
    image = commands.add_parser("image")
    image.add_argument("inputs", nargs="+")
    image.add_argument("--palette", required=True)
    image.add_argument("--output")
    image.add_argument("--block", type=float)
    image.add_argument("--tolerance", type=float, default=steps.DEFAULT_CHROMA_TOLERANCE)
    image.add_argument("--max-distance", type=float, default=steps.DEFAULT_MAX_DISTANCE)
    image.add_argument("--expect")
    image.add_argument("--allow-partial", action="store_true")
    image.add_argument("--no-outline", action="store_true")
    image.set_defaults(handler=run_image)
    rig = commands.add_parser("rig")
    rig.add_argument("id")
    rig.add_argument("--source")
    rig.add_argument("--output")
    rig.set_defaults(handler=run_rig)
    atlas_command = commands.add_parser("atlas")
    atlas_command.add_argument("folder")
    atlas_command.add_argument("--output", required=True)
    atlas_command.add_argument("--width", type=int, default=atlas.DEFAULT_WIDTH)
    atlas_command.add_argument("--padding", type=int, default=atlas.DEFAULT_PADDING)
    atlas_command.set_defaults(handler=run_atlas)
    sheet = commands.add_parser("sheet")
    sheet.add_argument("inputs", nargs="+")
    sheet.add_argument("--columns", type=int, required=True)
    sheet.add_argument("--output", required=True)
    sheet.set_defaults(handler=run_sheet)
    gpl = commands.add_parser("gpl")
    gpl.add_argument("ids", nargs="*")
    gpl.add_argument("--output")
    gpl.set_defaults(handler=run_gpl)
    reference = commands.add_parser("reference")
    reference.add_argument("id")
    reference.add_argument("--output")
    reference.add_argument("--godot")
    reference.set_defaults(handler=run_reference)
    for sub in (image, rig):
        sub.add_argument("--manual-minutes", type=float)
    return parser


def main(argv=None):
    args = build_parser().parse_args(argv)
    started = time.perf_counter()
    report, folder = args.handler(args)
    elapsed = time.perf_counter() - started
    if report.files:
        report.save(folder)
        print(report.text(), end="")
    if args.command in ("image", "rig"):
        log_time(folder, args.command, elapsed, getattr(args, "manual_minutes", None))
    return 1 if report.error_count() else 0


if __name__ == "__main__":
    sys.exit(main())
