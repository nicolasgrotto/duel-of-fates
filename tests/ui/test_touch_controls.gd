extends TestCase

const DUEL_LAYOUT: TouchLayoutData = preload("res://data/touch/duel.tres")
const VIEWPORTS: Array[Vector2] = [Vector2(1920.0, 1080.0), Vector2(2400.0, 1080.0), Vector2(1440.0, 1080.0)]
const SCALES: Array[float] = [1.0, 1.2, 1.4]
const EDGE_MARGIN: float = 40.0
const TOUCH_ON: int = 1
const LAYER_SCRIPT: GDScript = preload("res://ui/touch/touch_layer.gd")

var _events: Array[InputEventAction] = []


func before_each() -> void:
	InputBindings.apply_defaults()


func _record(event: InputEvent) -> void:
	_events.append(event as InputEventAction)


func _recording_sink() -> TouchActionSink:
	_events.clear()
	var sink: TouchActionSink = TouchActionSink.new()
	sink.emitter = _record
	return sink


func _summary() -> PackedStringArray:
	var lines: PackedStringArray = []
	for event in _events:
		lines.append("%s:%s" % [event.action, "down" if event.pressed else "up"])
	return lines


func test_stick_vector_applies_deadzone_and_clamps_to_radius() -> void:
	assert_eq(TouchStickMath.stick_vector(Vector2.ZERO, Vector2(30.0, 0.0), 150.0, 0.25), Vector2.ZERO)
	var full: Vector2 = TouchStickMath.stick_vector(Vector2.ZERO, Vector2(600.0, 0.0), 150.0, 0.25)
	assert_almost(full.x, 1.0)
	var half: Vector2 = TouchStickMath.stick_vector(Vector2.ZERO, Vector2(0.0, -93.75), 150.0, 0.25)
	assert_almost(half.y, -0.5)
	assert_eq(TouchStickMath.knob_position(Vector2.ZERO, Vector2(300.0, 0.0), 150.0), Vector2(150.0, 0.0))


func test_digital_stick_presses_move_and_evade_like_the_pad_stick() -> void:
	var stick: TouchStickData = DUEL_LAYOUT.sticks[0]
	var left: Dictionary = TouchStickMath.strengths(stick, Vector2(-0.8, 0.1))
	assert_eq(left[&"p1_move_left"], 1.0)
	assert_eq(left[&"p1_move_right"], 0.0)
	assert_eq(left[&"p1_evade"], 0.0)
	var down: Dictionary = TouchStickMath.strengths(stick, Vector2(0.2, 0.7))
	assert_eq(down[&"p1_evade"], 1.0)
	assert_eq(down[&"p1_move_right"], 0.0)
	assert_false(down.has(&""))


func test_analog_stick_passes_strength_and_fires_past_threshold() -> void:
	var stick: TouchStickData = TouchStickData.new()
	stick.analog = true
	stick.right_action = &"aim_right"
	stick.fire_action = &"fire"
	var light: Dictionary = TouchStickMath.strengths(stick, Vector2(0.4, 0.0))
	assert_almost(light[&"aim_right"], 0.4)
	assert_eq(light[&"fire"], 0.0)
	assert_eq(TouchStickMath.strengths(stick, Vector2(0.7, 0.0))[&"fire"], 1.0)


func test_sink_presses_once_per_action_and_releases_after_every_source() -> void:
	var sink: TouchActionSink = _recording_sink()
	sink.set_strength(&"a", &"p1_power", 1.0)
	sink.set_strength(&"b", &"p1_power", 1.0)
	sink.set_strength(&"a", &"p1_power", 0.0)
	assert_true(sink.is_pressed(&"p1_power"))
	sink.release_source(&"b")
	assert_eq(_summary(), PackedStringArray(["p1_power:down", "p1_power:up"]))


func test_sink_resends_strength_only_for_analog_actions() -> void:
	var sink: TouchActionSink = _recording_sink()
	sink.set_strength(&"s", &"digital", 1.0)
	sink.set_strength(&"s", &"digital", 0.5)
	sink.set_strength(&"s", &"analog", 0.3, true)
	sink.set_strength(&"s", &"analog", 0.8, true)
	assert_eq(_events.size(), 3)
	assert_almost(_events[2].strength, 0.8)
	sink.tap(&"ui_accept")
	sink.release_all()
	assert_eq(_summary().slice(3), PackedStringArray(["ui_accept:down", "ui_accept:up", "digital:up", "analog:up"]))


