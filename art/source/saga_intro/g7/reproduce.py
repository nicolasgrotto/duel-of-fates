import argparse
import hashlib
import json
import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

HERE = Path(__file__).resolve().parent
SOURCE = (1672, 941)
FRAME = (704, 396)
VIEW = (640, 360)
NEAREST = Image.Resampling.NEAREST
MAGENTA = (255, 0, 255)
DEPTH = (0.2, 0.6, 1.0)
MAX_EDGE_P90 = 6
MAX_EDGE_P90_SPREAD = 3
MAX_PANEL_COLORS = 16
LAYERS = ('far', 'middle', 'front')
CAMERA_FROM = (-20, 0)
CAMERA_TO = (20, -6)
PALETTES = {
    'aurora': ('#030611', '#050b17', '#0a1221', '#0d182b', '#14223b', '#1a2c49', '#254064', '#15364d',
               '#1f5470', '#2a6582', '#3684a2', '#4cb1c6', '#72d4de', '#9ee8ef', '#c5f4f4', '#1f335b'),
    'eclipse': ('#0b0710', '#140b17', '#21111f', '#301724', '#42202c', '#522936', '#6c3c42', '#302739',
                '#513c46', '#685654', '#8d6660', '#a15e36', '#c48443', '#e3a558', '#f4cb81', '#f8e3af'),
}
FAR_SWATCHES = {'aurora': (0, 2, 4, 15, 6, 8), 'eclipse': (0, 1, 2, 3, 6, 8, 10)}
ROUTES = (
    ((545, 151), (604, 142), (639, 108), (718, 93)),
    ((549, 158), (605, 172), (622, 211), (712, 221)),
    ((538, 163), (568, 199), (550, 229), (516, 336)),
)


def ellipse(center, radii):
    angle = math.radians(-13)
    points = []
    for index in range(128):
        t = index / 128 * math.tau
        x, y = math.cos(t) * radii[0], math.sin(t) * radii[1]
        points.append((round(center[0] + x * math.cos(angle) - y * math.sin(angle)),
                       round(center[1] + x * math.sin(angle) + y * math.cos(angle))))
    return points


def curves(paint, shades):
    for index, (start, first, second, end) in enumerate(ROUTES):
        points = []
        for step in range(160):
            t = step / 159
            weights = ((1-t)**3, 3*(1-t)**2*t, 3*(1-t)*t*t, t**3)
            points.append(tuple(round(sum(weight * point[dimension] for weight, point in
                                          zip(weights, (start, first, second, end)))) for dimension in (0, 1)))
        paint.line(points, fill=shades[0], width=5)
        paint.line(points, fill=shades[1 + (index == 0)], width=2)


def guide(path, layer):
    image = Image.new('RGB', FRAME, MAGENTA)
    paint = ImageDraw.Draw(image)
    palette = PALETTES[path]
    if layer == 'middle':
        paint.polygon(ellipse((435, 184), (125, 61)), fill=palette[3])
        paint.polygon(ellipse((435, 178), (125, 59)), fill=palette[7])
        paint.polygon(ellipse((435, 177), (118, 53)), fill=palette[9])
        paint.polygon(ellipse((435, 179), (106, 42)), fill=MAGENTA)
        paint.polygon([(520, 142), (553, 141), (576, 155), (567, 169), (533, 175), (517, 161)], fill=palette[6])
        paint.polygon([(538, 147), (560, 146), (568, 152), (563, 164), (536, 166)], fill=palette[10])
        if path == 'eclipse':
            curves(paint, palette[11:14])
    elif path == 'aurora':
        curves(paint, palette[10:13])
    else:
        paint.polygon([(586, 122), (602, 113), (629, 114), (647, 120), (657, 131), (631, 138),
                       (607, 136), (604, 143), (588, 140), (579, 133)], fill=palette[7])
        paint.polygon([(529, 226), (539, 220), (562, 218), (581, 222), (594, 232), (575, 239),
                       (550, 237), (537, 244), (524, 240)], fill=palette[7])
    return image.resize(SOURCE, NEAREST)


def prepare():
    destination = HERE / 'guides'
    destination.mkdir(exist_ok=False)
    for path in PALETTES:
        for layer in ('middle', 'front'):
            guide(path, layer).save(destination / f'{path}_1_{layer}.png')


def colors(path):
    return np.array([[int(code[i:i+2], 16) for i in (1, 3, 5)] for code in PALETTES[path]], dtype=np.int32)


def opaque_colors(pixels):
    return np.unique(pixels[pixels[..., 3] == 255, :3], axis=0)


def redraw_regions(pixels, palette, radius):
    planes = [np.all(pixels == color, axis=-1) for color in palette]
    votes = [np.asarray(Image.fromarray(plane.astype(np.uint8) * 255)
                        .filter(ImageFilter.GaussianBlur(radius))) for plane in planes]
    return palette[np.argmax(votes, axis=0)]


