import numpy as np
from PIL import Image

MAGENTA = (255, 0, 255)
DEFAULT_CHROMA_TOLERANCE = 72.0
RESIDUE_TOLERANCE = 150.0
DEFAULT_MAX_DISTANCE = 42.0
EDGE_FLOOR = 24.0
MIN_PERIOD = 2.0
MAX_PERIOD = 48.0
PERIOD_STEP = 0.01
PERIOD_AGREEMENT = 0.92
INTEGER_SNAP = 0.03
CELL_INNER = 0.6
OPAQUE_SHARE = 0.5
NEAR_BLACK = 26
RIM_SATURATION = 0.55
RIM_VALUE = 0.65
RIM_DISTANCE = 60.0


def load_rgba(path):
    return np.asarray(Image.open(path).convert("RGBA"), np.uint8).copy()


def save_png(array, path):
    Image.fromarray(array.astype(np.uint8), "RGBA").save(path, format="PNG", compress_level=9, optimize=False)


def remove_chroma(image, tolerance=DEFAULT_CHROMA_TOLERANCE):
    result = image.copy()
    distance = np.linalg.norm(image[..., :3].astype(np.float32) - np.array(MAGENTA, np.float32), axis=-1)
    keyed = distance <= tolerance
    result[keyed] = 0
    return result, int(np.count_nonzero(keyed & (image[..., 3] > 0)))


def _edge_energy(image, axis):
    alpha = image[..., 3:4].astype(np.float32)
    colors = image[..., :3].astype(np.float32) * (alpha / 255.0)
    full = np.concatenate([colors, alpha], axis=-1)
    delta = np.abs(np.diff(full, axis=axis)).sum(axis=-1)
    strong = np.where(delta > EDGE_FLOOR, 1.0, 0.0)
    return strong.sum(axis=1 - axis)


def _phase_strength(energy, period):
    positions = np.arange(1, energy.size + 1, dtype=np.float64)
    angles = 2.0 * np.pi * positions / period
    total = energy.sum()
    if total <= 0:
        return 0.0, 0.0
    real = float((energy * np.cos(angles)).sum())
    imag = float((energy * np.sin(angles)).sum())
    strength = float(np.hypot(real, imag) / total)
    offset = (np.arctan2(imag, real) / (2.0 * np.pi) * period) % period
    return strength, float(offset)


def detect_axis(energy):
    limit = min(MAX_PERIOD, max(energy.size / 2.0, MIN_PERIOD))
    periods = np.arange(MIN_PERIOD, limit + PERIOD_STEP, PERIOD_STEP)
    strengths = np.zeros(periods.size)
    offsets = np.zeros(periods.size)
    for index, period in enumerate(periods):
        strengths[index], offsets[index] = _phase_strength(energy, period)
    best = strengths.max()
    if best <= 0:
        return 1.0, 0.0
    candidates = np.nonzero(strengths >= best * PERIOD_AGREEMENT)[0]
    pick = candidates[-1]
    run_start = pick
    while run_start > 0 and strengths[run_start - 1] >= best * PERIOD_AGREEMENT:
        run_start -= 1
    pick = run_start + int(np.argmax(strengths[run_start:pick + 1]))
    return float(periods[pick]), float(offsets[pick])


def detect_block(image):
    period_x, offset_x = detect_axis(_edge_energy(image, 1))
    period_y, offset_y = detect_axis(_edge_energy(image, 0))
    period = _agree(period_x, period_y)
    return period, offset_x % period, offset_y % period


def _agree(a, b):
    period = (a + b) / 2.0 if abs(a - b) <= max(a, b) * 0.02 else min(a, b)
    if abs(period - round(period)) <= INTEGER_SNAP:
        return float(round(period))
    return round(period, 2)


