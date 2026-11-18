extends Control

const PALETTE: UiPalette = preload("res://ui/palette.tres")
const EDITORS: Dictionary[StringName, String] = {
	&"story_attributes": "STORY_ATTRIBUTES_TITLE",
	&"story_powers": "STORY_POWERS",
	&"story_arsenal": "ARSENAL_TITLE",
}
const PRACTICE_LABELS: PackedStringArray = ["SAGA_INSPECT", "ARSENAL_TITLE", "SAGA_RESUME_PRACTICE", "SAGA_RESUME_PRACTICE", "MENU_BACK"]
const PRACTICE_HINTS: PackedStringArray = ["SAGA_PRACTICE_INSPECT", "SAGA_PRACTICE_EQUIP", "SAGA_PRACTICE_RESUME", "SAGA_PRACTICE_RESUME", "SAGA_PRACTICE_DONE"]

var mode: SagaMode
var page: SagaMode.Page
var _heading: Label
var _list: MenuList
var _subtitle: Label
var _title: Label
var _detail: Label
var _status: Label
var _preview: TextureRect


func _ready() -> void:
	var backdrop: ColorRect = ColorRect.new()
	backdrop.color = PALETTE.background
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var root: VBoxContainer = VBoxContainer.new()
	root.add_theme_constant_override(&"separation", 28)
	center.add_child(root)
	_heading = _label(root, &"TitleLabel", HORIZONTAL_ALIGNMENT_CENTER)
	_subtitle = _label(root, &"SubtitleLabel", HORIZONTAL_ALIGNMENT_CENTER)
	var columns: HBoxContainer = HBoxContainer.new()
	columns.add_theme_constant_override(&"separation", 76)
	root.add_child(columns)
	_list = MenuList.new()
	_list.custom_minimum_size.x = 530.0
	_list.chosen.connect(_choose)
	_list.highlighted.connect(_highlight)
	columns.add_child(_list)
	var card: VBoxContainer = VBoxContainer.new()
	card.custom_minimum_size = Vector2(680.0, 300.0)
	card.add_theme_constant_override(&"separation", 16)
	columns.add_child(card)
	_preview = TextureRect.new()
	_preview.custom_minimum_size = Vector2(110.0, 110.0)
	_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_preview.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	card.add_child(_preview)
	_title = _label(card, &"HuntSubtitleLabel")
	_detail = _label(card, &"HuntBodyLabel")
	_status = _label(card, &"HuntHintLabel")
	var footer: Label = _label(root, &"HintLabel", HORIZONTAL_ALIGNMENT_CENTER)
	footer.text = ControlHints.line(PackedStringArray([ControlHints.hint(&"ui_accept", "HINT_CONFIRM"), ControlHints.hint(&"ui_cancel", "HINT_BACK")]))


func open(params: Dictionary) -> void:
	mode = params["mode"]
	page = params.get("page", SagaMode.Page.HUB)
	var progress: SagaProgress = mode.progress
	var chapter: SagaChapter = progress.chapter()
	var profile: StoryCampaign = progress.profile
	_heading.text = tr("SAGA_PRACTICE" if page == SagaMode.Page.PRACTICE else "SAGA_TITLE")
	if chapter != null and page != SagaMode.Page.PRACTICE:
		_subtitle.text = tr("STORY_BANNER").format({"chapter": chapter.number, "title": tr(chapter.title_key)})
	_subtitle.visible = not _subtitle.text.is_empty()
	var shown: StoryCampaign = mode.practice.profile if page == SagaMode.Page.PRACTICE else profile
	_preview.visible = shown != null
	if shown != null:
		_preview.texture = shown.style_character().portrait
	if progress.error != OK:
		_status.text = tr("SAGA_SAVE_ERROR")
	match page:
		SagaMode.Page.HUB:
			_show_hub()
		SagaMode.Page.BRIEFING:
			_show_briefing()
		SagaMode.Page.RESULT:
			_show_result()
		SagaMode.Page.PRACTICE:
			_show_practice()
	var focus: StringName = params.get("focus", &"")
	if focus != &"":
		_list.select_id(focus)
	_highlight(_list.current_id())


