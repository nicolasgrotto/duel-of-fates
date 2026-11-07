extends Node

var _passed: int = 0
var _failed: int = 0


func _ready() -> void:
	SaveService.path = "user://capture_progress.cfg"
	await get_tree().process_frame
	_test_intensity()
	_check(AudioMusicPolicy.result_key(0, true, false) == &"victory", "Local victory cue")
	_check(AudioMusicPolicy.result_key(1, true, false) == &"defeat", "Local defeat cue")
	_check(AudioMusicPolicy.result_key(1, false, false) == &"victory", "Spectator and two player neutral result cue")
	_check(AudioMusicPolicy.result_key(0, true, true) == &"arcade_final", "Arcade completion overrides victory cue")
	_test_stems()
	_test_menu_continuity()
	await _test_transitions()
	_test_muffle_and_mix()
	print("Audio tests: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func _check(condition: bool, label: String) -> void:
	if condition:
		_passed += 1
	else:
		_failed += 1
		push_error(label)


func _test_intensity() -> void:
	var normal: PackedFloat32Array = AudioMusicPolicy.layer_levels(AudioMusicPolicy.intensity(1.0))
	var low: PackedFloat32Array = AudioMusicPolicy.layer_levels(AudioMusicPolicy.intensity(0.25))
	var climax: PackedFloat32Array = AudioMusicPolicy.layer_levels(AudioMusicPolicy.intensity(0.0))
	_check(normal[0] == 0.0 and normal[1] == -60.0 and normal[2] == -60.0, "Full health keeps only base audible")
	_check(low[1] == 0.0 and low[2] > -60.0 and low[2] < -3.0, "Low health opens percussion and part of tension")
	_check(climax[1] == 0.0 and climax[2] == -3.0, "Climax opens both layers")
	_check(AudioMusicPolicy.intensity(1.0, 1.0) == 1.0, "Boss floor opens climax at full health")
	_check(AudioMusicPolicy.intensity(-1.0) == 1.0 and AudioMusicPolicy.intensity(2.0) == 0.0, "Health input is clamped")
	_check(AudioMusicPolicy.layer_levels(-2.0) == normal and AudioMusicPolicy.layer_levels(4.0) == climax, "Intensity input is clamped")


func _test_stems() -> void:
	var names: PackedStringArray = ["opening", "menu", "select_aurora", "select_eclipse", "arena_industrial", "arena_sacred", "arena_boss", "victory", "defeat", "arcade_final"]
	for name in names:
		var music: MusicData = load("res://data/audio/%s_music.tres" % name) as MusicData
		var one_shot: bool = name in ["victory", "defeat"]
		var length: float = music.base.get_length()
		_check(absf(music.percussion.get_length() - length) < 1.0 / 44100.0 and absf(music.tension.get_length() - length) < 1.0 / 44100.0, name + " stems align to one sample")
		_check((music.base as AudioStreamOggVorbis).loop != one_shot and (music.percussion as AudioStreamOggVorbis).loop != one_shot and (music.tension as AudioStreamOggVorbis).loop != one_shot, name + " loop flags")
	var routes: Resource = load("res://data/audio/screen_music.tres")
	_check(routes.screens["res://screens/select/character_select.tscn"] == routes.screens["res://screens/menu/main_menu.tscn"], "Selection shares menu music")
	_check(routes.local_music_scenes.has("res://screens/infiltration/infiltration_screen.tscn"), "Local Operations music excludes global playback")


func _test_transitions() -> void:
	var menu: MusicData = load("res://data/audio/menu_music.tres") as MusicData
	var aurora: MusicData = load("res://data/audio/select_aurora_music.tres") as MusicData
	var eclipse: MusicData = load("res://data/audio/select_eclipse_music.tres") as MusicData
	AudioDirector.play_music(menu)
	await get_tree().process_frame
	AudioDirector._process(1.0)
	var stream_before: AudioStream = AudioDirector._music.stream
	AudioDirector.play_music(menu)
	_check(AudioDirector._music.stream == stream_before, "Same track does not restart")
	for i in 20:
		AudioDirector.play_music(aurora if i % 2 == 0 else eclipse)
		await get_tree().process_frame
		AudioDirector._process(0.05)
		_check(_playing_count() <= 2, "Rapid transitions keep at most two voices")
	AudioDirector._process(1.0)
	_check(AudioDirector._outgoing.stream == null and AudioDirector._current_music == eclipse, "Crossfade releases old track and keeps last request")
	AudioDirector.set_music_paused(true)
	var time_before: float = AudioDirector._fade_time
	AudioDirector._process(0.5)
	_check(AudioDirector._fade_time == time_before and AudioDirector._music.stream_paused, "Pause freezes music and transition")
	AudioDirector.set_music_paused(false)
	AudioDirector.stop_music()
	AudioDirector._process(1.0)
	_check(_playing_count() == 0 and AudioDirector._music.stream == null and AudioDirector._outgoing.stream == null, "Stop releases both tracks")


func _test_menu_continuity() -> void:
	var music: MusicData = load("res://data/audio/menu_music.tres") as MusicData
	AudioDirector.play_music(music)
	var stream_before: AudioStream = AudioDirector._music.stream
	var observer: Node = AudioDirector.get_child(AudioDirector.get_child_count() - 1)
	for path: String in ["res://screens/select/character_select.tscn", "res://screens/story/story_new.tscn", "res://screens/menu/main_menu.tscn"]:
		var scene: Node = Node.new()
		scene.scene_file_path = path
		observer.call("_apply_scene", scene)
		_check(AudioDirector._current_music == music and AudioDirector._music.stream == stream_before, "Preparation preserves menu playback: " + path)
		scene.free()


func _playing_count() -> int:
	return int(AudioDirector._music.playing) + int(AudioDirector._outgoing.playing)


func _test_muffle_and_mix() -> void:
	AudioDirector.muffle(1.0)
	AudioDirector.duck_music(1.5)
	AudioDirector._process(0.0)
	for bus: StringName in [&"Effects", &"Ambience", &"Music"]:
		_check(AudioServer.is_bus_effect_enabled(AudioServer.get_bus_index(bus), 0), "Muffle affects " + String(bus))
	_check(AudioServer.get_bus_effect_count(AudioServer.get_bus_index(&"Blades")) == 0, "Blades stay clear during muffle")
	AudioDirector._process(2.0)
	_check(not AudioServer.is_bus_effect_enabled(AudioServer.get_bus_index(&"Music"), 0), "Muffle releases")
	var previous: int = Settings.music_volume
	Settings.music_volume = 0
	AudioDirector._process(0.0)
	_check(AudioServer.is_bus_mute(AudioServer.get_bus_index(&"Music")), "Zero music volume is silent")
	Settings.music_volume = previous
	Settings.apply()
	AudioDirector._process(0.0)
	_check(absf(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(&"Music")) - (-8.0 + linear_to_db(float(previous) / 10.0))) < 0.001, "Nominal mix survives applying Settings")
	_check(AudioServer.get_bus_effect(AudioServer.get_bus_index(&"Master"), 0) is AudioEffectHardLimiter, "Master protects summed voices")
	_check(absf(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(&"Ambience")) - (-20.0 + linear_to_db(float(Settings.effects_volume) / 10.0))) < 0.001, "Ambience stays behind music at its quieter nominal level")
