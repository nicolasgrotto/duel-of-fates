import json
import os

import numpy as np

import image_steps as steps
import palettes as palette_module

SLOT_ORDER = sorted(palette_module.SLOT_INDEX, key=palette_module.SLOT_INDEX.get)
HILT_WIDTH = 4
HILT_OVERHANG = 2
HILT_DRAWN_WIDTH = 3.0
SEARCH_GLOBAL = 30
SEARCH_PART = 4
BLADE_DISTANCE = 90.0
WHITE_LEVEL = 225
MIN_COMPONENT = 6
MARGIN = 3
FOREIGN_REACH = 6
DENOISE_KEEP = 3
DENOISE_TAKE = 3
DENOISE_PASSES = 3
STRICT_SLOTS = {"eyes": 80.0}
REGION_PENALTY = 3000.0
REGION_FREE = ("eyes", "metal")
REGION_KIN = {}
HAIR_CAP_SLOTS = ("cloak", "body", "trim", "leather", "skin", "metal")
HAIR_CAP_LUMA = 0.16
HAIR_CAP_CHROMA = 0.08
LUMA_WEIGHTS = (0.2126, 0.7152, 0.0722)
BACK_SHADE = (0.68, 0.68, 0.72)


class Instance:
    def __init__(self, index, part, bone, z, order, size, alpha, slots):
        self.index = index
        self.part = part
        self.bone = bone
        self.z = z
        self.order = order
        self.size = size
        self.alpha = alpha
        self.slots = slots
        self.cloth = False
        self.matrix = None
        self.origin = None
        self.triangles = []

    def texel_to_pixel(self, u, v):
        return self.origin[0] + self.matrix[0, 0] * u + self.matrix[0, 1] * v, self.origin[1] + self.matrix[1, 0] * u + self.matrix[1, 1] * v

    def pixel_to_texel(self, px, py):
        inverse = np.linalg.inv(self.matrix)
        dx = px - self.origin[0]
        dy = py - self.origin[1]
        return inverse[0, 0] * dx + inverse[0, 1] * dy, inverse[1, 0] * dx + inverse[1, 1] * dy


def load_material(path):
    image = steps.load_rgba(path)
    alpha = image[..., 3] > 0
    slots = np.where(alpha, np.clip(np.round(image[..., 1] / 255.0 * 7.0), 0, 7).astype(int), -1)
    return alpha, slots


def load_layout(layout_path, root):
    with open(layout_path, encoding="utf-8") as handle:
        layout = json.load(handle)
    instances = []
    for entry in layout["sprites"]:
        alpha, slots = load_material(_resource(root, entry["texture"]))
        item = Instance(len(instances), entry["part"], entry["bone"], entry["z"], entry["order"], tuple(entry["size"]), alpha, slots)
        item.texture_path = _resource(root, entry["texture"])
        item.matrix = np.array([[entry["x"][0], entry["y"][0]], [entry["x"][1], entry["y"][1]]], float)
        item.origin = np.array(entry["origin"], float)
        instances.append(item)
    for entry in layout["cloths"]:
        alpha, slots = load_material(_resource(root, entry["texture"]))
        item = Instance(len(instances), entry["part"], "cloth", entry["z"], entry["order"], tuple(entry["size"]), alpha, slots)
        item.texture_path = _resource(root, entry["texture"])
        item.cloth = True
        for quad in entry["quads"]:
            a, b, c, d = [np.array(point, float) for point in quad["points"]]
            t0, t1 = quad["v"]
            item.triangles.append(((a, b, c), ((0.0, t0), (1.0, t0), (1.0, t1))))
            item.triangles.append(((a, c, d), ((0.0, t0), (1.0, t1), (0.0, t1))))
        instances.append(item)
    hilt = layout.get("hilt")
    if hilt:
        instances.append(_hilt_instance(len(instances), hilt))
    return instances, tuple(layout["size"])