def rebuild_far(pixels, sky):
    rebuilt = redraw_regions(pixels[..., :3], opaque_colors(pixels), 7)
    foreground = np.any(pixels[..., :3] != sky, axis=-1)
    solid_regions = Image.fromarray(foreground.astype(np.uint8) * 255)
    solid_regions = solid_regions.filter(ImageFilter.MinFilter(5)).filter(ImageFilter.MaxFilter(29))
    isolated_stars = foreground & (np.asarray(solid_regions) == 0)
    rebuilt[isolated_stars] = pixels[isolated_stars, :3]
    return rebuilt


def edge_steps(pixels):
    color_steps = (np.any(pixels[1:] != pixels[:-1], axis=-1),
                   np.any(pixels[:, 1:] != pixels[:, :-1], axis=-1).T)
    lengths = []
    for edges in color_steps:
        turns = np.diff(np.pad(edges.astype(np.int8), ((0, 0), (1, 1))), axis=1)
        _, starts = np.where(turns == 1)
        _, ends = np.where(turns == -1)
        lengths.extend((ends - starts)[(starts > 0) & (ends < edges.shape[1])])
    if not lengths:
        raise ValueError('no measurable edge steps')
    counts = np.bincount(lengths)
    return {
        'samples': len(lengths),
        'mode_px': int(counts.argmax()),
        'one_pixel_share': round(float(counts[1] / len(lengths)), 4),
        'p90_px': int(np.percentile(lengths, 90, method='higher')),
    }


def verify_scale(layers):
    steps = {name: edge_steps(np.asarray(image)) for name, image in zip(LAYERS, layers)}
    coarse = [name for name, value in steps.items()
              if value['mode_px'] != 1 or value['p90_px'] > MAX_EDGE_P90]
    if coarse:
        raise ValueError(f'edge scale outside limits: {coarse} ({steps})')
    ninety = [metric['p90_px'] for metric in steps.values()]
    if max(ninety) - min(ninety) > MAX_EDGE_P90_SPREAD:
        raise ValueError(f'edge scale differs between layers: {steps}')
    union = np.unique(np.concatenate([opaque_colors(np.asarray(image)) for image in layers]), axis=0)
    if len(union) > MAX_PANEL_COLORS:
        raise ValueError(f'{len(union)} opaque colors exceed {MAX_PANEL_COLORS}')
    return {'layers': steps, 'p90_spread_px': max(ninety) - min(ninety), 'opaque_color_union': len(union)}


def convert(file, path, layer):
    raw = Image.open(file).convert('RGB')
    if raw.size != SOURCE:
        raise ValueError(f'{file.name}: expected {SOURCE}, got {raw.size}')
    x, y = (SOURCE[0] - 1664) // 2, (SOURCE[1] - 936) // 2
    sampled = np.array(raw.crop((x, y, x + 1664, y + 936)).resize(FRAME, NEAREST), dtype=np.int32)
    chroma = np.sum((sampled - MAGENTA) ** 2, axis=-1) < 72**2
    if layer == 'far' and chroma.any():
        raise ValueError(f'{file.name}: magenta in an opaque background')
    lookup = colors(path)
    if layer == 'far':
        lookup = lookup[list(FAR_SWATCHES[path])]
    indices = np.sum((sampled[..., None, :] - lookup) ** 2, axis=-1).argmin(axis=-1)
    rgba = np.zeros((*sampled.shape[:2], 4), dtype=np.uint8)
    rgba[~chroma, :3] = lookup[indices[~chroma]]
    rgba[~chroma, 3] = 255
    if layer != 'far' and (not chroma.any() or chroma.all()):
        raise ValueError(f'{file.name}: overlay must have both art and transparency')
    if layer == 'far':
        rgba[..., :3] = rebuild_far(rgba, lookup[0])
    if layer == 'middle':
        distinct = np.unique(rgba.reshape(-1, 4), axis=0)
        rebuilt = redraw_regions(rgba, distinct, 0.9)
        interior = (~chroma) & (rebuilt[..., 3] == 255)
        rgba[interior] = rebuilt[interior]
    return Image.fromarray(rgba), {
        'size': list(raw.size),
        'keyed_pixels': int(chroma.sum()),
        'colors': len(opaque_colors(rgba)),
        'source_sha256': hashlib.sha256(file.read_bytes()).hexdigest(),
        'rgba_sha256': hashlib.sha256(rgba.tobytes()).hexdigest(),
    }


def crop_box(depth, time):
    motion = [end - start for start, end in zip(CAMERA_FROM, CAMERA_TO)]
    eased = time * time * (3 - 2 * time)
    crop_offset = [round(start + delta * eased * depth) for start, delta in zip(CAMERA_FROM, motion)]
    x = (FRAME[0] - VIEW[0]) // 2 + crop_offset[0]
    y = (FRAME[1] - VIEW[1]) // 2 + crop_offset[1]
    box = (x, y, x + VIEW[0], y + VIEW[1])
    if x < 0 or y < 0 or box[2] > FRAME[0] or box[3] > FRAME[1]:
        raise ValueError('camera exceeds the supplied margin')
    return box


