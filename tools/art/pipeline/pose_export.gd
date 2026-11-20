extends Node

const SCREEN: PackedScene = preload("res://screens/duel/duel_screen.tscn")
const RIG_LAYOUT: GDScript = preload("res://tools/art/pipeline/rig_layout.gd")
const RIVAL: StringName = &"shadow"
const SETTLE_TICKS: int = 40
const SEQUENCE_TICKS: int = 90
const REACTION_TICKS: int = 200
const REACTIONS_MODE: String = "reactions"
const COMBAT: CombatConfig = preload("res://data/balance/combat_config.tres")
const REPULSE: PowerData = preload("res://data/powers/repulse.tres")
const PULL: PowerData = preload("res://data/powers/pull.tres")
const CHOKE: PowerData = preload("res://data/powers/choke.tres")
const HIGH_FLOW: int = 10
const LOW_FLOW: int = 3


class ScriptedController extends FighterController:
	var command: int = 0
	var held: int = 0
	var move_x: int = 0

	func produce(_sim: MatchSimulation, _index: int, intent: Intent) -> void:
		intent.clear()
		intent.pressed = command
		intent.held = held | command
		intent.move_x = move_x
		command = 0


class PoseMode extends DuelMode:
	var hero: CharacterData
	var rival: CharacterData
	var costume: int = 0

	func build_setup() -> DuelSetup:
		var result: DuelSetup = DuelSetup.new()
		result.characters = [hero, rival]
		result.costumes = [hero.costumes[costume], rival.costumes[0]]
		result.controllers = [DuelSetup.ControllerKind.DUMMY, DuelSetup.ControllerKind.DUMMY]
		result.rules = MatchRules.new()
		result.rules.round_intro = false
		result.rules.fighter_intros = false
		result.rules.endless = true
		result.arena = DuelMode.ARENAS[0]
		return result


var screen: Node
var hero_controller: ScriptedController
var rival_controller: ScriptedController
var hero_id: StringName
var costume: int = 0
var folder: String
var mode_name: String = ""
var index_lines: PackedStringArray = []


func _ready() -> void:
	SaveService.path = "user://capture_progress.cfg"
	Settings.fighter_intros = false
	Settings.final_blow_replay = false
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.size() < 2:
		printerr("usage: -- <fighter id> <output folder>")
		get_tree().quit(2)
		return
	hero_id = StringName(args[0])
	folder = args[1]
	if args.size() > 2:
		costume = int(args[2])
	if args.size() > 3:
		mode_name = args[3]
	DirAccess.make_dir_recursive_absolute(folder)
	get_tree().current_scene = null
	_run.call_deferred()


func _run() -> void:
	if mode_name == REACTIONS_MODE:
		await _run_reactions()
	else:
		await _run_standard()
	var file: FileAccess = FileAccess.open(folder.path_join("poses.csv"), FileAccess.WRITE)
	file.store_string("name,category,state,phase,phase_ticks,state_ticks\n" + "\n".join(index_lines) + "\n")
	file.close()
	print("pose export done: %d poses" % index_lines.size())
	get_tree().quit()


func _run_reactions() -> void:
	await _reaction("force", 120.0, _rival_power(REPULSE, HIGH_FLOW, HIGH_FLOW), func() -> void: rival_controller.command = Intent.Command.POWER, _settled(FighterState.State.STAGGERED, 8))
	await _reaction("force_toward", 260.0, _rival_power(PULL, HIGH_FLOW, HIGH_FLOW), func() -> void: rival_controller.command = Intent.Command.POWER, _settled(FighterState.State.STAGGERED, 8))
	await _reaction("held", 60.0, _rival_power(CHOKE, HIGH_FLOW, LOW_FLOW), func() -> void:
		rival_controller.command = Intent.Command.POWER
		rival_controller.held = Intent.Command.POWER, _settled(FighterState.State.HELD, 20))
	await _reaction("shove", 30.0, Callable(), func() -> void: rival_controller.command = Intent.Command.BLOCK | Intent.Command.LIGHT, _settled(FighterState.State.STAGGERED, 6))
	await _reaction("guard_break", 60.0, func(sim: MatchSimulation) -> void: sim.fighters[0].vigor = 0.0, func() -> void:
		hero_controller.held = Intent.Command.BLOCK
		rival_controller.command = Intent.Command.HEAVY, _settled(FighterState.State.STUNNED, 10))


func _rival_power(power: PowerData, rival_level: int, hero_level: int) -> Callable:
	return func(sim: MatchSimulation) -> void:
		sim.fighters[1].powers[0] = power
		sim.fighters[1].set_flow_level(rival_level, COMBAT)
		sim.fighters[0].set_flow_level(hero_level, COMBAT)
		sim.fighters[1].flow = 100.0


func _settled(state: FighterState.State, ticks: int) -> Callable:
	return func(fighter: FighterState) -> bool: return fighter.state == state and fighter.state_ticks >= ticks