def _hilt_instance(index, hilt):
    start = np.array(hilt["from"], float)
    end = np.array(hilt["to"], float)
    span = end - start
    length = float(np.linalg.norm(span))
    direction = span / max(length, 0.001)
    normal = np.array([-direction[1], direction[0]])
    width = int(round(length)) + HILT_OVERHANG * 2
    alpha = np.zeros((HILT_WIDTH, width), bool)
    inner = (HILT_WIDTH - HILT_DRAWN_WIDTH) * 0.5
    alpha[int(np.floor(inner)):int(np.ceil(HILT_WIDTH - inner)), HILT_OVERHANG:width - HILT_OVERHANG] = True
    slots = np.where(alpha, palette_module.SLOT_INDEX["metal"], -1)
    item = Instance(index, "hilt", "hilt", hilt["z"], 10 ** 6, (width, HILT_WIDTH), alpha, slots)
    item.matrix = np.array([[direction[0], normal[0]], [direction[1], normal[1]]], float)
    item.origin = start - direction * HILT_OVERHANG - normal * (HILT_WIDTH * 0.5)
    item.pivot = (HILT_OVERHANG + length * 0.5, HILT_WIDTH * 0.5)
    return item


def _resource(root, path):
    return os.path.join(root, path.replace("res://", "").replace("/", os.sep))


def texel_maps(instances, size):
    width, height = size
    label = np.full((height, width), -1, int)
    texel_u = np.zeros((height, width), float)
    texel_v = np.zeros((height, width), float)
    ys, xs = np.mgrid[0:height, 0:width]
    px = xs + 0.5
    py = ys + 0.5
    for item in sorted(instances, key=lambda entry: (entry.z, entry.order)):
        u, v, inside = _cover(item, px, py)
        columns = np.clip(np.floor(u).astype(int), 0, item.size[0] - 1)
        rows = np.clip(np.floor(v).astype(int), 0, item.size[1] - 1)
        solid = inside & item.alpha[rows, columns]
        label[solid] = item.index
        texel_u[solid] = u[solid]
        texel_v[solid] = v[solid]
    return label, texel_u, texel_v


def _cover(item, px, py):
    if not item.cloth:
        u, v = item.pixel_to_texel(px, py)
        inside = (u >= 0) & (v >= 0) & (u < item.size[0]) & (v < item.size[1])
        return u, v, inside
    u = np.zeros(px.shape, float)
    v = np.zeros(px.shape, float)
    inside = np.zeros(px.shape, bool)
    for (a, b, c), (ua, ub, uc) in item.triangles:
        l1, l2, l3 = _barycentric(px, py, a, b, c)
        hit = (l1 >= 0) & (l2 >= 0) & (l3 >= 0) & ~inside
        u[hit] = (l1 * ua[0] + l2 * ub[0] + l3 * uc[0])[hit] * item.size[0]
        v[hit] = (l1 * ua[1] + l2 * ub[1] + l3 * uc[1])[hit] * item.size[1]
        inside |= hit
    return u, v, inside & (u < item.size[0]) & (v < item.size[1])


def _barycentric(px, py, a, b, c):
    determinant = (b[1] - c[1]) * (a[0] - c[0]) + (c[0] - b[0]) * (a[1] - c[1])
    if abs(determinant) < 1e-9:
        zero = np.full(px.shape, -1.0)
        return zero, zero, zero
    l1 = ((b[1] - c[1]) * (px - c[0]) + (c[0] - b[0]) * (py - c[1])) / determinant
    l2 = ((c[1] - a[1]) * (px - c[0]) + (a[0] - c[0]) * (py - c[1])) / determinant
    return l1, l2, 1.0 - l1 - l2


def body_only(image, palette):
    solid = image[..., 3] > 0
    rgb = image[..., :3].astype(float)
    blade = np.zeros(solid.shape, bool)
    if palette.blade is not None:
        blade = np.sqrt(((rgb - np.array(palette.blade, float)) ** 2).sum(axis=-1)) < BLADE_DISTANCE
    blade |= rgb.min(axis=-1) >= WHITE_LEVEL
    blade |= (rgb[..., 2] > 200) & (rgb[..., 1] > 180) & (rgb[..., 0] < 180)
    body = solid & ~blade
    labels, sizes = _components(body)
    keep = np.zeros(body.shape, bool)
    largest = max(sizes, key=sizes.get) if sizes else None
    for key, count in sizes.items():
        if key == largest or count >= MIN_COMPONENT:
            keep |= labels == key
    result = image.copy()
    result[~keep] = 0
    return result, int((solid & blade).sum())


