extends Node

const BANK: SoundBank = preload("res://data/audio/sound_bank.tres")
const BUS_LAYOUT: AudioBusLayout = preload("res://data/audio/runtime_bus_layout.tres")
const SCREEN_MUSIC: Script = preload("res://presentation/audio/screen_music.gd")
const MIX: MusicMixData = preload("res://data/audio/music_mix.tres")
const VOICES: int = 18
const SILENT_DB: float = -60.0
const MUSIC_LAYER_FADE: float = 2.5
const MUSIC_CROSSFADE: float = 0.8
const MUSIC_LAYERS: int = 4
const CLIMAX_LAYER: int = 3
const CLIMAX_DB: float = -3.0
const MUFFLED_BUSES: Array[StringName] = [&"Effects", &"Ambience"]
const MIX_LEVELS: Dictionary[StringName, float] = {&"Master": 0.0, &"Music": -8.0, &"Effects": 0.0, &"Blades": -3.0, &"Interface": -4.0, &"Ambience": -20.0}
const ATTENUATION: float = 0.35
const MAX_DISTANCE: float = 5000.0

var _voices: Array[AudioStreamPlayer2D] = []
var _next_voice: int = 0
var _ui: AudioStreamPlayer
var _music: AudioStreamPlayer
var _outgoing: AudioStreamPlayer
var _music_stream: AudioStreamSynchronized
var _current_music: MusicData
var _ambience: AudioStreamPlayer
var _sting: AudioStreamPlayer
var _layer_db: PackedFloat32Array = [0.0, SILENT_DB, SILENT_DB, SILENT_DB]
var _layer_target: PackedFloat32Array = [0.0, SILENT_DB, SILENT_DB, SILENT_DB]
var _climax: bool = false
var _muffle_left: float = 0.0
var _duck_left: float = 0.0
var _fade_time: float = MUSIC_CROSSFADE
var _outgoing_gain: float = 0.0
var _music_paused: bool = false
var _level_db: float = 0.0
var _level_target: float = 0.0
var _dip_elapsed: float = INF


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	AudioServer.set_bus_layout(BUS_LAYOUT)
	_apply_mix()
	for i in VOICES:
		var voice: AudioStreamPlayer2D = AudioStreamPlayer2D.new()
		voice.bus = &"Effects"
		voice.attenuation = ATTENUATION
		voice.max_distance = MAX_DISTANCE
		add_child(voice)
		_voices.append(voice)
	_ui = _new_player(&"Interface")
	_music = _new_player(&"Music")
	_outgoing = _new_player(&"Music")
	_ambience = _new_player(&"Ambience")
	_sting = _new_player(&"Music")
	add_child(SCREEN_MUSIC.new())


func _new_player(bus: StringName) -> AudioStreamPlayer:
	var player: AudioStreamPlayer = AudioStreamPlayer.new()
	player.bus = bus
	add_child(player)
	return player


func _exit_tree() -> void:
	for voice in _voices:
		voice.stop()
		voice.stream = null
	for player in [_ui, _music, _outgoing, _ambience, _sting]:
		player.stop()
		player.stream = null


func play(id: StringName, at: Vector2, volume_db: float = 0.0, pitch: float = 1.0, bus: StringName = &"Effects") -> void:
	var sound: AudioStream = BANK.pick(id, randi())
	if sound == null:
		return
	var voice: AudioStreamPlayer2D = _voices[_next_voice]
	_next_voice = (_next_voice + 1) % VOICES
	voice.stream = sound
	voice.global_position = at
	voice.volume_db = volume_db
	voice.pitch_scale = pitch
	voice.bus = bus
	voice.play()


func play_ui(id: StringName) -> void:
	var sound: AudioStream = BANK.stream(id)
	if sound == null:
		return
	_ui.stream = sound
	_ui.play()


func stream(id: StringName) -> AudioStream:
	return BANK.stream(id)


func play_music(music: MusicData) -> void:
	if music == null:
		stop_music()
		return
	if music == _current_music:
		return
	_level_db = _level_target
	_dip_elapsed = INF
	_retain_outgoing()
	_current_music = music
	_climax = false
	_music_stream = AudioStreamSynchronized.new()
	_music_stream.stream_count = MUSIC_LAYERS if music.climax != null else CLIMAX_LAYER
	_music_stream.set_sync_stream(0, music.base)
	_music_stream.set_sync_stream(1, music.percussion)
	_music_stream.set_sync_stream(2, music.tension)
	if music.climax != null:
		_music_stream.set_sync_stream(CLIMAX_LAYER, music.climax)
	for i in MUSIC_LAYERS:
		_layer_db[i] = 0.0 if i == 0 else SILENT_DB
		_layer_target[i] = _layer_db[i]
	for i in _music_stream.stream_count:
		_music_stream.set_sync_stream_volume(i, _layer_db[i] + _level_db)
	_music.stream = _music_stream
	_music.pitch_scale = music.pitch
	_music.volume_linear = 0.0
	_music.play()
	_music.stream_paused = _music_paused
	_fade_time = 0.0