func _show_hub() -> void:
	var state: SagaProgress = mode.progress
	var beat: SagaBeat = state.beat()
	_item(&"practice", "SAGA_PRACTICE")
	if state.profile == null:
		_item(&"new", "SAGA_NEW")
		_title.text = tr("SAGA_WAY_OUT")
		_detail.text = tr("SAGA_OVERVIEW")
	else:
		_title.text = state.profile.name
		_detail.text = _equipment(state.profile)
		if beat != null:
			_item(&"brief", "SAGA_CONTINUE")
			_detail.text += "\n" + tr("SAGA_NEXT_BEAT").format({"beat": tr(beat.title_key)})
			_list.select_id(&"brief")
		else:
			_item(&"new", "SAGA_NEW")
			var ending: SagaOption = state.closing_option()
			_detail.text += "\n" + tr("SAGA_CHAPTER_CLEARED")
			if ending != null:
				_detail.text += "\n" + tr(ending.response_key)
		for screen in EDITORS:
			_item(screen, EDITORS[screen])
		_item(&"hangar", "SPACE_HANGAR_TITLE")
	_item(&"back", "MENU_BACK")


func _show_briefing() -> void:
	var beat: SagaBeat = mode.progress.beat()
	_title.text = tr(beat.title_key)
	_detail.text = tr(beat.brief_key)
	if beat.kind == SagaBeat.Kind.CHOICE:
		for option in (beat.payload as SagaChoice).options:
			_item(option.id, option.title_key)
	else:
		if mode.tutorial_available():
			_item(&"tutorial", "SAGA_MODE_TUTORIAL")
		_item(&"launch", "SAGA_ENTER")
		if _status.text.is_empty() and beat.has_ground_reward():
			_status.text = _equipment(mode.progress.profile)
	_item(&"hub", "SAGA_BACK_HUB")


func _show_result() -> void:
	_title.text = tr("SAGA_BEAT_CLEARED" if mode.won else "SAGA_BEAT_FAILED")
	if mode.last_beat != null:
		_detail.text = tr(mode.last_beat.title_key)
	if mode.progress.has_finished():
		_title.text = tr("SAGA_CHAPTER_CLEARED")
		var ending: SagaOption = mode.progress.closing_option()
		if ending != null:
			_detail.text = tr(ending.response_key)
	elif mode.won:
		_item(&"brief", "SAGA_CONTINUE")
	else:
		_item(&"retry", "RESULT_RETRY")
	_item(&"hub", "SAGA_BACK_HUB")


func _show_practice() -> void:
	var step: SagaPractice.Step = mode.practice.step
	_title.text = tr("SAGA_WAY_OUT" if step <= SagaPractice.Step.EQUIP else "SAGA_PRACTICE")
	_detail.text = tr(PRACTICE_HINTS[step])
	if step == SagaPractice.Step.EQUIP:
		_status.text = tr("SAGA_AURORA_BRIEF")
	_item(&"practice_action", PRACTICE_LABELS[step])
	if step != SagaPractice.Step.DONE:
		_item(&"hub", "SAGA_BACK_HUB")


func _equipment(profile: StoryCampaign) -> String:
	var weapon: String = tr(profile.blaster_data().name_key if profile.blaster_equipped() else "OPS_WEAPON_BLADE")
	var path: String = tr("PATH_AURORA" if profile.path == 0 else "PATH_ECLIPSE")
	return tr("SAGA_EQUIPMENT").format({"path": path, "weapon": weapon})


func _label(parent: Container, variation: StringName, alignment: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var label: Label = Label.new()
	label.horizontal_alignment = alignment
	label.theme_type_variation = variation
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(label)
	return label


func _item(id: StringName, key: String) -> void:
	_list.add_item(id, tr(key))


func _highlight(id: StringName) -> void:
	if mode == null or page != SagaMode.Page.BRIEFING:
		return
	var beat: SagaBeat = mode.progress.beat()
	if beat.kind == SagaBeat.Kind.CHOICE:
		var option: SagaOption = (beat.payload as SagaChoice).find(id)
		_status.text = tr(option.response_key) if option != null else ""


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
			mode.begin_profile()
		&"hangar":
			mode.hangar()
		&"practice":
			mode.start_practice()
		&"practice_action":
			mode.practice_action()
		&"brief":
			mode.briefing()
		&"launch", &"retry":
			mode.launch()
		&"tutorial":
			mode.launch(true)
		_:
			mode.choose(id)


func _leave() -> void:
	if page == SagaMode.Page.HUB:
		SceneRouter.change(&"menu", {"group": &"story", "focus": &"saga"})
	else:
		mode.show_hub()


func touch_back_visible() -> bool:
	return true


func _unhandled_input(event: InputEvent) -> void:
	if mode != null and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_leave()
