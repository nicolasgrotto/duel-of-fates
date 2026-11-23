extends RefCounted

const ANCHORS: Array[StringName] = [&"neck", &"eye", &"shoulder_front", &"shoulder_back"]
const SCREEN: PackedScene = preload("res://screens/duel/duel_screen.tscn")
const Controller := preload("res://tools/inspect/capture/scripted_controller.gd")
const Sets := preload("res://tools/inspect/capture/sets.gd")
const Lights := preload("res://tools/inspect/capture/lights.gd")
const RIVAL: StringName = &"shadow"
const SETTLE_TICKS: int = 40
const RIG_FRAME: String = "rig"
const EFFECT_SEED_STRIDE: int = 1000
const OVERLAY_BONES: PackedStringArray = ["shoulder_front", "shoulder_back", "hand_front", "hand_back"]


class StageMode extends DuelMode:
	var hero: CharacterData
	var rival: CharacterData
	var stage_arena: ArenaData
	var seed_value: int = 0
	var costume: int = 0
	var ai: bool = false
	var finishing: bool = false

	func build_setup() -> DuelSetup:
		var result: DuelSetup = DuelSetup.new()
		result.characters = [hero, rival]
		result.costumes = [hero.costumes[clampi(costume, 0, hero.costumes.size() - 1)], rival.costumes[0]]
		result.blade_colors = [hero.blade_colors[0], rival.blade_colors[0]]
		var kind: DuelSetup.ControllerKind = DuelSetup.ControllerKind.AI if ai else DuelSetup.ControllerKind.DUMMY
		result.controllers = [kind, kind]
		result.rules = MatchRules.new()
		result.rules.round_intro = false
		result.rules.fighter_intros = false
		result.rules.endless = not finishing
		if finishing:
			result.rules.rounds_to_win = 1
		result.arena = stage_arena
		result.difficulty = Settings.difficulty_data()
		result.match_seed = seed_value
		return result


var tree: SceneTree
var light: String
var seed_value: int
var costume: int = 0
var screen: Node
var screen_size: String = ""
var record_layers: bool = false
var record_leftovers: bool = false
var record_blade: bool = false
var hero: Controller
var rival: Controller
var _seeded_effects: int = 0


func _init(scene_tree: SceneTree, light_name: String, seed_number: int) -> void:
	tree = scene_tree
	light = light_name
	seed_value = seed_number


func open(hero_id: StringName, distance: float, ai: bool = false, finishing: bool = false, rival_id: StringName = RIVAL) -> void:
	seed(seed_value)
	_seeded_effects = 0
	if not tree.node_added.is_connected(_seed_effect):
		tree.node_added.connect(_seed_effect)
	var mode: StageMode = StageMode.new()
	mode.ai = ai
	mode.finishing = finishing
	mode.hero = Sets.character(hero_id)
	mode.rival = CharacterRoster.character(rival_id)
	mode.stage_arena = Lights.arena(light)
	mode.seed_value = seed_value
	mode.costume = costume
	screen = SCREEN.instantiate()
	tree.root.add_child(screen)
	screen.open({"mode": mode})
	Lights.apply(screen, light)
	screen._runner.set_process(false)
	hero = Controller.new()
	rival = Controller.new()
	if not ai:
		var scripted: Array[FighterController] = [hero, rival]
		use_controllers(scripted)
	screen.sim.restage()
	while screen.sim.phase != MatchSimulation.Phase.FIGHT:
		screen._runner.step_once()
	screen.sim.fighters[0].x = -distance
	screen.sim.fighters[1].x = distance
	screen.sim.fighters[0].facing = 1
	screen.sim.fighters[1].facing = -1
	screen._runner.alpha = 1.0
	for view: FighterView in screen._views:
		view.snap()
	var camera: CameraRig = screen._camera
	camera.setup(screen.sim, screen.EFFECTS)
	camera.set_process(false)
	_follow()
	for i in SETTLE_TICKS:
		await tick()


func use_controllers(controllers: Array[FighterController]) -> void:
	screen._runner.controllers = controllers


func close() -> void:
	if tree.node_added.is_connected(_seed_effect):
		tree.node_added.disconnect(_seed_effect)
	screen.queue_free()
	screen = null
	await tree.process_frame


