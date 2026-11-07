import json
import os

import numpy as np

import image_steps as steps
import palettes as palette_module


def process_image(path, palette, report, name=None, block=None, chroma_tolerance=steps.DEFAULT_CHROMA_TOLERANCE, max_distance=steps.DEFAULT_MAX_DISTANCE, expect=None, allow_partial=False, outline=True, blade_colors=()):
    name = name or os.path.basename(path)
    source = steps.load_rgba(path)
    report.stat(name, "source_size", f"{source.shape[1]}x{source.shape[0]}")
    keyed, chroma_count = steps.remove_chroma(source, chroma_tolerance)
    report.cleaned(name, "chroma", chroma_count)
    if block is None and expect is not None:
        block = source.shape[1] / float(expect[0])
    if block is None:
        period, offset_x, offset_y = steps.detect_block(keyed)
    else:
        period, offset_x, offset_y = float(block), 0.0, 0.0
    report.stat(name, "block", period)
    reduced = steps.reduce_to_grid(keyed, period, offset_x, offset_y) if period > 1.0 else keyed
    report.stat(name, "size", f"{reduced.shape[1]}x{reduced.shape[0]}")
    return finish_image(reduced, palette, report, name, max_distance, expect, allow_partial, outline, blade_colors)


def finish_image(image, palette, report, name, max_distance=steps.DEFAULT_MAX_DISTANCE, expect=None, allow_partial=False, outline=True, blade_colors=()):
    residue = steps.magenta_residue(image)
    for y, x in zip(*np.nonzero(residue)):
        report.error(name, "magenta_residue", "resíduo do fundo magenta", x, y)
    for x, y in steps.rim_light_pixels(image, palette, blade_colors):
        if not residue[y, x]:
            report.error(name, "rim_light", "cor de recorte na borda; nas peças a luz vem do shader (D4)", x, y)
    if not allow_partial:
        partial = steps.partial_alpha(image)
        for y, x in zip(*np.nonzero(partial)):
            report.error(name, "partial_alpha", "pixel parcialmente transparente", x, y)
    black = image.copy()
    without_black, black_fixed = _fix_black(black, palette)
    report.cleaned(name, "black", black_fixed)
    quantized, off_palette, snapped = steps.quantize(without_black, palette, max_distance)
    report.cleaned(name, "snapped", snapped)
    for y, x in zip(*np.nonzero(off_palette)):
        if residue[y, x]:
            continue
        color = "#%02x%02x%02x" % tuple(int(c) for c in quantized[y, x, :3])
        report.error(name, "off_palette", f"cor {color} fora da paleta", x, y)
    cleaned, orphans = steps.remove_orphans(quantized)
    report.cleaned(name, "orphans", orphans)
    for y, x in zip(*np.nonzero(steps.interior_holes(quantized))):
        report.manual(name, "hole", "furo dentro da silhueta: a cor pode ter saído com o chroma", x, y)
    cleaned, specks, review = steps.clean_specks(cleaned, palette)
    report.cleaned(name, "specks", specks)
    for x, y in review:
        report.manual(name, "isolated_detail", "pixel isolado de outro slot: conferir se é detalhe real", x, y)
    if outline:
        cleaned, outlined = steps.darken_shadow_outline(cleaned, palette)
        report.cleaned(name, "outline", outlined)
    report.stat(name, "colors", steps.distinct_colors(cleaned))
    report.stat(name, "palette_size", len(palette.colors()))
    if steps.distinct_colors(cleaned) > len(palette.colors()):
        report.error(name, "color_count", f"{steps.distinct_colors(cleaned)} cores na imagem, paleta tem {len(palette.colors())}")
    if expect is not None and (cleaned.shape[1], cleaned.shape[0]) != tuple(expect):
        report.error(name, "wrong_size", f"tamanho {cleaned.shape[1]}x{cleaned.shape[0]}, esperado {expect[0]}x{expect[1]}")
    return cleaned


