class_name DuelAudio
extends Node

const HUM_DB: float = -14.0
const HUM_ACTIVE_DB: float = -6.0
const HUM_ACTIVE_PITCH: float = 1.12
const HUM_FOLLOW: float = 12.0
const HEARTBEAT_RATIO: float = 0.25
const HEARTBEAT_INTERVAL: float = 0.9
const STEP_INTERVAL: float = 0.32
const MAX_FIGHTER_VOICES: int = 4
const KNOCKOUT_MUFFLE: float = 1.1
const LOCK_DUCK: float = 0.5
const PITCH_JITTER: float = 0.05
const SOUNDS: Dictionary = {
	CombatEvent.Type.GUARD_BREAK: &"guard_break",
	CombatEvent.Type.PARRY: &"parry",
	CombatEvent.Type.RESPONSE: &"parry",
	CombatEvent.Type.ARMOR_ABSORBED: &"hit_light",
	CombatEvent.Type.PERFECT_PARRY: &"perfect_parry",
	CombatEvent.Type.CLASH: &"clash",
	CombatEvent.Type.BLADE_LOCK_STARTED: &"clash",
	CombatEvent.Type.BLADE_PRESS_STARTED: &"clash",
	CombatEvent.Type.BLADE_LOCK_PRESSED: &"lock_press",
	CombatEvent.Type.SHOVE: &"shove",
	CombatEvent.Type.EVADE_SUCCESS: &"evade",
	CombatEvent.Type.WOUND: &"wound",
}

const IMPACTS: Array[CombatEvent.Type] = [
	CombatEvent.Type.HIT,
	CombatEvent.Type.BLOCK,
	CombatEvent.Type.PARRY,
	CombatEvent.Type.RESPONSE,
	CombatEvent.Type.CLASH,
	CombatEvent.Type.GUARD_BREAK,
	CombatEvent.Type.BLADE_LOCK_STARTED,
	CombatEvent.Type.BLADE_PRESS_STARTED,
	CombatEvent.Type.TECHNIQUE_CLASH,
	CombatEvent.Type.POWER_HIT,
	CombatEvent.Type.BOLT_HIT,
	CombatEvent.Type.BOLT_BLOCKED,
	CombatEvent.Type.BOLT_REFLECTED,
]

const POWER_DB: float = -3.0
const BOLT_DB: float = -6.0
const CHANNEL_DB: float = -8.0
const SANCTUARY_EXPIRY_TICKS: int = 4
const POWER_STARTS: Dictionary = {
	PowerData.Kind.SINGULARITY: &"power_singularity",
	PowerData.Kind.STORM: &"power_storm_rise",
	PowerData.Kind.MASS_TELEKINESIS: &"power_mass_rumble",
	PowerData.Kind.ARSENAL: &"power_mass_rumble",
	PowerData.Kind.WRATH: &"power_wrath",
}
const POWER_ACTIVES: Dictionary = {
	PowerData.Kind.HIGHER_INSTINCT: &"power_instinct",
	PowerData.Kind.REPULSE: &"power_repulse",
	PowerData.Kind.SUPREME_PUSH: &"power_supreme_push",
	PowerData.Kind.PULL: &"power_pull",
	PowerData.Kind.THROW: &"power_rock_lift",
	PowerData.Kind.FRACTURE: &"power_fracture",
	PowerData.Kind.MIND_TWIST: &"power_mind_twist",
	PowerData.Kind.SANCTUARY: &"power_sanctuary",
	PowerData.Kind.ABSORPTION: &"power_absorption",
	PowerData.Kind.HEAL: &"power_heal",
	PowerData.Kind.FOCUS: &"power_focus",
	PowerData.Kind.CHOKE: &"power_choke",
	PowerData.Kind.FREEZE: &"power_freeze",
	PowerData.Kind.STORM: &"power_thunder",
}
const CHANNEL_LOOPS: Dictionary = {
	PowerData.Kind.BARRIER: &"power_barrier_loop",
	PowerData.Kind.LIGHTNING: &"power_lightning_loop",
	PowerData.Kind.DRAIN: &"power_drain_loop",
}
const POWER_HITS: Dictionary = {
	PowerData.Kind.SINGULARITY: &"power_singularity_impact",
	PowerData.Kind.LIGHTNING: &"power_lightning_snap",
	PowerData.Kind.THROW: &"power_rock_impact",
	PowerData.Kind.MASS_TELEKINESIS: &"power_rock_impact",
	PowerData.Kind.FRACTURE: &"power_fracture_burst",
}
const HAZARD_STRIKES: Dictionary = {
	Hazard.Kind.EXTRACTION: &"power_singularity_extract",
	Hazard.Kind.BOLT: &"power_bolt_strike",
	Hazard.Kind.ROCK_DROP: &"power_rock_impact",
}
const HAZARD_MARKS: Dictionary = {
	Hazard.Kind.EXTRACTION: &"power_mark_tick",
	Hazard.Kind.BOLT: &"power_mark_tick",
	Hazard.Kind.ROCK_DROP: &"power_whistle",
}