func test_duel_layout_actions_exist_and_labels_are_translated() -> void:
	for button in DUEL_LAYOUT.buttons:
		for action in button.actions:
			assert_true(InputMap.has_action(action), "%s uses %s" % [button.id, action])
		if button.glyph == TouchButtonData.Glyph.LABEL:
			assert_ne(TranslationServer.translate(button.label_key), StringName(button.label_key), button.label_key)
	var stick: TouchStickData = DUEL_LAYOUT.sticks[0]
	for action in [stick.left_action, stick.right_action, stick.down_action]:
		assert_true(InputMap.has_action(action), action)


func test_duel_buttons_never_overlap_and_stay_inside_the_screen() -> void:
	for viewport in VIEWPORTS:
		for scale in SCALES:
			var circles: Array[Vector3] = []
			for button in DUEL_LAYOUT.buttons:
				var center: Vector2 = viewport * button.anchor + button.offset * scale
				var radius: float = button.diameter * scale * 0.5
				assert_true(Rect2(Vector2.ONE * EDGE_MARGIN, viewport - Vector2.ONE * EDGE_MARGIN * 2.0).grow(-radius).has_point(center), "%s at %s x%s" % [button.id, viewport, scale])
				for other in circles:
					assert_gt(center.distance_to(Vector2(other.x, other.y)), radius + other.z, "%s overlaps at %s x%s" % [button.id, viewport, scale])
				circles.append(Vector3(center.x, center.y, radius))
			var stick: TouchStickData = DUEL_LAYOUT.sticks[0]
			var rest: Vector2 = viewport * stick.rest_anchor + stick.rest_offset * scale
			assert_gt(rest.x - stick.radius * scale, EDGE_MARGIN)
			assert_lt(rest.y + stick.radius * scale, viewport.y - EDGE_MARGIN)


func test_layer_tracks_two_fingers_and_never_leaves_actions_stuck() -> void:
	var previous_mode: int = Settings.touch_mode
	Settings.touch_mode = TOUCH_ON
	InputDevice.refresh()
	var layer: Node = LAYER_SCRIPT.new()
	layer.show_layout(DUEL_LAYOUT)
	var sink: TouchActionSink = layer.sink()
	sink.emitter = _record
	_events.clear()
	var stick: TouchStickView = layer.find_stick(&"move")
	var start: Vector2 = stick.zone().get_center()
	_touch(layer, 0, start, true)
	_drag(layer, 0, start + Vector2(-140.0, 0.0))
	_touch(layer, 1, layer.find_button(&"light").center(), true)
	assert_true(sink.is_pressed(&"p1_move_left"))
	assert_true(sink.is_pressed(&"p1_light_attack"))
	assert_true(layer.find_button(&"light").pressed)
	_touch(layer, 0, start, false)
	assert_false(sink.is_pressed(&"p1_move_left"))
	assert_true(sink.is_pressed(&"p1_light_attack"))
	layer.set_suppressed(true)
	_touch(layer, 2, start, true)
	assert_true(_summary().has("ui_accept:down"))
	layer.clear()
	assert_true(sink.held_actions().is_empty(), str(sink.held_actions()))
	layer.free()
	Settings.touch_mode = previous_mode
	InputDevice.refresh()


func test_fourth_power_button_presses_the_chord_in_one_tick() -> void:
	var fourth: TouchButtonData
	for button in DUEL_LAYOUT.buttons:
		if button.id == &"fourth":
			fourth = button
	assert_eq(fourth.actions, [&"p1_power", &"p1_special"] as Array[StringName])
	assert_eq(fourth.visible_when, &"fourth_power")
	var sink: TouchActionSink = _recording_sink()
	for action in fourth.actions:
		sink.set_strength(&"finger:0", action, 1.0)
	var player: PlayerController = PlayerController.new(0)
	for event in _events:
		player.handle_input(event)
	var intent: Intent = Intent.new()
	player.produce(DuelFixture.create().sim, 0, intent)
	var chord: int = Intent.Command.POWER | Intent.Command.SPECIAL
	assert_eq(intent.pressed & chord, chord)


