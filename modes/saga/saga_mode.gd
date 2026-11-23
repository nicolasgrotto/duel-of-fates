class_name SagaMode
extends RefCounted

const CAMPAIGN_PATH: String = "res://data/saga/campaign.tres"
const PRACTICE_LESSON_PATH: String = "res://data/saga/tutorial_hub.tres"
const MUSIC: SagaMusicData = preload("res://data/audio/saga_music.tres")

enum Page { HUB, BRIEFING, RESULT, PRACTICE, EQUIPMENT }

static var session: SagaMode

var navigate: Callable = SceneRouter.change
var running: RefCounted
var progress: SagaProgress
var practice: SagaPractice
var won: bool = false
var training: bool = false
var last_beat: SagaBeat
var _attempt: int = 0
var _checkpoint: Dictionary = {}
var _replace: bool = false


func _init(state: SagaProgress = null) -> void:
	progress = state if state != null else SagaProgress.new(campaign_data())
	if state == null:
		progress.read()


static func campaign_data() -> SagaData:
	return load(CAMPAIGN_PATH) as SagaData


static func practice_lesson() -> LessonData:
	return load(PRACTICE_LESSON_PATH) as LessonData


static func release() -> void:
	session = null


func open(page: Page = Page.HUB, focus: StringName = &"") -> void:
	session = self
	running = null
	navigate.call(&"saga_hub", {"mode": self, "page": page, "focus": focus})


func page_music(page: Page) -> MusicData:
	var beat: SagaBeat = progress.beat()
	if page == Page.BRIEFING and beat != null:
		if beat.music != null:
			return beat.music
		if beat.kind == SagaBeat.Kind.CHOICE:
			return MUSIC.choice
	var chapter: SagaChapter = progress.chapter()
	return chapter.music if chapter != null and chapter.music != null else MUSIC.hub


func page_music_intensity() -> float:
	var chapter: SagaChapter = progress.chapter()
	return MUSIC.late_intensity if chapter != null and chapter.number >= MUSIC.late_chapter else 0.0


func exit() -> void:
	release()
	navigate.call(&"menu", {"group": &"story", "focus": &"saga"})


func show_hub() -> void:
	practice = null
	_checkpoint.clear()
	open()


func begin_profile(confirmed: bool = false) -> bool:
	if progress.has_progress() and not progress.has_finished() and not confirmed:
		return false
	_replace = confirmed
	navigate.call(&"story_new", {"created": _profile_created, "back": show_hub, "title_key": "SAGA_UI_NEW_TITLE"})
	return true


func _profile_created(profile: StoryCampaign) -> void:
	var destination: SagaProgress = SagaProgress.new(progress.data, progress.file_path) if progress.has_finished() or _replace else progress
	_replace = false
	if destination.open_profile(profile) == OK:
		progress = destination
		navigate.call(&"story_attributes", {"profile": progress.profile, "persist": progress.save, "back": _after_creation})
	else:
		progress.error = destination.error
		show_hub()


func _after_creation() -> void:
	var beat: SagaBeat = progress.beat()
	if beat != null and beat.kind == SagaBeat.Kind.CUTSCENE and beat.payload is CutsceneData:
		launch()
	else:
		open(Page.EQUIPMENT, &"story_attributes")


func equipment() -> void:
	if progress.profile != null:
		open(Page.EQUIPMENT)


func edit(screen: StringName) -> void:
	navigate.call(screen, {"profile": progress.profile, "persist": progress.save, "back": open.bind(Page.EQUIPMENT, screen)})


func hangar() -> void:
	navigate.call(&"space_ships", {"panel": &"ships", "progress": progress.space, "persist": progress.save, "back": open.bind(Page.EQUIPMENT, &"hangar")})


func briefing() -> void:
	if progress.beat() != null:
		open(Page.BRIEFING)


func tutorial_available() -> bool:
	var beat: SagaBeat = progress.beat()
	return beat != null and beat.tutorial != null and not beat.kind in progress.visited


func launch(as_training: bool = false) -> void:
	var beat: SagaBeat = progress.beat()
	if beat == null or beat.kind == SagaBeat.Kind.CHOICE or (as_training and beat.tutorial == null):
		return
	if beat.kind != SagaBeat.Kind.DIALOGUE and beat.kind != SagaBeat.Kind.CUTSCENE and progress.record_visit(beat.kind) != OK:
		briefing()
		return
	_attempt += 1
	var ticket: int = _attempt
	if beat.kind == SagaBeat.Kind.DIALOGUE:
		navigate.call(&"dialogue", {"campaign": progress.profile, "encounter": filtered(beat.payload as EncounterData), "completed": _dialogue_finished.bind(ticket)})
		return
	if beat.kind == SagaBeat.Kind.CUTSCENE:
		_play_scene(beat, ticket)
		return
	var prepared: RefCounted = SagaEmbeds.prepare(beat, progress.profile, progress.space, as_training)
	var result: Callable = _finished.bind(ticket, as_training)
	var cancelled: Callable = _cancelled.bind(ticket)
	_attach(prepared, result, cancelled, ticket, as_training)


func filtered(encounter: EncounterData) -> EncounterData:
	if encounter == null:
		return null
	var flags: Dictionary = progress.flags()
	var copy: EncounterData = encounter.duplicate() as EncounterData
	var before: Array[DialogueLine] = []
	before.assign(encounter.before.filter(func(line: DialogueLine) -> bool: return line.allowed(flags)))
	var after: Array[DialogueLine] = []
	after.assign(encounter.after.filter(func(line: DialogueLine) -> bool: return line.allowed(flags)))
	copy.before = before
	copy.after = after
	return copy


