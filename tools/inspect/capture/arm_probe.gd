extends RefCounted

const Stage := preload("res://tools/inspect/capture/inspect_stage.gd")
const SIDES: PackedStringArray = ["front", "back"]
const SEGMENTS: PackedStringArray = ["upper_arm", "forearm", "hand"]
const NEXT_JOINT: Dictionary = {"upper_arm": "forearm", "forearm": "hand"}
const OPAQUE: float = 0.5
const NECK_SEARCH: Vector2 = Vector2(0.1, 0.35)
const TORSO_SEARCH_END: float = 0.5
const SHOULDER_WIDTH_SHARE: float = 0.8
const LAYOUT_PATH: String = "res://art/reference/%s/poses/%s_layout.json"

var _columns: Dictionary = {}
var _shoulder_rows: Dictionary = {}
var _layouts: Dictionary = {}


func measure(stage: Stage, hero_id: StringName) -> Dictionary:
	var rig: FighterRig = stage.subject_view().rig
	var result: Dictionary = {}
	for side in SIDES:
		var arm: Dictionary = {}
		for segment in SEGMENTS:
			var sprite: Sprite2D = _sprite(rig, segment + "_" + side, segment)
			if sprite != null and sprite.is_visible_in_tree():
				arm[segment] = _segment(stage, rig, sprite, segment, side)
		result[side] = arm
	var drawn: DrawnBody = rig._drawn
	if drawn != null and drawn.showing():
		result["frame"] = _frame(stage, drawn, drawn.frame_set.frames[drawn.current], hero_id, result)
	return result


func _sprite(rig: FighterRig, bone: String, segment: String) -> Sprite2D:
	for key: String in rig._sprites:
		if key.begins_with(bone + ":" + segment):
			return rig._sprites[key]
	return null


func _segment(stage: Stage, rig: FighterRig, sprite: Sprite2D, segment: String, side: String) -> Dictionary:
	var columns: Array = _columns_of(sprite.texture)
	var used: Vector2i = _used(columns)
	if used.x < 0:
		return {}
	var middle: int = _nearest_filled(columns, (used.x + used.y) / 2)
	var column: Array = columns[middle]
	var texel_height: float = (_native(stage, sprite, Vector2(middle + 0.5, 0.0)) - _native(stage, sprite, Vector2(middle + 0.5, 1.0))).length()
	var entry: Dictionary = {"texels": column[2], "px": snappedf(column[2] * texel_height, 0.01)}
	var shoulder_column: int = _nearest_filled(columns, clampi(int(-sprite.offset.x), used.x, used.y))
	var edge: Array = columns[shoulder_column]
	entry["top"] = snappedf(minf(_native(stage, sprite, Vector2(shoulder_column + 0.5, edge[0])).y, _native(stage, sprite, Vector2(shoulder_column + 0.5, edge[1] + 1.0)).y), 0.01)
	if NEXT_JOINT.has(segment):
		var origin: Vector2 = stage.native_vector(sprite.get_parent().global_position)
		var joint: Vector2 = stage.native_vector((rig._bones[NEXT_JOINT[segment] + "_" + side] as Node2D).global_position)
		var length: float = origin.distance_to(joint)
		if length > 0.0:
			var direction: Vector2 = (joint - origin) / length
			var row: float = (column[0] + column[1] + 1.0) * 0.5
			var start: float = (_native(stage, sprite, Vector2(used.x, row)) - origin).dot(direction)
			var finish: float = (_native(stage, sprite, Vector2(used.y + 1.0, row)) - origin).dot(direction)
			entry["before_joint"] = snappedf(maxf(0.0, -minf(start, finish)), 0.01)
			entry["past_joint"] = snappedf(maxf(0.0, maxf(start, finish) - length), 0.01)
	return entry


