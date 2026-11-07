class_name AudioMusicPolicy
extends RefCounted

const SILENT_DB: float = -60.0


static func intensity(lowest_health: float, floor_value: float = 0.0) -> float:
	return clampf(maxf(1.0 - lowest_health, floor_value), 0.0, 1.0)


static func layer_levels(value: float) -> PackedFloat32Array:
	value = clampf(value, 0.0, 1.0)
	return PackedFloat32Array([0.0, lerpf(SILENT_DB, 0.0, clampf(value * 1.6, 0.0, 1.0)), lerpf(SILENT_DB, -3.0, smoothstep(0.45, 1.0, value))])



static func result_key(winner: int, local_player: bool, arcade_completed: bool) -> StringName:
	if arcade_completed:
		return &"arcade_final"
	return &"defeat" if local_player and winner != 0 else &"victory"
