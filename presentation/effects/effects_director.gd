class_name EffectsDirector
extends Node2D

signal camera_impulse(shake: float, duration: float, punch_in: float, focus: Vector2)
signal screen_flash(alpha: float)
signal rumbled(weak: float, strong: float, duration: float, source: int, target: int)

const PALETTE: UiPalette = preload("res://ui/palette.tres")
const SPARK_POOL: int = 256
const RING_POOL: int = 8
const RING_WIDTH: float = 3.0

var config: EffectsConfig
var sim: MatchSimulation
var reduced: bool = false
var blade_colors: Array[Color] = [Color.WHITE, Color.WHITE]
var views: Array[FighterView] = []

var _positions: PackedVector2Array = []
var _velocities: PackedVector2Array = []
var _lives: PackedFloat32Array = []
var _colors: PackedColorArray = []
var _widths: PackedFloat32Array = []
var _next_spark: int = 0
var _ring_positions: PackedVector2Array = []
var _ring_ages: PackedFloat32Array = []
var _ring_radii: PackedFloat32Array = []
var _ring_colors: PackedColorArray = []
var _next_ring: int = 0
var _lock_height: float = 0.0
var _lock_spark_clock: float = 0.0
var _lock_pulse_clock: float = 0.0
var _lock_pulse_side: int = 0


func _ready() -> void:
	var additive: CanvasItemMaterial = CanvasItemMaterial.new()
	additive.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = additive
	_positions.resize(SPARK_POOL)
	_velocities.resize(SPARK_POOL)
	_lives.resize(SPARK_POOL)
	_colors.resize(SPARK_POOL)
	_widths.resize(SPARK_POOL)
	_ring_positions.resize(RING_POOL)
	_ring_ages.resize(RING_POOL)
	_ring_radii.resize(RING_POOL)
	_ring_colors.resize(RING_POOL)
	_ring_ages.fill(INF)


func on_event(event: CombatEvent) -> void:
	if event.type == CombatEvent.Type.BLADE_LOCK_STARTED or event.type == CombatEvent.Type.BLADE_PRESS_STARTED:
		_lock_height = -event.position.y
	var recipe: EffectRecipe = recipe_for(event)
	if recipe == null:
		return
	var contact: Vector2 = _blade_contact(event, Vector2(event.position.x, -event.position.y))
	if event.type == CombatEvent.Type.LAND:
		contact = plunge_point(event.source)
	var direction: float = _direction(event)
	_burst(recipe, contact, direction, event)
	if recipe.ring_radius > 0.0:
		_ring(contact, recipe.ring_radius, _ring_color(event))
	var motion: float = config.reduced_motion_scale if reduced else 1.0
	camera_impulse.emit(recipe.shake * motion, recipe.shake_duration, recipe.punch_in * motion, contact)
	if recipe.flash > 0.0 and not reduced:
		screen_flash.emit(recipe.flash)
	if recipe.rumble_duration > 0.0:
		rumbled.emit(recipe.rumble_weak, recipe.rumble_strong, recipe.rumble_duration, event.source, event.target)


func recipe_for(event: CombatEvent) -> EffectRecipe:
	match event.type:
		CombatEvent.Type.HIT:
			return config.hit_heavy if event.heavy else config.hit_light
		CombatEvent.Type.BLOCK:
			return config.block_heavy if event.heavy else config.block
		CombatEvent.Type.GUARD_BREAK:
			return config.guard_break
		CombatEvent.Type.CLASH:
			return config.clash
		CombatEvent.Type.PARRY, CombatEvent.Type.RESPONSE:
			return config.parry
		CombatEvent.Type.ARMOR_ABSORBED:
			return config.hit_light
		CombatEvent.Type.PERFECT_PARRY:
			return config.perfect_parry
		CombatEvent.Type.SHOVE:
			return config.shove
		CombatEvent.Type.BLADE_LOCK_STARTED:
			return config.blade_lock_start
		CombatEvent.Type.BLADE_LOCK_PRESSED:
			return config.blade_lock_press
		CombatEvent.Type.BLADE_LOCK_ENDED:
			return config.blade_lock_end
		CombatEvent.Type.BLADE_PRESS_STARTED:
			return config.blade_press_start
		CombatEvent.Type.BLADE_PRESS_ENDED:
			return config.blade_press_end
		CombatEvent.Type.DISENGAGE:
			return config.disengage
		CombatEvent.Type.DEATH:
			return config.knockout
		CombatEvent.Type.POWER_HIT:
			return config.power_hit
		CombatEvent.Type.POWER_BLOCKED:
			return config.power_blocked
		CombatEvent.Type.HAZARD_TRIGGERED:
			return config.hazard
		CombatEvent.Type.TECHNIQUE_CLASH:
			return config.technique_clash
		CombatEvent.Type.PROJECTILE_REFLECTED:
			return config.parry
		CombatEvent.Type.BOLT_HIT:
			return config.bolt_hit
		CombatEvent.Type.BOLT_BLOCKED:
			return config.bolt_blocked
		CombatEvent.Type.BOLT_REFLECTED:
			return config.bolt_perfect_reflected if event.amount > 0.0 else config.bolt_reflected
		CombatEvent.Type.LAND:
			return config.plunge_impact if is_plunging(sim, event.source) else null
	return null


