extends Resource

enum Kind { LEVER, TERMINAL, GENERATOR, CELL, DOOR, BRIDGE }

@export var kind: Kind = Kind.LEVER
@export var section: int = 0
@export var rect: Rect2
@export var health: float = 0.0
@export var opens: PackedInt32Array


func triggered_by_strike() -> bool:
	return kind == Kind.LEVER or kind == Kind.TERMINAL or kind == Kind.CELL


func solid_when_off() -> bool:
	return kind == Kind.DOOR


func solid_when_on() -> bool:
	return kind == Kind.BRIDGE
