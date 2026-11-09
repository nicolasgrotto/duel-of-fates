class_name BodyFrameSet
extends Resource

const KEY_BONES: Array[String] = ["torso", "head", "thigh_front", "shin_front", "thigh_back", "shin_back"]
const KEY_WEIGHTS: PackedFloat32Array = [1.5, 0.5, 1.0, 1.0, 1.0, 1.0]

@export var frames: Array[BodyFrame] = []
@export var parts: Array[String] = ["torso", "head", "hair", "thigh", "shin", "boot", "skirt"]
@export var match_limit: float = 1.2
@export var hysteresis: float = 0.08
@export var min_hold_seconds: float = 0.05
@export var foot_follow_limit: float = 2.0
@export var baked_parts: PackedStringArray


func fits(visible_parts: PackedStringArray) -> bool:
	for part in baked_parts:
		if not visible_parts.has(part):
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
	match fighter.state:
		FighterState.State.IDLE:
			return &"guard"
		FighterState.State.WALKING:
			return &"walk"
		FighterState.State.ATTACKING, FighterState.State.HEAVY_ATTACK:
			return &"attack"
		FighterState.State.BLOCKING:
			return &"defense"
		FighterState.State.HIT, FighterState.State.STAGGERED, FighterState.State.STUNNED:
			return &"hit"
		FighterState.State.DODGING:
			return &"dodge"
	return &""


func nearest(key: PackedFloat32Array, current: int = -1, category: StringName = &"") -> int:
	if category != &"":
		var within: int = _nearest_in(key, current, String(category))
		if within >= 0:
			return within
	return _nearest_in(key, current, "")


func _nearest_in(key: PackedFloat32Array, current: int, prefix: String) -> int:
	var best: int = -1
	var best_distance: float = INF
	for index in frames.size():
		if not String(frames[index].id).begins_with(prefix):
			continue
		var candidate: float = distance(key, frames[index].key)
		if candidate < best_distance:
			best = index
			best_distance = candidate
	if current >= 0 and current < frames.size() and String(frames[current].id).begins_with(prefix) and distance(key, frames[current].key) <= best_distance + hysteresis:
		best = current
		best_distance = distance(key, frames[current].key)
	return best if best_distance <= match_limit else -1
