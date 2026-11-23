import argparse
import hashlib
import itertools
import json
from pathlib import Path
import shutil

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

import reproduce as proof


ROOT = proof.HERE.parent
ROUTES = ('aurora', 'eclipse')
LAYERS = proof.LAYERS
RADII = (0, 0.9, 1.6, 2.4)
ACCENTS = {('aurora', 5): (100, 242, 246), ('eclipse', 5): (255, 163, 67)}


def crop(path, part):
    image = Image.open(path).convert('RGB')
    if image.size != proof.SOURCE:
        raise ValueError(f'{path.name}: source is {image.size}, expected {proof.SOURCE}')
    pixels = np.asarray(image.crop((4, 2, 1668, 938)).resize(proof.FRAME, proof.NEAREST), dtype=np.int32)
    visible = np.sum((pixels - proof.MAGENTA) ** 2, axis=-1) >= 72 ** 2
    if part == 'far' and not visible.all():
        raise ValueError(f'{path.name}: key color in an opaque background')
    if part != 'far' and (visible.all() or not visible.any()):
        raise ValueError(f'{path.name}: no separate magenta-keyed artwork')
    return pixels, visible


def common_palette(images, accent):
    samples = []
    for pixels, mask in images.values():
        colors = pixels[mask]
        samples.append(colors[::max(1, len(colors) // 24000)][:24000])
    colors = np.concatenate(samples).astype(np.uint8)
    sample = Image.fromarray(colors[:, None, :])
    count = proof.MAX_PANEL_COLORS - int(accent is not None)
    quantized = sample.quantize(colors=count, method=Image.Quantize.MEDIANCUT)
    palette = np.asarray(quantized.getpalette()[:count * 3], dtype=np.int32).reshape(-1, 3)
    if accent is not None:
        palette = np.vstack((palette, accent))
    return np.unique(palette, axis=0)


def regions(pixels, visible, palette, radius):
    color_index = np.sum((pixels[..., None, :] - palette) ** 2, axis=-1).argmin(axis=-1)
    rgba = np.zeros((*pixels.shape[:2], 4), dtype=np.uint8)
    rgba[visible, :3] = palette[color_index[visible]]
    rgba[visible, 3] = 255
    if radius:
        colors = np.unique(rgba.reshape(-1, 4), axis=0)
        clean = proof.redraw_regions(rgba, colors, radius)
        if not visible.all():
            mask = Image.fromarray(visible.astype(np.uint8) * 255).filter(ImageFilter.GaussianBlur(radius))
            silhouette = np.asarray(mask) >= 128
            new_ink = silhouette & (clean[..., 3] == 0)
            clean[new_ink, :3] = palette[color_index[new_ink]]
            clean[..., 3] = np.where(silhouette, 255, 0)
            clean[~silhouette] = 0
        rgba = clean
    return Image.fromarray(rgba), proof.edge_steps(rgba)


def choose_grid(images, palette):
    alternatives, attempts = {}, {}
    for part, (pixels, mask) in images.items():
        alternatives[part], attempts[part] = [], []
        for radius in RADII:
            layer, measure = regions(pixels, mask, palette, radius)
            measure['radius_px'] = radius
            attempts[part].append(measure)
            if measure['mode_px'] == 1 and measure['p90_px'] <= proof.MAX_EDGE_P90:
                alternatives[part].append((layer, measure))
    for variants in itertools.product(*alternatives.values()):
        p90 = [measure['p90_px'] for _, measure in variants]
        if max(p90) - min(p90) <= proof.MAX_EDGE_P90_SPREAD:
            return dict(zip(images, variants)), attempts
    return {}, attempts


def selected_png(source, destination):
    if destination.exists():
        if source.read_bytes() != destination.read_bytes():
            raise FileExistsError(destination)
        return
    destination.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(source, destination)


def panel(route, index, inputs, output):
    name = f'{route}_{index}'
    sources, staged, errors = {}, {}, {}
    for part in LAYERS if index != 6 else ('far',):
        key = f'{name}_{part}'
        if key not in inputs:
            errors[part] = 'pending generation'
            continue
        for number, attempt in enumerate(inputs[key], 1):
            source = ROOT / route / 'candidates_30_11' / f'{key}_{number:02}.png'
            selected_png(Path(attempt['path']), source)
        sources[part] = source
        try:
            staged[part] = crop(source, part)
        except ValueError as error:
            errors[part] = str(error)
        if attempt.get('rejection'):
            errors[part] = attempt['rejection']
    if errors:
        return {}, {'errors': errors}
    palette = common_palette(staged, ACCENTS.get((route, index)))
    chosen, attempts = choose_grid(staged, palette)
    report = {'attempted_pixel_scale': attempts, 'files': {}}
    if not chosen:
        report['errors'] = {'grid': 'pixel mode, P90 or cross-layer P90 failed'}
        chosen = {part: regions(pixels, mask, palette, 0) for part, (pixels, mask) in staged.items()}
    layers = {}
    for part in LAYERS:
        key = f'{name}_{part}'
        if part in chosen:
            image, measure = chosen[part]
            source = sources[part]
        else:
            image = Image.new('RGBA', proof.FRAME)
            measure = {'empty_by_brief': True}
            source = ROOT / route / 'candidates_30_11' / f'{key}_01.png'
            if not source.exists():
                Image.new('RGB', proof.SOURCE, proof.MAGENTA).save(source)
        layers[part] = image
        target = output / f'{key}_704.png'
        image.save(target)
        report['files'][part] = {'source': source.relative_to(ROOT).as_posix(),
                                 'source_sha256': hashlib.sha256(source.read_bytes()).hexdigest(),
                                 'converted_sha256': hashlib.sha256(target.read_bytes()).hexdigest(),
                                 'scale': measure}
    for step in range(101):
        proof.camera_crop(tuple(layers.values()), step / 100)
    union = np.unique(np.concatenate([proof.opaque_colors(np.asarray(layer)) for layer in layers.values()]), axis=0)
    report['opaque_color_union'] = len(union)
    p90 = [entry['scale']['p90_px'] for entry in report['files'].values() if 'p90_px' in entry['scale']]
    report['p90_spread_px'] = max(p90) - min(p90)
    report['camera_positions'] = 101
    return layers, report


def sheet(route, panels, metrics, output):
    page = Image.new('RGB', (1496, 1350), '#131a22')
    draw = ImageDraw.Draw(page)
    draw.text((24, 14), f'G-7  /  {route.capitalize()}', font=proof.font(28), fill='#ebe5dc')
    for x, label in ((24, 'Composição'), (458, 'Fundo'), (798, 'Meio'), (1138, 'Frente')):
        draw.text((x, 56), label, font=proof.font(18), fill='#aab9c6')
    for index, parts in panels.items():
        y = 92 + (index - 1) * 207
        if not parts:
            draw.text((24, y), f'{index:02}  |  camadas pendentes', font=proof.font(17), fill='#d99689')
            continue
        status = 'reprovada na grade' if metrics[index].get('errors') else ''
        color = '#d99689' if status else '#ebe5dc'
        draw.text((24, y), f'{index:02}  {status}', font=proof.font(16), fill=color)
        proof.tile(page, proof.camera_crop(tuple(parts.values()), 0.5), 24, y + 23, 320, 180)
        for x, part in zip((458, 798, 1138), LAYERS):
            proof.tile(page, parts[part], x, y + 23, 320, 180)
    page.save(output / 'folha.png')


def main():
    cli = argparse.ArgumentParser()
    cli.add_argument('manifest', type=Path)
    cli.add_argument('output', type=Path)
    cli.add_argument('--publish', action='store_true')
    args = cli.parse_args()
    inputs = json.loads(args.manifest.read_text(encoding='utf-8'))
    checked = {}
    for route in ROUTES:
        output = args.output / route
        output.mkdir(parents=True)
        approved = proof.HERE / 'preview_grid' / route
        panels = {1: {part: Image.open(approved / f'{route}_1_{part}_704.png').convert('RGBA') for part in LAYERS}}
        for part in LAYERS:
            selected_png(approved / f'{route}_1_{part}_704.png', output / f'{route}_1_{part}_704.png')
        metrics = {1: json.loads((approved / 'metrics.json').read_text(encoding='utf-8'))}
        for index in range(2, 7):
            panels[index], metrics[index] = panel(route, index, inputs, output)
        sheet(route, panels, metrics, output)
        (output / 'metrics.json').write_text(json.dumps(metrics, indent=2) + '\n', encoding='utf-8')
        checked[route] = metrics
    if args.publish:
        if any(value.get('errors') for metrics in checked.values() for value in metrics.values()):
            raise SystemExit('At least one board has failed the production gate')
        for route, metrics in checked.items():
            for index in range(2, 7):
                for part, record in metrics[index]['files'].items():
                    source = ROOT / record['source']
                    selected_png(source, ROOT / route / f'{route}_{index}_{part}.png')


if __name__ == '__main__':
    main()
