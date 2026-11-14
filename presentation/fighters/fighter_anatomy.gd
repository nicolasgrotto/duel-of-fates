class_name FighterAnatomy
extends Resource

enum BodyType { SLIM, MEDIUM, MUSCULAR, ROBUST }

const GRIP_ADJUST_LIMIT: float = 2.0

static var _standard: FighterAnatomy

@export var body_type: BodyType = BodyType.MEDIUM
@export var upper_arm_px: int = 11
@export var forearm_px: int = 10
@export var hand_px: Vector2i = Vector2i(8, 7)
@export var shoulder_front_fallback: Vector2 = Vector2(2.0, 4.0)
@export var shoulder_back_fallback: Vector2 = Vector2(-3.0, 4.0)
@export var grip_adjust: Vector2 = Vector2.ZERO


static func of(anatomy: FighterAnatomy) -> FighterAnatomy:
	if anatomy != null:
		return anatomy
	if _standard == null:
		_standard = FighterAnatomy.new()
	return _standard


func grip_offset() -> Vector2:
	return grip_adjust.clamp(-Vector2.ONE * GRIP_ADJUST_LIMIT, Vector2.ONE * GRIP_ADJUST_LIMIT)


func shoulder_fallback(front: bool) -> Vector2:
	return shoulder_front_fallback if front else shoulder_back_fallback