def reduce_to_grid(image, period, offset_x=0.0, offset_y=0.0):
    height, width = image.shape[:2]
    if float(period).is_integer():
        offset_x = round(offset_x) % period
        offset_y = round(offset_y) % period
    start_x = offset_x - period if offset_x > period * 0.5 else offset_x
    start_y = offset_y - period if offset_y > period * 0.5 else offset_y
    columns = int(np.round((width - start_x) / period))
    rows = int(np.round((height - start_y) / period))
    output = np.zeros((rows, columns, 4), np.uint8)
    inner = (1.0 - CELL_INNER) * 0.5 * period
    for row in range(rows):
        top = start_y + row * period
        y0 = int(np.clip(np.floor(top + inner), 0, height - 1))
        y1 = int(np.clip(np.ceil(top + period - inner), y0 + 1, height))
        for column in range(columns):
            left = start_x + column * period
            x0 = int(np.clip(np.floor(left + inner), 0, width - 1))
            x1 = int(np.clip(np.ceil(left + period - inner), x0 + 1, width))
            output[row, column] = _cell_color(image[y0:y1, x0:x1])
    return output


def _cell_color(cell):
    pixels = cell.reshape(-1, 4)
    opaque = pixels[pixels[:, 3] >= 128]
    if opaque.shape[0] < pixels.shape[0] * OPAQUE_SHARE or opaque.shape[0] == 0:
        return (0, 0, 0, 0)
    colors, counts = np.unique(opaque[:, :3], axis=0, return_counts=True)
    order = np.lexsort((colors[:, 2], colors[:, 1], colors[:, 0], -counts))
    chosen = colors[order[0]]
    return (int(chosen[0]), int(chosen[1]), int(chosen[2]), 255)


def magenta_residue(image):
    rgb = image[..., :3].astype(np.float32)
    distance = np.linalg.norm(rgb - np.array(MAGENTA, np.float32), axis=-1)
    dominant = (rgb[..., 0] > rgb[..., 1] + 60) & (rgb[..., 2] > rgb[..., 1] + 60)
    return (image[..., 3] > 0) & (distance <= RESIDUE_TOLERANCE) & dominant


def quantize(image, palette, max_distance=DEFAULT_MAX_DISTANCE):
    colors = np.array(palette.colors(), np.float32)
    result = image.copy()
    solid = image[..., 3] > 0
    rgb = image[..., :3].astype(np.float32)
    distances = np.linalg.norm(rgb[:, :, None, :] - colors[None, None, :, :], axis=-1)
    nearest = distances.argmin(axis=-1)
    gap = distances.min(axis=-1)
    near = solid & (gap <= max_distance)
    result[near, :3] = colors[nearest[near]].astype(np.uint8)
    off_palette = solid & ~near
    changed = near & np.any(image[..., :3] != result[..., :3], axis=-1)
    return result, off_palette, int(np.count_nonzero(changed))


def _neighbors_4(mask):
    padded = np.pad(mask, 1)
    return padded[:-2, 1:-1], padded[2:, 1:-1], padded[1:-1, :-2], padded[1:-1, 2:]


def remove_orphans(image):
    solid = image[..., 3] > 0
    count = np.zeros(solid.shape, np.int32)
    for neighbor in _neighbors_4(solid):
        count += neighbor.astype(np.int32)
    orphan = solid & (count == 0)
    result = image.copy()
    result[orphan] = 0
    return result, int(np.count_nonzero(orphan))


def clean_specks(image, palette):
    table = palette.lookup()
    result = image.copy()
    fixed = 0
    review = []
    height, width = image.shape[:2]
    for y in range(1, height - 1):
        for x in range(1, width - 1):
            if image[y, x, 3] == 0:
                continue
            around = [image[y + dy, x + dx] for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1))]
            if any(pixel[3] == 0 for pixel in around):
                continue
            first = tuple(int(c) for c in around[0][:3])
            if any(tuple(int(c) for c in pixel[:3]) != first for pixel in around):
                continue
            own = tuple(int(c) for c in image[y, x, :3])
            if own == first:
                continue
            own_entry = table.get(own)
            near_entry = table.get(first)
            if own_entry is not None and near_entry is not None and own_entry[0] == near_entry[0]:
                result[y, x, :3] = first
                fixed += 1
            else:
                review.append((x, y))
    return result, fixed, review


