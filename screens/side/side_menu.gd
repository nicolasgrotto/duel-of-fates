extends Control

const PALETTE: UiPalette = preload("res://ui/palette.tres")
const DEFAULT_TUTOR: CharacterData = preload("res://data/characters/heron/heron.tres")
const PLATES: Texture2D = preload("res://assets/side/enemy_plates.png")
const MODEL = preload("res://screens/side/side_menu_model.gd")
const ROOT_MARGIN: Vector2 = Vector2(56.0, 44.0)
const ROOT_GAP: int = 16
const COLUMN_GAP: int = 16
const LIST_WIDTH: float = 640.0
const DETAIL_GAP: int = 12
const ROW_GAP: int = 12
const ENEMY_COLUMN_RATIO: float = 1.8
const SWATCH_SIZE: Vector2 = Vector2(24.0, 24.0)
const THUMBNAIL_GRID: Vector2i = Vector2i(360, 96)
const THUMBNAIL_SCALE: float = 3.0
const PLATE_SIZE: Vector2 = Vector2(24.0, 20.0)
const ICON_SCALE: float = 2.0
const PORTRAIT_SIZE: Vector2 = Vector2(64.0, 64.0)
const CHARACTER_ROW: StringName = &"character"
const COLOR_ROW: StringName = &"color"
const BACK_ROW: StringName = &"back"


class LevelMap:
	extends Control

	const LINE: float = 3.0
	const MARK: float = 9.0
	var level: SideLevelData

	func show_level(data: SideLevelData) -> void:
		level = data
		queue_redraw()

	func _draw() -> void:
		if level == null or level.world_bounds.size.x <= 0.0:
			return
		var bounds: Rect2 = level.world_bounds
		var scale_x: float = size.x / bounds.size.x
		var floor_y: float = size.y - LINE * 4.0
		var lift: float = (size.y * 0.6) / 400.0
		for platform in level.platforms:
			var top: float = floor_y - (platform.end.y) * lift
			draw_rect(Rect2((platform.position.x - bounds.position.x) * scale_x, top, platform.size.x * scale_x, LINE), PALETTE.tactical_line_strong)
		for platform in level.one_way_platforms:
			var top: float = floor_y - (platform.end.y) * lift
			draw_rect(Rect2((platform.position.x - bounds.position.x) * scale_x, top, platform.size.x * scale_x, LINE * 0.67), PALETTE.tactical_muted)
		for section in level.sections:
			if section.start_x < bounds.position.x:
				continue
			var x: float = (section.start_x - bounds.position.x) * scale_x
			draw_rect(Rect2(x - MARK * 0.5, floor_y - MARK * 2.0, MARK, MARK), PALETTE.accent)


var _model: MODEL = MODEL.new()
var _header: TacticalHeader
var _list: TacticalList
var _thumbnail: ArenaThumbnail
var _map: LevelMap
var _name: Label
var _pill: PanelContainer
var _pill_glyph: StatusGlyph
var _pill_text: Label
var _best: Label
var _briefing: Label
var _objectives: VBoxContainer
var _enemies: HFlowContainer
var _enemy_box: VBoxContainer
var _boss_portrait: TextureRect
var _boss_name: Label
var _boss_row: HBoxContainer
var _fighter_portrait: TextureRect
var _fighter_name: Label
var _color_hint: Label
var _powers: HBoxContainer
var _footer: KeyFooter
var _cast: Array[CharacterData] = []
var _unlocked: Array[SideLevelData] = []
var _selected: int = 0
var _color: int = 0
var _opened: bool = false
var _last_level: SideLevelData
var _swatch: ColorRect


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var ground: ColorRect = ColorRect.new()
	ground.color = PALETTE.tactical_ground
	ground.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(ground)
	var root: VBoxContainer = VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.offset_left = ROOT_MARGIN.x
	root.offset_right = -ROOT_MARGIN.x
	root.offset_top = ROOT_MARGIN.y
	root.offset_bottom = -ROOT_MARGIN.y
	root.add_theme_constant_override(&"separation", ROOT_GAP)
	add_child(root)
	_header = TacticalHeader.new()
	root.add_child(_header)
	var columns: HBoxContainer = HBoxContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override(&"separation", COLUMN_GAP)
	root.add_child(columns)
	columns.add_child(_build_list_panel())
	columns.add_child(_build_detail_panel())
	_footer = KeyFooter.new()
	root.add_child(_footer)
	_footer.set_hints(_hints())
	_open_direct.call_deferred()


