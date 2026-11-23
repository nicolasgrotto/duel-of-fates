extends Node

const ROUTES: Resource = preload("res://data/audio/screen_music.tres")

var _scene: Node
var _result: Node


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().node_added.connect(_on_node_added)


func _exit_tree() -> void:
	get_tree().node_added.disconnect(_on_node_added)


func _process(_delta: float) -> void:
	var current: Node = get_tree().current_scene
	if current != _scene:
		_scene = current
		_result = null
		if is_instance_valid(_scene):
			_apply_scene(_scene)
	var paused: bool = get_tree().paused and not is_instance_valid(_result) and not _keeps_music(_scene)
	AudioDirector.set_music_paused(paused)


func _on_node_added(node: Node) -> void:
	if node.scene_file_path == ROUTES.result_scene:
		_apply_result.call_deferred(node)


func _apply_scene(scene: Node) -> void:
	var path: String = scene.scene_file_path
	if path == ROUTES.duel_scene:
		var setup: DuelSetup = scene.get("setup") as DuelSetup
		if setup != null:
			AudioDirector.play_music(scene.call("duel_music", setup) as MusicData)
			AudioDirector.play_ambience(setup.arena.ambience)
		return
	if scene.has_method("screen_ambience"):
		AudioDirector.play_ambience(scene.call("screen_ambience") as AudioStream)
	else:
		AudioDirector.stop_ambience()
	if ROUTES.local_music_scenes.has(path):
		AudioDirector.stop_music()
		return
	var own: MusicData = scene.call("screen_music") as MusicData if scene.has_method("screen_music") else null
	var music: MusicData = own if own != null else ROUTES.screens.get(path) as MusicData
	if music != null:
		AudioDirector.play_music(music)
		AudioDirector.set_music_intensity(scene.call("screen_music_intensity") if scene.has_method("screen_music_intensity") else 0.0)


func _keeps_music(scene: Node) -> bool:
	return is_instance_valid(scene) and scene.has_method("music_unpaused") and scene.call("music_unpaused")


func _apply_result(node: Node) -> void:
	if not is_instance_valid(node) or node.is_queued_for_deletion():
		return
	_result = node
	var mode: DuelMode = node.get("mode") as DuelMode
	var winner: int = 0
	var local_player: bool = false
	if is_instance_valid(_scene) and _scene.scene_file_path == ROUTES.duel_scene:
		var sim: MatchSimulation = _scene.get("sim") as MatchSimulation
		var setup: DuelSetup = _scene.get("setup") as DuelSetup
		if sim != null:
			winner = sim.match_winner
		if setup != null:
			local_player = not setup.two_players and setup.controllers[0] == DuelSetup.ControllerKind.PLAYER
	var cleared: bool = mode is ArcadeMode and (mode as ArcadeMode).cleared
	var key: StringName = AudioMusicPolicy.result_key(winner, local_player, cleared)
	AudioDirector.set_combat_music(false)
	AudioDirector.play_music(ROUTES.results[key] as MusicData)
	AudioDirector.set_music_intensity(AudioDirector.MIX.result_intensity)