def _fix_black(image, palette):
    solid = image[..., 3] > 0
    black = solid & (image[..., :3].max(axis=-1) <= steps.NEAR_BLACK)
    if not black.any():
        return image, 0
    prepared, _, _ = steps.quantize(image, palette)
    prepared[black, :3] = image[black, :3]
    fixed, count = steps.fix_black_outline(prepared, palette)
    result = image.copy()
    result[black] = fixed[black]
    return result, count


def process_rig(identifier, source_root, output_root, report, palette=None):
    folder = os.path.join(source_root, identifier)
    with open(os.path.join(folder, "parts.json"), encoding="utf-8") as handle:
        manifest = json.load(handle)
    palette = palette or palette_module.load(manifest.get("palette", identifier))
    blades = [palette.blade] if palette.blade else []
    blades += [palette_module.rgb(value.lstrip("#")) for value in manifest.get("blade_colors", [])]
    out_folder = os.path.join(output_root, identifier, "parts")
    os.makedirs(out_folder, exist_ok=True)
    frames = {}
    for frame_name, frame in sorted(manifest.get("frames", {}).items()):
        path = os.path.join(folder, frame["file"])
        frames[frame_name] = process_image(path, palette, report, frame["file"], frame.get("block"), frame.get("chroma_tolerance", steps.DEFAULT_CHROMA_TOLERANCE), expect=frame.get("size"), outline=False, blade_colors=blades)
        steps.save_png(frames[frame_name], os.path.join(output_root, identifier, os.path.splitext(frame["file"])[0] + ".png"))
    pieces = {}
    for part in manifest["parts"]:
        name = part["name"]
        origin = part.get("origin")
        if origin not in ("ai", "code"):
            report.error(name, "bad_origin", "a peça precisa declarar origem ai ou code")
            continue
        if origin == "code":
            pieces[name] = {"origin": "code"}
            continue
        frame = frames.get(part.get("frame"))
        if frame is None:
            report.error(name, "missing_frame", f"quadro {part.get('frame')} não existe no manifesto")
            continue
        x, y, width, height = part["rect"]
        if x < 0 or y < 0 or x + width > frame.shape[1] or y + height > frame.shape[0]:
            report.error(name, "bad_rect", f"recorte fora do quadro {frame.shape[1]}x{frame.shape[0]}", x, y)
            continue
        cut = frame[y:y + height, x:x + width].copy()
        if not (cut[..., 3] > 0).any():
            report.error(name, "empty_part", "recorte vazio", x, y)
            continue
        cut = _keep_slots(cut, part, palette, report, name)
        cut, outlined = steps.darken_shadow_outline(cut, palette)
        report.cleaned(name, "outline", outlined)
        steps.save_png(cut, os.path.join(out_folder, f"{name}_color.png"))
        steps.save_png(steps.material_map(cut, palette, palette_module.SLOT_INDEX), os.path.join(out_folder, f"{name}.png"))
        steps.save_png(steps.bevel_normal(cut[..., 3], manifest.get("bevel", 2)), os.path.join(out_folder, f"{name}_n.png"))
        pieces[name] = {"origin": "ai", "size": [width, height], "pivot": part.get("pivot", [0, 0]), "frame": part["frame"]}
        report.stat(name, "colors", steps.distinct_colors(cut))
    with open(os.path.join(output_root, identifier, "pieces.json"), "w", encoding="utf-8", newline="\n") as handle:
        json.dump({"id": identifier, "palette": palette.name, "pieces": pieces}, handle, indent=1, sort_keys=True)
        handle.write("\n")
    return pieces


def _keep_slots(cut, part, palette, report, name):
    allowed = part.get("slots")
    if not allowed:
        return cut
    table = palette.lookup()
    result = cut.copy()
    for y, x in zip(*np.nonzero(cut[..., 3] > 0)):
        entry = table.get(tuple(int(c) for c in cut[y, x, :3]))
        if entry is not None and entry[0] not in allowed:
            report.manual(name, "foreign_slot", f"slot {entry[0]} fora do esperado para a peça", x, y)
    return result