def _components(mask):
    labels = np.zeros(mask.shape, int)
    sizes = {}
    current = 0
    height, width = mask.shape
    for y, x in zip(*np.nonzero(mask)):
        if labels[y, x]:
            continue
        current += 1
        stack = [(y, x)]
        labels[y, x] = current
        count = 0
        while stack:
            a, b = stack.pop()
            count += 1
            for c, d in ((a + 1, b), (a - 1, b), (a, b + 1), (a, b - 1)):
                if 0 <= c < height and 0 <= d < width and mask[c, d] and not labels[c, d]:
                    labels[c, d] = current
                    stack.append((c, d))
        sizes[current] = count
    return labels, sizes


def place(image, size, offset):
    width, height = size
    canvas = np.zeros((height, width, 4), np.uint8)
    dx, dy = offset
    source_y0 = max(0, -dy)
    source_x0 = max(0, -dx)
    target_y0 = max(0, dy)
    target_x0 = max(0, dx)
    rows = min(image.shape[0] - source_y0, height - target_y0)
    columns = min(image.shape[1] - source_x0, width - target_x0)
    if rows > 0 and columns > 0:
        canvas[target_y0:target_y0 + rows, target_x0:target_x0 + columns] = image[source_y0:source_y0 + rows, source_x0:source_x0 + columns]
    return canvas


def global_offset(image, reference_mask, size):
    best = (-1.0, (0, 0))
    ys, xs = np.nonzero(image[..., 3] > 0)
    rys, rxs = np.nonzero(reference_mask)
    base = (int(round(rxs.mean() - xs.mean())), int(round(rys.max() - ys.max())))
    for dy in range(base[1] - SEARCH_GLOBAL, base[1] + SEARCH_GLOBAL + 1):
        for dx in range(base[0] - SEARCH_GLOBAL, base[0] + SEARCH_GLOBAL + 1):
            placed = place(image, size, (dx, dy))[..., 3] > 0
            union = (placed | reference_mask).sum()
            score = (placed & reference_mask).sum() / max(union, 1)
            if score > best[0]:
                best = (score, (dx, dy))
    return best[1], best[0]


def nearest_tone(rgb, palette, slots):
    choices = [(slot, tone, color) for slot in slots if slot in palette.slots for tone, color in enumerate(palette.slots[slot])]
    pick = _tone_distances(rgb, choices).argmin(axis=-1)
    return pick, choices


def slot_map(image, palette, slots):
    solid = image[..., 3] > 0
    result = np.full(solid.shape, -1, int)
    if not solid.any():
        return result
    pick, choices = nearest_tone(image[..., :3].astype(float)[solid], palette, slots)
    result[solid] = [palette_module.SLOT_INDEX[choices[i][0]] for i in pick]
    return result


def refine_offsets(instances, label, texel_u, texel_v, placed, palette, part_slots):
    groups = {}
    for item in instances:
        groups.setdefault(_group(item), []).append(item)
    offsets = {}
    for key, members in groups.items():
        allowed = sorted({slot for item in members for slot in part_slots.get(item.part, SLOT_ORDER)}, key=palette_module.SLOT_INDEX.get)
        generated = slot_map(placed, palette, allowed)
        visible = np.isin(label, [item.index for item in members])
        ys, xs = np.nonzero(visible)
        if len(ys) == 0:
            offsets[key] = (0, 0)
            continue
        expected = np.array([_old_slot(instances[label[y, x]], texel_u[y, x], texel_v[y, x]) for y, x in zip(ys, xs)])
        best = (-1, 0, (0, 0))
        height, width = label.shape
        for dy in range(-SEARCH_PART, SEARCH_PART + 1):
            for dx in range(-SEARCH_PART, SEARCH_PART + 1):
                ty = np.clip(ys + dy, 0, height - 1)
                tx = np.clip(xs + dx, 0, width - 1)
                score = int((generated[ty, tx] == expected).sum())
                penalty = abs(dx) + abs(dy)
                if score > best[0] or (score == best[0] and penalty < best[1]):
                    best = (score, penalty, (dx, dy))
        offsets[key] = best[2]
    return offsets


