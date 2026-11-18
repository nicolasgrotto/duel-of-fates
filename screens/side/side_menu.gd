extends Control

const PALETTE: UiPalette = preload("res://ui/palette.tres")
const DEFAULT_TUTOR: CharacterData = preload("res://data/characters/heron/heron.tres")

var _list: MenuList
var _briefing: Label
var _detail: Label
var _title: Label
var _portrait: TextureRect
var _cast: Array[CharacterData] = []
var _unlocked: Array[SideLevelData] = []
var _progress: SideProgress = SideProgress.new()
var _selected: int = 0
var _color: int = 0
var _opened: bool = false


func _ready() -> void:
	var background: ColorRect = ColorRect.new()
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.color = PALETTE.background
	add_child(background)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var root: VBoxContainer = VBoxContainer.new()
	root.add_theme_constant_override("separation", 46)
	center.add_child(root)
	var header: Label = _label(&"TitleLabel")
	header.text = tr("SIDE_ACTION")
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(header)
	var columns: HBoxContainer = HBoxContainer.new()
	columns.add_theme_constant_override("separation", 94)
	root.add_child(columns)
	_list = MenuList.new()
	_list.custom_minimum_size.x = 560.0
	_list.chosen.connect(_choose)
	_list.adjusted.connect(_adjust)
	_list.highlighted.connect(_show_detail)
	columns.add_child(_list)
	var card: VBoxContainer = VBoxContainer.new()
	card.custom_minimum_size.x = 620.0
	card.add_theme_constant_override("separation", 20)
	columns.add_child(card)
	_portrait = TextureRect.new()
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_portrait.custom_minimum_size = Vector2(112.0, 112.0)
	card.add_child(_portrait)
	_title = _label(&"HuntSubtitleLabel")
	_briefing = _label(&"HuntBodyLabel")
	_detail = _label(&"HuntHintLabel")
	card.add_child(_title)
	card.add_child(_briefing)
	card.add_child(_detail)
	_open_direct.call_deferred()


func _open_direct() -> void:
	if not _opened:
		open({})


func open(params: Dictionary) -> void:
	_opened = true
	for id in CharacterRoster.IDS:
		var data: CharacterData = CharacterRoster.character(id)
		if data != null and data.selectable:
			_cast.append(data)
			if data.id == params.get("character"):
				_selected = _cast.size() - 1
	for stage in SideMode.LEVELS:
		if _progress.has_color(stage.id):
			_unlocked.append(stage)
			if stage.loot_color == params.get("color"):
				_color = _unlocked.size()
	_list.add_item(SideMode.TUTORIAL.id, tr(SideMode.TUTORIAL.title_key))
	for level in SideMode.LEVELS:
		_list.add_item(level.id, tr(level.title_key))
	_list.add_item(&"character", "")
	_list.set_item_adjustable(&"character")
	_list.add_item(&"color", "")
	_list.set_item_adjustable(&"color")
	_list.add_item(&"back", tr("MENU_BACK"))
	_update_setup()
	_list.select_id(params.get("focus", SideMode.TUTORIAL.id))
	_show_detail(_list.current_id())


func _label(variation: StringName) -> Label:
	var label: Label = Label.new()
	label.theme_type_variation = variation
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label


func _update_setup() -> void:
	_list.set_item_text(&"character", tr("SIDE_CHARACTER").format({"name": tr(_cast[_selected].name_key)}))
	var tint: String = tr("SIDE_COLOR_DEFAULT") if _color == 0 else tr(_unlocked[_color - 1].title_key)
	_list.set_item_text(&"color", tr("SIDE_COLOR").format({"name": tint}))


func _show_detail(id: StringName) -> void:
	var stage: SideLevelData = _level(id)
	var character: CharacterData = DEFAULT_TUTOR if id == SideMode.TUTORIAL.id else _cast[_selected]
	_portrait.texture = character.portrait
	_title.text = tr(character.name_key) if stage == null else tr(stage.title_key)
	_briefing.text = "" if stage == null else tr(stage.briefing_key)
	_detail.text = ""
	if id == &"color":
		_briefing.text = tr("SIDE_COLOR_HINT")
		if _color > 0:
			_detail.text = tr(_unlocked[_color - 1].title_key)
	elif stage != null and not stage.tutorial:
		var best: int = _progress.best_time(stage.id)
		if best > 0:
			_detail.text = tr("SIDE_BEST").format({"time": "%.2f" % Ticks.to_seconds(best)})
		if stage.boss_section.has_area():
			var boss: String = tr(stage.enemies[0].character.name_key)
			_detail.text += ("\n" if not _detail.text.is_empty() else "") + tr("SIDE_BOSS").format({"name": boss})


func _level(id: StringName) -> SideLevelData:
	if id == SideMode.TUTORIAL.id:
		return SideMode.TUTORIAL
	for level in SideMode.LEVELS:
		if level.id == id:
			return level
	return null


func _adjust(id: StringName, step: int) -> void:
	match id:
		&"character":
			_selected = posmod(_selected + step, _cast.size())
		&"color":
			_color = posmod(_color + step, _unlocked.size() + 1)
	_update_setup()
	_show_detail(id)


func _choose(id: StringName) -> void:
	if id == &"back":
		SceneRouter.change(&"menu", {"group": &"special", "focus": &"side_action"})
		return
	if id == &"character" or id == &"color":
		_adjust(id, 1)
		return
	var stage: SideLevelData = _level(id)
	if stage == null:
		return
	var fighter: CharacterData = DEFAULT_TUTOR if stage.tutorial else _cast[_selected]
	var loadout: SideLoadout = SideLoadout.new()
	if _color > 0 and not stage.tutorial:
		loadout.blade_color = _unlocked[_color - 1].loot_color
	SceneRouter.change(&"side_screen", {"mode": SideMode.new(stage, fighter, loadout)})


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_choose(&"back")
