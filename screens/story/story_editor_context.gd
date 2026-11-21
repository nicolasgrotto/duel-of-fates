class_name StoryEditorContext
extends RefCounted

var campaign: StoryCampaign
var orphaned: bool = false
var _persist: Callable
var _back: Callable


func _init(params: Dictionary, fallback: StoryCampaign = null) -> void:
	orphaned = broken_link(params, "persist") or broken_link(params, "back") or (params.has("profile") and params["profile"] == null)
	campaign = params.get("profile", fallback)
	if campaign == null and not orphaned:
		campaign = StoryCampaign.current()
	_persist = params.get("persist", Callable())
	_back = params.get("back", Callable())
	if orphaned:
		abandon("story editor")


static func broken_link(params: Dictionary, key: String) -> bool:
	if not params.has(key):
		return false
	var value: Variant = params[key]
	return not (value is Callable and (value as Callable).is_valid())


static func abandon(screen: String) -> void:
	push_warning("%s lost the flow that opened it; returning to the main menu without saving" % screen)
	SceneRouter.change.call_deferred(&"menu")


func save() -> void:
	if orphaned:
		return
	if _persist.is_valid():
		_persist.call()
	else:
		campaign.save()


func leave() -> void:
	if orphaned:
		SceneRouter.change(&"menu")
	elif _back.is_valid():
		_back.call()
	else:
		SceneRouter.change(&"story_hub")
