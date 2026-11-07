class_name EndlessOpsCheckpoint
extends RefCounted

const PATH: String = "user://endless_operation.cfg"


static func save_run(run: EndlessOpsRun, path: String = PATH) -> Error:
	var value: Dictionary = run.checkpoint()
	if value.is_empty():
		return ERR_INVALID_DATA
	var file: ConfigFile = ConfigFile.new()
	file.set_value("run", "state", value)
	return file.save(path)


static func load_run(path: String = PATH) -> EndlessOpsRun:
	var file: ConfigFile = ConfigFile.new()
	if file.load(path) != OK:
		return null
	var value: Variant = file.get_value("run", "state", {})
	return EndlessOpsRun.resume(value) if value is Dictionary else null


static func consume(path: String = PATH) -> Error:
	if not FileAccess.file_exists(path):
		return OK
	return DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