func _build_list_panel() -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.theme_type_variation = &"TacticalPanel"
	panel.custom_minimum_size.x = LIST_WIDTH
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	_list = TacticalList.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)
	_list.chosen.connect(_choose)
	_list.adjusted.connect(_adjust)
	_list.highlighted.connect(_show_detail)
	return panel


func _build_detail_panel() -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.theme_type_variation = &"TacticalDetailPanel"
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	var column: VBoxContainer = VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override(&"separation", DETAIL_GAP)
	scroll.add_child(column)
	column.add_child(_build_preview())
	column.add_child(_build_title_row())
	_briefing = _label(&"TacticalBodyLabel")
	_briefing.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_briefing)
	var facts: HBoxContainer = HBoxContainer.new()
	facts.add_theme_constant_override(&"separation", COLUMN_GAP * 2)
	column.add_child(facts)
	var objective_box: VBoxContainer = VBoxContainer.new()
	objective_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	objective_box.add_child(_label(&"TacticalGroupLabel", tr("SIDE_MENU_OBJECTIVES").to_upper()))
	_objectives = VBoxContainer.new()
	objective_box.add_child(_objectives)
	facts.add_child(objective_box)
	facts.add_child(_build_enemy_box())
	column.add_child(_build_fighter_row())
	return panel


func _build_preview() -> Control:
	var preview: Control = Control.new()
	preview.custom_minimum_size = Vector2(THUMBNAIL_GRID) * THUMBNAIL_SCALE
	preview.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	preview.clip_contents = true
	_thumbnail = ArenaThumbnail.new()
	_thumbnail.configure(THUMBNAIL_GRID, THUMBNAIL_SCALE)
	_thumbnail.position = Vector2(THUMBNAIL_GRID) * THUMBNAIL_SCALE * 0.5
	preview.add_child(_thumbnail)
	_map = LevelMap.new()
	_map.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_map.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview.add_child(_map)
	return preview


func _build_title_row() -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override(&"separation", ROW_GAP)
	_name = _label(&"TacticalNameLabel")
	_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(_name)
	_best = _label(&"TacticalNoteLabel")
	_best.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_best)
	_pill = PanelContainer.new()
	_pill.theme_type_variation = &"TacticalPill"
	_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var pill_row: HBoxContainer = HBoxContainer.new()
	pill_row.add_theme_constant_override(&"separation", ROW_GAP)
	_pill.add_child(pill_row)
	_pill_glyph = StatusGlyph.new()
	pill_row.add_child(_pill_glyph)
	_pill_text = _label(&"TacticalValueLabel")
	pill_row.add_child(_pill_text)
	row.add_child(_pill)
	return row


func _build_enemy_box() -> VBoxContainer:
	_enemy_box = VBoxContainer.new()
	_enemy_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_enemy_box.size_flags_stretch_ratio = ENEMY_COLUMN_RATIO
	_enemy_box.add_theme_constant_override(&"separation", ROW_GAP)
	_enemy_box.add_child(_label(&"TacticalGroupLabel", tr("SIDE_MENU_ENEMIES").to_upper()))
	_enemies = HFlowContainer.new()
	_enemies.add_theme_constant_override(&"h_separation", ROW_GAP)
	_enemies.add_theme_constant_override(&"v_separation", ROW_GAP)
	_enemy_box.add_child(_enemies)
	_boss_row = HBoxContainer.new()
	_boss_row.add_theme_constant_override(&"separation", ROW_GAP)
	_boss_portrait = _portrait()
	_boss_row.add_child(_boss_portrait.get_parent())
	_boss_name = _label(&"TacticalBodyLabel")
	_boss_name.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_boss_row.add_child(_boss_name)
	_enemy_box.add_child(_boss_row)
	return _enemy_box


