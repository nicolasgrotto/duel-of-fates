extends TestCase

const LAYOUTS: Array[TouchLayoutData] = [preload("res://data/touch/operations.tres"), preload("res://data/touch/blaster_ops.tres")]
const VIEWPORTS: Array[Vector2] = [Vector2(1920.0, 1080.0), Vector2(2400.0, 1080.0), Vector2(1440.0, 1080.0)]
const SCALES: Array[float] = [1.0, 1.4]
const EDGE_MARGIN: float = 40.0


func before_each() -> void:
	InputBindings.apply_defaults()


func _press(controller: BlasterOpsPlayerController, action: StringName) -> void:
	var event: InputEventAction = InputEventAction.new()
	event.action = action
	event.pressed = true
	controller.handle_input(event)


func test_order_actions_give_direct_ally_orders() -> void:
	InfiltrationBindings.install()
	var fixture: BlasterOpsFixture = BlasterOpsFixture.create()
	var controller: InfiltrationPlayerController = InfiltrationPlayerController.new()
	var intent: InfiltrationIntent = InfiltrationIntent.new()
	_press(controller, &"infiltration_order_guard")
	controller.produce(fixture.sim, intent)
	assert_eq(intent.ally_order, BlasterOpsMissionState.AllyOrder.GUARD)
	controller.produce(fixture.sim, intent)
	assert_eq(intent.ally_order, -1, "the order is given once")
	_press(controller, &"infiltration_order_hold")
	controller.produce(fixture.sim, intent)
	assert_eq(intent.ally_order, BlasterOpsMissionState.AllyOrder.HOLD)
	InfiltrationBindings.uninstall()
	assert_false(InputMap.has_action(&"infiltration_order_hold"))


func test_touch_removes_mouse_fire_and_guard_until_it_ends() -> void:
	InfiltrationBindings.install()
	BlasterOpsBindings.set_mouse_enabled(false)
	for action in [&"blaster_ops_fire", &"blaster_ops_guard", &"infiltration_attack", &"infiltration_guard"]:
		assert_false(_has_mouse(action), action)
	assert_false(InputMap.action_get_events(&"infiltration_attack").is_empty(), "keys and pad stay")
	BlasterOpsBindings.set_mouse_enabled(true)
	for action in [&"blaster_ops_fire", &"blaster_ops_guard", &"infiltration_attack", &"infiltration_guard"]:
		assert_true(_has_mouse(action), action)
	assert_eq(_mouse_count(&"blaster_ops_fire"), 1)
	InfiltrationBindings.uninstall()


func test_operation_layouts_use_installed_actions_and_fit_the_screen() -> void:
	InfiltrationBindings.install()
	for layout in LAYOUTS:
		for button in layout.buttons + layout.menu_buttons:
			for action in button.actions:
				assert_true(InputMap.has_action(action), "%s: %s" % [layout.id, action])
		for stick in layout.sticks:
			for action in [stick.left_action, stick.right_action, stick.up_action, stick.down_action, stick.fire_action]:
				assert_true(action == &"" or InputMap.has_action(action), "%s: %s" % [layout.id, action])
		for viewport in VIEWPORTS:
			for scale in SCALES:
				_assert_separate(layout.id, layout.buttons, viewport, scale)
				_assert_separate(layout.id, layout.menu_buttons, viewport, scale)
	InfiltrationBindings.uninstall()


func _assert_separate(id: StringName, buttons: Array[TouchButtonData], viewport: Vector2, scale: float) -> void:
	var placed: Array[Vector3] = []
	var inner: Rect2 = Rect2(Vector2.ONE * EDGE_MARGIN, viewport - Vector2.ONE * EDGE_MARGIN * 2.0)
	for button in buttons:
		var center: Vector2 = viewport * button.anchor + button.offset * scale
		var radius: float = button.diameter * scale * 0.5
		assert_true(inner.grow(-radius).has_point(center), "%s %s at %s x%s" % [id, button.id, viewport, scale])
		for other in placed:
			assert_gt(center.distance_to(Vector2(other.x, other.y)), radius + other.z, "%s %s overlaps at %s x%s" % [id, button.id, viewport, scale])
		placed.append(Vector3(center.x, center.y, radius))


func _has_mouse(action: StringName) -> bool:
	return _mouse_count(action) > 0


func _mouse_count(action: StringName) -> int:
	var count: int = 0
	for event in InputMap.action_get_events(action):
		if event is InputEventMouseButton:
			count += 1
	return count
