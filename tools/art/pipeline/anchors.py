import json
import os

import numpy as np

import image_steps as steps

SLOT_STEPS = 7
NECK_SEARCH_SHARE = 0.55
HEAD_SEARCH_SHARE = 0.3
SHOULDER_WIDENING = 1.3
SHOULDER_DROP = 1.5
SHOULDER_SPREAD = 0.15
SHOULDER_SEARCH_ROWS = 10
EYE_HEIGHT_SHARE = 0.45
EYE_INSET = 2.0
EYE_TONE_DISTANCE = 80.0
EYE_MIN_PIXELS = 2
EYE_MIN_CELLS = 0.3
EYE_MAX_CELLS = 6.0
BORDER_TOLERANCE = 1.0
NAMES = ("neck", "eye", "shoulder_front", "shoulder_back")


def opaque(material):
    return material[..., 3] > 0


def _span(mask, row):
    columns = np.nonzero(mask[row])[0]
    if columns.size == 0:
        return None
    return int(columns.min()), int(columns.max())


def _width(mask, row):
    span = _span(mask, row)
    return 0 if span is None else span[1] - span[0] + 1


def neck_row(mask, pivot):
    rows = np.nonzero(mask.any(axis=1))[0]
    top = int(rows.min())
    height = max(float(pivot[1]) - top, 1.0)
    head_end = top + max(int(height * HEAD_SEARCH_SHARE), 1)
    head = max(range(top, head_end + 1), key=lambda row: (_width(mask, row), -row))
    search = [row for row in range(head + 1, top + int(height * NECK_SEARCH_SHARE) + 1) if _width(mask, row) > 0]
    if not search:
        return head
    return min(search, key=lambda row: (_width(mask, row), row))


def neck(mask, pivot):
    row = neck_row(mask, pivot)
    left, right = _span(mask, row)
    return ((left + right + 1) * 0.5, row + 0.5)


def shoulders(mask, neck_point):
    row = int(neck_point[1])
    base = _width(mask, row)
    shoulder = row + 1
    for candidate in range(row + 1, min(row + 1 + SHOULDER_SEARCH_ROWS, mask.shape[0])):
        if _width(mask, candidate) >= base * SHOULDER_WIDENING:
            shoulder = candidate
            break
    y = min(shoulder + SHOULDER_DROP, mask.shape[0] - 0.5)
    left, right = _span(mask, min(int(y), mask.shape[0] - 1)) or _span(mask, shoulder)
    center = (left + right + 1) * 0.5
    spread = (right - left + 1) * SHOULDER_SPREAD
    return (center + spread, y), (center - spread, y)


def estimated_eye(mask, neck_point):
    rows = np.nonzero(mask.any(axis=1))[0]
    top = float(rows.min())
    y = top + (neck_point[1] - top) * EYE_HEIGHT_SHARE
    span = _span(mask, int(y))
    return (span[1] + 1 - EYE_INSET, y)


def source_to_frame(point, grid, global_offset, frame_origin):
    period, start_x, start_y = grid
    return ((point[0] - start_x) / period + global_offset[0] - frame_origin[0], (point[1] - start_y) / period + global_offset[1] - frame_origin[1])


def grid_of(keyed, block=None):
    period, offset_x, offset_y = steps.detect_block(keyed) if block is None else (block, 0.0, 0.0)
    if float(period).is_integer():
        offset_x = round(offset_x) % period
        offset_y = round(offset_y) % period
    start_x = offset_x - period if offset_x > period * 0.5 else offset_x
    start_y = offset_y - period if offset_y > period * 0.5 else offset_y
    return period, start_x, start_y


def eye_pixels(keyed, eye_tones):
    if not eye_tones:
        return np.zeros(keyed.shape[:2], bool)
    rgb = keyed[..., :3].astype(np.float32)
    near = np.zeros(keyed.shape[:2], bool)
    for tone in eye_tones:
        near |= np.sqrt(((rgb - np.asarray(tone[:3], np.float32)) ** 2).sum(axis=2)) <= EYE_TONE_DISTANCE
    return near & (keyed[..., 3] > 0)