static func is_plunging(simulation: MatchSimulation, index: int) -> bool:
	if simulation == null or index < 0:
		return false
	var fighter: FighterState = simulation.fighters[index]
	return fighter.is_attacking() and fighter.move != null and fighter.move.technique_style == MoveData.TechniqueStyle.PLUNGE


func plunge_point(index: int) -> Vector2:
	var fighter: FighterState = sim.fighters[index]
	var segment: PackedVector2Array = views[index].blade_segment() if index < views.size() else PackedVector2Array()
	var x: float = segment[1].x if not segment.is_empty() else fighter.x + fighter.facing * sim.config.body_width
	return Vector2(x, 0.0)


func _blade_contact(event: CombatEvent, fallback: Vector2) -> Vector2:
	match event.type:
		CombatEvent.Type.BLOCK, CombatEvent.Type.PARRY, CombatEvent.Type.PERFECT_PARRY, CombatEvent.Type.CLASH:
			pass
		_:
			return fallback
	if views.size() < 2 or event.source < 0 or event.target < 0:
		return fallback
	var attacker: PackedVector2Array = views[event.source].blade_segment()
	var defender: PackedVector2Array = views[event.target].blade_segment()
	if attacker.is_empty() or defender.is_empty():
		return fallback
	var closest: PackedVector2Array = Geometry2D.get_closest_points_between_segments(attacker[0], attacker[1], defender[0], defender[1])
	if closest[0].distance_to(closest[1]) > config.blade_contact_snap:
		return fallback
	return (closest[0] + closest[1]) * 0.5


func _direction(event: CombatEvent) -> float:
	if sim == null or event.source == CombatEvent.NO_FIGHTER or event.target == CombatEvent.NO_FIGHTER:
		return 0.0
	return float(sim.fighters[event.source].facing)


func _ring_color(event: CombatEvent) -> Color:
	if event.type == CombatEvent.Type.BOLT_REFLECTED and event.source >= 0:
		return blade_colors[event.source]
	if event.target >= 0:
		return blade_colors[event.target]
	return PALETTE.spark_hot


func _burst(recipe: EffectRecipe, origin: Vector2, direction: float, event: CombatEvent) -> void:
	var force: float = contact_force(event, config)
	var count: int = roundi(randi_range(recipe.sparks_min, recipe.sparks_max) * force)
	if reduced:
		count = int(count * config.reduced_spark_scale)
	var base_angle: float = -deg_to_rad(recipe.lift_degrees)
	if direction < 0.0:
		base_angle = PI - base_angle
	var spread: float = deg_to_rad(recipe.spread_degrees)
	var tint: Color = _spark_tint(event)
	for i in count:
		var angle: float = base_angle + randf_range(-spread, spread) * 0.5
		if direction == 0.0:
			angle = -PI * 0.5 + randf_range(-spread, spread)
		var speed: float = recipe.spark_speed * force * randf_range(0.5, 1.1)
		_spawn_spark(origin, Vector2.from_angle(angle) * speed, _burst_color(event, i, tint), config.spark_width * force)


static func contact_force(event: CombatEvent, effects: EffectsConfig) -> float:
	match event.type:
		CombatEvent.Type.TECHNIQUE_CLASH:
			return effects.spark_force_technique
		CombatEvent.Type.HIT, CombatEvent.Type.BLOCK, CombatEvent.Type.GUARD_BREAK, CombatEvent.Type.CLASH, CombatEvent.Type.PARRY, CombatEvent.Type.PERFECT_PARRY, CombatEvent.Type.RESPONSE:
			return effects.spark_force_heavy if event.heavy else effects.spark_force_light
	return 1.0


