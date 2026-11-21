class_name ProtagonistPortraitView
extends Control

const PORTRAIT: ProtagonistPortrait = preload("res://data/story/protagonist_portrait.tres")
const PALETTE_SHADER: Shader = preload("res://presentation/fighters/fighter_material.gdshader")
const LAYERS: int = 4

var _layers: Array[TextureRect] = []
var _material: ShaderMaterial = ShaderMaterial.new()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_material.shader = PALETTE_SHADER
	for index in LAYERS:
		var layer: TextureRect = TextureRect.new()
		layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		layer.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.material = _material
		add_child(layer)
		_layers.append(layer)


func show_campaign(campaign: StoryCampaign) -> void:
	var data: CampaignData = StoryCampaign.CAMPAIGN
	var hair: String = data.hair_styles[clampi(campaign.hair, 0, data.hair_styles.size() - 1)]
	var beard: String = data.beard_styles[clampi(campaign.beard, 0, data.beard_styles.size() - 1)]
	show_look(campaign.appearance(), hair, beard)


func show_look(outfit: CostumeData, hair: String, beard: String) -> void:
	_material.set_shader_parameter(&"palette", outfit.colors)
	_layers[0].texture = PORTRAIT.base
	_layers[1].texture = PORTRAIT.beard_texture(outfit, beard)
	_layers[2].texture = PORTRAIT.outfit_texture(outfit)
	_layers[3].texture = PORTRAIT.hair_texture(outfit, hair)


func layer_textures() -> Array[Texture2D]:
	var textures: Array[Texture2D] = []
	for layer in _layers:
		textures.append(layer.texture)
	return textures
