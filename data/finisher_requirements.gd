class_name FinisherRequirements
extends Resource

enum Approach { ANY, FRONT, BACK }
enum VictimStance { ANY, GROUNDED, AIRBORNE }

const BLADE_HANDS_DUAL: int = 2
const BLADE_HANDS_OTHER: int = 1
const HANDS: int = 2

@export var killer_weapons: Array[WeaponData.Kind] = []
@export var killer_sidearms: Array[WeaponData.Sidearm] = []
@export var killer_free_hands: int = 0
@export var victim_weapons: Array[WeaponData.Kind] = []
@export var move_kinds: Array[MoveData.Kind] = []
@export var approach: Approach = Approach.ANY
@export var victim_stance: VictimStance = VictimStance.ANY


static func free_hands(weapon: WeaponData) -> int:
	var blade_hands: int = BLADE_HANDS_DUAL if weapon.kind == WeaponData.Kind.DUAL else BLADE_HANDS_OTHER
	var sidearm_hands: int = 1 if weapon.sidearm == WeaponData.Sidearm.BLASTER else 0
	return maxi(HANDS - blade_hands - sidearm_hands, 0)


func accepts(killer: CharacterData, victim: CharacterData, move: MoveData) -> bool:
	if not killer_weapons.is_empty() and not killer_weapons.has(killer.weapon.kind):
		return false
	if not killer_sidearms.is_empty() and not killer_sidearms.has(killer.weapon.sidearm):
		return false
	if free_hands(killer.weapon) < killer_free_hands:
		return false
	if not accepts_victim(victim):
		return false
	return move_kinds.is_empty() or move == null or move_kinds.has(move.kind)


func accepts_victim(victim: CharacterData) -> bool:
	return victim_weapons.is_empty() or victim_weapons.has(victim.weapon.kind)
