class_name ReactionClip
extends Resource

enum Shape { JOLT, WOBBLE, SLUMP, HOLD, RECOIL, TUMBLE, TREMOR, SHOCK, POSE }
enum Policy { RESTART, SUSTAIN, ACCENT }
enum Layer { STATE, OVERLAY }

@export var id: StringName
@export var shape: Shape = Shape.JOLT
@export var policy: Policy = Policy.RESTART
@export var layer: Layer = Layer.STATE
@export var frame_category: StringName = &"hit"
@export var holds_guard: bool = false
@export var key: ReactionKey
@export var swing: ReactionKey
@export var rebound: ReactionKey
@export var decay: float = 0.0
@export var duration: float = 0.0
@export var entry: float = 0.0
@export var release: float = 0.0
@export var rate: float = 0.0
@export var lean_floor: float = 0.0
@export var lean_gain: float = 1.0
@export var grip_floor: float = 0.0
@export var grip_gain: float = 1.0
@export var blade_floor: float = 0.0
@export var blade_gain: float = 1.0
@export var lift: float = 0.0
@export var amplitude: float = 0.0
@export var pattern: PackedFloat32Array = PackedFloat32Array()
