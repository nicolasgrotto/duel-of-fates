class_name StoryEditorContext
extends RefCounted

var campaign: StoryCampaign
var _persist: Callable
var _back: Callable


func _init(params: Dictionary, fallback: StoryCampaign = null) -> void:
	campaign = params.get("profile", fallback)
	if campaign == null:
		campaign = StoryCampaign.current()
	_persist = params.get("persist", Callable())
	_back = params.get("back", Callable())


func save() -> void:
	if _persist.is_valid():
		_persist.call()
	else:
		campaign.save()


func leave() -> void:
	if _back.is_valid():
		_back.call()
	else:
		SceneRouter.change(&"story_hub")
