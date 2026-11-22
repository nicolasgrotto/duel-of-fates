class_name SideResult
extends RefCounted

var level_id: StringName
var won: bool
var ticks: int
var damage: float
var collected: bool
var checkpoint_state: Dictionary = {}
var resumed: bool = false
var objectives: int = 0
var objective_failed: bool = false
var capsule_mask: int = 0
var capsule_full: int = 0
var sections_done: PackedByteArray = PackedByteArray()
var previous_best: int = 0


func to_dict() -> Dictionary:
	return {"level_id": level_id, "won": won, "ticks": ticks, "damage": damage, "collected": collected, "resumed": resumed, "objectives": objectives, "capsule_mask": capsule_mask, "capsule_full": capsule_full}
