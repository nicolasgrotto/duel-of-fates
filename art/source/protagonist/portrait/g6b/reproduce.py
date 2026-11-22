import argparse
import hashlib
import json
from pathlib import Path
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFont

sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[4]
sys.path.insert(0, str(ROOT / 'tools/art'))
import make_portrait_layers as portrait

SAMPLES = ('base', 'outfit_wanderer', 'hair_short', 'beard_mustache')
SOURCE_SIZE = (1024, 1024)
NEAREST = Image.Resampling.NEAREST


def source_mask(path):
    rgb = np.asarray(Image.open(path).convert('RGB'), dtype=np.float32)
    if rgb.shape[0] != rgb.shape[1]:
        raise ValueError(f'{path.name}: the source must be square')
    image = Image.fromarray(rgb.astype(np.uint8)).resize(SOURCE_SIZE, NEAREST)
    normalized = np.asarray(image, dtype=np.float32)
    return image, np.linalg.norm(normalized - portrait.MAGENTA, axis=-1) >= portrait.CHROMA_TOLERANCE


def occupancy(rgb, solid):
    return portrait.shrink(np.asarray(rgb, dtype=np.float32), solid)[1]


def shape_paint(name):
    sample = portrait.provisional(name).reshape(64, 16, 64, 16, 3)[:, 8, :, 8, :].copy()
    if name == 'outfit_wanderer':
        source, solid = source_mask(HERE.parent / 'discarded/base_01.png')
        exposed_shoulders = occupancy(source, solid) & np.all(sample == portrait.MAGENTA, axis=-1)
        exposed_shoulders[:44] = False
        sample[exposed_shoulders] = portrait.key_slots(name)[portrait.SLOTS['body']]
    if name in portrait.HAIR_STYLES:
        hairline = Image.new('1', (64, 64))
        ImageDraw.Draw(hairline).polygon(
            [(21, 16), (42, 16), (42, 23), (41, 27), (40, 25), (40, 21),
             (38, 19), (36, 18), (34, 20), (32, 19), (30, 20), (28, 21),
             (26, 19), (24, 21), (23, 24), (23, 27), (22, 26), (21, 22)],
            fill=1)
        permitted = portrait.mask_for(name)
        sample[np.asarray(hairline) & permitted] = portrait.KEY_HAIR
    if name == 'beard_mustache':
        sample = np.roll(sample, 3, axis=1)
        sample[30, 31] = portrait.MAGENTA
        sample[30, 38] = portrait.MAGENTA
    return sample


def prepare(folder):
    guides = folder / 'guides'
    guides.mkdir(parents=True, exist_ok=False)
    names = ('base', 'outfit_wanderer', *portrait.HAIR_STYLES, *portrait.BEARD_STYLES)
    targets = {}
    for name in names:
        sample = shape_paint(name)
        mask = np.any(sample != portrait.MAGENTA, axis=-1)
        if (mask & ~portrait.mask_for(name)).any():
            raise ValueError(f'{name}: target outside the family mask')
        targets[name] = {str(y): np.flatnonzero(row).tolist() for y, row in enumerate(mask) if row.any()}
        if name == 'hair_short':
            Image.fromarray(sample).resize(SOURCE_SIZE, NEAREST).save(guides / f'{name}.png')
    rows = [f'  {json.dumps(name)}: {json.dumps(matrix, separators=(",", ":"))}'
            for name, matrix in targets.items()]
    (folder / 'target_masks.json').write_text('{\n' + ',\n'.join(rows) + '\n}\n', encoding='utf-8')


def target_mask(targets, name):
    mask = np.zeros((64, 64), dtype=bool)
    for row, columns in targets[name].items():
        mask[int(row), columns] = True
    return mask


def compare(drawn, target, allowed):
    count = int(drawn.sum())
    return {
        'pixels': count,
        'target_pixels': int(target.sum()),
        'inside': round(float((drawn & allowed).sum() / max(count, 1)), 6),
        'iou': round(float((drawn & target).sum() / (drawn | target).sum()), 6),
        'iou_family': round(float((drawn & allowed).sum() / (drawn | allowed).sum()), 6),
    }


def rendered(encoded, name):
    channels = np.asarray(encoded)
    pixels = np.zeros_like(channels)
    for slot, key in portrait.key_slots(name).items():
        selected = (channels[..., 1] == round(slot / 7 * 255)) & (channels[..., 3] != 0)
        shade = channels[..., 0][selected, None] / 255 * 2
        pixels[selected, :3] = np.rint(np.clip(shade * np.asarray(key), 0, 255)).astype(np.uint8)
    pixels[..., 3] = channels[..., 3]
    return Image.fromarray(pixels)


def candidate(path, name, targets, directory):
    normalized, _ = source_mask(path)
    directory.mkdir(parents=True, exist_ok=True)
    formatted = directory / f'{name}_1024.png'
    normalized.save(formatted)
    encoded, inside, _ = portrait.build_layer(formatted, name)
    mask = encoded[..., 3] != 0
    result = compare(mask, target_mask(targets, name), portrait.mask_for(name))
    if abs(result['inside'] - inside) > 0.000001:
        raise ValueError(f'{name}: containment differs from the existing pipeline')
    result.update({
        'source': path.relative_to(HERE.parent).as_posix(),
        'source_size': list(Image.open(path).size),
        'source_sha256': hashlib.sha256(path.read_bytes()).hexdigest(),
        'encoded_sha256': hashlib.sha256(encoded.tobytes()).hexdigest(),
    })
    return result, rendered(encoded, name)


