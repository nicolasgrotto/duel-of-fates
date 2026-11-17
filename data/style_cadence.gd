class_name StyleCadence
extends Resource

@export var light: Vector3 = Vector3.ONE
@export var heavy: Vector3 = Vector3.ONE


func is_neutral() -> bool:
	return light == Vector3.ONE and heavy == Vector3.ONE


func scaled(move: MoveData, heavy_move: bool) -> MoveData:
	var factors: Vector3 = heavy if heavy_move else light
	if move == null or factors == Vector3.ONE:
		return move
	var copy: MoveData = move.duplicate() as MoveData
	copy.startup = _snapped(move.startup, factors.x)
	copy.active = _snapped(move.active, factors.y)
	copy.recovery = _snapped(move.recovery, factors.z)
	return copy


static func _snapped(seconds: float, factor: float) -> float:
	if factor == 1.0:
		return seconds
	return Ticks.to_seconds(maxi(Ticks.from_seconds(seconds * factor), 1))
