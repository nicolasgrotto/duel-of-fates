import argparse
import json
from pathlib import Path
import shutil

import numpy as np
from PIL import Image, ImageDraw

import reproduce as proof


ROOT = proof.HERE.parent
CANDIDATE = ROOT / 'g6b/lote_30_11'
REFERENCE = {'base': 'base_01.png', 'outfit_wanderer': 'outfit_wanderer_02.png',
             'hair_short': 'hair_short_02.png', 'beard_mustache': 'beard_mustache_01.png'}
CAPS = ('hair_ponytail', 'hair_bun', 'hair_braid', 'hair_high_ponytail', 'hair_side_bangs')
GROUPS = {
    'cabelos': proof.portrait.HAIR_STYLES,
    'barbas': proof.portrait.BEARD_STYLES,
    'trajes': [f'outfit_{name}' for name in proof.portrait.OUTFIT_IDS],
}
HOODS = ('outfit_watcher', 'outfit_ash', 'outfit_desert')


def geometry(image, name, base):
    mask = np.asarray(image)[..., 3] > 0
    if name.startswith('outfit_'):
        skin = np.asarray(base)[44:, :, 3] > 0
        return {'exposed_shoulder_pixels': int((skin & ~mask[44:]).sum())}
    if not name.startswith('hair_'):
        return {}
    temple = [int(np.flatnonzero(mask[:, a:b].any(axis=1))[-1]) if mask[:, a:b].any() else -1
              for a, b in ((20, 25), (39, 44))]
    forehead = [int(np.flatnonzero(mask[:, x])[-1]) for x in range(26, 39) if mask[:, x].any()]
    return {'temples_last_row': temple, 'forehead_last_rows': forehead}


def rejection(value, name):
    if value['inside'] < 0.95 or value['iou'] < 0.85:
        return 'geometry'
    if value.get('exposed_shoulder_pixels', 0):
        return 'exposed shoulders'
    if name in CAPS or name == 'hair_short':
        forehead = value['forehead_last_rows']
        if min(value['temples_last_row']) < 27 or len(set(forehead)) < 3:
            return 'hairline'
    return None


def combinations(name, layers):
    names = ['base']
    if name.startswith('hair_'):
        names.extend(('outfit_wanderer', name))
    elif name.startswith('beard_'):
        outfit = 'outfit_sentry' if name == 'beard_long' else 'outfit_duelist'
        names.extend((name, outfit, 'hair_short'))
    else:
        names.append(name)
        if name not in HOODS:
            names.append('hair_short')
    return proof.composite({key: layers[key] for key in names if key in layers})


def sheet(group, names, layers, values, out):
    columns = 4
    rows = (len(names) + columns - 1) // columns
    picture = Image.new('RGB', (1012, 84 + rows * 188), '#131a22')
    paint = ImageDraw.Draw(picture)
    proof.title(paint, (22, 17), f'G-6b  /  {group.capitalize()}', 28)
    proof.title(paint, (22, 55), 'Composição 64 e 110 px', 17, '#aab9c6')
    for index, name in enumerate(names):
        x = 22 + index % columns * 250
        y = 89 + index // columns * 188
        proof.title(paint, (x, y), name, 17)
        if name not in values:
            proof.title(paint, (x, y + 37), 'Sem candidato aceito', 15, '#d99689')
            continue
        panel = combinations(name, layers)
        proof.put(picture, panel, x, y + 51, 64)
        proof.put(picture, panel, x + 81, y + 27, 110)
        value = values[name]
        proof.title(paint, (x, y + 148), f"IoU {value['iou']:.3f}  |  dentro {value['inside']:.1%}", 15)
    picture.save(out / f'folha_{group}.png')


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('attempts', type=Path)
    parser.add_argument('output', type=Path)
    parser.add_argument('--publish', action='store_true')
    args = parser.parse_args()
    args.output.mkdir(parents=True)
    inputs = json.loads(args.attempts.read_text(encoding='utf-8'))
    targets = proof.load_targets(proof.HERE / 'guides_lot_nov30')
    results, selected, sheets, attempts = {}, {}, {}, {}
    for name in proof.portrait.layer_names():
        candidates = []
        if name in REFERENCE:
            candidates.append((proof.HERE / 'sources' / REFERENCE[name], None))
        for index, item in enumerate(inputs.get(name, []), 1):
            source = CANDIDATE / 'sources' / f'{name}_{index:02}.png'
            source.parent.mkdir(parents=True, exist_ok=True)
            original = Path(item['path'])
            if not source.exists():
                shutil.copyfile(original, source)
            elif source.read_bytes() != original.read_bytes():
                raise FileExistsError(source)
            candidates.append((source, item.get('rejection')))
        attempts[name] = []
        for index, (source, manual_rejection) in enumerate(candidates, 1):
            metrics, image = proof.candidate(source, name, targets, args.output / 'converted' / f'{name}_{index:02}')
            metrics.update(geometry(image, name, sheets.get('base')))
            metrics['rejection'] = manual_rejection or rejection(metrics, name)
            attempts[name].append(metrics)
            if metrics['rejection'] is None:
                results[name], selected[name], sheets[name] = metrics, source, image
    for group, names in GROUPS.items():
        sheet(group, names, sheets, results, args.output)
    (args.output / 'metrics.json').write_text(json.dumps({'selected': results, 'attempts': attempts}, indent=2) + '\n', encoding='utf-8')
    print(json.dumps({name: [(record['iou'], record['inside'], record['rejection']) for record in values]
                      for name, values in attempts.items()}, indent=2))
    if args.publish:
        if len(selected) != len(proof.portrait.layer_names()):
            raise SystemExit('Incomplete lot: see metrics.json')
        for name, source in selected.items():
            target = ROOT / f'{name}.png'
            if target.exists() and target.read_bytes() != source.read_bytes():
                raise FileExistsError(target)
        for name, source in selected.items():
            target = ROOT / f'{name}.png'
            if not target.exists():
                shutil.copyfile(source, target)


if __name__ == '__main__':
    main()
