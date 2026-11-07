class_name EndlessOpsRoom
extends Resource

enum Kind { COMBAT, ELITE, REST, EVENT, BOSS }

@export var id: StringName
@export var name_key: String
@export var kind: Kind
@export var icon: Texture2D
@export var enemies: Array[BlasterOpsEnemyData] = []
@export var phases: Array[BlasterOpsPhaseData] = []
@export var heal: float = 0.0
@export var pool: Array[BlasterOpsEnemyData] = []
@export var waves: int = 0
@export var wave_size: int = 3
@export var wave_growth: float = 0.5
@export var wave_cap: int = 6
