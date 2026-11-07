extends Node

const ROUTES: Resource = preload("res://data/audio/screen_music.tres")

var _scene: Node
var _result: Node
var _selection_list: MenuList


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().node_added.connect(_on_node_added)


func _exit_tree() -> void:
	_disconnect_selection()
	get_tree().node_added.disconnect(_on_node_added)


func _process(_delta: float) -> void:
	var current: Node = get_tree().current_scene
	if current != _scene:
		_disconnect_selection()
		_scene = current
		_result = null
		if is_instance_valid(_scene):
			_apply_scene(_scene)
	var paused: bool = get_tree().paused and not is_instance_valid(_result)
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
	AudioDirector.stop_ambience()
	if ROUTES.local_music_scenes.has(path):
		AudioDirector.stop_music()
		return
	if ROUTES.screens.has(path):
		AudioDirector.play_music(ROUTES.screens[path] as MusicData)
		AudioDirector.set_music_intensity(0.0)
	if path == ROUTES.selection_scene:
		_selection_list = _find_menu(scene)
		if _selection_list != null:
			_selection_list.highlighted.connect(_on_highlighted)
			_on_highlighted(_selection_list.current_id())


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
	AudioDirector.play_music(ROUTES.results[key] as MusicData)
	AudioDirector.set_music_intensity(0.65)


func _find_menu(node: Node) -> MenuList:
	if node is MenuList:
		return node as MenuList
	for child in node.get_children():
		var found: MenuList = _find_menu(child)
		if found != null:
			return found
	return null


func _on_highlighted(id: StringName) -> void:
	if not is_instance_valid(_scene) or _scene != get_tree().current_scene or _scene.scene_file_path != ROUTES.selection_scene:
		return
	if not CharacterRoster.IDS.has(id):
		return
	var character: CharacterData = load(CharacterRoster.PATH % [id, id]) as CharacterData
	var key: StringName = &"eclipse" if character.path == CharacterData.Path.ECLIPSE else &"aurora"
	AudioDirector.play_music(ROUTES.selection[key] as MusicData)


func _disconnect_selection() -> void:
	if is_instance_valid(_selection_list) and _selection_list.highlighted.is_connected(_on_highlighted):
		_selection_list.highlighted.disconnect(_on_highlighted)
	_selection_list = null