func _frame(stage: Stage, drawn: DrawnBody, frame: BodyFrame, hero_id: StringName, arms: Dictionary) -> Dictionary:
	var entry: Dictionary = {"id": String(frame.id)}
	var row: Vector2 = _shoulder_row(frame.texture)
	if row.y >= 0.0:
		var line: float = _native(stage, drawn, row).y
		entry["shoulder_line"] = snappedf(line, 0.01)
		for side in SIDES:
			var upper: Dictionary = (arms[side] as Dictionary).get("upper_arm", {})
			if upper.has("top"):
				entry["gap_" + side] = snappedf(float(upper["top"]) - line, 0.01)
	var layout: Dictionary = _layout(hero_id, frame.id)
	var bones: Dictionary = layout.get("bones", {})
	if bones.is_empty():
		return entry
	var pelvis: Vector2 = _pair(bones["pelvis"]["at"])
	var ankle: float = maxf(_pair(bones["boot_front"]["at"]).y, _pair(bones["boot_back"]["at"]).y)
	if ankle - pelvis.y <= 0.0:
		return entry
	var texels_per_unit: float = frame.foot_drop / (ankle - pelvis.y)
	var facing: float = float(layout.get("facing", 1.0))
	entry["texels_per_layout_px"] = snappedf(texels_per_unit, 0.0001)
	for side in SIDES:
		var delta: Vector2 = (_pair(bones["shoulder_" + side]["at"]) - pelvis) * texels_per_unit
		delta.x *= facing
		var painted: Vector2 = stage.native_vector(drawn.to_global(delta))
		var live: Vector2 = stage.native_vector((stage.subject_view().rig._bones["shoulder_" + side] as Node2D).global_position)
		entry["shoulder_" + side] = [snappedf(live.x - painted.x, 0.01), snappedf(live.y - painted.y, 0.01)]
	return entry


func _native(stage: Stage, sprite: Sprite2D, texel: Vector2) -> Vector2:
	return stage.native_vector(sprite.to_global(sprite.offset + texel))


func _columns_of(texture: Texture2D) -> Array:
	if _columns.has(texture):
		return _columns[texture]
	var image: Image = _image(texture)
	var columns: Array = []
	for x in image.get_width():
		var top: int = -1
		var bottom: int = -1
		var count: int = 0
		for y in image.get_height():
			if image.get_pixel(x, y).a > OPAQUE:
				if top < 0:
					top = y
				bottom = y
				count += 1
		columns.append([top, bottom, count])
	_columns[texture] = columns
	return columns


func _shoulder_row(texture: Texture2D) -> Vector2:
	if _shoulder_rows.has(texture):
		return _shoulder_rows[texture]
	var image: Image = _image(texture)
	var widths: PackedInt32Array = []
	var centers: PackedFloat32Array = []
	var top: int = -1
	var bottom: int = -1
	for y in image.get_height():
		var count: int = 0
		var total: float = 0.0
		for x in image.get_width():
			if image.get_pixel(x, y).a > OPAQUE:
				count += 1
				total += x + 0.5
		widths.append(count)
		centers.append(total / count if count > 0 else 0.0)
		if count > 0:
			if top < 0:
				top = y
			bottom = y
	var result: Vector2 = Vector2(-1.0, -1.0)
	if top >= 0:
		var height: int = bottom - top + 1
		var neck: int = _argmin(widths, top + int(height * NECK_SEARCH.x), top + int(height * NECK_SEARCH.y))
		var torso_end: int = top + int(height * TORSO_SEARCH_END)
		var widest: int = 0
		for y in range(neck, torso_end + 1):
			widest = maxi(widest, widths[y])
		for y in range(neck, torso_end + 1):
			if widths[y] >= widest * SHOULDER_WIDTH_SHARE:
				result = Vector2(centers[y], y)
				break
	_shoulder_rows[texture] = result
	return result


func _layout(hero_id: StringName, frame_id: StringName) -> Dictionary:
	var key: String = "%s/%s" % [hero_id, frame_id]
	if not _layouts.has(key):
		var path: String = LAYOUT_PATH % [hero_id, frame_id]
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
		_layouts[key] = parsed if parsed is Dictionary else {}
	return _layouts[key]


func _image(texture: Texture2D) -> Image:
	var source: Texture2D = (texture as CanvasTexture).diffuse_texture if texture is CanvasTexture else texture
	var image: Image = source.get_image()
	if image.is_compressed():
		image.decompress()
	return image


func _used(columns: Array) -> Vector2i:
	var first: int = -1
	var last: int = -1
	for x in columns.size():
		if columns[x][2] > 0:
			if first < 0:
				first = x
			last = x
	return Vector2i(first, last)


func _nearest_filled(columns: Array, wanted: int) -> int:
	for step in columns.size():
		for candidate in [wanted - step, wanted + step]:
			if candidate >= 0 and candidate < columns.size() and columns[candidate][2] > 0:
				return candidate
	return wanted


func _argmin(values: PackedInt32Array, from: int, to: int) -> int:
	var best: int = from
	for index in range(from, mini(to, values.size() - 1) + 1):
		if values[index] > 0 and (values[best] == 0 or values[index] < values[best]):
			best = index
	return best


func _pair(value: Array) -> Vector2:
	return Vector2(float(value[0]), float(value[1]))
