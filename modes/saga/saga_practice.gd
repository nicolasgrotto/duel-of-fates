class_name SagaPractice
extends RefCounted

enum Step { INSPECT, EQUIP, RESUME, FIGHT, DONE }

var step: Step = Step.INSPECT
var profile: StoryCampaign = StoryCampaign.create(StoryCampaign.CAMPAIGN.names[0], 0, 0, 0, 0, 1)


func _init() -> void:
	profile.owned_blasters.append(StoryCampaign.CAMPAIGN.blasters[0].id)


func inspect() -> void:
	if step == Step.INSPECT:
		step = Step.EQUIP


func equipment_changed() -> void:
	if step == Step.EQUIP and profile.blaster_equipped():
		step = Step.RESUME


func resume() -> void:
	if step == Step.RESUME:
		step = Step.FIGHT


func finish(won: bool) -> void:
	if step == Step.FIGHT:
		step = Step.DONE if won else Step.RESUME