func _reaction(category: String, distance: float, prepare: Callable, start: Callable, matches: Callable) -> void:
	await _open(distance)
	if prepare.is_valid():
		prepare.call(screen.sim)
	start.call()
	for tick in REACTION_TICKS:
		_advance()
		await get_tree().process_frame
		if matches.call(screen.sim.fighters[0]):
			_unturn(screen._views[0])
			await _save(category, category)
			break
	await _close()


func _unturn(view: FighterView) -> void:
	view.set_process(false)
	view.rig.scale.x = view.fighter.character.art.dim("scale")


func _run_standard() -> void:
	await _still("idle", 420.0)
	await _still("guard", 90.0)
	await _sequence("attack", 70.0, func() -> void: hero_controller.command = Intent.Command.LIGHT, func(fighter: FighterState) -> bool: return fighter.move != null and fighter.move_phase != FighterState.Phase.NONE)
	await _sequence("defense", 90.0, func() -> void:
		hero_controller.held = Intent.Command.BLOCK
		rival_controller.command = Intent.Command.HEAVY, func(fighter: FighterState) -> bool: return fighter.state == FighterState.State.BLOCKING)
	await _sequence("hit", 60.0, func() -> void: rival_controller.command = Intent.Command.HEAVY, func(fighter: FighterState) -> bool: return fighter.state == FighterState.State.HIT or fighter.state == FighterState.State.STAGGERED)
	await _sequence("walk", 380.0, func() -> void: hero_controller.move_x = 1, func(fighter: FighterState) -> bool: return fighter.state == FighterState.State.WALKING)
	await _sequence("dodge", 120.0, func() -> void: hero_controller.command = Intent.Command.DODGE, func(fighter: FighterState) -> bool: return fighter.state == FighterState.State.DODGING)


func _open(distance: float) -> void:
	var mode: PoseMode = PoseMode.new()
	var data: CharacterData = (load(CharacterRoster.path(hero_id)) as CharacterData).duplicate()
	data.art = data.art.identity()
	mode.hero = data
	mode.costume = costume
	mode.rival = load(CharacterRoster.path(RIVAL)) as CharacterData
	screen = SCREEN.instantiate()
	get_tree().root.add_child(screen)
	screen.open({"mode": mode})
	screen._runner.set_process(false)
	hero_controller = ScriptedController.new()
	rival_controller = ScriptedController.new()
	var controllers: Array[FighterController] = [hero_controller, rival_controller]
	screen._runner.controllers = controllers
	screen.sim.restage()
	while screen.sim.phase != MatchSimulation.Phase.FIGHT:
		_advance()
	screen.sim.fighters[0].x = -distance
	screen.sim.fighters[1].x = distance
	screen.sim.fighters[0].facing = 1
	screen.sim.fighters[1].facing = -1
	for view in screen._views:
		view.snap()
	screen._camera.setup(screen.sim, screen.EFFECTS)
	for tick in SETTLE_TICKS:
		_advance()
		await get_tree().process_frame


func _close() -> void:
	screen.queue_free()
	screen = null
	await get_tree().process_frame


func _advance() -> void:
	screen._runner.step_once()
	screen._runner.alpha = 1.0


func _still(name: String, distance: float) -> void:
	await _open(distance)
	await _save(name, name)
	await _close()


func _sequence(category: String, distance: float, start: Callable, matches: Callable) -> void:
	await _open(distance)
	start.call()
	var saved: int = 0
	for tick in SEQUENCE_TICKS:
		_advance()
		await get_tree().process_frame
		if matches.call(screen.sim.fighters[0]):
			await _save("%s_%02d" % [category, saved], category)
			saved += 1
	await _close()


func _save(name: String, category: String) -> void:
	await RenderingServer.frame_post_draw
	var view: FighterView = screen._views[0]
	var stage_viewport: SubViewport = screen._stage.viewport
	var blade_shown: bool = view.blade.visible
	view.blade.visible = false
	await RenderingServer.frame_post_draw
	var image: Image = stage_viewport.get_texture().get_image()
	view.blade.visible = blade_shown
	image.save_png(folder.path_join(name + "_rig.png"))
	var layout: Dictionary = RIG_LAYOUT.collect(view.rig, stage_viewport.get_canvas_transform())
	layout["size"] = [image.get_width(), image.get_height()]
	var fighter: FighterState = screen.sim.fighters[0]
	layout["category"] = category
	layout["state"] = FighterState.State.keys()[fighter.state]
	layout["phase"] = FighterState.Phase.keys()[fighter.move_phase]
	var file: FileAccess = FileAccess.open(folder.path_join(name + "_layout.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(layout, " "))
	file.close()
	index_lines.append("%s,%s,%s,%s,%d,%d" % [name, category, layout["state"], layout["phase"], fighter.phase_ticks, fighter.state_ticks])