var sim: MatchSimulation
var views: Array[FighterView] = []
var player_index: int = 0
var intensity_floor: float = 0.0
var focused: bool = false
var climax: bool = false
var climax_follows_floor: bool = true
var focus_target: int = -1

var _hums: Array[AudioStreamPlayer2D] = []
var _detuned_hums: Array[AudioStreamPlayer2D] = []
var _hum_pitch: PackedFloat32Array = []
var _lock_loop: AudioStreamPlayer2D
var _was_active: Array[bool] = [false, false]
var _step_timers: PackedFloat32Array = [0.0, 0.0]
var _heartbeat_timer: float = 0.0
var _channels: Array[AudioStreamPlayer2D] = []
var _channel_ids: Array[StringName] = [&"", &""]
var _was_frozen: Array[bool] = [false, false]
var _sanctuary_ticks: PackedInt32Array = [0, 0]
var _wrath_armor: PackedInt32Array = [0, 0]
var _lit: PackedFloat32Array = [0.0, 0.0, 0.0, 0.0]
var _count: int = 2
var _audible: PackedByteArray = [1, 1]
var _distances: PackedFloat32Array = [0.0, 0.0]


func setup(simulation: MatchSimulation, fighter_views: Array[FighterView], local_player: int, fighter_count: int = -1) -> void:
	sim = simulation
	views = fighter_views
	for view in views:
		if not view.finisher_cue.is_connected(_on_finisher_cue):
			view.finisher_cue.connect(_on_finisher_cue)
	player_index = local_player
	resize_fighters(fighter_count if fighter_count >= 0 else mini(views.size(), sim.fighters.size()))
	for i in _count:
		var weapon: WeaponData = sim.fighters[i].character.weapon
		_hum_pitch[i] = weapon.hum_pitch
		_hums[i].pitch_scale = weapon.hum_pitch
		_hums[i].volume_db = HUM_DB
		if not _hums[i].playing:
			_hums[i].play()
		_detuned_hums[i].volume_db = HUM_DB - 6.0
		_detuned_hums[i].pitch_scale = weapon.hum_pitch * (1.0 + weapon.hum_detune)
		if weapon.hum_detune > 0.0 and not _detuned_hums[i].playing:
			_detuned_hums[i].play()


