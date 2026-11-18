extends Control

const PALETTE: UiPalette = preload("res://ui/palette.tres")

var _mode: SideMode
var _result: SideResult
var _title: Label
var _details: Label
var _list: MenuList


func _ready() -> void:
	var backdrop: ColorRect = ColorRect.new()
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(PALETTE.background, 0.84)
	add_child(backdrop)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", 26)
	center.add_child(column)
	_title = Label.new()
	_title.theme_type_variation = &"TitleLabel"
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_title)
	_details = Label.new()
	_details.theme_type_variation = &"HuntBodyLabel"
	_details.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_details)
	_list = MenuList.new()
	_list.chosen.connect(_choose)
	column.add_child(_list)


func open(params: Dictionary) -> void:
	_mode = params["mode"]
	_result = params.get("result") as SideResult
	if _result == null:
		_title.text = tr("PAUSE_TITLE")
		_list.add_item(&"resume", tr("PAUSE_CONTINUE"))
	else:
		_title.text = tr("SIDE_CLEAR" if _result.won else "SIDE_FAILED")
		if not _mode.data.tutorial:
			var loot: String = tr("SIDE_COLLECTED" if _result.collected else "SIDE_NOT_COLLECTED")
			_details.text = tr("SIDE_RESULT").format({"time": "%.2f" % Ticks.to_seconds(_result.ticks), "damage": "%.0f" % _result.damage, "loot": loot})
			if _mode.save_error != OK:
				_details.text += "\n" + tr("SIDE_SAVE_FAILED")
	_details.visible = not _details.text.is_empty()
	if not _mode.external:
		_list.add_item(&"restart", tr("SIDE_RESTART"))
		if _result != null and _result.won and not _mode.data.tutorial and _mode.next_level() != null:
			_list.add_item(&"next", tr("SIDE_NEXT"))
	_list.add_item(&"back", tr("MENU_BACK" if _mode.external else "SIDE_LEVELS"))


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