def _group(item):
    if item.bone in ("head",):
        return "head"
    return item.bone


def _old_slot(item, u, v):
    column = min(max(int(np.floor(u)), 0), item.size[0] - 1)
    row = min(max(int(np.floor(v)), 0), item.size[1] - 1)
    return item.slots[row, column]


def claims(instances, label, placed, offsets, palette, part_slots, hair_parts=("hair",)):
    height, width = label.shape
    solid = placed[..., 3] > 0
    claim = np.full((height, width), -1, int)
    claim_z = np.full((height, width), -10 ** 9, float)
    for item in sorted(instances, key=lambda entry: (entry.z, entry.order)):
        dx, dy = offsets[_group(item)]
        ys, xs = np.nonzero(label == item.index)
        ty = ys + dy
        tx = xs + dx
        valid = (ty >= 0) & (ty < height) & (tx >= 0) & (tx < width)
        ty, tx = ty[valid], tx[valid]
        rank = item.z * 10 ** 6 + item.order
        better = rank >= claim_z[ty, tx]
        claim[ty[better], tx[better]] = item.index
        claim_z[ty[better], tx[better]] = rank
    claim[~solid] = -1
    unclaimed = solid & (claim < 0)
    if unclaimed.any() and (claim >= 0).any():
        cy, cx = np.nonzero(claim >= 0)
        for y, x in zip(*np.nonzero(unclaimed)):
            nearest = np.argmin((cy - y) ** 2 + (cx - x) ** 2)
            claim[y, x] = claim[cy[nearest], cx[nearest]]
    claim = _reassign_foreign(instances, claim, placed, palette, part_slots)
    by_part = {item.part: item for item in instances}
    hair = [by_part[name] for name in hair_parts if name in by_part]
    head = by_part.get("head")
    if head is not None and hair:
        group = np.isin(claim, [head.index] + [item.index for item in hair])
        slots = slot_map(placed, palette, sorted(set(part_slots.get("head", SLOT_ORDER)) | {"hair"}, key=palette_module.SLOT_INDEX.get))
        hair_pixels = group & (slots == palette_module.SLOT_INDEX["hair"])
        labels, sizes = _components(hair_pixels)
        main = labels == max(sizes, key=sizes.get) if sizes else np.zeros(hair_pixels.shape, bool)
        claim[group & ~main] = head.index
        claim[main] = hair[0].index
    return claim


def _reassign_foreign(instances, claim, placed, palette, part_slots):
    solid = claim >= 0
    if not solid.any():
        return claim
    global_slots = slot_map(placed, palette, SLOT_ORDER)
    allowed = {item.index: {palette_module.SLOT_INDEX[slot] for slot in part_slots.get(item.part, SLOT_ORDER)} for item in instances}
    result = claim.copy()
    foreign = [(y, x) for y, x in zip(*np.nonzero(solid)) if global_slots[y, x] not in allowed[claim[y, x]]]
    for y, x in foreign:
        slot = global_slots[y, x]
        candidates = np.isin(claim, [index for index, slots in allowed.items() if slot in slots])
        if not candidates.any():
            continue
        cy, cx = np.nonzero(candidates)
        distance = (cy - y) ** 2 + (cx - x) ** 2
        nearest = np.argmin(distance)
        if distance[nearest] <= FOREIGN_REACH ** 2:
            result[y, x] = claim[cy[nearest], cx[nearest]]
    return result


def face_lines(color, palette, neck_row):
    skin = palette.slots.get("skin", [])
    protect = np.zeros(color.shape[:2], bool)
    if not skin:
        return protect
    darkest = min(skin, key=lambda tone: sum(tone))
    head = np.zeros(protect.shape, bool)
    head[:max(int(neck_row) + 1, 0)] = True
    return head & (color[..., 3] > 0) & np.all(color[..., :3] == np.array(darkest, color.dtype), axis=-1)


