class_name ControlHints

const SEPARATOR: String = "  ·  "
const WEB_FEATURE: String = "web"
const KEYPAD_PREFIX: String = "Kp "
const KEYPAD_LABEL: String = "Num "
const KEYPAD_SYMBOLS: Dictionary = {"Subtract": "-", "Add": "+", "Multiply": "*", "Divide": "/", "Period": "."}
const DPAD_ARROWS: Dictionary = {"up": "↑", "down": "↓", "left": "←", "right": "→"}
const TOUCH_LAYOUTS: Array[TouchLayoutData] = [
	preload("res://data/touch/duel.tres"), preload("res://data/touch/blaster_ops.tres"),
	preload("res://data/touch/operations.tres"), preload("res://data/touch/space.tres"),
]
const TOUCH_HOLD_WEAPON: String = "TOUCH_HOLD_WEAPON"


static func touch_active() -> bool:
	return InputDevice.is_touch_active()


static func touch_label(action: StringName) -> String:
	for layout in TOUCH_LAYOUTS:
		for button in layout.buttons:
			if button.label_key != "" and button.actions.size() == 1 and button.actions[0] == action:
				return TranslationServer.translate(button.label_key)
		for stick in layout.sticks:
			var key: String = _stick_key(stick, action)
			if key != "":
				return TranslationServer.translate(key)
	return ""


static func _stick_key(stick: TouchStickData, action: StringName) -> String:
	if action == stick.fire_action:
		return "TOUCH_STICK_AIM"
	for direction in ["left", "right", "up", "down"]:
		if action == stick.get(direction + "_action"):
			return "TOUCH_STICK_" + direction.to_upper()
	return ""


static func key_label(action: StringName) -> String:
	if touch_active():
		return touch_label(action)
	var keys: PackedStringArray = key_names(action)
	return keys[0] if not keys.is_empty() else ""


static func key_names(action: StringName) -> PackedStringArray:
	var names: PackedStringArray = []
	if touch_active():
		var label: String = touch_label(action)
		if label != "":
			names.append(label)
		return names
	if not InputMap.has_action(action):
		return names
	for event in InputMap.action_get_events(action):
		var key: InputEventKey = event as InputEventKey
		if key == null:
			continue
		names.append(key_name(key.physical_keycode if key.physical_keycode != KEY_NONE else key.keycode))
	return names


static func button_names(action: StringName) -> PackedStringArray:
	var names: PackedStringArray = []
	if not InputMap.has_action(action):
		return names
	for event in InputMap.action_get_events(action):
		var button: InputEventJoypadButton = event as InputEventJoypadButton
		if button != null:
			names.append(button_name(button.button_index))
		var motion: InputEventJoypadMotion = event as InputEventJoypadMotion
		if motion != null:
			names.append(TranslationServer.translate("PAD_AXIS_%d" % motion.axis))
	return names


static func button_name(button: JoyButton) -> String:
	return TranslationServer.translate("PAD_%d" % button)


static func key_name(physical: Key) -> String:
	var keypad: String = OS.get_keycode_string(physical)
	if keypad.begins_with(KEYPAD_PREFIX):
		var rest: String = keypad.trim_prefix(KEYPAD_PREFIX)
		return KEYPAD_LABEL + KEYPAD_SYMBOLS.get(rest, rest)
	var code: Key = physical
	if not OS.has_feature(WEB_FEATURE):
		code = DisplayServer.keyboard_get_keycode_from_physical(code)
	return OS.get_keycode_string(code)


static func hint(action: StringName, text_key: String) -> String:
	var label: String = key_label(action)
	if label == "" and touch_active():
		return ""
	return "%s  %s" % [label, TranslationServer.translate(text_key)]


static func line(hints: PackedStringArray) -> String:
	var shown: PackedStringArray = []
	for entry in hints:
		if entry != "":
			shown.append(entry)
	return SEPARATOR.join(shown)


static func blaster_ops_hud_hint(suffix: String) -> String:
	if touch_active() and blaster_ops_hud_key(suffix) == "":
		return ""
	return "%s  %s" % [blaster_ops_hud_key(suffix), TranslationServer.translate("BOPS_ACTION_" + suffix.to_upper())]


static func hold_command_label() -> String:
	var buttons: PackedStringArray = button_names(StringName(BlasterOpsBindings.PREFIX + "switch_weapon"))
	return TranslationServer.translate("BOPS_HOLD_BUTTON").format({"button": buttons[0]}) if not buttons.is_empty() else ""


static func blaster_ops_hud_key(suffix: String) -> String:
	var action: StringName = StringName(BlasterOpsBindings.PREFIX + suffix)
	if touch_active():
		return TranslationServer.translate(TOUCH_HOLD_WEAPON) if suffix == "order_allies" else ""
	var label: String = ""
	if not Input.get_connected_joypads().is_empty():
		var buttons: PackedStringArray = button_names(action)
		label = buttons[0] if not buttons.is_empty() else ""
		if label.is_empty() and suffix == "order_allies":
			label = hold_command_label()
		if BlasterOpsBindings.DPAD.has(suffix):
			label = DPAD_ARROWS[suffix]
	if label.is_empty():
		for event in InputMap.action_get_events(action):
			if event is InputEventMouseButton:
				label = TranslationServer.translate("BOPS_MOUSE_LEFT" if event.button_index == MOUSE_BUTTON_LEFT else "BOPS_MOUSE_RIGHT")
				break
	return label if not label.is_empty() else key_label(action)


static func blaster_ops_hint(suffix: String) -> String:
	var action: StringName = StringName(BlasterOpsBindings.PREFIX + suffix)
	if touch_active():
		var label: String = TranslationServer.translate(TOUCH_HOLD_WEAPON) if suffix == "order_allies" else touch_label(action)
		return "%s  %s" % [label, TranslationServer.translate("BOPS_ACTION_" + suffix.to_upper())] if label != "" else ""
	var names: PackedStringArray = key_names(action)
	for event in InputMap.action_get_events(action):
		if event is InputEventMouseButton:
			names.append(TranslationServer.translate("BOPS_MOUSE_LEFT" if event.button_index == MOUSE_BUTTON_LEFT else "BOPS_MOUSE_RIGHT"))
	var buttons: PackedStringArray = button_names(action)
	if not buttons.is_empty():
		names.append(buttons[0])
	elif suffix == "order_allies" and not hold_command_label().is_empty():
		names.append(hold_command_label())
	return "%s  %s" % [" / ".join(names), TranslationServer.translate("BOPS_ACTION_" + suffix.to_upper())]