def head_rows(keyed, grid, global_offset, frame_origin, neck_point):
    period, _, start_y = grid
    limit = (neck_point[1] + frame_origin[1] - global_offset[1]) * period + start_y
    return int(np.clip(np.floor(limit), 0, keyed.shape[0]))


def _centroid(mask, grid, global_offset, frame_origin):
    ys, xs = np.nonzero(mask)
    if xs.size < EYE_MIN_PIXELS:
        return None
    return source_to_frame((xs.mean() + 0.5, ys.mean() + 0.5), grid, global_offset, frame_origin)


def components(mask):
    seen = np.zeros(mask.shape, bool)
    found = []
    for start in zip(*np.nonzero(mask)):
        if seen[start]:
            continue
        stack = [start]
        seen[start] = True
        pixels = []
        while stack:
            y, x = stack.pop()
            pixels.append((y, x))
            for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                ny, nx = y + dy, x + dx
                if 0 <= ny < mask.shape[0] and 0 <= nx < mask.shape[1] and mask[ny, nx] and not seen[ny, nx]:
                    seen[ny, nx] = True
                    stack.append((ny, nx))
        found.append(pixels)
    return found


def source_eye(keyed, eye_tones, grid, global_offset, frame_origin, neck_point):
    rows = head_rows(keyed, grid, global_offset, frame_origin, neck_point)
    eye = eye_pixels(keyed, eye_tones)
    cell = grid[0] * grid[0]
    candidates = [pixels for pixels in components(eye) if max(y for y, _ in pixels) < rows and EYE_MIN_CELLS * cell <= len(pixels) <= EYE_MAX_CELLS * cell]
    if not candidates:
        return None
    chosen = np.zeros(keyed.shape[:2], bool)
    for pixels in candidates:
        for y, x in pixels:
            chosen[y, x] = True
    return _centroid(chosen, grid, global_offset, frame_origin)


def detect(material, pivot, eye=None):
    mask = opaque(material)
    neck_point = neck(mask, pivot)
    front, back = shoulders(mask, neck_point)
    visible = eye is not None
    return {
        "neck": neck_point,
        "eye": eye if visible else estimated_eye(mask, neck_point),
        "eye_visible": visible,
        "shoulder_front": front,
        "shoulder_back": back,
    }


def near_silhouette(mask, point):
    ys, xs = np.nonzero(mask)
    distance = np.sqrt((xs + 0.5 - point[0]) ** 2 + (ys + 0.5 - point[1]) ** 2).min()
    return bool(distance <= BORDER_TOLERANCE + 0.5)


def _down(found, name, torso_angle):
    direction = (-np.sin(torso_angle), np.cos(torso_angle))
    return (found[name][0] - found["neck"][0]) * direction[0] + (found[name][1] - found["neck"][1]) * direction[1]


def problems(material, found, torso_angle=0.0):
    mask = opaque(material)
    issues = []
    for name in NAMES:
        if not near_silhouette(mask, found[name]):
            issues.append(f"{name}_outside")
    if _down(found, "shoulder_front", torso_angle) <= 0.0 or _down(found, "shoulder_back", torso_angle) <= 0.0:
        issues.append("shoulder_above_neck")
    if _down(found, "eye", torso_angle) >= 0.0:
        issues.append("eye_below_neck")
    return issues


def line(found):
    parts = [f'{name} = Vector2({found[name][0]:.2f}, {found[name][1]:.2f})' for name in NAMES]
    parts.append(f'eye_visible = {"true" if found["eye_visible"] else "false"}')
    return parts


def frame_origin(entry, pivot):
    pelvis = entry["anchors"]["pelvis"]
    return (pelvis[0] - pivot[0], pelvis[1] - pivot[1])


def load_material(path):
    return steps.load_rgba(path)


def manifest_entries(reference):
    with open(os.path.join(reference, "poses.json"), encoding="utf-8") as handle:
        return {entry["name"]: entry for entry in json.load(handle)["frames"]}


def corrected(found, correction):
    result = dict(found)
    for name in NAMES:
        if name in correction:
            result[name] = tuple(correction[name])
    if "eye_visible" in correction:
        result["eye_visible"] = bool(correction["eye_visible"])
    return result
