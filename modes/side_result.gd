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


func to_dict() -> Dictionary:
	return {"level_id": level_id, "won": won, "ticks": ticks, "damage": damage, "collected": collected, "resumed": resumed, "objectives": objectives}
