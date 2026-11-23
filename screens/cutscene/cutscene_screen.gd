extends Control

const PALETTE: UiPalette = preload("res://ui/palette.tres")
const THEME: Theme = preload("res://ui/theme/main_theme.tres")
const GRID_HEIGHT: float = 360.0
const BAR_HEIGHT: float = 150.0
const CAPTION_MARGIN: float = 40.0
const CHARACTER_PATH: String = "res://data/characters/%s/%s.tres"
const TITLE_FADE_IN: float = 3.0

var player: CutscenePlayer = CutscenePlayer.new()
var _flow: Variant
var _stage: PixelStage
var _rig: Camera2D
var _sprites: Array[Sprite2D] = []
var _shade: ColorRect
var _top: ColorRect
var _bottom: ColorRect
var _speaker: Label
var _caption: Label
var _title: Label
var _hint: Label
var _shown: int = -1


func _ready() -> void:
	_open_direct.call_deferred()


func _open_direct() -> void:
	if player.data == null:
		SceneRouter.change(&"menu")


func screen_music() -> MusicData:
	return player.data.music if player.data != null else null


func open(params: Dictionary) -> void:
	_flow = params.get("flow")
	var completed: Callable = params.get("completed", Callable())
	if not completed.is_valid():
		completed = SceneRouter.change.bind(&"menu")
	_build()
	var data: CutsceneData = params["data"]
	player.start(data, completed, Settings.reduced_effects)
	_show_panel()


func _build() -> void:
	theme = THEME
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var black: ColorRect = ColorRect.new()
	black.color = PALETTE.background
	black.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(black)
	_stage = PixelStage.new(1.0)
	add_child(_stage)
	_rig = Camera2D.new()
	_rig.zoom = Vector2.ONE * get_viewport_rect().size.y / GRID_HEIGHT
	add_child(_rig)
	_stage.rig = _rig
	var overlay: CanvasLayer = CanvasLayer.new()
	overlay.layer = 1
	add_child(overlay)
	_shade = _rect(PALETTE.background, overlay)
	_shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_top = _rect(PALETTE.letterbox, overlay)
	_top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_bottom = _rect(PALETTE.letterbox, overlay)
	_bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	var text: VBoxContainer = VBoxContainer.new()
	text.theme = THEME
	text.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	text.offset_top = -BAR_HEIGHT + CAPTION_MARGIN * 0.5
	text.offset_left = CAPTION_MARGIN * 3.0
	text.offset_right = -CAPTION_MARGIN * 3.0
	overlay.add_child(text)
	_speaker = _label(&"SubtitleLabel", text)
	_caption = _label(&"InfoLabel", text)
	_title = _label(&"ScreenTitleLabel", overlay)
	_title.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hint = _label(&"HintLabel", overlay)
	_hint.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_hint.offset_left = -900.0
	_hint.offset_right = -CAPTION_MARGIN
	_hint.offset_top = CAPTION_MARGIN * 0.5
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hint.text = ControlHints.line(PackedStringArray([ControlHints.hint(&"ui_accept", "CUTSCENE_NEXT"), ControlHints.hint(&"ui_cancel", "CUTSCENE_SKIP")]))


func _rect(color: Color, parent: Node) -> ColorRect:
	var rect: ColorRect = ColorRect.new()
	rect.color = color
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(rect)
	return rect


func _label(variation: StringName, parent: Node) -> Label:
	var label: Label = Label.new()
	label.theme_type_variation = variation
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label


func _show_panel() -> void:
	if player.finished or player.index == _shown:
		return
	_shown = player.index
	for sprite in _sprites:
		sprite.queue_free()
	_sprites.clear()
	var panel: CutscenePanel = player.panel()
	for texture in panel.layers:
		var sprite: Sprite2D = Sprite2D.new()
		sprite.texture = texture
		_stage.viewport.add_child(sprite)
		_sprites.append(sprite)
	_speaker.text = _speaker_name(panel.speaker)
	_caption.text = "" if panel.title else tr(panel.caption_key)
	_title.text = tr(panel.caption_key) if panel.title else ""
	if panel.sound != &"":
		AudioDirector.play_ui(panel.sound)


func _speaker_name(id: StringName) -> String:
	var path: String = CHARACTER_PATH % [id, id]
	if id == &"" or not ResourceLoader.exists(path):
		return ""
	return tr((load(path) as CharacterData).name_key)


func _process(delta: float) -> void:
	if player.data == null:
		return
	player.tick(delta, Input.is_action_pressed(&"ui_cancel"))
	if player.finished:
		return
	_show_panel()
	_rig.position = player.camera()
	for layer in _sprites.size():
		_sprites[layer].position = player.layer_offset(layer)
	_shade.modulate.a = 1.0 - player.opacity()
	_title.modulate.a = clampf(player.progress() * TITLE_FADE_IN, 0.0, 1.0) * player.opacity()
	var bar: float = BAR_HEIGHT * player.letterbox()
	_top.offset_bottom = bar
	_bottom.offset_top = -bar


func _unhandled_input(event: InputEvent) -> void:
	if player.data == null or player.finished:
		return
	var tapped: bool = event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed
	if event.is_action_pressed(&"ui_accept") or tapped:
		get_viewport().set_input_as_handled()
		player.advance()


func touch_back_visible() -> bool:
	return false
