class_name HiltDesign
extends Resource

enum Emitter { RING, FLARE, CROWN, SHROUD, CUP, NEEDLE, BLOCK, FORK }
enum Grip { SMOOTH, WRAP, RIBS, SLEEVE, BANDS }
enum Pommel { NONE, FLAT, HOOK, SPIKE, BALL, CAP, RING }
enum Guard { NONE, CROSS, FIN, TWIN_FIN, BOW, CENTER_MARK }

@export var id: StringName
@export var emitter: Emitter = Emitter.RING
@export var grip: Grip = Grip.SMOOTH
@export var pommel: Pommel = Pommel.FLAT
@export var guard: Guard = Guard.NONE


func signature() -> Vector4i:
	return Vector4i(emitter, grip, pommel, guard)
