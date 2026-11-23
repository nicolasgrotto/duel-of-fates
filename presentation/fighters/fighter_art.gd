class_name FighterArt
extends Resource

@export var pixels_per_unit: float = 4.0
@export var textures: Dictionary = {}
@export var normals: Dictionary = {}
@export var pivots: Dictionary = {}
@export var dims: Dictionary = {}
@export var cloths: Array = []
@export var default_parts: PackedStringArray
@export var base_art: FighterArt
@export var body_frames: BodyFrameSet
@export var costume_frames: Dictionary = {}
@export var drawn_body: bool = true
@export var drawn_head: bool = true
@export var eye_halo: bool = true

var _canvas_textures: Dictionary = {}


func frames_for(look: CostumeData) -> BodyFrameSet:
	if look != null and costume_frames.has(look.id):
		return costume_frames[look.id] as BodyFrameSet
	return body_frames


func identity() -> FighterArt:
	return base_art.identity() if base_art != null else self


func has_part(part: String) -> bool:
	return textures.has(part)


func canvas_texture(part: String) -> CanvasTexture:
	if not _canvas_textures.has(part):
		var texture: CanvasTexture = CanvasTexture.new()
		texture.diffuse_texture = textures[part]
		texture.normal_texture = normals[part]
		_canvas_textures[part] = texture
	return _canvas_textures[part]


func pivot(part: String) -> Vector2:
	return pivots.get(part, Vector2.ZERO)


func dim(key: String) -> float:
	return dims.get(key, 0.0)