func resize_fighters(count: int) -> void:
	if _lock_loop == null:
		_lock_loop = AudioStreamPlayer2D.new()
		_lock_loop.stream = AudioDirector.stream(&"lock_loop")
		_lock_loop.bus = &"Effects"
		add_child(_lock_loop)
	while _hums.size() < count:
		var hum: AudioStreamPlayer2D = AudioStreamPlayer2D.new()
		hum.stream = AudioDirector.stream(&"blade_hum")
		hum.bus = &"Blades"
		hum.attenuation = AudioDirector.ATTENUATION
		hum.max_distance = AudioDirector.MAX_DISTANCE
		add_child(hum)
		_hums.append(hum)
		var detuned: AudioStreamPlayer2D = AudioStreamPlayer2D.new()
		detuned.stream = hum.stream
		detuned.bus = hum.bus
		detuned.attenuation = hum.attenuation
		detuned.max_distance = hum.max_distance
		add_child(detuned)
		_detuned_hums.append(detuned)
		var channel: AudioStreamPlayer2D = AudioStreamPlayer2D.new()
		channel.bus = &"Effects"
		channel.volume_db = CHANNEL_DB
		add_child(channel)
		_channels.append(channel)
	_hum_pitch.resize(count)
	if _count == count:
		return
	_count = count
	_was_active.resize(count)
	_was_active.fill(false)
	_step_timers.resize(count)
	_step_timers.fill(0.0)
	_channel_ids.resize(count)
	_channel_ids.fill(&"")
	_was_frozen.resize(count)
	_was_frozen.fill(false)
	_sanctuary_ticks.resize(count)
	_sanctuary_ticks.fill(0)
	_wrath_armor.resize(count)
	_wrath_armor.fill(0)
	_lit.resize(count * 2)
	_lit.fill(0.0)
	_audible.resize(count)
	_audible.fill(1)
	_distances.resize(count)


func _enter_tree() -> void:
	AudioDirector.set_combat_music(true)


func _exit_tree() -> void:
	stop()
	AudioDirector.set_combat_music(false)
	AudioDirector.set_music_climax(false)


func stop() -> void:
	for view in views:
		if is_instance_valid(view) and view.finisher_cue.is_connected(_on_finisher_cue):
			view.finisher_cue.disconnect(_on_finisher_cue)
	for hum in _hums:
		hum.stop()
		hum.stream = null
	for detuned in _detuned_hums:
		detuned.stop()
		detuned.stream = null
	if _lock_loop != null:
		_lock_loop.stop()
		_lock_loop.stream = null
	for channel in _channels:
		channel.stop()
		channel.stream = null


func _on_finisher_cue(cue: FinisherCue, at: Vector2) -> void:
	AudioDirector.play(cue.sound, at, cue.volume_db, cue.pitch, &"Blades")


func on_ticked() -> void:
	for i in _count:
		var fighter: FighterState = sim.fighters[i]
		var active: bool = fighter.is_active()
		if active and not _was_active[i] and fighter.move != null and fighter.move.is_blade():
			var swing: StringName = &"swing_heavy" if fighter.move.is_heavy() else &"swing_light"
			AudioDirector.play(swing, views[i].blade.center(), 0.0, randf_range(1.0 - PITCH_JITTER, 1.0 + PITCH_JITTER), &"Blades")
		_was_active[i] = active


