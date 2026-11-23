extends Control

const PALETTE: UiPalette = preload("res://ui/palette.tres")
const MODEL = preload("res://screens/saga/saga_hub_model.gd")
const ROOT_MARGIN: Vector2 = Vector2(56.0, 40.0)
const ROOT_GAP: int = 14
const COLUMN_GAP: int = 16
const SIDE_WIDTH: float = 640.0
const CARD_GAP: int = 10
const ROW_GAP: int = 8
const CHAPTER_ROW_HEIGHT: float = 70.0
const CHAPTER_NUMBER_WIDTH: float = 44.0
const CHAPTER_TITLE_WIDTH: float = 360.0
const BEAT_SIZE: Vector2 = Vector2(48.0, 44.0)
const PORTRAIT_PIXEL: float = 2.0
const EDITORS: Array[StringName] = [&"story_attributes", &"story_powers", &"story_arsenal"]

var mode: SagaMode
var page: SagaMode.Page
var _model: MODEL
var _header: TacticalHeader
var _map: VBoxContainer
var _name: Label
var _equipment: Label
var _portrait_frame: PortraitFrame
var _portrait: ProtagonistPortraitView
var _card_heading: Label
var _card_title: Label
var _card_kind: Label
var _card_brief: Label
var _card_facts: VBoxContainer
var _card_reward: Label
var _card_status: Label
var _list: TacticalList
var _footer: KeyFooter
var _inspect: int = 0
var _confirm_new: bool = false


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
	var map_panel: PanelContainer = PanelContainer.new()
	map_panel.theme_type_variation = &"TacticalPanel"
	map_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_map = VBoxContainer.new()
	_map.add_theme_constant_override(&"separation", ROW_GAP)
	map_panel.add_child(_map)
	columns.add_child(map_panel)
	columns.add_child(_build_side())
	_footer = KeyFooter.new()
	root.add_child(_footer)


func _build_side() -> VBoxContainer:
	var side: VBoxContainer = VBoxContainer.new()
	side.custom_minimum_size.x = SIDE_WIDTH
	side.add_theme_constant_override(&"separation", CARD_GAP)
	var identity: HBoxContainer = HBoxContainer.new()
	identity.add_theme_constant_override(&"separation", CARD_GAP)
	side.add_child(identity)
	var names: VBoxContainer = VBoxContainer.new()
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.size_flags_vertical = Control.SIZE_SHRINK_END
	_name = _label(&"TacticalNameLabel")
	names.add_child(_name)
	_equipment = _label(&"TacticalNoteLabel")
	_equipment.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	names.add_child(_equipment)
	identity.add_child(names)
	_portrait_frame = PortraitFrame.new(PORTRAIT_PIXEL)
	_portrait_frame.size_flags_vertical = Control.SIZE_SHRINK_END
	_portrait_frame.reduced = Settings.reduced_effects
	_portrait = ProtagonistPortraitView.new()
	identity.add_child(_portrait_frame)
	var card: PanelContainer = PanelContainer.new()
	card.theme_type_variation = &"TacticalDetailPanel"
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override(&"separation", CARD_GAP)
	card.add_child(column)
	_card_heading = _label(&"TacticalGroupLabel")
	column.add_child(_card_heading)
	var title_row: HBoxContainer = HBoxContainer.new()
	title_row.add_theme_constant_override(&"separation", CARD_GAP)
	_card_title = _label(&"TacticalNameLabel")
	_card_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_card_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_row.add_child(_card_title)
	var pill: PanelContainer = PanelContainer.new()
	pill.theme_type_variation = &"TacticalPill"
	pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_card_kind = _label(&"TacticalValueLabel")
	pill.add_child(_card_kind)
	title_row.add_child(pill)
	column.add_child(title_row)
	_card_brief = _label(&"TacticalBodyLabel")
	_card_brief.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_card_brief)
	_card_facts = VBoxContainer.new()
	column.add_child(_card_facts)
	_card_reward = _label(&"TacticalAmberLabel")
	_card_reward.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_card_reward)
	_card_status = _label(&"TacticalNoteLabel")
	_card_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_card_status)
	side.add_child(card)
	_list = TacticalList.new()
	_list.chosen.connect(_choose)
	_list.highlighted.connect(_highlight)
	_list.adjusted.connect(_adjust)
	side.add_child(_list)
	return side


func screen_music() -> MusicData:
	return mode.page_music(page) if mode != null else null


func screen_music_intensity() -> float:
	return mode.page_music_intensity() if mode != null else 0.0