def denoise(color, palette, passes=DENOISE_PASSES, protect=None):
    table = palette.lookup()
    result = color.copy()
    height, width = color.shape[:2]
    for _ in range(passes):
        source = result.copy()
        solid = source[..., 3] > 0
        for y, x in zip(*np.nonzero(solid)):
            neighbors = []
            for dy in (-1, 0, 1):
                for dx in (-1, 0, 1):
                    if (dy or dx) and 0 <= y + dy < height and 0 <= x + dx < width and solid[y + dy, x + dx]:
                        neighbors.append(tuple(source[y + dy, x + dx, :3]))
            own = tuple(source[y, x, :3])
            if protect is not None and protect[y, x]:
                continue
            if len(neighbors) < 5 or neighbors.count(own) >= DENOISE_KEEP or own not in table:
                continue
            same_slot = [color for color in neighbors if color in table and table[color][0] == table[own][0]]
            if not same_slot:
                continue
            common = max(set(same_slot), key=same_slot.count)
            if common != own and same_slot.count(common) >= DENOISE_TAKE:
                result[y, x, :3] = common
    return result


def build_texture(item, instances, label, placed, claim, offsets, margin):
    dx, dy = offsets[_group(item)]
    width, height = item.size
    grow = 0 if item.cloth else margin
    out_w = width + grow * 2
    out_h = height + grow * 2
    color = np.zeros((out_h, out_w, 4), np.uint8)
    state = np.zeros((out_h, out_w), int)
    canvas_h, canvas_w = label.shape
    for row in range(out_h):
        for column in range(out_w):
            u = column - grow + 0.5
            v = row - grow + 0.5
            inside_old = 0 <= column - grow < width and 0 <= row - grow < height and item.alpha[row - grow, column - grow]
            pixel = _texel_pixel(item, u, v)
            if pixel is None:
                state[row, column] = 2 if inside_old else 0
                continue
            x = int(np.floor(pixel[0])) + dx
            y = int(np.floor(pixel[1])) + dy
            if not (0 <= x < canvas_w and 0 <= y < canvas_h):
                state[row, column] = 0
                continue
            owner = claim[y, x]
            if owner == item.index:
                color[row, column] = placed[y, x]
                state[row, column] = 1
            elif owner >= 0 and inside_old:
                state[row, column] = 2
    return color, state, grow


def _texel_pixel(item, u, v):
    if not item.cloth:
        return item.texel_to_pixel(u, v)
    tu = u / item.size[0]
    tv = v / item.size[1]
    for (a, b, c), (ua, ub, uc) in item.triangles:
        l1, l2, l3 = _barycentric(np.array([tu]), np.array([tv]), np.array(ua), np.array(ub), np.array(uc))
        if l1[0] >= -1e-6 and l2[0] >= -1e-6 and l3[0] >= -1e-6:
            return (l1[0] * a[0] + l2[0] * b[0] + l3[0] * c[0], l1[0] * a[1] + l2[0] * b[1] + l3[0] * c[1])
    return None


def fill_hidden(color, state):
    known = state == 1
    hidden = state == 2
    if not hidden.any() or not known.any():
        result = color.copy()
        return result, int(hidden.sum()), 0
    ky, kx = np.nonzero(known)
    result = color.copy()
    for y, x in zip(*np.nonzero(hidden)):
        nearest = np.argmin((ky - y) ** 2 + (kx - x) ** 2)
        result[y, x] = color[ky[nearest], kx[nearest]]
    return result, 0, int(hidden.sum())


def quantize_part(color, palette, slots):
    solid = color[..., 3] > 0
    result = np.zeros_like(color)
    if not solid.any():
        return result
    pick, choices = nearest_tone(color[..., :3].astype(float)[solid], palette, slots)
    result[solid, :3] = np.array([choices[i][2] for i in pick], np.uint8)
    result[solid, 3] = 255
    return result


def region_map(reference, palette, slots, size):
    solid = reference[..., 3] > 0
    labels = np.full(solid.shape, -1, int)
    if solid.any():
        rgb = reference[..., :3].astype(float)[solid]
        table = palette.lookup()
        shaded = np.array([tuple(int(c) for c in color) not in table for color in rgb])
        rgb[shaded] = rgb[shaded] / np.array(BACK_SHADE)
        pick, choices = nearest_tone(rgb, palette, slots)
        labels[solid] = [palette_module.SLOT_INDEX[choices[i][0]] for i in pick]
    height, width = size[1], size[0]
    grown = np.full((height, width), -1, int)
    rows = min(height, labels.shape[0])
    columns = min(width, labels.shape[1])
    grown[:rows, :columns] = labels[:rows, :columns]
    while (grown < 0).any() and (grown >= 0).any():
        before = grown.copy()
        for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
            shifted = np.full_like(before, -1)
            source = before[max(0, -dy):height - max(0, dy), max(0, -dx):width - max(0, dx)]
            shifted[max(0, dy):max(0, dy) + source.shape[0], max(0, dx):max(0, dx) + source.shape[1]] = source
            grown = np.where((grown < 0) & (shifted >= 0), shifted, grown)
    return grown