func on_event(event: CombatEvent) -> void:
	var at: Vector2 = Vector2(event.position.x, -event.position.y)
	if event.type == CombatEvent.Type.EVADE_SUCCESS and event.power != null and event.power.kind == PowerData.Kind.HIGHER_INSTINCT:
		AudioDirector.play(&"power_instinct_evade", at, POWER_DB)
	elif SOUNDS.has(event.type):
		AudioDirector.play(SOUNDS[event.type], at, 0.0, randf_range(1.0 - PITCH_JITTER, 1.0 + PITCH_JITTER))
	if IMPACTS.has(event.type):
		AudioDirector.dip_music()
	match event.type:
		CombatEvent.Type.HIT:
			AudioDirector.play(&"hit_heavy" if event.heavy else &"hit_light", at, 0.0, randf_range(0.95, 1.05))
		CombatEvent.Type.BLOCK:
			AudioDirector.play(block_sound(event), at, 0.0, randf_range(1.0 - PITCH_JITTER, 1.0 + PITCH_JITTER))
		CombatEvent.Type.PERFECT_PARRY:
			AudioDirector.muffle(sim.config.perfect_parry_slow_motion)
		CombatEvent.Type.BLADE_LOCK_STARTED, CombatEvent.Type.BLADE_PRESS_STARTED:
			_lock_loop.global_position = at
			_lock_loop.play()
		CombatEvent.Type.DISENGAGE:
			_lock_loop.stop()
			AudioDirector.play(&"lock_tie", at, 0.0, randf_range(1.1, 1.2))
		CombatEvent.Type.BLADE_LOCK_ENDED, CombatEvent.Type.BLADE_PRESS_ENDED:
			_lock_loop.stop()
			AudioDirector.play(&"lock_tie" if event.source == CombatEvent.NO_FIGHTER else &"lock_win", at)
			if event.type == CombatEvent.Type.BLADE_LOCK_ENDED and event.source >= 0 and sim.fighters[event.source].character.lock_style == CharacterData.LockStyle.FLOW_HOLD:
				AudioDirector.play(&"power_repulse", at, POWER_DB)
		CombatEvent.Type.DEATH:
			AudioDirector.play(&"knockout", at)
			AudioDirector.play(&"extinguish", views[event.target].blade.center(), 0.0, 1.0, &"Blades")
			AudioDirector.muffle(KNOCKOUT_MUFFLE)
			AudioDirector.duck_music(KNOCKOUT_MUFFLE * 2.0)
		CombatEvent.Type.DODGE:
			AudioDirector.play(&"dodge", views[event.source].global_position)
		CombatEvent.Type.JUMP:
			AudioDirector.play(&"jump", views[event.source].global_position, -4.0)
		CombatEvent.Type.LAND:
			AudioDirector.play(&"land", views[event.source].global_position, -6.0)
		CombatEvent.Type.ACTION_REJECTED:
			AudioDirector.play(&"rejected", views[event.source].global_position, -2.0, 1.0, &"Interface")
		CombatEvent.Type.FEINT:
			AudioDirector.play(&"swing_light", views[event.source].global_position, -8.0, 0.8)
		CombatEvent.Type.EXHAUSTION:
			AudioDirector.play(&"exhaustion", views[event.source].global_position)
	_on_flow_event(event, at)


static func block_sound(event: CombatEvent) -> StringName:
	return &"block_heavy" if event.heavy else &"block"


func _on_flow_event(event: CombatEvent, at: Vector2) -> void:
	match event.type:
		CombatEvent.Type.POWER_STARTED:
			AudioDirector.play(POWER_STARTS.get(event.power.kind, &"power_cast"), views[event.source].global_position, POWER_DB)
		CombatEvent.Type.POWER_ACTIVE:
			if POWER_ACTIVES.has(event.power.kind):
				AudioDirector.play(POWER_ACTIVES[event.power.kind], views[event.source].global_position, POWER_DB)
		CombatEvent.Type.POWER_HIT:
			var kind: PowerData.Kind = event.power.kind if event.power != null else PowerData.Kind.REPULSE
			if kind != PowerData.Kind.SINGULARITY or sim.fighters[event.source].singularity_ticks == 0:
				AudioDirector.play(POWER_HITS.get(kind, &"hit_light"), at, POWER_DB, randf_range(0.95, 1.05))
		CombatEvent.Type.POWER_BLOCKED:
			var barrier: bool = sim.fighters[event.target].power_kind_active(PowerData.Kind.BARRIER)
			AudioDirector.play(&"power_barrier_absorb" if barrier else &"block", at, POWER_DB)
		CombatEvent.Type.POWER_RESISTED:
			AudioDirector.play(&"power_resisted", at)
		CombatEvent.Type.POWER_ABSORBED:
			AudioDirector.play(&"power_absorption", at, POWER_DB, 1.2)
		CombatEvent.Type.POWER_REJECTED:
			AudioDirector.play(&"rejected", views[event.source].global_position, -2.0, 1.0, &"Interface")
		CombatEvent.Type.HAZARD_MARKED:
			if HAZARD_MARKS.has(int(event.amount)):
				AudioDirector.play(HAZARD_MARKS[int(event.amount)], at, -8.0)
		CombatEvent.Type.HAZARD_TRIGGERED:
			if HAZARD_STRIKES.has(int(event.amount)):
				AudioDirector.play(HAZARD_STRIKES[int(event.amount)], at, POWER_DB, randf_range(0.9, 1.1))
		CombatEvent.Type.PROJECTILE_SPAWNED:
			match int(event.amount):
				Projectile.Kind.SINGULARITY:
					AudioDirector.play(&"power_singularity_throw", views[event.source].global_position, POWER_DB)
				Projectile.Kind.ARSENAL:
					AudioDirector.play(&"power_arsenal_launch", views[event.source].global_position, POWER_DB, randf_range(0.9, 1.1))
				Projectile.Kind.CLEAVE:
					AudioDirector.play(&"power_cleave", views[event.source].global_position, POWER_DB)
				Projectile.Kind.BLADE:
					AudioDirector.play(&"swing_heavy", views[event.source].global_position, 0.0, 1.2, &"Blades")
				Projectile.Kind.BOLT:
					AudioDirector.play(_blaster_sound(event.source, &"shot"), views[event.source].global_position, BOLT_DB, _bolt_pitch(event.source) * randf_range(0.95, 1.05))
		CombatEvent.Type.PROJECTILE_REFLECTED:
			AudioDirector.play(&"power_cleave_return", at)
		CombatEvent.Type.BOLT_HIT:
			AudioDirector.play(_blaster_sound(event.source, &"hit"), at, BOLT_DB)
		CombatEvent.Type.BOLT_BLOCKED:
			AudioDirector.play(&"power_barrier_absorb" if event.power != null else _blaster_sound(event.source, &"block"), at, BOLT_DB, randf_range(0.95, 1.1))
		CombatEvent.Type.BOLT_REFLECTED:
			AudioDirector.play(_blaster_sound(event.target, &"reflect"), at, BOLT_DB, 1.15 if event.amount > 0.0 else 1.0)
		CombatEvent.Type.TECHNIQUE_CLASH:
			AudioDirector.play(&"clash", at, 2.0, 0.8)
			AudioDirector.play(&"power_supreme_push", at, -4.0, 1.4)


