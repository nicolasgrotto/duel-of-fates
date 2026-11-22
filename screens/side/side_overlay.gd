extends Control

const PALETTE: UiPalette = preload("res://ui/palette.tres")
const MODEL = preload("res://screens/side/side_menu_model.gd")
const BACKDROP_ALPHA: float = 0.72
const COLUMN_GAP: int = 20
const ROW_GAP: int = 12
const LIST_WIDTH: float = 520.0
const OBJECTIVE_WIDTH: float = 760.0

var _mode: SideMode
var _result: SideResult
var _model: MODEL
var _title: Label
var _section: Label
var _stats: Label
var _capsules: HBoxContainer
var _objectives: VBoxContainer
var _record: Label
var _notice: Label
var _list: TacticalList
var _footer: KeyFooter


func _ready() -> void:
	var backdrop: ColorRect = ColorRect.new()
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(PALETTE.background, BACKDROP_ALPHA)
	add_child(backdrop)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override(&"separation", COLUMN_GAP)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(column)
	_title = _label(&"TitleLabel")
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_title)
	_section = _centered(column, &"TacticalGroupLabel")
	_stats = _centered(column, &"TacticalBodyLabel")
	_capsules = HBoxContainer.new()
	_capsules.alignment = BoxContainer.ALIGNMENT_CENTER
	_capsules.add_theme_constant_override(&"separation", ROW_GAP)
	column.add_child(_capsules)
	_objectives = VBoxContainer.new()
	_objectives.custom_minimum_size.x = OBJECTIVE_WIDTH
	_objectives.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(_objectives)
	_record = _centered(column, &"TacticalAmberLabel")
	_notice = _centered(column, &"TacticalNoteLabel")
	_list = TacticalList.new()
	_list.custom_minimum_size.x = LIST_WIDTH
	_list.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_list.chosen.connect(_choose)
	column.add_child(_list)
	_footer = KeyFooter.new()
	_footer.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(_footer)


func open(params: Dictionary) -> void:
	_mode = params["mode"]
	_result = params.get("result") as SideResult
	_model = MODEL.new(_mode.progress)
	if _result == null:
		_show_pause()
	else:
		_show_result()
	_add_buttons()
	_footer.set_hints([
		{"keys": PackedStringArray(["↑", "↓"]), "text": tr("HINT_CHANGE")},
		{"keys": PackedStringArray([ControlHints.key_label(&"ui_accept")]), "text": tr("HINT_CONFIRM")},
		{"keys": PackedStringArray([ControlHints.key_label(&"ui_cancel")]), "text": tr("HINT_BACK"), "touch": [TouchActionBar.entry(&"ui_cancel", tr("HINT_BACK"))]},
	])


func _show_pause() -> void:
	_title.text = tr("PAUSE_TITLE")
	var attempt: SideSimulation = _mode.simulation
	if attempt != null and attempt.sections.size() > 1:
		_section.text = tr("SIDE_OBJ_SECTION").format({"index": attempt.section + 1, "total": attempt.sections.size()}).to_upper()
		_stats.text = _model.objective_text(_mode.data, attempt.section)
	_hide_empty()


func _show_result() -> void:
	_title.text = tr("SIDE_CLEAR" if _result.won else "SIDE_FAILED")
	if not _mode.data.tutorial:
		_stats.text = tr("SIDE_MENU_STATS").format({"time": MODEL.seconds(_result.ticks), "damage": "%.0f" % _result.damage})
		_show_capsules()
		for line in _model.result_objectives(_mode.data, _result):
			_objectives.add_child(_objective_row(line))
		_record.text = _model.record_line(_result)
		if not _result.won:
			_record.theme_type_variation = &"TacticalDangerLabel"
		if _mode.save_error != OK:
			_notice.text = tr("SIDE_SAVE_FAILED")
	_hide_empty()


func _show_capsules() -> void:
	if _result.capsule_full == 0:
		_stats.text += "    " + tr("SIDE_COLLECTED" if _result.collected else "SIDE_NOT_COLLECTED")
		return
	_capsules.add_child(_label(&"TacticalNoteLabel", tr("SIDE_MENU_CAPSULES")))
	for index in _mode.data.sections.size():
		var bit: int = 1 << index
		if _result.capsule_full & bit == 0:
			continue
		_capsules.add_child(StatusGlyph.new(StatusGlyph.State.COMPLETED if _result.capsule_mask & bit != 0 else StatusGlyph.State.AVAILABLE))


func _objective_row(line: Dictionary) -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override(&"separation", ROW_GAP)
	row.add_child(StatusGlyph.new(StatusGlyph.State.COMPLETED if line.done else StatusGlyph.State.AVAILABLE))
	var mark: Label = _label(&"TacticalMutedLabel", tr("SIDE_MENU_DONE_MARK" if line.done else "SIDE_MENU_PENDING_MARK"))
	row.add_child(mark)
	row.add_child(_label(&"TacticalNoteLabel" if line.done else &"TacticalMutedLabel", line.text))
	return row


func _hide_empty() -> void:
	for label in [_section, _stats, _record, _notice]:
		label.visible = not label.text.is_empty()
	_capsules.visible = _capsules.get_child_count() > 0
	_objectives.visible = _objectives.get_child_count() > 0


func _add_buttons() -> void:
	if _result == null:
		_list.add_row(&"resume", tr("PAUSE_CONTINUE"))
	if not _mode.external:
		if _result != null and _result.won and not _mode.data.tutorial and _mode.next_level() != null:
			_list.add_row(&"next", tr("SIDE_NEXT"))
		_list.add_row(&"restart", tr("SIDE_RESTART"))
	_list.add_row(&"back", tr("MENU_BACK" if _mode.external else "SIDE_LEVELS"))
	_list.select_id(_list.current_id())


func _label(variation: StringName, text: String = "") -> Label:
	var label: Label = Label.new()
	label.theme_type_variation = variation
	label.text = text
	return label


func _centered(parent: Container, variation: StringName) -> Label:
	var label: Label = _label(variation)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(label)
	return label


func _choose(id: StringName) -> void:
	match id:
		&"resume":
			SceneRouter.pop()
		&"restart":
			SceneRouter.change(&"side_screen", {"mode": _mode})
		&"next":
			SceneRouter.change(&"side_screen", {"mode": SideMode.new(_mode.next_level(), _mode.character, _mode.loadout)})
		&"back":
			if _mode.external:
				_mode.request_exit()
			else:
				SceneRouter.change(&"side_menu", {"focus": _mode.data.id, "character": _mode.character.id, "color": _mode.loadout.blade_color})


func _unhandled_input(event: InputEvent) -> void:
	if _mode != null and (event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"p1_pause")):
		get_viewport().set_input_as_handled()
		_choose(&"resume" if _result == null else &"back")
