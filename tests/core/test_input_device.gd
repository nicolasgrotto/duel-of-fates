extends TestCase

const DEVICE: GDScript = preload("res://core/input_device.gd")
const SETTINGS: GDScript = preload("res://core/settings.gd")
const PATH: String = "user://test_touch_settings.cfg"
const KEYBOARD: int = 0
const PAD: int = 1
const TOUCH: int = 2


func test_touch_events_select_touch() -> void:
	var touch: InputEventScreenTouch = InputEventScreenTouch.new()
	touch.pressed = true
	assert_eq(DEVICE.device_for(touch, KEYBOARD), TOUCH)
	assert_eq(DEVICE.device_for(InputEventScreenDrag.new(), PAD), TOUCH)


func test_key_and_pad_presses_switch_away_from_touch() -> void:
	var key: InputEventKey = InputEventKey.new()
	key.pressed = true
	assert_eq(DEVICE.device_for(key, TOUCH), KEYBOARD)
	var button: InputEventJoypadButton = InputEventJoypadButton.new()
	button.pressed = true
	assert_eq(DEVICE.device_for(button, TOUCH), PAD)
	var released: InputEventKey = InputEventKey.new()
	assert_eq(DEVICE.device_for(released, TOUCH), TOUCH, "releases keep the device")


func test_small_stick_drift_does_not_leave_touch() -> void:
	var drift: InputEventJoypadMotion = InputEventJoypadMotion.new()
	drift.axis_value = 0.2
	assert_eq(DEVICE.device_for(drift, TOUCH), TOUCH)
	drift.axis_value = -0.9
	assert_eq(DEVICE.device_for(drift, TOUCH), PAD)


func test_only_presses_other_than_escape_can_bring_back_fullscreen() -> void:
	var key: InputEventKey = InputEventKey.new()
	key.pressed = true
	key.keycode = KEY_ENTER
	assert_true(DEVICE.activates_page(key))
	key.echo = true
	assert_false(DEVICE.activates_page(key), "a held key does not count twice")
	var escape: InputEventKey = InputEventKey.new()
	escape.pressed = true
	escape.keycode = KEY_ESCAPE
	assert_false(DEVICE.activates_page(escape), "the browser never lets Escape enter fullscreen")
	var click: InputEventMouseButton = InputEventMouseButton.new()
	click.pressed = true
	assert_true(DEVICE.activates_page(click))
	assert_false(DEVICE.activates_page(InputEventMouseButton.new()), "releases do not count")
	var pad: InputEventJoypadButton = InputEventJoypadButton.new()
	pad.pressed = true
	assert_false(DEVICE.activates_page(pad), "gamepad buttons are not page activations")


func test_emulated_mouse_from_touch_keeps_touch() -> void:
	var emulated: InputEventMouseButton = InputEventMouseButton.new()
	emulated.pressed = true
	emulated.device = InputEvent.DEVICE_ID_EMULATION
	assert_eq(DEVICE.device_for(emulated, TOUCH), TOUCH)
	var real: InputEventMouseButton = InputEventMouseButton.new()
	real.pressed = true
	assert_eq(DEVICE.device_for(real, TOUCH), KEYBOARD)


func test_mode_forces_touch_controls_on_or_off() -> void:
	assert_true(DEVICE.touch_active_for(0, TOUCH))
	assert_false(DEVICE.touch_active_for(0, KEYBOARD))
	assert_true(DEVICE.touch_active_for(1, PAD))
	assert_false(DEVICE.touch_active_for(2, TOUCH))
	assert_eq(DEVICE.initial_device(true), TOUCH)
	assert_eq(DEVICE.initial_device(false), KEYBOARD)


func test_touch_settings_round_trip_and_clamp() -> void:
	var settings: Node = SETTINGS.new()
	settings.touch_mode = 2
	settings.cycle_touch_scale(1)
	settings.cycle_touch_opacity(-1)
	settings.save_settings(PATH)
	var copy: Node = SETTINGS.new()
	copy.load_settings(PATH)
	assert_eq(copy.touch_mode, 2)
	assert_eq(copy.touch_scale, 120)
	assert_eq(copy.touch_opacity, 80)
	var broken: ConfigFile = ConfigFile.new()
	broken.set_value("touch", "scale", 77)
	broken.set_value("touch", "opacity", 5)
	broken.set_value("touch", "mode", 9)
	broken.save(PATH)
	copy.load_settings(PATH)
	assert_eq(copy.touch_scale, 100)
	assert_eq(copy.touch_opacity, 40)
	assert_eq(copy.touch_mode, 2)
	copy.cycle_touch_mode(1)
	assert_eq(copy.touch_mode, 0)
	DirAccess.remove_absolute(PATH)
	settings.free()
	copy.free()