func _seed_effect(node: Node) -> void:
	if not (node is DebrisLayer or node is CutMarks or node is FinisherPlayer):
		return
	_seeded_effects += 1
	(node.get("_rng") as RandomNumberGenerator).seed = seed_value * EFFECT_SEED_STRIDE + _seeded_effects


func tick() -> void:
	screen._runner.step_once()
	screen._runner.alpha = 1.0
	_follow()
	await RenderingServer.frame_post_draw


func subject() -> FighterState:
	return screen.sim.fighters[0]


func subject_view() -> FighterView:
	return screen._views[0]


func frame_name() -> String:
	var drawn: DrawnBody = subject_view().rig._drawn
	if drawn == null or not drawn.showing():
		return RIG_FRAME
	return String(drawn.frame_set.frames[drawn.current].id)


func native_size() -> Vector2i:
	var stage: PixelStage = screen._stage
	var visible: Vector2 = stage.get_viewport().get_visible_rect().size
	return Vector2i(roundi(visible.x / stage.pixel_scale), roundi(visible.y / stage.pixel_scale))


func native_image() -> Image:
	var image: Image = (screen._stage as PixelStage).viewport.get_texture().get_image()
	return image.get_region(Rect2i(_native_corner(), native_size()))


func screen_image() -> Image:
	return tree.root.get_texture().get_image()


func screen_scale() -> float:
	return (screen._stage as PixelStage).screen_pixels_per_grid_pixel()


func subject_points() -> Dictionary:
	var rig: FighterRig = subject_view().rig
	var hilt: PackedVector2Array = rig.hilt_segment()
	var points: Dictionary = {
		"feet": _native_point(rig.global_position),
		"eye": _native_point(rig.to_global(rig.eye_position())),
		"hilt_from": _native_point(hilt[0]),
		"hilt_to": _native_point(hilt[1]),
		"grip_front": _native_point(rig.to_global(rig.front_hand)),
		"grip_back": _native_point(rig.to_global(rig.back_hand)),
		"elbow_front": _native_point(rig.to_global(rig.front_elbow)),
		"elbow_back": _native_point(rig.to_global(rig.back_elbow)),
	}
	for bone: String in OVERLAY_BONES:
		points[bone] = _native_point((rig._bones[bone] as Bone2D).global_position)
	points["rig_eye"] = points["eye"]
	if rig.drawn_body_shown():
		for anchor: StringName in ANCHORS:
			points["anchor_" + anchor] = _native_point(rig.to_global(rig._drawn.anchor(anchor)))
		points["eye"] = points["anchor_eye"]
	return points


func native_to_global() -> Transform2D:
	var canvas: Transform2D = (screen._stage as PixelStage).viewport.get_canvas_transform()
	return canvas.affine_inverse() * Transform2D(0.0, Vector2(_native_corner()))


func native_to_screen() -> Transform2D:
	var stage: PixelStage = screen._stage
	var final: float = stage.get_viewport().get_final_transform().x.x
	var scale: float = stage.pixel_scale * final
	var origin: Vector2 = (stage.display_position() * final) + Vector2(_native_corner()) * scale
	return Transform2D(0.0, Vector2(scale, scale), 0.0, origin)


func native_point(point: Vector2) -> Array:
	return _native_point(point)


func native_vector(point: Vector2) -> Vector2:
	return (screen._stage as PixelStage).viewport.get_canvas_transform() * point - Vector2(_native_corner())


func _native_corner() -> Vector2i:
	return ((screen._stage as PixelStage).viewport.size - native_size()) / 2


func _native_point(point: Vector2) -> Array:
	var canvas: Transform2D = (screen._stage as PixelStage).viewport.get_canvas_transform()
	var local: Vector2 = canvas * point - Vector2(_native_corner())
	return [snappedf(local.x, 0.01), snappedf(local.y, 0.01)]


func _follow() -> void:
	var camera: CameraRig = screen._camera
	var effects: EffectsConfig = screen.EFFECTS
	var size: Vector2 = camera.get_viewport_rect().size
	var zoom: float = size.y / (effects.neutral_grid_height * effects.units_per_pixel)
	camera.zoom = Vector2(zoom, zoom)
	var ground: float = size.y * (effects.ground_screen_ratio - 0.5) / zoom
	camera.position = Vector2(subject().x, -ground - subject().y * effects.jump_follow)
