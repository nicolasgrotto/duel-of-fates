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


func capsules(level: StringName) -> int:
	var data: ConfigFile = _load()
	return maxi(int(data.get_value(String(level), "capsules", 0)), 0)


static func capsule_mask(sections: Array, taken: PackedByteArray = PackedByteArray()) -> int:
	var mask: int = 0
	for index in sections.size():
		if sections[index].has_loot and (taken.is_empty() or (index < taken.size() and taken[index] == 1)):
			mask |= 1 << index
	return mask


static func count_bits(mask: int) -> int:
	var count: int = 0
	while mask > 0:
		count += mask & 1
		mask >>= 1
	return count


func record(result: SideResult) -> Error:
	if not result.won:
		return OK
	var data: ConfigFile = _load()
	var section: String = String(result.level_id)
	var previous: int = maxi(int(data.get_value(section, "ticks", 0)), 0)
	if not result.resumed:
		data.set_value(section, "ticks", mini(previous, result.ticks) if previous > 0 else result.ticks)
	var mask: int = maxi(int(data.get_value(section, "capsules", 0)), 0) | result.capsule_mask
	if mask != 0:
		data.set_value(section, "capsules", mask)
	var gathered: bool = result.capsule_full != 0 and mask & result.capsule_full == result.capsule_full
	data.set_value(section, "collected", result.collected or gathered or bool(data.get_value(section, "collected", false)))
	var pending: String = path + ".pending"
	var error: Error = data.save(pending)
	if error != OK:
		return error
	return DirAccess.rename_absolute(pending, path)


func _load() -> ConfigFile:
	var data: ConfigFile = ConfigFile.new()
	data.load(path)
	return data
