extends RefCounted

const KIND_NAMES: Array[String] = [
	"SAGA_UI_KIND_DIALOGUE", "SAGA_UI_KIND_INFILTRATION", "SAGA_UI_KIND_INCURSION", "SAGA_UI_KIND_SPACE", "SAGA_UI_KIND_SIDE",
	"SAGA_UI_KIND_DUEL", "SAGA_UI_KIND_HUNT", "SAGA_UI_KIND_CHOICE", "SAGA_UI_KIND_CUTSCENE",
]
const KIND_CODES: Array[String] = [
	"SAGA_UI_CODE_DIALOGUE", "SAGA_UI_CODE_INFILTRATION", "SAGA_UI_CODE_INCURSION", "SAGA_UI_CODE_SPACE", "SAGA_UI_CODE_SIDE",
	"SAGA_UI_CODE_DUEL", "SAGA_UI_CODE_HUNT", "SAGA_UI_CODE_CHOICE", "SAGA_UI_CODE_CUTSCENE",
]
const STORY_KINDS: Array[SagaBeat.Kind] = [SagaBeat.Kind.DIALOGUE, SagaBeat.Kind.CHOICE, SagaBeat.Kind.CUTSCENE]
const KIND_WINS: Array[String] = [
	"SAGA_UI_WIN_DIALOGUE", "SAGA_UI_WIN_INFILTRATION", "SAGA_UI_WIN_INCURSION", "SAGA_UI_WIN_SPACE", "SAGA_UI_WIN_SIDE",
	"SAGA_UI_WIN_DUEL", "SAGA_UI_WIN_HUNT", "SAGA_UI_WIN_CHOICE", "SAGA_UI_WIN_CUTSCENE",
]

var progress: SagaProgress


func _init(state: SagaProgress) -> void:
	progress = state


func kind_name(kind: int) -> String:
	return tr(KIND_NAMES[kind])


func kind_code(kind: int) -> String:
	return tr(KIND_CODES[kind])


func win_condition(beat: SagaBeat) -> String:
	var hunt: HuntData = beat.payload as HuntData
	if beat.kind == SagaBeat.Kind.HUNT and hunt != null and hunt.condition != null and not hunt.condition.description_key.is_empty():
		return tr(hunt.condition.description_key)
	return tr(KIND_WINS[beat.kind])


func equipment(profile: StoryCampaign) -> String:
	if profile == null:
		return ""
	var weapon: String = tr(profile.blaster_data().name_key if profile.blaster_equipped() else "OPS_WEAPON_BLADE")
	return tr("SAGA_UI_GEAR").format({"weapon": weapon, "powers": profile.equipped_powers().size()})


func reward(beat: SagaBeat) -> String:
	var chapter: SagaChapter = progress.chapter()
	if beat.has_ground_reward() and chapter != null and not String(chapter.id) in progress.rewarded:
		return tr("SAGA_UI_REWARD_SKILL").format({"points": StoryCampaign.CAMPAIGN.skill_points_win})
	return tr("SAGA_UI_REWARD_PROGRESS")


func chapters() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for entry in progress.map():
		var states: Array = entry["beats"].map(func(beat: Dictionary) -> StringName: return beat["state"])
		var row: Dictionary = {"number": entry["number"], "title": tr(entry["title_key"]), "milestone": entry["milestone"], "beats": entry["beats"]}
		if not states.has(&"locked") and not states.has(&"current"):
			row["state"] = &"done"
			row["note"] = tr("SAGA_UI_CHAPTER_DONE")
		elif states.has(&"current"):
			row["state"] = &"current"
			row["note"] = tr("SAGA_UI_CHAPTER_CURRENT").format({"index": states.find(&"current") + 1, "total": states.size()})
		else:
			row["state"] = &"locked"
			row["note"] = tr("SAGA_UI_CHAPTER_LOCKED").format({"number": int(entry["number"]) - 1})
		if entry["milestone"]:
			row["note"] += " · " + tr("SAGA_UI_MILESTONE")
		rows.append(row)
	return rows


