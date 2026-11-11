extends TestCase

const DUEL_CONFIG_PATH: String = "res://data/balance/combat_config.tres"
const OPERATION_CONFIGS: Array[String] = ["res://data/balance/infiltration_config.tres", "res://data/balance/blaster_ops_config.tres"]
const FROZEN: Dictionary = {
	"parry_window": 0.20,
	"parry_lockout": 0.4,
	"perfect_parry_window": 0.08,
	"flow:wrath_taken": 0.85,
	"flow:wrath_dealt": 1.2,
}


func test_operations_read_the_duel_config() -> void:
	for path in OPERATION_CONFIGS:
		var config: Resource = load(path)
		assert_eq(config.duel_config.resource_path, DUEL_CONFIG_PATH, path)


func test_duel_values_read_by_the_operations_are_frozen() -> void:
	for path in OPERATION_CONFIGS:
		var duel_config: CombatConfig = load(path).duel_config
		for property in FROZEN:
			assert_eq(duel_config.get_indexed(NodePath(property)), FROZEN[property], "%s %s" % [path, property])
