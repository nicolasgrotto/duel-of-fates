class_name BodyFrameSet
extends Resource

const KEY_BONES: Array[String] = ["torso", "head", "thigh_front", "shin_front", "thigh_back", "shin_back"]
const KEY_WEIGHTS: PackedFloat32Array = [1.5, 0.5, 1.0, 1.0, 1.0, 1.0]
const MANNEQUIN: StringName = &"mannequin"
const COVER_PARTS: PackedStringArray = ["hood", "mask"]
const STATE_CATEGORIES: Dictionary = {
	FighterState.State.IDLE: &"guard",
	FighterState.State.WALKING: &"walk",
	FighterState.State.ATTACKING: &"attack",
	FighterState.State.HEAVY_ATTACK: &"attack",
	FighterState.State.BLADE_LOCK: &"attack",
	FighterState.State.BLOCKING: &"defense",
	FighterState.State.HIT: &"hit",
	FighterState.State.STAGGERED: &"hit",
	FighterState.State.STUNNED: &"hit",
	FighterState.State.DODGING: &"dodge",
}

@export var frames: Array[BodyFrame] = []
@export var parts: Array[String] = ["torso", "head", "hair", "thigh", "shin", "boot", "skirt"]
@export var match_limit: float = 1.2
@export var category_limits: Dictionary = {&"guard": 1.15, &"walk": 0.6, &"attack": 1.2, &"defense": 0.9, &"hit": 1.2, &"dodge": 1.2}
@export var hysteresis: float = 0.08
@export var min_hold_seconds: float = 0.1
@export var foot_follow_limit: float = 2.0
@export var baked_parts: PackedStringArray
@export var painted_parts: PackedStringArray
@export var painted_cloth: Dictionary = {}

var _legacy_painted: PackedStringArray


func painted() -> PackedStringArray:
	if not painted_parts.is_empty():
		return painted_parts
	if _legacy_painted.is_empty():
		_legacy_painted = PackedStringArray(parts)
		for part in baked_parts:
			if not _legacy_painted.has(part):
				_legacy_painted.append(part)
	return _legacy_painted


func painted_cloth_fraction(cloth: String) -> float:
	return clampf(float(painted_cloth.get(cloth, 0.0)), 0.0, 1.0)


func is_painted(part: String) -> bool:
	return painted().has(part)


func fits(visible_parts: PackedStringArray) -> bool:
	for part in COVER_PARTS:
		if is_painted(part) and not visible_parts.has(part):
			return false
	return true


static func key_from(bones: Dictionary) -> PackedFloat32Array:
	var key: PackedFloat32Array = []
	for bone_name in KEY_BONES:
		key.append((bones[bone_name] as Bone2D).rotation)
	return key


static func distance(a: PackedFloat32Array, b: PackedFloat32Array) -> float:
	var total: float = 0.0
	for index in mini(a.size(), b.size()):
		total += absf(wrapf(a[index] - b[index], -PI, PI)) * KEY_WEIGHTS[index]
	return total


static func category_for(fighter: FighterState) -> StringName:
	return STATE_CATEGORIES.get(fighter.state, MANNEQUIN)


func limit_for(category: StringName) -> float:
	return minf(category_limits.get(category, match_limit), match_limit)


func accepts(index: int, key: PackedFloat32Array, category: StringName) -> bool:
	if category == MANNEQUIN or index < 0 or index >= frames.size():
		return false
	return String(frames[index].id).begins_with(category) and distance(key, frames[index].key) <= limit_for(category) + hysteresis


func nearest(key: PackedFloat32Array, current: int = -1, category: StringName = &"") -> int:
	if category == MANNEQUIN:
		return -1
	return _nearest_in(key, current, category)


func _nearest_in(key: PackedFloat32Array, current: int, category: StringName) -> int:
	var prefix: String = String(category)
	var best: int = -1
	var best_distance: float = INF
	for index in frames.size():
		if not String(frames[index].id).begins_with(prefix):
			continue
		var candidate: float = distance(key, frames[index].key)
		if candidate < best_distance:
			best = index
			best_distance = candidate
	var limit: float = limit_for(category)
	if current >= 0 and current < frames.size() and String(frames[current].id).begins_with(prefix):
		var kept: float = distance(key, frames[current].key)
		if kept <= best_distance + hysteresis and kept <= limit + hysteresis:
			return current
	return best if best_distance <= limit else -1
