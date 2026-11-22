extends RefCounted

const SideObjectiveData = preload("res://data/side/side_objective_data.gd")
const KIND_KEYS: Array[String] = ["SIDE_OBJ_REACH", "SIDE_OBJ_CLEAR", "SIDE_OBJ_INTERACT", "SIDE_OBJ_DESTROY", "SIDE_OBJ_RESCUE", "SIDE_OBJ_HOLD", "SIDE_OBJ_ESCAPE", "SIDE_OBJ_BOSS"]
const ENEMY_KEYS: Array[String] = [
	"SIDE_MENU_ENEMY_BLADE", "SIDE_MENU_ENEMY_SHOOTER", "SIDE_MENU_ENEMY_SHIELD", "SIDE_MENU_ENEMY_TURRET", "SIDE_MENU_ENEMY_HEAVY",
	"", "SIDE_MENU_ENEMY_SNIPER", "SIDE_MENU_ENEMY_GRENADIER", "SIDE_MENU_ENEMY_ACROBAT", "SIDE_MENU_ENEMY_ADEPT",
]

var progress: SideProgress


func _init(save: SideProgress = SideProgress.new()) -> void:
	progress = save


static func boss_of(level: SideLevelData) -> SideEnemyData:
	for enemy in level.enemies:
		if enemy.tactic == SideEnemyData.Tactic.BOSS:
			return enemy
	return null


static func capsule_total(level: SideLevelData) -> int:
	return SideProgress.count_bits(SideProgress.capsule_mask(level.sections))


static func seconds(ticks: int) -> String:
	return "%.2f" % Ticks.to_seconds(ticks)


static func enemy_tactics(level: SideLevelData) -> Array[int]:
	var tactics: Array[int] = []
	for enemy in level.enemies:
		if enemy.tactic != SideEnemyData.Tactic.BOSS and not tactics.has(int(enemy.tactic)):
			tactics.append(int(enemy.tactic))
	return tactics


static func plate_index(tactic: int) -> int:
	return tactic if tactic < SideEnemyData.Tactic.BOSS else tactic - 1


func capsules_taken(level: SideLevelData) -> int:
	return SideProgress.count_bits(progress.capsules(level.id) & SideProgress.capsule_mask(level.sections))


func cleared(level: SideLevelData) -> bool:
	return progress.best_time(level.id) > 0


func row(level: SideLevelData) -> Dictionary:
	var total: int = capsule_total(level)
	var best: int = progress.best_time(level.id)
	return {
		"state": StatusGlyph.State.COMPLETED if best > 0 else StatusGlyph.State.AVAILABLE,
		"mark": "%d/%d" % [capsules_taken(level), total] if total > 0 else " ",
		"time": seconds(best) + " s" if best > 0 else tr("SIDE_MENU_NEW"),
	}


func header_line(levels: Array[SideLevelData]) -> String:
	var done: int = 0
	var colors: int = 0
	for level in levels:
		done += int(cleared(level))
		colors += int(progress.has_color(level.id))
	return tr("SIDE_MENU_DONE").format({"done": done, "total": levels.size()}) + ControlHints.SEPARATOR + tr("SIDE_MENU_COLORS").format({"done": colors, "total": levels.size()})


func objectives(level: SideLevelData) -> PackedStringArray:
	var lines: PackedStringArray = []
	if level.sections.is_empty():
		var boss: SideEnemyData = boss_of(level)
		lines.append(tr("SIDE_OBJ_EXIT"))
		if boss != null:
			lines.append(tr("SIDE_OBJ_BOSS").format({"name": tr(boss.character.name_key)}))
		return lines
	for index in level.sections.size():
		lines.append(objective_text(level, index))
	return lines


func objective_text(level: SideLevelData, index: int) -> String:
	var objective: SideObjectiveData = level.sections[index].objective
	var last: bool = index + 1 >= level.sections.size()
	if objective == null or objective.kind == SideObjectiveData.Kind.REACH:
		return tr("SIDE_OBJ_EXIT" if last else "SIDE_OBJ_REACH")
	if objective.kind == SideObjectiveData.Kind.BOSS:
		var boss: SideEnemyData = boss_of(level)
		return tr("SIDE_OBJ_BOSS").format({"name": tr(boss.character.name_key) if boss != null else ""})
	if not objective.title_key.is_empty():
		return tr(objective.title_key)
	return tr(KIND_KEYS[objective.kind])


func color_hint(level: SideLevelData) -> String:
	if progress.has_color(level.id):
		return tr("SIDE_COLOR").format({"name": tr(level.title_key)})
	return tr("SIDE_MENU_COLOR_LOCKED").format({"level": tr(level.title_key)})


func record_line(result: SideResult) -> String:
	if not result.won:
		return tr("SIDE_MENU_FAIL_ESCAPE" if result.objective_failed else "SIDE_MENU_FAIL_DOWN")
	if result.resumed:
		return tr("SIDE_MENU_RESUMED")
	if result.previous_best <= 0:
		return tr("SIDE_MENU_FIRST_TIME")
	if result.ticks < result.previous_best:
		return tr("SIDE_MENU_RECORD").format({"time": seconds(result.previous_best)})
	return tr("SIDE_BEST").format({"time": seconds(result.previous_best)})


func result_objectives(level: SideLevelData, result: SideResult) -> Array[Dictionary]:
	var lines: Array[Dictionary] = []
	for index in level.sections.size():
		var done: bool = index < result.sections_done.size() and result.sections_done[index] == 1
		lines.append({"text": objective_text(level, index), "done": done or result.won})
	return lines
