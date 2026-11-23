class_name SagaChapter
extends Resource

const NO_POINTS: PackedInt32Array = [0, 0, 0]

@export var id: StringName
@export var number: int = 1
@export var title_key: String
@export var aurora: Array[SagaBeat] = []
@export var eclipse: Array[SagaBeat] = []
@export var attribute_points: PackedInt32Array = NO_POINTS
@export var milestone: bool = false
@export var music: MusicData


func beats(path: int) -> Array[SagaBeat]:
	return eclipse if path == 1 else aurora