def camera_crop(layers, time):
    scene = Image.new('RGBA', VIEW)
    for layer, depth in zip(layers, DEPTH):
        scene.alpha_composite(layer.crop(crop_box(depth, time)))
    if scene.getchannel('A').getextrema() != (255, 255):
        raise ValueError('the viewport exposed an empty border')
    return scene


def verify_sweep(path, layers):
    metrics = {
        'frames': 101, 'empty_border_frames': 0,
        'camera_from': CAMERA_FROM, 'camera_to': CAMERA_TO,
        'depth': DEPTH,
    }
    if path == 'aurora':
        attached = 0
        middle = layers[1].getchannel('A')
        front = layers[2].getchannel('A')
        for step in range(101):
            time = step / 100
            camera_crop(layers, time)
            mx, my, _, _ = crop_box(DEPTH[1], time)
            fx, fy, _, _ = crop_box(DEPTH[2], time)
            docks = []
            for root, *_ in ROUTES:
                x, y = root
                cx, cy = x + mx - fx, y + my - fy
                docks.append(bool(front.crop((x-2, y-2, x+3, y+3)).getbbox())
                             and bool(middle.crop((cx-2, cy-2, cx+3, cy+3)).getbbox()))
            attached += all(docks)
        metrics['frames_with_all_routes_at_dock'] = attached
    else:
        occluded = []
        for step in range(101):
            time = step / 100
            camera_crop(layers, time)
            middle = np.asarray(layers[1].crop(crop_box(DEPTH[1], time)))
            hulls = np.asarray(layers[2].crop(crop_box(DEPTH[2], time)))[..., 3] > 0
            amber = (middle[..., 0] >= 193) & (middle[..., 1] >= 128) & (middle[..., 3] > 0)
            occluded.append(int((amber & hulls).sum()))
        metrics['min_amber_pixels_behind_hulls'] = min(occluded)
        metrics['max_amber_pixels_behind_hulls'] = max(occluded)
    return metrics


def font(size):
    try:
        return ImageFont.truetype('segoeui.ttf', size)
    except OSError:
        return ImageFont.load_default(size=size)


def tile(sheet, image, x, y, width, height):
    background = Image.new('RGBA', (width, height), '#43515e')
    background.alpha_composite(image.resize((width, height), NEAREST))
    sheet.paste(background.convert('RGB'), (x, y))


def render(path, files, destination):
    destination.mkdir(parents=True, exist_ok=False)
    metrics = {}
    converted = []
    for layer, file in zip(LAYERS, files):
        image, entry = convert(file, path, layer)
        target = destination / f'{path}_1_{layer}_704.png'
        image.save(target)
        entry['source'] = file.relative_to(HERE.parent).as_posix()
        metrics[layer] = entry
        converted.append(image)

    metrics['pixel_scale'] = verify_scale(converted)
    metrics['sweep'] = verify_sweep(path, converted)
    frames = [camera_crop(converted, time) for time in (0, 0.5, 1)]
    for factor in (2, 3):
        size = (VIEW[0] * factor, VIEW[1] * factor)
        frames[1].resize(size, NEAREST).save(destination / f'{path}_1_{size[1]}p.png')

    sheet = Image.new('RGB', (1228, 878), '#131a22')
    draw = ImageDraw.Draw(sheet)
    draw.text((24, 20), f'G-7  /  {path.title()}  /  01', fill='#ebe5dc', font=font(29))
    draw.text((24, 62), 'Anel Orbital  |  Fundo 0,2  ·  Meio 0,6  ·  Frente 1,0',
              fill='#aab9c6', font=font(18))
    for i, name in enumerate(('Fundo', 'Meio', 'Frente')):
        x = 24 + 400 * i
        draw.text((x, 99), name, fill='#ebe5dc', font=font(17))
        tile(sheet, converted[i], x, 125, 380, 214)
    draw.text((24, 366), 'Composição 640 × 360  /  meio da trajetória', fill='#ebe5dc', font=font(19))
    tile(sheet, frames[1], 24, 404, 768, 432)
    for i, (image, label) in enumerate(zip((frames[0], frames[2]), ('Câmera inicial', 'Câmera final'))):
        y = 364 + i * 253
        draw.text((820, y), label, fill='#ebe5dc', font=font(18))
        tile(sheet, image, 820, y + 31, 384, 216)
    sheet.save(destination / 'folha.png')
    (destination / 'metrics.json').write_text(json.dumps(metrics, indent=2) + '\n', encoding='utf-8')


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('action', choices=('prepare', 'aurora', 'eclipse'))
    parser.add_argument('sources', nargs='*', type=Path)
    parser.add_argument('--out', type=Path)
    args = parser.parse_args()
    if args.action == 'prepare':
        prepare()
    else:
        if len(args.sources) != 3 or args.out is None:
            parser.error('supply far, middle, front and a new --out folder')
        render(args.action, [path.resolve() for path in args.sources], args.out)


if __name__ == '__main__':
    main()