def composite(layers):
    result = Image.new('RGBA', (64, 64))
    for name in layers:
        result.alpha_composite(layers[name])
    return result


def title(paint, position, label, size=17, color='#ebe5dc'):
    try:
        font = ImageFont.truetype('segoeui.ttf', size)
    except OSError:
        font = ImageFont.load_default(size=size)
    paint.text(position, label, font=font, fill=color)


def put(sheet, picture, x, y, size):
    tile = Image.new('RGBA', (size, size), '#28323d')
    tile.alpha_composite(picture.resize((size, size), NEAREST))
    sheet.paste(tile.convert('RGB'), (x, y))


def sheets(layers, targets, values, directory):
    sheet = Image.new('RGB', (1056, 868), '#131a22')
    paint = ImageDraw.Draw(sheet)
    title(paint, (24, 22), 'G-6b  /  Retrato em camadas', 27)
    title(paint, (24, 64), 'Prova de geometria  |  Alvo em azul-claro acima de cada camada', 17, '#aab9c6')
    for column, name in enumerate(SAMPLES):
        x = 24 + column * 256
        shape = target_mask(targets, name)
        pixels = np.zeros((64, 64, 4), dtype=np.uint8)
        pixels[shape] = (157, 202, 213, 255)
        title(paint, (x, 104), name, 18)
        put(sheet, Image.fromarray(pixels), x, 136, 112)
        put(sheet, layers[name], x, 263, 208)
        value = values[name]
        title(paint, (x, 482), f"IoU {value['iou']:.3f}  |  dentro {value['inside']:.1%}", 15)
    title(paint, (24, 536), 'Composi\u00e7\u00e3o na grade 64 \u00d7 64  /  Base, barba, traje, cabelo', 20)
    all_layers = {name: layers[name] for name in ('base', 'beard_mustache', 'outfit_wanderer', 'hair_short')}
    clean = {name: layer for name, layer in all_layers.items() if name != 'beard_mustache'}
    put(sheet, composite(all_layers), 24, 576, 256)
    put(sheet, composite(clean), 300, 576, 256)
    put(sheet, composite(all_layers), 595, 627, 110)
    put(sheet, composite(clean), 740, 627, 110)
    put(sheet, composite(all_layers), 908, 650, 64)
    put(sheet, composite(clean), 980, 650, 64)
    title(paint, (24, 837), 'Com bigode', 15)
    title(paint, (300, 837), 'Sem bigode', 15)
    title(paint, (595, 746), '110 px  /  hub', 15)
    title(paint, (908, 725), '64 px', 15)
    sheet.save(directory / 'folha_composta.png')

    atlas = Image.new('RGB', (1032, 674), '#131a22')
    paint = ImageDraw.Draw(atlas)
    title(paint, (24, 22), 'G-6b  /  Silhuetas propostas', 27)
    title(paint, (24, 62), 'Ciano claro: alvo  |  Cinza: \u00e1rea permitida na AT-74', 17, '#aab9c6')
    for index, name in enumerate(targets):
        x = 24 + index % 6 * 169
        y = 107 + index // 6 * 181
        rgba = np.zeros((64, 64, 4), dtype=np.uint8)
        rgba[portrait.mask_for(name)] = (66, 82, 97, 255)
        rgba[target_mask(targets, name)] = (157, 202, 213, 255)
        put(atlas, Image.fromarray(rgba), x, y, 128)
        title(paint, (x, y + 137), name, 14)
    atlas.save(directory / 'folha_silhuetas.png')


def load_targets(folder):
    return json.loads((folder / 'target_masks.json').read_text(encoding='utf-8'))


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('mode', choices=('prepare', 'measure', 'sheet'))
    parser.add_argument('pairs', nargs='*')
    parser.add_argument('--targets', type=Path, default=HERE / 'targets')
    parser.add_argument('--out', type=Path, default=HERE / 'preview')
    args = parser.parse_args()
    if args.mode == 'prepare':
        prepare(args.targets)
        return
    targets = load_targets(args.targets)
    values = {}
    layers = {}
    for pair in args.pairs:
        name, source = pair.split('=', 1)
        values[name], layers[name] = candidate(HERE.parent / source, name, targets, args.out)
    if args.mode == 'sheet':
        if set(layers) != set(SAMPLES):
            parser.error('the sheets require all four layer classes')
        base = np.asarray(layers['base'])[44:, :, 3] != 0
        outfit = np.asarray(layers['outfit_wanderer'])[44:, :, 3] != 0
        hair = np.asarray(layers['hair_short'])[..., 3] != 0
        values['hair_short']['temples_last_row'] = [int(np.nonzero(hair[:, x:y])[0].max())
                                                  for x, y in ((20, 25), (39, 44))]
        values['hair_short']['forehead_last_rows'] = [int(np.nonzero(hair[:, x])[0].max())
                                                     for x in range(26, 39)]
        values['outfit_wanderer']['exposed_shoulder_pixels'] = int((base & ~outfit).sum())
        sheets(layers, targets, values, args.out)
        (args.out / 'metrics.json').write_text(json.dumps(values, indent=2) + '\n', encoding='utf-8')
    print(json.dumps(values, indent=2))


if __name__ == '__main__':
    main()
