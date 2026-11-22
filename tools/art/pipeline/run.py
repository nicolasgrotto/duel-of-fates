"""Converts source images to the game's grid, palette and rig formats.

    python tools/art/pipeline/run.py image art/source/guardian/idle_01.png --palette guardian
    python tools/art/pipeline/run.py rig guardian
    python tools/art/pipeline/run.py atlas art/processed/icons --output art/processed/icons_atlas.png
    python tools/art/pipeline/run.py sheet a.png b.png --columns 2 --output sheet.png
    python tools/art/pipeline/run.py gpl guardian
    python tools/art/pipeline/run.py reference guardian
    python tools/art/pipeline/run.py parts guardian art/source/guardian/idle_01.png --variant ai --parts head,hair,torso
    python tools/art/pipeline/run.py repack guardian --variant ai --manual-minutes 12
    python tools/art/pipeline/run.py poses guardian
    python tools/art/pipeline/run.py frames guardian
    python tools/art/pipeline/run.py reactions heron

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
import extract
import frames
import mannequin
import image_steps as steps
import palettes
import process
import variant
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


def run_parts(args):
    godot = args.godot or os.environ.get("GODOT", DEFAULT_GODOT)
    palette = palettes.load(args.palette or args.id)
    layout_folder = args.layout or os.path.join(ROOT, "art", "processed", args.id, "layout")
    layout = os.path.join(layout_folder, f"{args.id}_layout.json")
    if not os.path.exists(layout):
        os.makedirs(layout_folder, exist_ok=True)
        code = subprocess.call([godot, "--path", ROOT, "--resolution", "640x360", "res://tools/art/pipeline/rig_export.tscn", "--", args.id, os.path.abspath(layout_folder)])
        if code != 0:
            raise SystemExit(code)
    base_art = variant.base_art_path(ROOT, args.id)
    with open(base_art, encoding="utf-8") as handle:
        pivots = variant.read_pivots(handle.read())
    source = steps.load_rgba(args.image)
    keyed, _ = steps.remove_chroma(source, args.tolerance)
    period, offset_x, offset_y = steps.detect_block(keyed) if args.block is None else (args.block, 0.0, 0.0)
    reduced = steps.reduce_to_grid(keyed, period, offset_x, offset_y)
    parts = [name.strip() for name in args.parts.split(",") if name.strip()]
    base_fill = [name.strip() for name in (args.fill_from_code or "").split(",") if name.strip()]
    results, stats, _ = extract.extract_parts(layout, ROOT, reduced, palette, parts, pivots=pivots, base_fill=base_fill)
    report = Report()
    name = os.path.basename(args.image)
    report.stat(name, "block", period)
    for key, value in stats.items():
        report.stat(name, key, value)
    for part, data in results.items():
        report.stat(part, "size", f"{data['color'].shape[1]}x{data['color'].shape[0]}")
        report.stat(part, "from_image", data["known"])
        report.stat(part, "filled_hidden", data["hidden"])
        report.stat(part, "filled_from_code", data["from_base"])
        report.cleaned(part, "orphans", data["orphans"])
        report.cleaned(part, "specks", data["specks"])
        for x, y in data["review"]:
            report.manual(part, "isolated_detail", "pixel isolado de outro slot: conferir se é detalhe real", x, y)
        for code, message, x, y in extract.check_part(data["color"], palette):
            report.error(part, code, message, x, y)
    missing = sorted(set(parts) - set(results))
    for part in missing:
        report.error(part, "missing_part", "a peça não aparece no rig exportado")
    target = os.path.join(ROOT, "assets", "characters", f"{args.id}_{args.variant}")
    processed = os.path.join(ROOT, "art", "processed", args.id, args.variant)
    variant.write_variant(base_art, target, results, palette, processed)
    return report, processed


def run_repack(args):
    palette = palettes.load(args.palette or args.id)
    target = os.path.join(ROOT, "assets", "characters", f"{args.id}_{args.variant}")
    processed = os.path.join(ROOT, "art", "processed", args.id, args.variant)
    report = Report()
    variant.repack(target, processed, palette, report, extract.check_part)
    return report, processed


def run_poses(args):
    godot = args.godot or os.environ.get("GODOT", DEFAULT_GODOT)
    suffix = ("_reactions" if args.reactions else "") + (f"_c{args.costume}" if args.costume else "")
    raw = os.path.join(ROOT, "art", "processed", args.id, "poses_raw" + suffix)
    os.makedirs(raw, exist_ok=True)
    mode = ["reactions"] if args.reactions else []
    code = subprocess.call([godot, "--path", ROOT, "--resolution", "1280x720", "res://tools/art/pipeline/pose_export.tscn", "--", args.id, os.path.abspath(raw), str(args.costume)] + mode)
    if code != 0:
        raise SystemExit(code)
    output = os.path.join(ROOT, "art", "reference", args.id, "poses" + suffix)
    palette = palettes.load(args.palette or args.id)
    if args.reactions:
        mannequin.export(raw, ROOT, palette, output, mannequin.REACTION_PLAN)
        return Report(), output
    mannequin.export(raw, ROOT, palette, output)
    mannequin.arm_reference(os.path.dirname(variant.base_art_path(ROOT, args.id)), palette, output)
    return Report(), output


def run_anchors(args):
    palette = palettes.load(args.palette or args.id)
    reference = args.reference or os.path.join(ROOT, "art", "reference", args.id, "poses")
    source = args.source or frames.source_folder(ROOT, args.id)
    report = Report()
    found, issues, mismatched = frames.refresh_anchors(args.id, reference, source, ROOT, palette)
    for name in mismatched:
        report.error(name, "frame_changed", "o quadro recalculado difere do PNG atual; âncoras não gravadas")
    for name, codes in issues.items():
        report.stat(name, "eye_visible", found[name]["eye_visible"])
        for code in codes:
            report.error(name, code, f"âncora: {code}")
    return report, os.path.join(ROOT, "art", "processed", args.id, "drawn")


def run_frames(args):
    palette = palettes.load(args.palette or args.id)
    suffix = f"_c{args.costume}" if args.costume else ""
    reference = args.reference or os.path.join(ROOT, "art", "reference", args.id, "poses" + suffix)
    source = args.source or frames.source_folder(ROOT, args.id, suffix)
    report = Report()
    frames.build(args.id, reference, source, ROOT, palette, report, suffix)
    return report, os.path.join(ROOT, "art", "processed", args.id, "drawn" + suffix)


def run_reactions(args):
    palette = palettes.load(args.palette or args.id)
    report = Report()
    frames.add_reactions(args.id, ROOT, palette, report)
    return report, os.path.join(ROOT, "art", "processed", args.id, "drawn")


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
    parts = commands.add_parser("parts")
    parts.add_argument("id")
    parts.add_argument("image")
    parts.add_argument("--variant", required=True)
    parts.add_argument("--parts", required=True)
    parts.add_argument("--palette")
    parts.add_argument("--fill-from-code")
    parts.add_argument("--layout")
    parts.add_argument("--block", type=float)
    parts.add_argument("--tolerance", type=float, default=steps.DEFAULT_CHROMA_TOLERANCE)
    parts.add_argument("--godot")
    parts.set_defaults(handler=run_parts)
    repack = commands.add_parser("repack")
    repack.add_argument("id")
    repack.add_argument("--variant", required=True)
    repack.add_argument("--palette")
    repack.set_defaults(handler=run_repack)
    poses = commands.add_parser("poses")
    poses.add_argument("id")
    poses.add_argument("--palette")
    poses.add_argument("--godot")
    poses.add_argument("--costume", type=int, default=0)
    poses.add_argument("--reactions", action="store_true")
    poses.set_defaults(handler=run_poses)
    anchors_command = commands.add_parser("anchors")
    anchors_command.add_argument("id")
    anchors_command.add_argument("--palette")
    anchors_command.add_argument("--reference")
    anchors_command.add_argument("--source")
    anchors_command.set_defaults(handler=run_anchors)
    frames_command = commands.add_parser("frames")
    frames_command.add_argument("id")
    frames_command.add_argument("--palette")
    frames_command.add_argument("--reference")
    frames_command.add_argument("--source")
    frames_command.add_argument("--costume", type=int, default=0)
    frames_command.set_defaults(handler=run_frames)
    reactions_command = commands.add_parser("reactions")
    reactions_command.add_argument("id")
    reactions_command.add_argument("--palette")
    reactions_command.set_defaults(handler=run_reactions)
    for sub in (image, rig, parts, repack, frames_command):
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
    if args.command in ("image", "rig", "parts", "repack", "frames"):
        log_time(folder, args.command, elapsed, getattr(args, "manual_minutes", None))
    return 1 if report.error_count() else 0


if __name__ == "__main__":
    sys.exit(main())
