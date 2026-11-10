extends RefCounted

const SCREEN: PackedScene = preload("res://screens/duel/duel_screen.tscn")
const Controller := preload("res://tools/inspect/capture/scripted_controller.gd")
const Lights := preload("res://tools/inspect/capture/lights.gd")
const RIVAL: StringName = &"shadow"
const SETTLE_TICKS: int = 40
const RIG_FRAME: String = "rig"


class StageMode extends DuelMode:
	var hero: CharacterData
	var rival: CharacterData
	var stage_arena: ArenaData
	var seed_value: int = 0

	func build_setup() -> DuelSetup:
		var result: DuelSetup = DuelSetup.new()
		result.characters = [hero, rival]
		result.costumes = [hero.costumes[0], rival.costumes[0]]
		result.blade_colors = [hero.blade_colors[0], rival.blade_colors[0]]
		result.controllers = [DuelSetup.ControllerKind.DUMMY, DuelSetup.ControllerKind.DUMMY]
		result.rules = MatchRules.new()
		result.rules.round_intro = false
		result.rules.fighter_intros = false
		result.rules.endless = true
		result.arena = stage_arena
		result.difficulty = Settings.difficulty_data()
		result.match_seed = seed_value
		return result


var tree: SceneTree
var light: String
var seed_value: int
var screen: Node
var hero: Controller
var rival: Controller


func _init(scene_tree: SceneTree, light_name: String, seed_number: int) -> void:
	tree = scene_tree
	light = light_name
	seed_value = seed_number


func open(hero_id: StringName, distance: float) -> void:
	seed(seed_value)
	var mode: StageMode = StageMode.new()
	mode.hero = CharacterRoster.character(hero_id)
	mode.rival = CharacterRoster.character(RIVAL)
	mode.stage_arena = Lights.arena(light)
	mode.seed_value = seed_value
	screen = SCREEN.instantiate()
	tree.root.add_child(screen)
	screen.open({"mode": mode})
	Lights.apply(screen, light)
	screen._runner.set_process(false)
	hero = Controller.new()
	rival = Controller.new()
	var controllers: Array[FighterController] = [hero, rival]
	screen._runner.controllers = controllers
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


func close() -> void:
	screen.queue_free()
	screen = null
	await tree.process_frame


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
	var size: Vector2i = native_size()
	var corner: Vector2i = (Vector2i(image.get_width(), image.get_height()) - size) / 2
	return image.get_region(Rect2i(corner, size))


func _follow() -> void:
	var camera: CameraRig = screen._camera
	var effects: EffectsConfig = screen.EFFECTS
	var size: Vector2 = camera.get_viewport_rect().size
	var zoom: float = size.y / (effects.neutral_grid_height * effects.units_per_pixel)
	camera.zoom = Vector2(zoom, zoom)
	var ground: float = size.y * (effects.ground_screen_ratio - 0.5) / zoom
	camera.position = Vector2(subject().x, -ground - subject().y * effects.jump_follow)
