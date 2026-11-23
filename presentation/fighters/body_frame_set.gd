class_name BodyFrameSet
extends Resource

const KEY_BONES: Array[String] = ["torso", "head", "thigh_front", "shin_front", "thigh_back", "shin_back"]
const KEY_WEIGHTS: PackedFloat32Array = [1.5, 0.5, 1.0, 1.0, 1.0, 1.0]
const MANNEQUIN: StringName = &"mannequin"
const COVER_PARTS: PackedStringArray = ["hood", "mask"]
const AIRBORNE: StringName = &"airborne"
const CATEGORY_GROUPS: Dictionary = {
	AIRBORNE: [&"dodge", &"attack"],
	&"pushed": [&"pushed", &"attack"],
	&"pulled": [&"pulled", &"attack"],
	&"held": [&"held", &"dodge", &"attack"],
	&"shoved": [&"shoved", &"guard"],
	&"broken": [&"broken", &"attack"],
}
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
	FighterState.State.JUMPING: AIRBORNE,
	FighterState.State.CASTING: &"guard",
	FighterState.State.CHANNELING: &"guard",
}

@export var frames: Array[BodyFrame] = []
@export var match_limit: float = 1.2
@export var category_limits: Dictionary = {&"guard": 1.15, &"walk": 0.6, &"attack": 1.2, &"defense": 0.9, &"hit": 1.2, &"dodge": 1.2}
@export var hysteresis: float = 0.08
@export var min_hold_seconds: float = 0.1
@export var foot_follow_limit: float = 2.0
@export var painted_parts: PackedStringArray
@export var painted_cloth: Dictionary = {}

func painted_cloth_fraction(cloth: String) -> float:
	return clampf(float(painted_cloth.get(cloth, 0.0)), 0.0, 1.0)


func is_painted(part: String) -> bool:
	return painted_parts.has(part)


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


static func members(category: StringName) -> Array:
	return CATEGORY_GROUPS.get(category, [category])


func member_of(index: int, category: StringName) -> StringName:
	var id: String = String(frames[index].id)
	for member: StringName in members(category):
		if id.begins_with(member):
			return member
	return MANNEQUIN


func accepts(index: int, key: PackedFloat32Array, category: StringName, reserve: StringName = &"") -> bool:
	if reserve != &"" and accepts(index, key, reserve):
		return true
	if category == MANNEQUIN or index < 0 or index >= frames.size():
		return false
	var member: StringName = member_of(index, category)
	return member != MANNEQUIN and distance(key, frames[index].key) <= limit_for(member) + hysteresis


func nearest(key: PackedFloat32Array, current: int = -1, category: StringName = &"", reserve: StringName = &"") -> int:
	var pick: int = -1 if category == MANNEQUIN else _nearest_in(key, current, category)
	if pick < 0 and reserve != &"" and reserve != MANNEQUIN:
		pick = _nearest_in(key, current, reserve)
	return pick


func _nearest_in(key: PackedFloat32Array, current: int, category: StringName) -> int:
	var best: int = -1
	var best_distance: float = INF
	for index in frames.size():
		var member: StringName = member_of(index, category)
		if member == MANNEQUIN:
			continue
		var candidate: float = distance(key, frames[index].key)
		if candidate <= limit_for(member) and candidate < best_distance:
			best = index
			best_distance = candidate
	if current >= 0 and current < frames.size() and member_of(current, category) != MANNEQUIN:
		var kept: float = distance(key, frames[current].key)
		if kept <= best_distance + hysteresis and kept <= limit_for(member_of(current, category)) + hysteresis:
			return current
	return best
