extends Node

class RefinoMode extends SpectateMode:
	func build_setup() -> DuelSetup:
		var duel: DuelSetup = super.build_setup()
		duel.match_seed = 9501
		return duel

var blades: AudioEffectRecord
var duel_screen: Node2D
var previous_active: Array[bool] = [false, false]

func _ready() -> void:
	seed(9501)
	var music_index: int = AudioServer.get_bus_index(&"Music")
	print("AT95_MUSIC_DB ", AudioServer.get_bus_volume_db(music_index))
	AudioServer.set_bus_mute(music_index, true)
	var index: int = AudioServer.get_bus_index(&"Blades")
	blades = AudioEffectRecord.new()
	blades.format = AudioStreamWAV.FORMAT_16_BITS
	AudioServer.add_bus_effect(index, blades)
	blades.set_recording_active(true)
	var screen: Node2D = preload("res://screens/duel/duel_screen.tscn").instantiate()
	add_child(screen)
	screen.open({"mode": RefinoMode.new(), "embedded": true})
	print("AT95_ARENA ", screen.setup.arena.resource_path)
	screen._runner.combat_event.connect(_log_event)
	duel_screen = screen
	screen._runner.ticked.connect(_log_swings)

func _log_swings() -> void:
	for i in duel_screen.sim.fighters.size():
		var fighter: FighterState = duel_screen.sim.fighters[i]
		var active: bool = fighter.is_active()
		if active and not previous_active[i] and fighter.move != null and fighter.move.is_blade():
			print("AT95_EVENT ", Engine.get_process_frames() / 30.0, " swing")
		previous_active[i] = active

func _log_event(event: CombatEvent) -> void:
	if event.type in [CombatEvent.Type.BLOCK, CombatEvent.Type.HIT, CombatEvent.Type.PARRY, CombatEvent.Type.CLASH]:
		print("AT95_EVENT ", Engine.get_process_frames() / 30.0, " ", event.type_name())

func _process(_delta: float) -> void:
	if Engine.get_process_frames() >= 1020:
		blades.set_recording_active(false)
		var path: String = ProjectSettings.globalize_path("res://.preview/at95_final/blades.wav")
		print("AT95_BLADE_RECORD ", blades.get_recording().save_to_wav(path))
		get_tree().quit()
