extends Node

signal device_changed(device: int)
signal touch_active_changed(active: bool)

enum Device { KEYBOARD, PAD, TOUCH }
enum TouchMode { AUTO, ON, OFF }

const TOUCH_FEATURES: Array[String] = ["web_android", "web_ios"]
const PAD_MOTION_THRESHOLD: float = 0.5

var current: int = Device.KEYBOARD
var _touch_active: bool = false
var _fullscreen_requested: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	current = initial_device(has_touch_hardware())
	_touch_active = is_touch_active()


func _input(event: InputEvent) -> void:
	set_device(device_for(event, current))
	if event is InputEventScreenTouch and event.pressed and not _fullscreen_requested and is_mobile_browser():
		_fullscreen_requested = true
		Settings.fullscreen = true
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	elif activates_page(event):
		Settings.restore_fullscreen()


func set_device(device: int) -> void:
	if device == current:
		return
	current = device
	device_changed.emit(current)
	refresh()


func refresh() -> void:
	var active: bool = is_touch_active()
	if active == _touch_active:
		return
	_touch_active = active
	touch_active_changed.emit(active)


func is_touch_active() -> bool:
	return touch_active_for(Settings.touch_mode, current)


func is_touch_device() -> bool:
	return current == Device.TOUCH


static func touch_active_for(mode: int, device: int) -> bool:
	match mode:
		TouchMode.ON:
			return true
		TouchMode.OFF:
			return false
	return device == Device.TOUCH


static func initial_device(touch_hardware: bool) -> int:
	return Device.TOUCH if touch_hardware else Device.KEYBOARD


static func is_mobile_browser() -> bool:
	for feature in TOUCH_FEATURES:
		if OS.has_feature(feature):
			return true
	return false


static func has_touch_hardware() -> bool:
	return is_mobile_browser() or DisplayServer.is_touchscreen_available()


static func activates_page(event: InputEvent) -> bool:
	if event is InputEventKey:
		return event.pressed and not event.echo and event.keycode != KEY_ESCAPE
	if event is InputEventMouseButton or event is InputEventScreenTouch:
		return event.pressed
	return false


static func device_for(event: InputEvent, fallback: int) -> int:
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		return Device.TOUCH
	if event is InputEventKey:
		return Device.KEYBOARD if event.pressed else fallback
	if event is InputEventJoypadButton:
		return Device.PAD if event.pressed else fallback
	if event is InputEventJoypadMotion:
		return Device.PAD if absf(event.axis_value) >= PAD_MOTION_THRESHOLD else fallback
	if event is InputEventMouseButton:
		return Device.KEYBOARD if event.pressed and event.device != InputEvent.DEVICE_ID_EMULATION else fallback
	return fallback