func _build_fighter_row() -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override(&"separation", ROW_GAP * 2)
	_fighter_portrait = _portrait()
	row.add_child(_fighter_portrait.get_parent())
	var names: VBoxContainer = VBoxContainer.new()
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_fighter_name = _label(&"TacticalNameLabel")
	names.add_child(_fighter_name)
	_color_hint = _label(&"TacticalNoteLabel")
	_color_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	names.add_child(_color_hint)
	row.add_child(names)
	_powers = HBoxContainer.new()
	_powers.add_theme_constant_override(&"separation", ROW_GAP)
	_powers.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_powers)
	return row


func _portrait() -> TextureRect:
	var frame: PanelContainer = PanelContainer.new()
	frame.theme_type_variation = &"TacticalChip"
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var picture: TextureRect = TextureRect.new()
	picture.custom_minimum_size = PORTRAIT_SIZE
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	frame.add_child(picture)
	return picture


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
		if _model.progress.has_color(stage.id):
			_unlocked.append(stage)
			if stage.loot_color == params.get("color"):
				_color = _unlocked.size()
	_header.set_content(tr("SIDE_ACTION"), _model.header_line(SideMode.LEVELS))
	_add_level_row(SideMode.TUTORIAL)
	for level in SideMode.LEVELS:
		_add_level_row(level)
	_list.add_rule()
	_list.add_row(CHARACTER_ROW, "")
	_list.set_item_adjustable(CHARACTER_ROW)
	_swatch = ColorRect.new()
	_swatch.custom_minimum_size = SWATCH_SIZE
	_swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_list.add_row(COLOR_ROW, "", StatusGlyph.State.NONE, "", "", false, _swatch)
	_list.set_item_adjustable(COLOR_ROW)
	_list.add_row(BACK_ROW, tr("MENU_BACK"))
	_update_setup()
	_list.select_id(params.get("focus", SideMode.TUTORIAL.id))
	_show_detail(_list.current_id())


func _add_level_row(level: SideLevelData) -> void:
	var summary: Dictionary = _model.row(level)
	if level.tutorial:
		_list.add_row(level.id, tr(level.title_key), summary.state, " ", " ")
		return
	_list.add_row(level.id, tr(level.title_key), summary.state, summary.mark, summary.time)


func _label(variation: StringName, text: String = "") -> Label:
	var label: Label = Label.new()
	label.theme_type_variation = variation
	label.text = text
	return label


func _update_setup() -> void:
	_list.set_item_text(CHARACTER_ROW, tr("SIDE_CHARACTER").format({"name": tr(_cast[_selected].name_key)}))
	var tint: String = tr("SIDE_COLOR_DEFAULT") if _color == 0 else tr(_unlocked[_color - 1].title_key)
	_list.set_item_text(COLOR_ROW, tr("SIDE_COLOR").format({"name": tint}))
	_swatch.visible = _color > 0
	if _color > 0:
		_swatch.color = _unlocked[_color - 1].loot_color


func _show_detail(id: StringName) -> void:
	var stage: SideLevelData = _level(id)
	if stage != null:
		_last_level = stage
	var shown: SideLevelData = _last_level if _last_level != null else SideMode.TUTORIAL
	_show_level(shown, stage != null)
	var fighter: CharacterData = DEFAULT_TUTOR if stage != null and stage.tutorial else _cast[_selected]
	_fighter_portrait.texture = fighter.portrait
	_fighter_name.text = tr(fighter.name_key)
	_show_powers(fighter)
	if id == COLOR_ROW:
		_briefing.text = tr("SIDE_COLOR_HINT")
		_color_hint.text = tr("SIDE_COLOR").format({"name": tr("SIDE_COLOR_DEFAULT") if _color == 0 else tr(_unlocked[_color - 1].title_key)})
	elif id == CHARACTER_ROW or id == BACK_ROW:
		_briefing.text = ""
		_color_hint.text = ""
	else:
		_color_hint.text = "" if shown.tutorial else _model.color_hint(shown)