def hair_cap_rules(color, regions, rules):
    rgb = color[..., :3].astype(float) / 255.0
    luma = rgb @ np.array(LUMA_WEIGHTS)
    chroma = rgb.max(axis=-1) - rgb.min(axis=-1)
    cap = (regions == palette_module.SLOT_INDEX["skin"]) & (color[..., 3] > 0) & (luma < HAIR_CAP_LUMA) & (chroma < HAIR_CAP_CHROMA)
    merged = dict(rules)
    for slot in HAIR_CAP_SLOTS:
        merged[slot] = merged[slot] | cap if slot in merged else cap
    if "hair" in merged:
        merged["hair"] = merged["hair"] & ~cap
    return merged


def body_rules(regions, pelvis_row, neck_row, metal_on_skin=False):
    rules = {}
    if not metal_on_skin:
        face = np.zeros(regions.shape, bool)
        face[:max(int(neck_row) + 1, 0)] = True
        rules["metal"] = face & (regions == palette_module.SLOT_INDEX["skin"])
    below = np.zeros(regions.shape, bool)
    below[max(int(np.ceil(pelvis_row)), 0):] = True
    rules["hair"] = below & (regions != palette_module.SLOT_INDEX["hair"])
    return rules


def quantize_by_region(color, palette, slots, regions, penalty=REGION_PENALTY, forbidden=None):
    solid = color[..., 3] > 0
    result = np.zeros_like(color)
    if not solid.any():
        return result
    choices = [(slot, tone, value) for slot in slots if slot in palette.slots for tone, value in enumerate(palette.slots[slot])]
    distances = _tone_distances(color[..., :3].astype(float)[solid], choices)
    names = {index: slot for slot, index in palette_module.SLOT_INDEX.items()}
    region = regions[solid]
    extra = np.zeros((len(region), len(choices)))
    for index, choice in enumerate(choices):
        if choice[0] in REGION_FREE:
            continue
        for label in np.unique(region):
            if label < 0:
                continue
            owner = names[int(label)]
            if choice[0] != owner:
                extra[region == label, index] = REGION_KIN.get(owner, {}).get(choice[0], penalty)
    for index, choice in enumerate(choices):
        if forbidden and choice[0] in forbidden:
            extra[forbidden[choice[0]][solid], index] = np.inf
    chosen = (distances + extra).argmin(axis=-1)
    result[solid, :3] = np.array([choices[i][2] for i in chosen], np.uint8)
    result[solid, 3] = 255
    return result


def _tone_distances(rgb, choices):
    colors = np.array([choice[2] for choice in choices], float)
    mean = (rgb[..., None, 0] + colors[None, :, 0]) * 0.5
    delta = rgb[..., None, :] - colors[None, :, :]
    distance = (2.0 + mean / 256.0) * delta[..., 0] ** 2 + 4.0 * delta[..., 1] ** 2 + (2.0 + (255.0 - mean) / 256.0) * delta[..., 2] ** 2
    for index, choice in enumerate(choices):
        if choice[0] in STRICT_SLOTS:
            plain = np.sqrt((delta[..., index, :] ** 2).sum(axis=-1))
            distance[..., index] = np.where(plain <= STRICT_SLOTS[choice[0]], distance[..., index], np.inf)
    return distance


def crop(color, pivot):
    solid = color[..., 3] > 0
    if not solid.any():
        return color, pivot
    ys, xs = np.nonzero(solid)
    top, bottom, left, right = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
    return color[top:bottom, left:right].copy(), (pivot[0] - left, pivot[1] - top)


