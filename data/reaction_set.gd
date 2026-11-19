class_name ReactionSet
extends Resource

@export var clips: Dictionary[StringName, ReactionClip] = {}

@export_group("Hit")
@export var light_jolt: float = 1.0
@export var heavy_jolt: float = 1.0
@export var heavy_hold: float = 1.0
@export var descending_crouch: float = 0.0
@export var descending_head: float = 0.0
@export var rising_lean: float = 0.0
@export var rising_head: float = 0.0
@export var thrust_shift: float = 0.0
@export_range(0.0, 1.0) var behind_share: float = 0.0

@export_group("Staggered")
@export var stagger_wobble: float = 1.0
@export var stagger_rate: float = 1.0
@export var stagger_lean: float = 0.0

@export_group("Stunned")
@export var stun_lean: float = 0.0
@export var stun_crouch: float = 0.0
@export var stun_sway: float = 1.0
@export var break_lean: float = 0.0
@export var break_time: float = 0.0


func jolt_scale(heavy: bool) -> float:
	return heavy_jolt if heavy else light_jolt


func hold(heavy: bool) -> float:
	return heavy_hold if heavy else 1.0