func _touch(layer: Node, index: int, point: Vector2, pressed: bool) -> void:
	var event: InputEventScreenTouch = InputEventScreenTouch.new()
	event.index = index
	event.position = point
	event.pressed = pressed
	layer._input(event)


func _drag(layer: Node, index: int, point: Vector2) -> void:
	var event: InputEventScreenDrag = InputEventScreenDrag.new()
	event.index = index
	event.position = point
	layer._input(event)


func test_hints_and_lessons_follow_the_touch_device() -> void:
	var previous_mode: int = Settings.touch_mode
	Settings.touch_mode = TOUCH_ON
	assert_eq(ControlHints.key_label(&"p1_light_attack"), String(TranslationServer.translate("TOUCH_LIGHT")))
	assert_eq(ControlHints.key_label(&"p1_evade"), String(TranslationServer.translate("TOUCH_STICK_DOWN")))
	assert_eq(ControlHints.hint(&"ui_accept", "HINT_CONFIRM"), "")
	assert_eq(ControlHints.line(PackedStringArray(["", "a", ""])), "a")
	assert_eq(DuelObjective.format_keys("{block} + {light_attack}"), "%s + %s" % [TranslationServer.translate("TOUCH_BLOCK"), TranslationServer.translate("TOUCH_LIGHT")])
	assert_eq(ControlHints.key_names(&"p1_pause"), PackedStringArray())
	Settings.touch_mode = previous_mode


func test_space_layout_uses_space_actions_and_fits() -> void:
	var layout: TouchLayoutData = load("res://data/touch/space.tres")
	SpaceBindings.install()
	for button in layout.buttons:
		for action in button.actions:
			assert_true(InputMap.has_action(action), action)
	var stick: TouchStickData = layout.sticks[0]
	assert_true(stick.analog)
	for action in [stick.left_action, stick.right_action, stick.up_action, stick.down_action]:
		assert_true(InputMap.has_action(action), action)
	var thrust: Dictionary = TouchStickMath.strengths(stick, Vector2(0.3, -0.8))
	assert_almost(thrust[stick.up_action], 0.8)
	assert_almost(thrust[stick.right_action], 0.3)
	SpaceBindings.uninstall()
	for viewport in VIEWPORTS:
		for scale in SCALES:
			var circles: Array[Vector3] = []
			for button in layout.buttons:
				var center: Vector2 = viewport * button.anchor + button.offset * scale
				var radius: float = button.diameter * scale * 0.5
				assert_true(Rect2(Vector2.ONE * EDGE_MARGIN, viewport - Vector2.ONE * EDGE_MARGIN * 2.0).grow(-radius).has_point(center), "%s at %s x%s" % [button.id, viewport, scale])
				for other in circles:
					assert_gt(center.distance_to(Vector2(other.x, other.y)), radius + other.z)
				circles.append(Vector3(center.x, center.y, radius))


func test_rotate_notice_shows_only_on_touch_hardware_in_portrait() -> void:
	var notice: RotateNotice = RotateNotice.new()
	assert_true(notice.refresh(Vector2(1920.0, 4266.0), true))
	assert_false(notice.refresh(Vector2(2400.0, 1080.0), true))
	assert_false(notice.refresh(Vector2(1080.0, 1920.0), false), "desktop windows never ask to rotate")
	notice.free()


func test_touch_readability_raises_reading_text_and_restores_it() -> void:
	var readability: TouchReadabilityData = load("res://data/touch/readability.tres")
	var theme: Theme = Theme.new()
	theme.set_font_size(&"font_size", &"HintLabel", 20)
	var originals: Dictionary = {}
	readability.apply(theme, true, originals)
	assert_eq(theme.get_font_size(&"font_size", &"HintLabel"), 27)
	readability.apply(theme, false, originals)
	assert_eq(theme.get_font_size(&"font_size", &"HintLabel"), 20)
	for type in readability.font_sizes:
		assert_true(readability.font_sizes[type] >= 24, type)