func open(params: Dictionary) -> void:
	mode = params["mode"]
	page = params.get("page", SagaMode.Page.HUB)
	var progress: SagaProgress = mode.progress
	if page == SagaMode.Page.PRACTICE:
		progress = SagaProgress.new(progress.data, "")
		progress.profile = mode.practice.profile
	_model = MODEL.new(progress)
	_inspect = progress.beat_index
	_show_identity(progress.profile)
	_show_map()
	match page:
		SagaMode.Page.HUB:
			_show_hub()
		SagaMode.Page.BRIEFING:
			_show_briefing()
		SagaMode.Page.RESULT:
			_show_result()
		SagaMode.Page.PRACTICE:
			_show_practice()
		SagaMode.Page.EQUIPMENT:
			_show_equipment()
	if mode.progress.error != OK:
		_card_status.text = tr("SAGA_SAVE_ERROR")
	var focus: StringName = params.get("focus", &"")
	if focus != &"":
		_list.select_id(focus)
	_highlight(_list.current_id())
	_set_footer()
	_hide_empty()


func _show_identity(profile: StoryCampaign) -> void:
	var chapter: SagaChapter = mode.progress.chapter()
	var side: String = tr("SAGA_WAY_OUT")
	if page == SagaMode.Page.PRACTICE:
		side = tr("SAGA_PRACTICE")
	elif mode.progress.has_finished():
		side = tr("SAGA_UI_FINISHED")
	elif chapter != null and mode.progress.profile != null:
		side = tr("STORY_BANNER").format({"chapter": chapter.number, "title": tr(chapter.title_key)})
	_header.set_content(tr("SAGA_TITLE").to_upper(), side)
	_name.text = profile.name if profile != null else ""
	_equipment.text = ""
	if profile != null:
		var path: String = tr("PATH_AURORA" if profile.path == 0 else "PATH_ECLIPSE")
		_equipment.text = path + ControlHints.SEPARATOR + _model.equipment(profile)
		_portrait.show_campaign(profile)
		_portrait_frame.show_content(_portrait, _accent())
	else:
		_portrait_frame.visible = false


func _accent() -> Color:
	var profile: StoryCampaign = _model.progress.profile
	return PALETTE.eclipse if profile != null and profile.path == 1 else PALETTE.aurora


func _show_map() -> void:
	for row in _model.chapters():
		_map.add_child(_chapter_row(row))


func _chapter_row(row: Dictionary) -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.theme_type_variation = &"TacticalRowSelected" if row["state"] == &"current" else &"TacticalRow"
	panel.custom_minimum_size.y = CHAPTER_ROW_HEIGHT
	var cells: HBoxContainer = HBoxContainer.new()
	cells.add_theme_constant_override(&"separation", CARD_GAP)
	panel.add_child(cells)
	var locked: bool = row["state"] == &"locked"
	var number: Label = _label(&"TacticalRowDimLabel" if locked else &"TacticalNameLabel", str(row["number"]))
	number.custom_minimum_size.x = CHAPTER_NUMBER_WIDTH
	number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if not locked:
		number.add_theme_color_override(&"font_color", _accent())
	cells.add_child(number)
	var names: VBoxContainer = VBoxContainer.new()
	names.custom_minimum_size.x = CHAPTER_TITLE_WIDTH
	names.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	names.add_child(_label(&"TacticalRowDimLabel" if locked else &"TacticalRowLabel", row["title"]))
	names.add_child(_label(&"TacticalMutedLabel", row["note"]))
	cells.add_child(names)
	var beats: HBoxContainer = HBoxContainer.new()
	beats.add_theme_constant_override(&"separation", ROW_GAP)
	beats.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for beat in row["beats"]:
		beats.add_child(_beat_chip(beat))
	cells.add_child(beats)
	return panel


func _beat_chip(beat: Dictionary) -> PanelContainer:
	var chip: PanelContainer = PanelContainer.new()
	var state: StringName = beat["state"]
	chip.theme_type_variation = &"TacticalPill" if state == &"current" else (&"TacticalChip" if state == &"done" else &"TacticalRow")
	chip.custom_minimum_size = BEAT_SIZE
	var code: Label = _label(&"TacticalRowDimLabel" if state == &"locked" else &"TacticalValueLabel", _model.kind_code(beat["kind"]))
	code.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	code.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	chip.add_child(code)
	return chip


func _show_card(card: Dictionary) -> void:
	_card_heading.text = card.get("heading", "")
	_card_title.text = card.get("title", "")
	_card_kind.text = card.get("kind", "")
	_card_kind.get_parent().visible = not _card_kind.text.is_empty()
	_card_brief.text = card.get("brief", "")
	_card_reward.text = card.get("reward", "")
	for child in _card_facts.get_children():
		_card_facts.remove_child(child)
		child.queue_free()
	for line in card.get("facts", PackedStringArray()):
		var fact: Label = _label(&"TacticalNoteLabel", line)
		fact.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_card_facts.add_child(fact)