func _show_level(level: SideLevelData, focused: bool) -> void:
	_thumbnail.show_arena(level.arena)
	_map.show_level(level)
	_name.text = tr(level.title_key)
	_briefing.text = tr(level.briefing_key) if focused else ""
	var cleared: bool = _model.cleared(level)
	_pill_glyph.state = StatusGlyph.State.COMPLETED if cleared else StatusGlyph.State.AVAILABLE
	_pill_text.text = tr("SIDE_MENU_CLEARED" if cleared else "SIDE_MENU_NEW")
	var best: int = _model.progress.best_time(level.id)
	_best.text = tr("SIDE_BEST").format({"time": MODEL.seconds(best)}) if best > 0 and not level.tutorial else ""
	_best.visible = not _best.text.is_empty()
	for child in _objectives.get_children():
		_objectives.remove_child(child)
		child.queue_free()
	var lines: PackedStringArray = _model.objectives(level)
	for index in lines.size():
		_objectives.add_child(_label(&"TacticalNoteLabel", "%d  %s" % [index + 1, lines[index]]))
	_show_enemies(level)


func _show_enemies(level: SideLevelData) -> void:
	for child in _enemies.get_children():
		_enemies.remove_child(child)
		child.queue_free()
	var tactics: Array[int] = MODEL.enemy_tactics(level)
	for tactic in tactics:
		_enemies.add_child(_enemy_chip(tactic))
	_enemy_box.visible = not tactics.is_empty()
	var boss: SideEnemyData = MODEL.boss_of(level)
	_boss_row.visible = boss != null
	if boss != null:
		_boss_portrait.texture = boss.character.portrait
		_boss_name.text = tr("SIDE_BOSS").format({"name": tr(boss.character.name_key)})


func _enemy_chip(tactic: int) -> PanelContainer:
	var chip: PanelContainer = PanelContainer.new()
	chip.theme_type_variation = &"TacticalChip"
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override(&"separation", ROW_GAP)
	chip.add_child(row)
	var plate: AtlasTexture = AtlasTexture.new()
	plate.atlas = PLATES
	plate.region = Rect2(Vector2(MODEL.plate_index(tactic) * PLATE_SIZE.x, 0.0), PLATE_SIZE)
	row.add_child(TacticalList.icon_rect(plate))
	var name: Label = _label(&"TacticalValueLabel", tr(MODEL.ENEMY_KEYS[tactic]))
	name.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(name)
	return chip


func _show_powers(fighter: CharacterData) -> void:
	for child in _powers.get_children():
		_powers.remove_child(child)
		child.queue_free()
	for power in fighter.powers:
		if power == null or power.small_icon == null:
			continue
		var icon: TextureRect = TacticalList.icon_rect(power.small_icon)
		icon.custom_minimum_size = power.small_icon.get_size() * ICON_SCALE
		_powers.add_child(icon)


func _level(id: StringName) -> SideLevelData:
	if id == SideMode.TUTORIAL.id:
		return SideMode.TUTORIAL
	for level in SideMode.LEVELS:
		if level.id == id:
			return level
	return null


func _adjust(id: StringName, step: int) -> void:
	match id:
		CHARACTER_ROW:
			_selected = posmod(_selected + step, _cast.size())
		COLOR_ROW:
			_color = posmod(_color + step, _unlocked.size() + 1)
		_:
			return
	_update_setup()
	_show_detail(id)


func _choose(id: StringName) -> void:
	if id == BACK_ROW:
		SceneRouter.change(&"menu", {"group": &"special", "focus": &"side_action"})
		return
	if id == CHARACTER_ROW or id == COLOR_ROW:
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


func _hints() -> Array[Dictionary]:
	return [
		{"keys": PackedStringArray(["↑", "↓"]), "text": tr("HINT_CHANGE")},
		{"keys": PackedStringArray(["←", "→"]), "text": tr("HINT_ADJUST"), "touch": [
			TouchActionBar.entry(&"ui_left", "‹  " + tr("HINT_ADJUST")), TouchActionBar.entry(&"ui_right", tr("HINT_ADJUST") + "  ›")]},
		{"keys": PackedStringArray([ControlHints.key_label(&"ui_accept")]), "text": tr("SIDE_MENU_PLAY")},
		{"keys": PackedStringArray([ControlHints.key_label(&"ui_cancel")]), "text": tr("HINT_BACK"), "touch": [
			TouchActionBar.entry(&"ui_cancel", tr("HINT_BACK"))]},
	]


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_choose(BACK_ROW)