func current_beats() -> Array[SagaBeat]:
	var chapter: SagaChapter = progress.chapter()
	if chapter == null:
		return []
	return chapter.beats(progress.profile.path if progress.profile != null else 0)


func brief(beat: SagaBeat) -> String:
	var text: String = tr(beat.brief_key)
	var held: Dictionary = progress.flags()
	for flag in beat.brief_notes:
		if held.has(flag):
			text += " " + tr(beat.brief_notes[flag])
	return text


func beat_card(index: int) -> Dictionary:
	var beats: Array[SagaBeat] = current_beats()
	if index < 0 or index >= beats.size():
		return {}
	var beat: SagaBeat = beats[index]
	var state: StringName = &"done" if index < progress.beat_index else (&"current" if index == progress.beat_index else &"locked")
	var heading: String = tr("SAGA_UI_NEXT") if state == &"current" else tr("SAGA_UI_INSPECT").format({"index": index + 1, "total": beats.size()})
	var card: Dictionary = {"heading": heading, "title": tr(beat.title_key), "kind": kind_name(beat.kind), "state": state, "brief": "", "facts": PackedStringArray(), "reward": ""}
	match state:
		&"done":
			card["brief"] = tr("SAGA_UI_DONE_BEAT")
		&"locked":
			card["brief"] = tr("SAGA_UI_LOCKED_BEAT")
		_:
			card["brief"] = brief(beat)
			var facts: PackedStringArray = [tr("SAGA_UI_WIN").format({"text": win_condition(beat)})]
			if not beat.kind in STORY_KINDS:
				facts.append(equipment(progress.profile))
			card["facts"] = facts
			card["reward"] = reward(beat)
	return card


func options(beat: SagaBeat) -> Array[Dictionary]:
	var lines: Array[Dictionary] = []
	var choice: SagaChoice = beat.payload as SagaChoice
	if choice == null:
		return lines
	for option in choice.options:
		var open: bool = progress.option_available(option)
		lines.append({"id": option.id, "title": tr(option.title_key), "available": open, "detail": tr(option.response_key) if open else tr("SAGA_UI_REQUIRES")})
	return lines


func ending_title() -> String:
	var path: int = progress.profile.path if progress.profile != null else 0
	for beat in progress.data.chapters.back().beats(path):
		var endings: SagaEndingSet = beat.payload as SagaEndingSet
		var ending: SagaEnding = endings.pick(path, progress.flags()) if endings != null else null
		if ending != null:
			return tr(ending.title_key)
	return tr("SAGA_CHAPTER_CLEARED")


func epilogue() -> PackedStringArray:
	var lines: PackedStringArray = []
	for chapter in progress.data.chapters:
		for beat in chapter.beats(progress.profile.path if progress.profile != null else 0):
			if beat.kind != SagaBeat.Kind.CHOICE or not progress.choices.has(beat.id):
				continue
			var option: SagaOption = (beat.payload as SagaChoice).find(progress.choices[beat.id])
			if option != null:
				lines.append("%s · %s" % [tr(beat.title_key), tr(option.title_key)])
	return lines


func equipment_rows(profile: StoryCampaign) -> Array[Dictionary]:
	if profile == null:
		return []
	var weapon: String = tr(profile.blaster_data().name_key if profile.blaster_equipped() else "OPS_WEAPON_BLADE")
	return [
		{"id": &"story_attributes", "title": tr("STORY_ATTRIBUTES_TITLE"), "detail": tr("SAGA_UI_EQUIP_ATTRIBUTES").format({"points": profile.free_points})},
		{"id": &"story_powers", "title": tr("STORY_POWERS"), "detail": tr("SAGA_UI_EQUIP_POWERS").format({"count": profile.equipped_powers().size(), "points": profile.skill_points})},
		{"id": &"story_arsenal", "title": tr("ARSENAL_TITLE"), "detail": tr("SAGA_UI_EQUIP_ARSENAL").format({"weapon": weapon})},
		{"id": &"hangar", "title": tr("SPACE_HANGAR_TITLE"), "detail": tr("SAGA_UI_EQUIP_HANGAR")},
	]