func _show_hub() -> void:
	var state: SagaProgress = mode.progress
	_add(&"practice", tr("SAGA_PRACTICE"))
	if state.profile == null:
		_show_card({"heading": tr("SAGA_TITLE").to_upper(), "title": tr("SAGA_WAY_OUT"), "brief": tr("SAGA_OVERVIEW")})
		_add(&"new", tr("SAGA_NEW"))
	elif state.beat() == null:
		_show_epilogue()
		_add(&"equipment", tr("SAGA_UI_EQUIPMENT"))
		_add(&"new", tr("SAGA_NEW"))
	else:
		_show_card(_model.beat_card(_inspect))
		_add(&"brief", tr("SAGA_CONTINUE"))
		_list.set_item_adjustable(&"brief")
		_add(&"equipment", tr("SAGA_UI_EQUIPMENT"))
		_add(&"new", tr("SAGA_NEW"))
		_list.select_id(&"brief")
	_add(&"back", tr("MENU_BACK"))


func _show_epilogue() -> void:
	var ending: SagaOption = mode.progress.closing_option()
	var lines: PackedStringArray = _model.epilogue()
	_show_card({
		"heading": tr("SAGA_UI_EPILOGUE"),
		"title": _model.ending_title(),
		"brief": tr(ending.response_key) if ending != null else "",
		"facts": PackedStringArray([tr("SAGA_UI_CHOICES")]) + lines,
	})


func _show_briefing() -> void:
	var beat: SagaBeat = mode.progress.beat()
	var card: Dictionary = _model.beat_card(mode.progress.beat_index)
	_show_card(card)
	if beat.kind == SagaBeat.Kind.CHOICE:
		_card_reward.text = ""
		for option in _model.options(beat):
			_add(option["id"], option["title"], not option["available"])
	else:
		if mode.tutorial_available():
			_add(&"tutorial", tr("SAGA_MODE_TUTORIAL"))
		_add(&"launch", tr("SAGA_ENTER"))
		_list.select_id(&"launch")
		_add(&"equipment", tr("SAGA_UI_EQUIPMENT"))
	_add(&"hub", tr("SAGA_BACK_HUB"))


func _show_result() -> void:
	var title: String = tr(mode.last_beat.title_key) if mode.last_beat != null else ""
	if mode.progress.has_finished():
		_show_epilogue()
	elif mode.won:
		_show_card({"heading": tr("SAGA_BEAT_CLEARED").to_upper(), "title": title, "brief": tr("SAGA_UI_RESULT_WON"), "reward": _model.reward(mode.last_beat) if mode.last_beat != null and not mode.training else ""})
		_add(&"brief", tr("SAGA_UI_NEXT_BEAT_ITEM"))
	else:
		_show_card({"heading": tr("SAGA_BEAT_FAILED").to_upper(), "title": title})
		_card_status.theme_type_variation = &"TacticalDangerLabel"
		_card_status.text = tr("SAGA_UI_FAIL_REASON")
		_add(&"retry", tr("RESULT_RETRY"))
		_add(&"equipment", tr("SAGA_UI_EQUIPMENT"))
	_add(&"hub", tr("SAGA_BACK_HUB"))


func _show_equipment() -> void:
	_show_card({"heading": tr("SAGA_UI_EQUIPMENT").to_upper()})
	for row in _model.equipment_rows(mode.progress.profile):
		_add(row["id"], row["title"])
	_add(&"hub", tr("SAGA_BACK_HUB"))


func _show_practice() -> void:
	var step: SagaPractice.Step = mode.practice.step
	var card: Dictionary = {"heading": tr("SAGA_PRACTICE").to_upper(), "title": tr("SAGA_UI_PRACTICE_BEAT"), "kind": _model.kind_name(SagaBeat.Kind.DUEL)}
	match step:
		SagaPractice.Step.HUB:
			card["brief"] = tr("SAGA_UI_PRACTICE_HUB")
			_add(&"practice_see", tr("SAGA_UI_PRACTICE_SEE"))
		SagaPractice.Step.BRIEFING, SagaPractice.Step.FIGHT:
			card["brief"] = tr("SAGA_UI_PRACTICE_BRIEF")
			card["facts"] = PackedStringArray([tr("SAGA_UI_WIN").format({"text": tr("SAGA_UI_PRACTICE_WIN")}), _model.equipment(mode.practice.profile)])
			card["reward"] = tr("SAGA_UI_PRACTICE_REWARD")
			_add(&"practice_start", tr("SAGA_ENTER"))
			_add(&"practice_equip", tr("SAGA_UI_PRACTICE_EQUIP"))
		SagaPractice.Step.RESULT:
			card["heading"] = tr("SAGA_BEAT_CLEARED" if mode.practice.won else "SAGA_BEAT_FAILED").to_upper()
			card["brief"] = tr("SAGA_UI_PRACTICE_WON" if mode.practice.won else "SAGA_UI_PRACTICE_LOST")
			_add(&"practice_next" if mode.practice.won else &"practice_start", tr("SAGA_UI_NEXT_BEAT_ITEM" if mode.practice.won else "RESULT_RETRY"))
		SagaPractice.Step.DONE:
			card["brief"] = tr("SAGA_UI_PRACTICE_DONE")
			_add(&"practice_done", tr("SAGA_BACK_HUB"))
	_show_card(card)
	if step != SagaPractice.Step.DONE:
		_add(&"hub", tr("SAGA_UI_PRACTICE_EXIT"))