func _burst_color(event: CombatEvent, index: int, tint: Color) -> Color:
	if event.type == CombatEvent.Type.CLASH or event.type == CombatEvent.Type.TECHNIQUE_CLASH:
		match index % 3:
			1:
				return blade_colors[event.source]
			2:
				return blade_colors[event.target]
		return PALETTE.spark_hot
	return PALETTE.spark_hot if index % 2 == 0 else tint


func _spark_tint(event: CombatEvent) -> Color:
	if event.source < 0 or sim == null:
		return PALETTE.spark_warm
	match event.type:
		CombatEvent.Type.BLADE_LOCK_PRESSED, CombatEvent.Type.BOLT_REFLECTED:
			return blade_colors[event.source]
		CombatEvent.Type.BOLT_HIT, CombatEvent.Type.BOLT_BLOCKED:
			return PALETTE.bolt
		CombatEvent.Type.POWER_HIT, CombatEvent.Type.POWER_BLOCKED, CombatEvent.Type.HAZARD_TRIGGERED:
			var tiers: PackedColorArray = PALETTE.flow_tiers
			return tiers[clampi(sim.fighters[event.source].flow_tier, 0, tiers.size() - 1)]
	return PALETTE.spark_warm


func _spawn_spark(origin: Vector2, velocity: Vector2, color: Color, width: float) -> void:
	_widths[_next_spark] = width
	_positions[_next_spark] = origin
	_velocities[_next_spark] = velocity
	_lives[_next_spark] = config.spark_life * randf_range(0.6, 1.0)
	_colors[_next_spark] = color
	_next_spark = (_next_spark + 1) % SPARK_POOL


func _ring(origin: Vector2, radius: float, color: Color) -> void:
	_ring_positions[_next_ring] = origin
	_ring_ages[_next_ring] = 0.0
	_ring_radii[_next_ring] = radius
	_ring_colors[_next_ring] = color
	_next_ring = (_next_ring + 1) % RING_POOL


func _process(delta: float) -> void:
	var drag: float = clampf(1.0 - config.spark_drag * delta, 0.0, 1.0)
	for i in SPARK_POOL:
		if _lives[i] <= 0.0:
			continue
		_lives[i] -= delta
		var velocity: Vector2 = _velocities[i] * drag
		velocity.y += config.spark_gravity * delta
		_velocities[i] = velocity
		_positions[i] += velocity * delta
	for i in RING_POOL:
		_ring_ages[i] += delta
	_feed_lock(delta)
	queue_redraw()


func _feed_lock(delta: float) -> void:
	if sim == null or not BladeLockResolver.is_active(sim):
		return
	var contact: Vector2 = Vector2((sim.fighters[0].x + sim.fighters[1].x) * 0.5, _lock_height)
	_lock_spark_clock += delta
	if _lock_spark_clock >= config.lock_spark_interval and not reduced:
		_lock_spark_clock = 0.0
		for side in 2:
			var angle: float = -PI * 0.5 + randf_range(-1.2, 1.2)
			_spawn_spark(contact, Vector2.from_angle(angle) * randf_range(180.0, 380.0), _lock_spark_color(side), config.spark_width)
	_lock_pulse_clock += delta
	if _lock_pulse_clock >= config.lock_pulse_interval:
		_lock_pulse_clock = 0.0
		_lock_pulse_side = 1 - _lock_pulse_side
		_ring(contact, config.lock_pulse_radius, _lock_spark_color(_lock_pulse_side))


func _lock_spark_color(side: int) -> Color:
	for fighter in sim.fighters:
		if fighter.character.lock_style == CharacterData.LockStyle.FLOW_HOLD:
			var tiers: PackedColorArray = PALETTE.flow_tiers
			return tiers[clampi(fighter.flow_tier, 0, tiers.size() - 1)]
	return blade_colors[side] if randf() < 0.5 else PALETTE.spark_hot


func _draw() -> void:
	for i in SPARK_POOL:
		if _lives[i] <= 0.0:
			continue
		var fade: float = _banded(_lives[i] / config.spark_life)
		var tail: Vector2 = _positions[i] - _velocities[i] * config.spark_length
		draw_line(tail, _positions[i], Color(_colors[i], fade), _widths[i])
	for i in RING_POOL:
		var progress: float = _ring_ages[i] / config.ring_duration
		if progress >= 1.0:
			continue
		var radius: float = _ring_radii[i] * ease(progress, 0.4)
		draw_arc(_ring_positions[i], radius, 0.0, TAU, 40, Color(_ring_colors[i], _banded(1.0 - progress)), RING_WIDTH)


func _banded(value: float) -> float:
	return ceilf(clampf(value, 0.0, 1.0) * config.fade_steps) / config.fade_steps
