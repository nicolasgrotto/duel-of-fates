class_name BlasterOpsArenaData
extends InfiltrationMapData

@export var covers: Array[BlasterOpsCoverData] = []
@export var cover_atlas: Texture2D
@export var enemies_alerted: bool = true
@export var secret_cache: Vector2i = Vector2i(-1, -1)
@export var secret_room: Rect2i = Rect2i()