def fix_black_outline(image, palette):
    table = palette.lookup()
    result = image.copy()
    solid = image[..., 3] > 0
    black = solid & (image[..., :3].max(axis=-1) <= NEAR_BLACK)
    fixed = 0
    height, width = image.shape[:2]
    for y, x in zip(*np.nonzero(black)):
        votes = {}
        for dy in (-1, 0, 1):
            for dx in (-1, 0, 1):
                ny, nx = y + dy, x + dx
                if 0 <= ny < height and 0 <= nx < width and solid[ny, nx] and not black[ny, nx]:
                    entry = table.get(tuple(int(c) for c in image[ny, nx, :3]))
                    if entry is not None:
                        votes[entry[0]] = votes.get(entry[0], 0) + 1
        if votes:
            slot = sorted(votes, key=lambda key: (-votes[key], key))[0]
        else:
            slot = sorted(palette.slots, key=lambda key: sum(palette.slots[key][0]))[0]
        result[y, x, :3] = palette.slots[slot][0]
        result[y, x, 3] = 255
        fixed += 1
    return result, fixed


def darken_shadow_outline(image, palette):
    table = palette.lookup()
    result = image.copy()
    solid = image[..., 3] > 0
    above, below, left, right = _neighbors_4(solid)
    shadow_side = solid & (~left | ~below)
    fixed = 0
    for y, x in zip(*np.nonzero(shadow_side)):
        color = tuple(int(c) for c in image[y, x, :3])
        entry = table.get(color)
        if entry is None:
            continue
        darkest = palette.slots[entry[0]][0]
        if color != darkest:
            result[y, x, :3] = darkest
            fixed += 1
    return result, fixed


def rim_light_pixels(image, palette, blade_colors=()):
    solid = image[..., 3] > 0
    above, below, left, right = _neighbors_4(solid)
    edge = solid & (~above | ~below | ~left | ~right)
    table = palette.lookup()
    found = []
    rgb = image[..., :3].astype(np.float32) / 255.0
    high = rgb.max(axis=-1)
    low = rgb.min(axis=-1)
    saturation = np.where(high > 0, (high - low) / np.maximum(high, 1e-5), 0.0)
    for y, x in zip(*np.nonzero(edge)):
        color = tuple(int(c) for c in image[y, x, :3])
        if color in table:
            continue
        close_to_blade = any(np.linalg.norm(np.array(color, np.float32) - np.array(blade, np.float32)) <= RIM_DISTANCE for blade in blade_colors)
        if close_to_blade or (saturation[y, x] >= RIM_SATURATION and high[y, x] >= RIM_VALUE):
            found.append((int(x), int(y)))
    return found


def interior_holes(image):
    solid = image[..., 3] > 0
    above, below, left, right = _neighbors_4(solid)
    return ~solid & above & below & left & right


def distinct_colors(image):
    solid = image[image[..., 3] > 0]
    if solid.size == 0:
        return 0
    return int(np.unique(solid[:, :3], axis=0).shape[0])


def partial_alpha(image):
    return (image[..., 3] > 0) & (image[..., 3] < 255)


def bevel_normal(alpha, bevel=2, strength=0.6):
    solid = alpha > 0
    height = np.zeros(solid.shape, np.float32)
    current = solid.copy()
    for level in range(1, bevel + 1):
        height[current] = float(level) / bevel
        above, below, left, right = _neighbors_4(current)
        current = current & above & below & left & right
    gy, gx = np.gradient(height)
    nx = -gx * strength * bevel
    ny = gy * strength * bevel
    nz = np.ones_like(nx)
    length = np.sqrt(nx * nx + ny * ny + nz * nz)
    normal = np.stack([nx / length, ny / length, nz / length], axis=-1) * 0.5 + 0.5
    rgba = np.concatenate([normal, solid[..., None].astype(np.float32)], axis=-1)
    return (rgba * 255.0).astype(np.uint8)


def material_map(image, palette, slot_index):
    table = palette.lookup()
    height, width = image.shape[:2]
    output = np.zeros((height, width, 4), np.uint8)
    for y, x in zip(*np.nonzero(image[..., 3] > 0)):
        color = tuple(int(c) for c in image[y, x, :3])
        if color not in table:
            continue
        slot, _ = table[color]
        output[y, x, 0] = int(round(palette.shade(color) * 255))
        output[y, x, 1] = int(round(slot_index[slot] / 7.0 * 255))
        output[y, x, 3] = 255
    return output
