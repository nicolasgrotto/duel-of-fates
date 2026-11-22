class_name SagaProgress
extends RefCounted

const FILE_NAME: String = "user://saga.cfg"
const SECTION: String = "saga"
const VERSION: int = 2

var data: SagaData
var profile: StoryCampaign
var space: SpaceProgress = SpaceProgress.new()
var chapter_index: int = 0
var beat_index: int = 0
var choices: Dictionary[StringName, StringName] = {}
var visited: PackedInt32Array = []
var rewarded: PackedStringArray = []
var file_path: String
var error: Error = OK


func _init(campaign_data: SagaData, save_path: String = FILE_NAME) -> void:
	data = campaign_data
	file_path = save_path


func read() -> void:
	var config: ConfigFile = ConfigFile.new()
	var status: Error = config.load(file_path)
	if status == ERR_FILE_NOT_FOUND:
		return
	if status != OK:
		error = status
		return
	var state: Variant = config.get_value(SECTION, "progress", {})
	if state is Dictionary:
		restore(state)
	else:
		error = ERR_FILE_CORRUPT


func open_profile(value: StoryCampaign) -> Error:
	if profile != null:
		return ERR_ALREADY_IN_USE
	profile = value
	data.apply_trees(profile)
	profile.credits += data.opening_credits
	var status: Error = save()
	if status != OK:
		profile.credits -= data.opening_credits
		profile = null
	return status


func flags() -> Dictionary:
	var result: Dictionary = {}
	for flag in data.flag_beats:
		var beat_id: StringName = data.flag_beats[flag]
		if choices.has(beat_id):
			result["%s=%s" % [flag, choices[beat_id]]] = true
	return result


func option_available(option: SagaOption) -> bool:
	return option != null and option.available(flags())


func has_progress() -> bool:
	return profile != null


func map() -> Array[Dictionary]:
	var chapters: Array[Dictionary] = []
	for index in data.chapters.size():
		var current: SagaChapter = data.chapters[index]
		var beats: Array[Dictionary] = []
		var sequence: Array[SagaBeat] = current.beats(profile.path) if profile != null else current.aurora
		for step in sequence.size():
			var state: StringName = &"locked"
			if index < chapter_index or (index == chapter_index and step < beat_index):
				state = &"done"
			elif index == chapter_index and step == beat_index:
				state = &"current"
			beats.append({"id": sequence[step].id, "kind": sequence[step].kind, "title_key": sequence[step].title_key, "state": state})
		chapters.append({"id": current.id, "number": current.number, "title_key": current.title_key, "milestone": current.milestone, "beats": beats})
	return chapters


func chapter() -> SagaChapter:
	return data.chapters[chapter_index] if chapter_index < data.chapters.size() else null


func beat() -> SagaBeat:
	var current: SagaChapter = chapter()
	if profile == null or current == null:
		return null
	var sequence: Array[SagaBeat] = current.beats(profile.path)
	return sequence[beat_index] if beat_index < sequence.size() else null


func has_finished() -> bool:
	return profile != null and chapter_index >= data.chapters.size()


func record_visit(kind: SagaBeat.Kind) -> Error:
	if kind in visited:
		return OK
	visited.append(kind)
	var status: Error = save()
	if status != OK:
		visited.remove_at(visited.size() - 1)
	return status


func advance(expected: SagaBeat, choice_id: StringName = &"", flight: SpaceMissionResult = null) -> Error:
	if expected == null or beat() != expected:
		return ERR_INVALID_PARAMETER
	var before: Dictionary = capture()
	if expected.kind == SagaBeat.Kind.CHOICE:
		var choice: SagaChoice = expected.payload as SagaChoice
		if choice == null or choice.find(choice_id) == null:
			return ERR_INVALID_PARAMETER
		choices[expected.id] = choice_id
	var current: SagaChapter = chapter()
	if expected.has_ground_reward() and not String(current.id) in rewarded:
		rewarded.append(String(current.id))
		profile.skill_points += StoryCampaign.CAMPAIGN.skill_points_win
		profile.credits += StoryCampaign.CAMPAIGN.credits_win
	if flight != null and flight.won():
		space.record(flight.mission_id, flight.ticks, flight.rating)
	beat_index += 1
	if beat_index == current.beats(profile.path).size():
		profile.free_points += current.attribute_points[profile.difficulty]
		if current.milestone:
			profile.skill_points += StoryCampaign.CAMPAIGN.skill_points_milestone
			profile.slots_open = mini(profile.slots_open + 1, StoryCampaign.SLOTS)
		chapter_index += 1
		beat_index = 0
	var status: Error = save()
	if status != OK:
		restore(before)
	return status


func closing_option() -> SagaOption:
	if not has_finished():
		return null
	var sequence: Array[SagaBeat] = data.chapters.back().beats(profile.path)
	for index in range(sequence.size() - 1, -1, -1):
		var item: SagaBeat = sequence[index]
		if item.kind == SagaBeat.Kind.CHOICE and choices.has(item.id):
			return (item.payload as SagaChoice).find(choices[item.id])
	return null


func capture() -> Dictionary:
	return {
		"version": VERSION,
		"profile": profile.to_dict() if profile != null else {},
		"chapter": chapter().id if chapter() != null else &"",
		"beat": beat().id if beat() != null else &"",
		"complete": has_finished(),
		"choices": choices.duplicate(),
		"visited": visited.duplicate(),
		"rewarded": rewarded.duplicate(),
		"space": space.capture(),
	}


func restore(state: Dictionary) -> void:
	var saved: Dictionary = state.get("profile", {})
	profile = StoryCampaign.from_dict(saved) if not saved.is_empty() else null
	if profile != null:
		data.apply_trees(profile)
	space.restore(state.get("space", {}))
	choices.assign(state.get("choices", {}))
	visited = state.get("visited", PackedInt32Array())
	rewarded = state.get("rewarded", PackedStringArray())
	chapter_index = 0
	beat_index = 0
	if profile == null:
		return
	var chapter_id: StringName = state.get("chapter", &"")
	var beat_id: StringName = state.get("beat", &"")
	if state.get("complete", false):
		chapter_index = data.chapters.size()
		return
	for index in data.chapters.size():
		if data.chapters[index].id == chapter_id:
			chapter_index = index
			break
	var sequence: Array[SagaBeat] = chapter().beats(profile.path)
	for index in sequence.size():
		if sequence[index].id == beat_id:
			beat_index = index
			break


func save() -> Error:
	if file_path.is_empty():
		error = OK
		return error
	var config: ConfigFile = ConfigFile.new()
	config.set_value(SECTION, "progress", capture())
	var temporary: String = file_path + ".tmp"
	error = config.save(temporary)
	if error == OK:
		error = DirAccess.rename_absolute(temporary, file_path)
	return error