func _play_scene(beat: SagaBeat, ticket: int) -> void:
	var finished: Callable = _dialogue_finished.bind(ticket)
	if beat.payload is CutsceneData:
		navigate.call(&"cutscene", {"data": beat.payload, "completed": finished, "flow": self})
	elif beat.payload is SagaEndingSet:
		var ending: SagaEnding = (beat.payload as SagaEndingSet).pick(progress.profile.path, progress.flags())
		navigate.call(&"ending", {"ending": ending.to_ending(progress.flags()), "campaign": progress.profile, "leave": finished, "music": MUSIC.epilogue(ending.path)})
	else:
		finished.call()


func choose(option: StringName) -> void:
	var beat: SagaBeat = progress.beat()
	var choice: SagaChoice = beat.payload as SagaChoice if beat != null else null
	if choice != null and not progress.option_available(choice.find(option)):
		briefing()
		return
	if beat == null or beat.kind != SagaBeat.Kind.CHOICE or progress.advance(beat, option) != OK:
		briefing()
		return
	last_beat = beat
	won = true
	training = false
	open(Page.RESULT)


func start_practice() -> void:
	practice = SagaPractice.new()
	open(Page.PRACTICE)


func practice_action(action: StringName) -> void:
	match action:
		&"practice_see":
			practice.inspect()
			open(Page.PRACTICE)
		&"practice_equip":
			navigate.call(&"story_arsenal", {"profile": practice.profile, "persist": func() -> void: pass, "back": open.bind(Page.PRACTICE)})
		&"practice_start":
			if practice.start():
				var lesson: SagaDuel = SagaDuel.new(LessonMode.new(practice_lesson()), practice.profile)
				lesson.finished.connect(_practice_finished, CONNECT_ONE_SHOT)
				lesson.exit_requested.connect(_practice_finished.bind(false), CONNECT_ONE_SHOT)
				lesson.start()
		&"practice_next":
			practice.next()
			open(Page.PRACTICE)
		&"practice_done":
			show_hub()


func _practice_finished(success: bool) -> void:
	practice.finish(success)
	open(Page.PRACTICE)


func _attach(mode: RefCounted, report: Callable, leave: Callable, ticket: int, as_training: bool) -> void:
	running = mode
	if mode is BlasterOpsMode:
		var ops: BlasterOpsMode = mode as BlasterOpsMode
		ops.finished.connect(func(result: BlasterOpsMissionResult) -> void: report.call(result.won), CONNECT_ONE_SHOT)
		ops.exit_requested.connect(leave, CONNECT_ONE_SHOT)
		ops.start()
	elif mode is InfiltrationMode:
		var infiltration: InfiltrationMode = mode as InfiltrationMode
		infiltration.infiltration_finished.connect(report, CONNECT_ONE_SHOT)
		infiltration.exit_requested.connect(leave, CONNECT_ONE_SHOT)
		infiltration.start()
	elif mode is SpaceMode:
		var flight: SpaceMode = mode as SpaceMode
		flight.finished.connect(_space_finished.bind(ticket, as_training), CONNECT_ONE_SHOT)
		flight.exit_requested.connect(leave, CONNECT_ONE_SHOT)
		flight.start()
	elif mode is SideMode:
		var side: SideMode = mode as SideMode
		side.finished.connect(_side_finished.bind(report, ticket, as_training), CONNECT_ONE_SHOT)
		side.exit_requested.connect(leave, CONNECT_ONE_SHOT)
		navigate.call(&"side_screen", {"mode": side, "checkpoint": {} if as_training else _checkpoint})
	elif mode is SagaDuel:
		var duel: SagaDuel = mode as SagaDuel
		duel.finished.connect(report, CONNECT_ONE_SHOT)
		duel.exit_requested.connect(leave, CONNECT_ONE_SHOT)
		duel.start()


func _space_finished(result: SpaceMissionResult, ticket: int, as_training: bool) -> void:
	_finished(result.won(), ticket, as_training, result)


func _side_finished(result: SideResult, report: Callable, ticket: int, as_training: bool) -> void:
	if ticket != _attempt:
		return
	if not as_training:
		_checkpoint = result.checkpoint_state
	report.call(result.won)


func _dialogue_finished(ticket: int) -> void:
	if not _apply_result(true, ticket, false):
		return
	if won and progress.beat() != null:
		briefing()
	else:
		open(Page.RESULT)


func _finished(success: bool, ticket: int, as_training: bool, flight: SpaceMissionResult = null) -> void:
	if not _apply_result(success, ticket, as_training, flight):
		return
	if as_training:
		briefing()
	else:
		open(Page.RESULT)


func _apply_result(success: bool, ticket: int, as_training: bool, flight: SpaceMissionResult = null) -> bool:
	if ticket != _attempt:
		return false
	_attempt += 1
	last_beat = progress.beat()
	training = as_training
	won = success
	if won and not training:
		won = progress.advance(last_beat, &"", flight) == OK
	return true


func _cancelled(ticket: int) -> void:
	if ticket != _attempt:
		return
	_attempt += 1
	_checkpoint.clear()
	briefing()
