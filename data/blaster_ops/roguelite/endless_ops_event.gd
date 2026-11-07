class_name EndlessOpsEvent
extends Resource

enum Kind { RECRUIT, POWER, BLOOD_PACT, DEPOT, SPRING, TRAINING }

@export var id: StringName
@export var name_key: String
@export var description_key: String
@export var icon: Texture2D
@export var kind: Kind
@export var amount: float = 0.0
@export var levels: int = 0
@export var allies: Array[BlasterOpsAllyData] = []
@export var powers: Array[BlasterOpsPowerData] = []
