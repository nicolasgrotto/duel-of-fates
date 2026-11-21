class_name SideProgress
extends RefCounted

const DEFAULT_PATH: String = "user://side_action.cfg"

var path: String = DEFAULT_PATH


func best_time(level: StringName) -> int:
	var data: ConfigFile = _load()
	return maxi(int(data.get_value(String(level), "ticks", 0)), 0)


func has_color(level: StringName) -> bool:
	var data: ConfigFile = _load()
	return bool(data.get_value(String(level), "collected", false))


func record(result: SideResult) -> Error:
	if not result.won:
		return OK
	var data: ConfigFile = _load()
	var section: String = String(result.level_id)
	var previous: int = maxi(int(data.get_value(section, "ticks", 0)), 0)
	if not result.resumed:
		data.set_value(section, "ticks", mini(previous, result.ticks) if previous > 0 else result.ticks)
	data.set_value(section, "collected", result.collected or bool(data.get_value(section, "collected", false)))
	var pending: String = path + ".pending"
	var error: Error = data.save(pending)
	if error != OK:
		return error
	return DirAccess.rename_absolute(pending, path)


func _load() -> ConfigFile:
	var data: ConfigFile = ConfigFile.new()
	data.load(path)
	return data
