class_name EndlessOpsRoom
extends Resource

enum Kind { COMBAT, ELITE, REST, EVENT, BOSS }

@export var id: StringName
@export var name_key: String
@export var kind: Kind
@export var enemies: Array[BlasterOpsEnemyData] = []
@export var phases: Array[BlasterOpsPhaseData] = []
@export var heal: float = 0.0
