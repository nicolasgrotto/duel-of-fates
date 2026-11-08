extends Node

signal popup_closed

const LAYER: int = 45
const HIT_SLOP: float = 1.15
const PERCENT: float = 100.0
const PALETTE: UiPalette = preload("res://ui/palette.tres")
const DEBUG_LINE_WIDTH: float = 2.0
const DEBUG_ARC_POINTS: int = 32
const BACK_MARGIN: Vector2 = Vector2(40.0, 32.0)
const BACK_QUERY: StringName = &"touch_back_visible"
const READABILITY: TouchReadabilityData = preload("res://data/touch/readability.tres")
const DEBUG_ACTION: StringName = &"debug_overlay"
const DEBUG_FINGERS: int = 4
const DEBUG_FINGER_RADIUS: float = 40.0

var debug_zones: bool = false:
	set(value):
		debug_zones = value
		if _debug != null:
			_debug.queue_redraw()

var _canvas: CanvasLayer
var _root: Control
var _debug: Control
var _back: TouchActionBar
var _rotate: RotateNotice
var _touch_hardware: bool = false
var _original_sizes: Dictionary = {}
var _back_locale: String = ""
var _sink: TouchActionSink = TouchActionSink.new()
var _layout: TouchLayoutData
var _conditions: Callable = Callable()
var _buttons: Array[TouchButtonView] = []
var _sticks: Array[TouchStickView] = []
var _popup: Array[TouchButtonView] = []
var _bound: Array[Dictionary] = []
var _fingers: Dictionary = {}
var _suppressed: bool = false


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_canvas = CanvasLayer.new()
	_canvas.layer = LAYER
	add_child(_canvas)
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.visible = false
	_canvas.add_child(_root)
	_debug = Control.new()
	_debug.set_anchors_preset(Control.PRESET_FULL_RECT)
	_debug.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_debug.draw.connect(_draw_debug)
	_canvas.add_child(_debug)


func _ready() -> void:
	get_viewport().size_changed.connect(_place_all)
	_back = TouchActionBar.new()
	_back.position = BACK_MARGIN
	_canvas.add_child(_back)
	_touch_hardware = InputDevice.has_touch_hardware()
	_rotate = RotateNotice.new()
	_canvas.add_child(_rotate)
	InputDevice.touch_active_changed.connect(_on_touch_active_changed)
	_on_touch_active_changed(InputDevice.is_touch_active())


func _on_touch_active_changed(active: bool) -> void:
	READABILITY.apply(ThemeDB.get_project_theme(), active, _original_sizes)


func show_layout(layout: TouchLayoutData, conditions: Callable = Callable()) -> void:
	clear()
	_layout = layout
	_conditions = conditions
	var scale: float = Settings.touch_scale / PERCENT
	_root.modulate.a = Settings.touch_opacity / PERCENT
	for stick_data in layout.sticks:
		var stick: TouchStickView = TouchStickView.new()
		stick.setup(stick_data, scale)
		_root.add_child(stick)
		_sticks.append(stick)
	for button_data in layout.buttons:
		_buttons.append(_add_button(button_data, scale))
	_place_all()
	_process(0.0)


func clear() -> void:
	_release_fingers()
	close_popup()
	for view in _buttons:
		view.queue_free()
	for view in _sticks:
		view.queue_free()
	_buttons.clear()
	_sticks.clear()
	_bound.clear()
	_layout = null
	_conditions = Callable()
	_suppressed = false
	_root.visible = false


func has_layout() -> bool:
	return _layout != null


func set_suppressed(value: bool) -> void:
	_suppressed = value


func bind_control(control: Control, actions: Array[StringName], hold_seconds: float = 0.0, on_hold: Callable = Callable()) -> void:
	_bound.append({"control": control, "actions": actions, "hold": hold_seconds, "on_hold": on_hold})


func show_popup(buttons: Array[TouchButtonData]) -> void:
	close_popup()
	var scale: float = Settings.touch_scale / PERCENT
	for button_data in buttons:
		_popup.append(_add_button(button_data, scale))
	_place_all()