func _bolt_pitch(index: int) -> float:
	var bolt: BoltData = sim.fighters[index].move_bolt()
	return bolt.pitch if bolt != null else 1.0


func _blaster_sound(index: int, kind: StringName) -> StringName:
	var blaster: BlasterData = sim.fighters[index].carried_blaster()
	if blaster != null:
		return blaster.get(String(kind) + "_sound")
	return &"bolt_deflect" if kind == &"block" else StringName("bolt_" + String(kind))


func _process(delta: float) -> void:
	if sim == null:
		return
	var lowest: float = 1.0
	_update_audible()
	for i in _count:
		var fighter: FighterState = sim.fighters[i]
		_update_ignition(i)
		_update_hum(i, fighter, delta)
		_update_steps(i, fighter, delta)
		_update_flow(i, fighter)
		if not focused or i == player_index or i == focus_target:
			lowest = minf(lowest, fighter.health_ratio())
	if BladeLockResolver.is_active(sim):
		AudioDirector.duck_music(LOCK_DUCK)
	AudioDirector.set_music_intensity(AudioMusicPolicy.intensity(lowest, intensity_floor))
	var open: bool = intensity_floor > 0.0 if climax_follows_floor else climax
	if open != AudioDirector.music_climax():
		AudioDirector.set_music_climax(open)
	_update_heartbeat(delta)


func _update_audible() -> void:
	if _count <= MAX_FIGHTER_VOICES:
		return
	var origin: Vector2 = views[player_index].global_position
	for i in _count:
		_audible[i] = 0
		_distances[i] = origin.distance_squared_to(views[i].global_position) if sim.fighters[i].is_alive() else INF
	for voice in MAX_FIGHTER_VOICES:
		var nearest: int = -1
		for i in _count:
			if _audible[i] == 0 and _distances[i] < INF and (nearest < 0 or _distances[i] < _distances[nearest]):
				nearest = i
		if nearest < 0:
			return
		_audible[nearest] = 1


func audible_voices() -> int:
	var total: int = 0
	for i in _count:
		total += _audible[i]
	return total