func _hide_empty() -> void:
	for label in [_card_heading, _card_brief, _card_reward, _card_status, _name, _equipment]:
		label.visible = not label.text.is_empty()
	_card_facts.visible = _card_facts.get_child_count() > 0


func _label(variation: StringName, text: String = "") -> Label:
	var label: Label = Label.new()
	label.theme_type_variation = variation
	label.text = text
	return label


func _add(id: StringName, text: String, dimmed: bool = false) -> void:
	_list.add_row(id, text, StatusGlyph.State.NONE, "", "", dimmed)


func _highlight(id: StringName) -> void:
	if mode == null:
		return
	match page:
		SagaMode.Page.BRIEFING:
			var beat: SagaBeat = mode.progress.beat()
			if beat != null and beat.kind == SagaBeat.Kind.CHOICE:
				_card_status.text = ""
				for option in _model.options(beat):
					if option["id"] == id:
						_card_status.text = option["detail"]
		SagaMode.Page.EQUIPMENT:
			_card_status.text = ""
			for row in _model.equipment_rows(mode.progress.profile):
				if row["id"] == id:
					_card_title.text = row["title"]
					_card_brief.text = row["detail"]
			_card_brief.visible = not _card_brief.text.is_empty()
		SagaMode.Page.HUB:
			if id == &"new" and _confirm_new:
				_card_status.text = tr("SAGA_UI_REPLACE")
	_card_status.visible = not _card_status.text.is_empty()


func _adjust(id: StringName, step: int) -> void:
	if id != &"brief" or page != SagaMode.Page.HUB:
		return
	var beats: Array[SagaBeat] = _model.current_beats()
	if beats.is_empty():
		return
	_inspect = clampi(_inspect + step, 0, beats.size() - 1)
	_show_card(_model.beat_card(_inspect))
	_hide_empty()


func _set_footer() -> void:
	var hints: Array[Dictionary] = [{"keys": PackedStringArray(["↑", "↓"]), "text": tr("HINT_CHANGE")}]
	if page == SagaMode.Page.HUB and mode.progress.beat() != null and mode.progress.profile != null:
		hints.append({"keys": PackedStringArray(["←", "→"]), "text": tr("SAGA_UI_INSPECT_HINT"), "touch": [
			TouchActionBar.entry(&"ui_left", "‹  " + tr("SAGA_UI_INSPECT_HINT")), TouchActionBar.entry(&"ui_right", tr("SAGA_UI_INSPECT_HINT") + "  ›")]})
	hints.append({"keys": PackedStringArray([ControlHints.key_label(&"ui_accept")]), "text": tr("HINT_CONFIRM")})
	hints.append({"keys": PackedStringArray([ControlHints.key_label(&"ui_cancel")]), "text": tr("HINT_BACK"), "touch": [TouchActionBar.entry(&"ui_cancel", tr("HINT_BACK"))]})
	_footer.set_hints(hints)


func _choose(id: StringName) -> void:
	if EDITORS.has(id):
		mode.edit(id)
		return
	match id:
		&"back":
			_leave()
		&"hub":
			mode.show_hub()
		&"new":
			_new_saga()
		&"hangar":
			mode.hangar()
		&"equipment":
			mode.equipment()
		&"practice":
			mode.start_practice()
		&"practice_see", &"practice_start", &"practice_equip", &"practice_next", &"practice_done":
			mode.practice_action(id)
		&"brief":
			mode.briefing()
		&"launch", &"retry":
			mode.launch()
		&"tutorial":
			mode.launch(true)
		_:
			mode.choose(id)


func _new_saga() -> void:
	if mode.begin_profile(_confirm_new):
		return
	_confirm_new = true
	_list.set_item_text(&"new", tr("SAGA_UI_CONFIRM_NEW"))
	_highlight(&"new")


func _leave() -> void:
	if page == SagaMode.Page.HUB:
		mode.exit()
	else:
		mode.show_hub()


func touch_back_visible() -> bool:
	return true


func _unhandled_input(event: InputEvent) -> void:
	if mode != null and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_leave()