PART_SLOTS = {
    "head": ["skin", "hair", "eyes"],
    "hair": ["hair"],
    "torso": ["cloak", "body", "trim", "metal", "leather"],
    "upper_arm": ["cloak", "body", "trim", "leather"],
    "forearm": ["cloak", "body", "trim", "leather", "skin"],
    "hand": ["skin", "leather", "body"],
    "thigh": ["body", "cloak", "trim"],
    "shin": ["body", "leather", "cloak"],
    "boot": ["leather", "body"],
    "skirt": ["cloak", "trim", "body", "leather"],
    "hilt": ["metal", "body", "leather", "trim"],
}


def base_colors(material, palette):
    result = np.zeros(material.shape, np.uint8)
    for y, x in zip(*np.nonzero(material[..., 3] > 0)):
        slot = SLOT_ORDER[int(round(material[y, x, 1] / 255.0 * 7.0))]
        if slot not in palette.slots:
            continue
        target = np.array(palette.base_color(slot), float) * material[y, x, 0] / 255.0 * 2.0
        tones = np.array(palette.slots[slot], float)
        result[y, x, :3] = tones[np.argmin(((tones - target) ** 2).sum(axis=-1))].astype(np.uint8)
        result[y, x, 3] = 255
    return result


def fill_from_base(color, state, base, grow):
    result = color.copy()
    used = 0
    for y, x in zip(*np.nonzero(state == 2)):
        by, bx = y - grow, x - grow
        if 0 <= by < base.shape[0] and 0 <= bx < base.shape[1] and base[by, bx, 3] > 0:
            result[y, x] = base[by, bx]
            state[y, x] = 3
            used += 1
    return result, used


def extract_parts(layout_path, root, generated, palette, parts, part_slots=None, pivots=None, margin=MARGIN, base_fill=()):
    part_slots = part_slots or PART_SLOTS
    instances, size = load_layout(layout_path, root)
    label, texel_u, texel_v = texel_maps(instances, size)
    body, blade_pixels = body_only(generated, palette)
    offset, iou = global_offset(body, label >= 0, size)
    placed = place(body, size, offset)
    offsets = refine_offsets(instances, label, texel_u, texel_v, placed, palette, part_slots)
    claim = claims(instances, label, placed, offsets, palette, part_slots)
    stats = {"offset": list(offset), "iou": round(float(iou), 3), "blade_pixels": blade_pixels, "part_offsets": {key: list(value) for key, value in offsets.items()}}
    results = {}
    for part in parts:
        candidates = [item for item in instances if item.part == part]
        if not candidates:
            continue
        item = max(candidates, key=lambda entry: int((label == entry.index).sum()))
        color, state, grow = build_texture(item, instances, label, placed, claim, offsets, margin)
        from_base = 0
        if part in base_fill and getattr(item, "texture_path", None):
            color, from_base = fill_from_base(color, state, base_colors(steps.load_rgba(item.texture_path), palette), grow)
        filled, empty, hidden = fill_hidden(color, state)
        slots = part_slots.get(part, SLOT_ORDER)
        quantized = denoise(quantize_part(filled, palette, slots), palette)
        cleaned, orphans = steps.remove_orphans(quantized)
        cleaned, specks, review = steps.clean_specks(cleaned, palette)
        base_pivot = getattr(item, "pivot", None) or (pivots or {}).get(part, (0.0, 0.0))
        pivot = (base_pivot[0] + grow, base_pivot[1] + grow)
        if not item.cloth:
            cleaned, pivot = crop(cleaned, pivot)
        known = int((state == 1).sum())
        results[part] = {"color": cleaned, "pivot": pivot, "cloth": item.cloth, "known": known, "hidden": hidden, "from_base": from_base, "orphans": orphans, "specks": specks, "review": review}
    return results, stats, (label, placed, claim, instances)


def check_part(color, palette):
    problems = []
    table = palette.lookup()
    alpha = color[..., 3]
    for y, x in zip(*np.nonzero((alpha > 0) & (alpha < 255))):
        problems.append(("partial_alpha", "pixel parcialmente transparente", x, y))
    for y, x in zip(*np.nonzero(alpha > 0)):
        if tuple(int(c) for c in color[y, x, :3]) not in table:
            problems.append(("off_palette", "cor fora da paleta", x, y))
    return problems
