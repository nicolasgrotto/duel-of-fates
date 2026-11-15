class_name TwoBoneIk


static func solve(root: Vector2, target: Vector2, first: float, second: float, prefer: Vector2) -> Vector2:
	return solve_held(root, target, first, second, prefer, 0, 0.0, 0.0, 0.0)


static func solve_held(root: Vector2, target: Vector2, first: float, second: float, prefer: Vector2, held: int, margin: float, spread: float, strong: float) -> Vector2:
	var to_target: Vector2 = target - root
	var distance: float = clampf(to_target.length(), 0.001, first + second - 0.001)
	var base_angle: float = to_target.angle()
	var cosine: float = clampf((first * first + distance * distance - second * second) / (2.0 * first * distance), -1.0, 1.0)
	var offset: float = acos(cosine)
	var joint_a: Vector2 = root + Vector2.from_angle(base_angle + offset) * first
	var joint_b: Vector2 = root + Vector2.from_angle(base_angle - offset) * first
	var split: Vector2 = joint_a - joint_b
	var lean: float = 0.0 if split.is_zero_approx() or prefer.is_zero_approx() else split.normalized().dot(prefer.normalized())
	var wide: bool = split.length() > spread * first
	if held != 0 and (absf(lean) < margin or (wide and absf(lean) < strong)):
		return joint_a if branch(root, target, joint_a) == held else joint_b
	return joint_a if lean >= 0.0 else joint_b


static func branch(root: Vector2, target: Vector2, joint: Vector2) -> int:
	return signi(roundi((target - root).cross(joint - root) * 100.0))