func close_popup() -> void:
	if _popup.is_empty():
		return
	for view in _popup:
		view.queue_free()
	_popup.clear()
	popup_closed.emit()


func is_live() -> bool:
	return _layout != null and InputDevice.is_touch_active() and not (is_inside_tree() and get_tree().paused)


func controls_shown() -> bool:
	return is_live() and not _suppressed


func sink() -> TouchActionSink:
	return _sink


func find_button(id: StringName) -> TouchButtonView:
	for view in _buttons + _popup:
		if view.data.id == id:
			return view
	return null


func find_stick(id: StringName) -> TouchStickView:
	for stick in _sticks:
		if stick.data.id == id:
			return stick
	return null


func _add_button(button_data: TouchButtonData, scale: float) -> TouchButtonView:
	var view: TouchButtonView = TouchButtonView.new()
	view.setup(button_data, scale)
	_root.add_child(view)
	return view


func _place_all() -> void:
	var viewport_size: Vector2 = _viewport_size()
	for stick in _sticks:
		stick.place(viewport_size)
	for view in _buttons + _popup:
		view.place(viewport_size)
	_debug.queue_redraw()


func _viewport_size() -> Vector2:
	if is_inside_tree():
		return get_viewport().get_visible_rect().size
	return Vector2(ProjectSettings.get_setting("display/window/size/viewport_width"), ProjectSettings.get_setting("display/window/size/viewport_height"))


func _process(delta: float) -> void:
	_update_rotate()
	_update_back()
	var shown: bool = controls_shown()
	if _root.visible != shown:
		_root.visible = shown
		if not shown:
			_release_fingers()
			close_popup()
	if not shown:
		return
	for view in _buttons:
		view.visible = _condition(view.data.visible_when)
		view.lit = view.data.lit_when != &"" and _condition(view.data.lit_when)
	for finger in _fingers.values():
		if finger.has("hold") and not finger["held"]:
			finger["elapsed"] += delta
			if finger["elapsed"] >= finger["hold"]:
				finger["held"] = true
				finger["on_hold"].call()


func _update_rotate() -> void:
	if _rotate == null:
		return
	var was_shown: bool = _rotate.visible
	if _rotate.refresh(_viewport_size(), _touch_hardware) and not was_shown and controls_shown():
		_sink.tap(_pause_action())


func _pause_action() -> StringName:
	for view in _buttons:
		if view.data.glyph == TouchButtonData.Glyph.PAUSE and not view.data.actions.is_empty():
			return view.data.actions[0]
	return &""


func _update_back() -> void:
	if _back == null:
		return
	var wanted: bool = InputDevice.is_touch_active() and (_layout == null or get_tree().paused) and _screen_wants_back()
	var locale: String = TranslationServer.get_locale()
	if wanted and (_back.get_child_count() == 0 or locale != _back_locale):
		_back_locale = locale
		_back.set_actions([TouchActionBar.entry(&"ui_cancel", tr("MENU_BACK"))])
	elif not wanted and _back.get_child_count() > 0:
		_back.set_actions([])


func _screen_wants_back() -> bool:
	var screen: Node = SceneRouter.top_screen()
	if screen == null:
		return false
	return not screen.has_method(BACK_QUERY) or screen.call(BACK_QUERY)


func _condition(id: StringName) -> bool:
	if id == &"":
		return true
	return _conditions.is_valid() and _conditions.call(id)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed(DEBUG_ACTION):
		debug_zones = not debug_zones
	if not (event is InputEventScreenTouch or event is InputEventScreenDrag):
		return
	InputDevice.set_device(InputDevice.Device.TOUCH)
	if not is_live():
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			_begin(event.index, event.position)
		else:
			_finish(event.index)
	else:
		_move(event.index, event.position)
	if is_inside_tree():
		get_viewport().set_input_as_handled()