func _update_ignition(i: int) -> void:
	var blade: BladeView = views[i].blade
	var main: float = blade.length_ratio
	var second: float = main * blade.second_ratio
	if sim.phase == MatchSimulation.Phase.INTRO:
		if main > 0.0 and _lit[i * 2] <= 0.0:
			AudioDirector.play(&"ignition", views[i].global_position, -2.0, 1.0, &"Blades")
		elif second > 0.0 and _lit[i * 2 + 1] <= 0.0 and sim.fighters[i].character.weapon.kind in [WeaponData.Kind.STAFF, WeaponData.Kind.DUAL]:
			AudioDirector.play(&"ignition", views[i].global_position, -4.0, 0.9, &"Blades")
	_lit[i * 2] = main
	_lit[i * 2 + 1] = second


func _update_hum(i: int, fighter: FighterState, delta: float) -> void:
	var hum: AudioStreamPlayer2D = _hums[i]
	var view: FighterView = views[i]
	hum.global_position = view.blade.center()
	var lit: float = view.blade.length_ratio
	var active: bool = fighter.is_active()
	var target_db: float = (HUM_ACTIVE_DB if active else HUM_DB) if lit > 0.0 and _audible[i] == 1 else AudioDirector.SILENT_DB
	var target_pitch: float = _hum_pitch[i] * (HUM_ACTIVE_PITCH if active else 1.0) * lerpf(0.6, 1.0, lit)
	var weight: float = 1.0 - exp(-HUM_FOLLOW * delta)
	hum.volume_db = lerpf(hum.volume_db, target_db, weight)
	hum.pitch_scale = maxf(lerpf(hum.pitch_scale, target_pitch, weight), 0.05)
	var detuned: AudioStreamPlayer2D = _detuned_hums[i]
	detuned.global_position = hum.global_position
	detuned.pitch_scale = hum.pitch_scale * (1.0 + fighter.character.weapon.hum_detune)
	detuned.volume_db = hum.volume_db - 6.0 if fighter.character.weapon.hum_detune > 0.0 else AudioDirector.SILENT_DB


func _update_flow(i: int, fighter: FighterState) -> void:
	var loop: StringName = &""
	if fighter.state == FighterState.State.CHANNELING and fighter.power != null:
		loop = CHANNEL_LOOPS.get(fighter.power.kind, &"")
	var channel: AudioStreamPlayer2D = _channels[i]
	if loop != _channel_ids[i]:
		_channel_ids[i] = loop
		channel.stop()
		if loop != &"":
			channel.stream = AudioDirector.stream(loop)
			channel.play()
	channel.global_position = views[i].global_position
	var at: Vector2 = views[i].global_position
	var frozen: bool = fighter.state == FighterState.State.HELD and not fighter.held_by_choke
	if _was_frozen[i] and not frozen:
		AudioDirector.play(&"power_freeze_break", at, POWER_DB)
	_was_frozen[i] = frozen
	if _sanctuary_ticks[i] > SANCTUARY_EXPIRY_TICKS and fighter.sanctuary_ticks == 0:
		AudioDirector.play(&"power_sanctuary_break", at, POWER_DB)
	_sanctuary_ticks[i] = fighter.sanctuary_ticks
	if fighter.wrath_armor < _wrath_armor[i]:
		AudioDirector.play(&"power_wrath_armor", at, POWER_DB)
	_wrath_armor[i] = fighter.wrath_armor


func _update_steps(i: int, fighter: FighterState, delta: float) -> void:
	if fighter.state != FighterState.State.WALKING or _audible[i] == 0:
		_step_timers[i] = 0.0
		return
	_step_timers[i] -= delta
	if _step_timers[i] <= 0.0:
		_step_timers[i] = STEP_INTERVAL
		AudioDirector.play(&"step", views[i].global_position, -10.0, randf_range(0.9, 1.1))


func _update_heartbeat(delta: float) -> void:
	var fighter: FighterState = sim.fighters[player_index]
	if fighter.health_ratio() >= HEARTBEAT_RATIO or not fighter.is_alive() or sim.phase != MatchSimulation.Phase.FIGHT:
		_heartbeat_timer = 0.0
		return
	_heartbeat_timer -= delta
	if _heartbeat_timer <= 0.0:
		_heartbeat_timer = HEARTBEAT_INTERVAL
		AudioDirector.play(&"heartbeat", views[player_index].global_position, -4.0, 1.0, &"Music")
