class_name SagaPractice
extends RefCounted

enum Step { HUB, BRIEFING, FIGHT, RESULT, DONE }

var step: Step = Step.HUB
var won: bool = false
var profile: StoryCampaign = StoryCampaign.create(StoryCampaign.CAMPAIGN.names[0], 0, 0, 0, 0, 1)


func _init() -> void:
	profile.owned_blasters.append(StoryCampaign.CAMPAIGN.blasters[0].id)


func inspect() -> void:
	if step == Step.HUB:
		step = Step.BRIEFING


func start() -> bool:
	if step == Step.BRIEFING or (step == Step.RESULT and not won):
		step = Step.FIGHT
		return true
	return false


func finish(success: bool) -> void:
	if step == Step.FIGHT:
		won = success
		step = Step.RESULT


func next() -> void:
	if step == Step.RESULT and won:
		step = Step.DONE
