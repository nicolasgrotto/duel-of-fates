extends Resource

const SideDeviceData = preload("res://data/side/side_device_data.gd")

enum Kind { REACH, CLEAR, INTERACT, DESTROY, RESCUE, HOLD, ESCAPE, BOSS }

@export var kind: Kind = Kind.REACH
@export var title_key: String
@export var area: Rect2
@export var seconds: float = 0.0
@export var wave_seconds: PackedFloat32Array


func gates() -> bool:
	return kind != Kind.REACH and kind != Kind.ESCAPE


func device_kinds() -> Array[int]:
	match kind:
		Kind.INTERACT:
			return [SideDeviceData.Kind.LEVER, SideDeviceData.Kind.TERMINAL]
		Kind.DESTROY:
			return [SideDeviceData.Kind.GENERATOR]
		Kind.RESCUE:
			return [SideDeviceData.Kind.CELL]
	return []
