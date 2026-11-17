class_name SideFighterView
extends FighterView

var reflect_seconds: float
var _return_left: float = 0.0
var _was_dead: bool = false
var _rear_pose: RigPose = RigPose.new()


func on_event(event: CombatEvent) -> void:
	if event.type == CombatEvent.Type.BOLT_REFLECTED and event.source == fighter.index and not event.from_front:
		_return_left = reflect_seconds
	if event.type == CombatEvent.Type.DEATH and event.target == fighter.index:
		_was_dead = true
	super.on_event(event)


func on_ticked() -> void:
	if _was_dead and fighter.is_alive():
		reset_round(false)
	_was_dead = not fighter.is_alive()
	super.on_ticked()


func _process(delta: float) -> void:
	_return_left = maxf(0.0, _return_left - delta)
	super._process(delta)


func _update_blade() -> void:
	if _return_left <= 0.0:
		super._update_blade()
		return
	var amount: float = smoothstep(0.0, reflect_seconds * 0.55, _return_left)
	var base: RigPose = _pose
	_rear_pose.copy_from(base)
	_rear_pose.grip = base.grip.lerp(Vector2(-18.0, -112.0), amount)
	_rear_pose.off_hand = base.off_hand.lerp(Vector2(1.0, -104.0), amount)
	_rear_pose.blade_angle = lerpf(base.blade_angle, -150.0, amount)
	_rear_pose.torso_angle -= 0.32 * amount
	_rear_pose.head_angle -= 0.43 * amount
	_pose = _rear_pose
	rig.apply(_rear_pose, fighter.facing, 0.0)
	super._update_blade()
	_pose = base
