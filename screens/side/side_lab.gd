extends Control

const PALETTE: UiPalette = preload("res://ui/palette.tres")
const PRACTICE: SideLevelData = preload("res://data/side/levels/proving_ground.tres")
const TUTORIAL: SideLevelData = preload("res://data/side/levels/tutorial.tres")

var _list: MenuList
var _title: Label
var _params: Dictionary
var _opened: bool = false


func _ready() -> void:
	var backdrop: ColorRect = ColorRect.new()
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(PALETTE.background, 0.84)
	add_child(backdrop)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", 36)
	center.add_child(column)
	_title = Label.new()
	_title.theme_type_variation = &"TitleLabel"
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_title)
	_list = MenuList.new()
	_list.chosen.connect(_choose)
	column.add_child(_list)
	_open_direct.call_deferred()


func _open_direct() -> void:
	if not _opened:
		open({})


func open(params: Dictionary) -> void:
	_params = params
	_opened = true
	_list.clear_items()
	if params.has("result"):
		_title.text = tr("SIDE_CLEAR" if params["result"] else "SIDE_FAILED")
		_list.add_item(&"restart", tr("PAUSE_RESTART"))
	elif params.has("attempt"):
		_title.text = tr("PAUSE_TITLE")
		_list.add_item(&"resume", tr("PAUSE_CONTINUE"))
		_list.add_item(&"restart", tr("PAUSE_RESTART"))
	else:
		_title.text = tr("SIDE_ACTION")
		_list.add_item(&"tutorial", tr(TUTORIAL.title_key))
		_list.add_item(&"practice", tr(PRACTICE.title_key))
	_list.add_item(&"back", tr("MENU_BACK"))


func _choose(id: StringName) -> void:
	match id:
		&"tutorial":
			SceneRouter.change(&"side_screen", {"level": TUTORIAL})
		&"practice":
			SceneRouter.change(&"side_screen", {"level": PRACTICE})
		&"restart":
			SceneRouter.change(&"side_screen", _params["attempt"])
		&"resume":
			SceneRouter.pop()
		&"back":
			if _params.has("attempt"):
				SceneRouter.change(&"side_lab")
			else:
				SceneRouter.change(&"menu", {"group": &"special"})


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"p1_pause"):
		get_viewport().set_input_as_handled()
		_choose(&"resume" if _params.has("attempt") and not _params.has("result") else &"back")
