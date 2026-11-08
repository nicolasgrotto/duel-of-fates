class_name TouchStickMath
extends RefCounted


static func stick_vector(origin: Vector2, point: Vector2, radius: float, deadzone: float) -> Vector2:
	var offset: Vector2 = (point - origin) / maxf(radius, 1.0)
	var length: float = minf(offset.length(), 1.0)
	if length <= deadzone:
		return Vector2.ZERO
	return offset.normalized() * (length - deadzone) / (1.0 - deadzone)


static func knob_position(origin: Vector2, point: Vector2, radius: float) -> Vector2:
	return origin + (point - origin).limit_length(radius)


static func strengths(stick: TouchStickData, vector: Vector2) -> Dictionary:
	var result: Dictionary = {}
	_assign(result, stick.left_action, _component(stick, -vector.x))
	_assign(result, stick.right_action, _component(stick, vector.x))
	_assign(result, stick.up_action, _component(stick, -vector.y))
	_assign(result, stick.down_action, _component(stick, vector.y))
	_assign(result, stick.fire_action, 1.0 if vector.length() >= stick.fire_threshold else 0.0)
	return result


static func _component(stick: TouchStickData, value: float) -> float:
	if value <= 0.0:
		return 0.0
	if stick.analog:
		return value
	return 1.0 if value >= stick.press_threshold else 0.0


static func _assign(result: Dictionary, action: StringName, value: float) -> void:
	if action == &"":
		return
	result[action] = maxf(result.get(action, 0.0), value)
