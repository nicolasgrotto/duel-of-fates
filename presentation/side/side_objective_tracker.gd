extends DuelObjective

const SideObjectiveData = preload("res://data/side/side_objective_data.gd")
const KIND_KEYS: Array[String] = ["SIDE_OBJ_REACH", "SIDE_OBJ_CLEAR", "SIDE_OBJ_INTERACT", "SIDE_OBJ_DESTROY", "SIDE_OBJ_RESCUE", "SIDE_OBJ_HOLD", "SIDE_OBJ_ESCAPE", "SIDE_OBJ_BOSS"]

var eyebrow: String = ""
var text: String = ""
var ratio: float = -1.0
var timer: String = ""
var urgent: bool = false
var _section: int = -1
var _done: int = 0


func on_tick(sim: MatchSimulation) -> void:
	var side: SideSimulation = sim as SideSimulation
	if side == null:
		return
	if side.section != _section or side.section_done[side.section] != _done:
		if side.section > _section and _section >= 0 or side.section_done[side.section] > _done:
			announced.emit("SIDE_OBJ_DONE")
		_section = side.section
		_done = side.section_done[side.section]
	eyebrow = tr("SIDE_OBJ_SECTION").format({"index": side.section + 1, "total": side.sections.size()}) if side.sections.size() > 1 else tr(side.level.title_key)
	text = _text(side)
	ratio = side.objective_progress()
	var objective: SideObjectiveData = side.current_objective()
	urgent = objective != null and objective.kind == SideObjectiveData.Kind.ESCAPE and side.section_done[side.section] == 0
	timer = "%d s" % ceili(objective.seconds - side.objective_ticks / float(Ticks.RATE)) if urgent else ""


func _text(side: SideSimulation) -> String:
	var objective: SideObjectiveData = side.current_objective()
	if side.boss_engaged and side.boss_index() > 0:
		return tr("SIDE_OBJ_BOSS").format({"name": tr(side.fighters[side.boss_index()].character.name_key)})
	if objective == null or side.section_done[side.section] == 1:
		return tr("SIDE_OBJ_EXIT") if side.section + 1 >= side.sections.size() else tr("SIDE_OBJ_REACH")
	if not objective.title_key.is_empty():
		return tr(objective.title_key)
	return tr(KIND_KEYS[objective.kind])


func instruction() -> String:
	return text


func progress_line() -> String:
	return "" if ratio < 0.0 else "%d%%" % roundi(ratio * 100.0)


func debug_lines() -> PackedStringArray:
	return PackedStringArray([eyebrow, text, progress_line()])