func _begin(index: int, point: Vector2) -> void:
	_finish(index)
	if _fingers.size() + 1 >= DEBUG_FINGERS:
		_sink.tap(DEBUG_ACTION)
		return
	if _suppressed:
		_sink.tap(_layout.tap_action)
		return
	if not _popup.is_empty():
		_tap_popup(point)
		return
	for view in _buttons:
		if view.contains(point, HIT_SLOP):
			_press_button(index, view, point)
			return
	for binding in _bound:
		var control: Control = binding["control"]
		if is_instance_valid(control) and control.is_visible_in_tree() and control.get_global_rect().has_point(point):
			_press_binding(index, binding)
			return
	for stick in _sticks:
		if not stick.active and stick.zone().has_point(point):
			stick.begin(point)
			_fingers[index] = {"stick": stick, "point": point}
			_apply_stick(stick)
			return
	if _layout.tap_action != &"":
		_sink.tap(_layout.tap_action)


func _press_button(index: int, view: TouchButtonView, point: Vector2) -> void:
	var source: StringName = _source(index)
	_fingers[index] = {"button": view, "point": point}
	view.pressed = true
	for action in view.data.actions:
		_sink.set_strength(source, action, 1.0)


func _press_binding(index: int, binding: Dictionary) -> void:
	if binding["hold"] <= 0.0:
		var source: StringName = _source(index)
		for action in binding["actions"]:
			_sink.set_strength(source, action, 1.0)
		_fingers[index] = {"binding": binding}
		return
	_fingers[index] = {"binding": binding, "hold": binding["hold"], "elapsed": 0.0, "held": false, "on_hold": binding["on_hold"]}


func _tap_popup(point: Vector2) -> void:
	for view in _popup:
		if view.contains(point, HIT_SLOP):
			for action in view.data.actions:
				_sink.tap(action)
			break
	close_popup()


func _move(index: int, point: Vector2) -> void:
	var finger: Dictionary = _fingers.get(index, {})
	if finger.has("point"):
		finger["point"] = point
		_debug.queue_redraw()
	if finger.has("stick"):
		var stick: TouchStickView = finger["stick"]
		stick.follow(point)
		_apply_stick(stick)


func _apply_stick(stick: TouchStickView) -> void:
	var source: StringName = StringName("stick:%s" % stick.data.id)
	var values: Dictionary = TouchStickMath.strengths(stick.data, stick.vector)
	for action in values:
		_sink.set_strength(source, action, values[action], stick.data.analog and action != stick.data.fire_action)


func _finish(index: int) -> void:
	var finger: Dictionary = _fingers.get(index, {})
	if finger.is_empty():
		return
	_fingers.erase(index)
	_debug.queue_redraw()
	if finger.has("stick"):
		var stick: TouchStickView = finger["stick"]
		stick.finish()
		_sink.release_source(StringName("stick:%s" % stick.data.id))
	elif finger.has("button"):
		_sink.release_source(_source(index))
		var view: TouchButtonView = finger["button"]
		if is_instance_valid(view):
			view.pressed = _is_held_by_other(view)
	elif finger.has("hold"):
		if not finger["held"]:
			for action in finger["binding"]["actions"]:
				_sink.tap(action)
	else:
		_sink.release_source(_source(index))


func _is_held_by_other(view: TouchButtonView) -> bool:
	for finger in _fingers.values():
		if finger.get("button") == view:
			return true
	return false


func _release_fingers() -> void:
	for index in _fingers.keys():
		_finish(index)
	_fingers.clear()
	_sink.release_all()


func _source(index: int) -> StringName:
	return StringName("finger:%d" % index)


func _draw_debug() -> void:
	if not debug_zones or _layout == null:
		return
	for stick in _sticks:
		_debug.draw_rect(stick.zone(), PALETTE.accent, false, DEBUG_LINE_WIDTH)
	for view in _buttons + _popup:
		if view.visible:
			_debug.draw_arc(view.center(), view.radius * HIT_SLOP, 0.0, TAU, DEBUG_ARC_POINTS, PALETTE.danger, DEBUG_LINE_WIDTH)
	for finger in _fingers.values():
		if finger.has("point"):
			_debug.draw_arc(finger["point"], DEBUG_FINGER_RADIUS, 0.0, TAU, DEBUG_ARC_POINTS, PALETTE.text, DEBUG_LINE_WIDTH)