func _retain_outgoing() -> void:
	if _music.playing and (not _outgoing.playing or _music.volume_linear >= _outgoing.volume_linear):
		var swap: AudioStreamPlayer = _outgoing
		_outgoing = _music
		_music = swap
	_music.stop()
	_music.stream = null
	_outgoing_gain = _outgoing.volume_linear if _outgoing.playing else 0.0


func set_combat_music(on: bool) -> void:
	_level_target = MIX.combat_db if on else 0.0
	if _current_music == null:
		_level_db = _level_target


func combat_music() -> bool:
	return _level_target < 0.0


func dip_music() -> void:
	_dip_elapsed = AudioMusicPolicy.restarted_dip(_dip_elapsed, MIX)


func music_offset_db() -> float:
	return _level_db - AudioMusicPolicy.impact_dip(_dip_elapsed, MIX)


func stop_music() -> void:
	_retain_outgoing()
	_current_music = null
	_music_stream = null
	_fade_time = 0.0


func set_music_paused(paused: bool) -> void:
	_music_paused = paused
	_music.stream_paused = paused
	_outgoing.stream_paused = paused


func set_music_intensity(intensity: float) -> void:
	var levels: PackedFloat32Array = AudioMusicPolicy.layer_levels(intensity)
	for i in levels.size():
		_layer_target[i] = levels[i]


func set_music_climax(on: bool) -> void:
	_climax = on
	_layer_target[CLIMAX_LAYER] = CLIMAX_DB if on else SILENT_DB


func music_climax() -> bool:
	return _climax


func play_sting(music: MusicData) -> void:
	if music == null or music.base == null:
		return
	_sting.stream = music.base
	_sting.volume_db = _level_target
	_sting.play()


func ambience() -> AudioStream:
	return _ambience.stream


func play_ambience(ambience: AudioStream) -> void:
	if ambience == null:
		stop_ambience()
		return
	if _ambience.stream == ambience and _ambience.playing:
		return
	_ambience.stream = ambience
	_ambience.play()


func stop_ambience() -> void:
	_ambience.stop()
	_ambience.stream = null


func muffle(seconds: float) -> void:
	_muffle_left = maxf(_muffle_left, seconds)


func duck_music(seconds: float) -> void:
	_duck_left = maxf(_duck_left, seconds)


func _apply_mix() -> void:
	for bus_name: StringName in MIX_LEVELS:
		var volume: int = Settings.master_volume if bus_name == &"Master" else (Settings.music_volume if bus_name == &"Music" else Settings.effects_volume)
		var index: int = AudioServer.get_bus_index(bus_name)
		var level: float = MIX_LEVELS[bus_name] + linear_to_db(float(volume) / Settings.VOLUME_STEPS) if volume > 0 else SILENT_DB
		AudioServer.set_bus_mute(index, volume == 0)
		if not is_equal_approx(AudioServer.get_bus_volume_db(index), level):
			AudioServer.set_bus_volume_db(index, level)


func _process(delta: float) -> void:
	_apply_mix()
	if not _music_paused:
		_muffle_left = maxf(_muffle_left - delta, 0.0)
		_duck_left = maxf(_duck_left - delta, 0.0)
		_dip_elapsed += delta
		_level_db = move_toward(_level_db, _level_target, absf(MIX.combat_db) * delta / MIX.level_glide_seconds)
	for bus_name in MUFFLED_BUSES:
		AudioServer.set_bus_effect_enabled(AudioServer.get_bus_index(bus_name), 0, _muffle_left > 0.0)
	AudioServer.set_bus_effect_enabled(AudioServer.get_bus_index(&"Music"), 0, _muffle_left > 0.0 or _duck_left > 0.0)
	if _music_paused:
		return
	_fade_time = minf(_fade_time + delta, MUSIC_CROSSFADE)
	var progress: float = _fade_time / MUSIC_CROSSFADE
	_music.volume_linear = progress if _current_music != null else 0.0
	_outgoing.volume_linear = _outgoing_gain * (1.0 - progress)
	if progress >= 1.0 and _outgoing.stream != null:
		_outgoing.stop()
		_outgoing.stream = null
	if _music_stream == null:
		return
	var step: float = absf(SILENT_DB) * delta / MUSIC_LAYER_FADE
	for i in _music_stream.stream_count:
		_layer_db[i] = move_toward(_layer_db[i], _layer_target[i], step)
		_music_stream.set_sync_stream_volume(i, _layer_db[i] + music_offset_db() - (8.0 if _duck_left > 0.0 else 0.0))
