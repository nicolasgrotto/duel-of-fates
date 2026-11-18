class_name SagaDuel
extends DuelMode

signal finished(won: bool)
signal exit_requested

var original: DuelMode
var profile: StoryCampaign
var _reported: bool = false


func _init(delegate: DuelMode, protagonist: StoryCampaign) -> void:
	original = delegate
	profile = protagonist


func build_setup() -> DuelSetup:
	_reported = false
	var setup: DuelSetup = original.build_setup()
	if profile == null or original is StoryMode:
		return setup
	var hero: CharacterData = profile.protagonist()
	setup.characters[0] = hero
	setup.costumes[0] = hero.costumes[0]
	setup.blade_colors[0] = hero.blade_colors[0]
	if original is HuntMode:
		setup.difficulty = difficulty(profile.difficulty_id(0))
	return setup


func required_resources() -> PackedStringArray:
	return original.required_resources()


func create_objective(dummy: DummyController) -> DuelObjective:
	return original.create_objective(dummy)


func create_replay_objective() -> DuelObjective:
	return original.create_replay_objective()


func create_ai(data: AiDifficultyData, ai_profile: AiProfileData, ai_seed: int) -> AiController:
	return original.create_ai(data, ai_profile, ai_seed)


func start() -> void:
	SceneRouter.change(&"duel", {"mode": self, "embedded": true, "leave": request_exit})


func finish(winner: int, _sim: MatchSimulation, _seconds: float) -> void:
	if _reported:
		return
	_reported = true
	var won: bool = winner == 0
	if original is HuntMode:
		won = won and (original as HuntMode).tracker.condition_met()
	elif original is LessonMode:
		won = (original as LessonMode).tracker.done
	finished.emit(won)


func request_exit() -> void:
	if not _reported:
		_reported = true
		exit_requested.emit()
