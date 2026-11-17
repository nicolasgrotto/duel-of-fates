class_name ChainRoute
extends Resource

enum Trigger { LIGHT, HEAVY, SPECIAL, AUTO }

@export var trigger: Trigger = Trigger.HEAVY
@export var move: MoveData
@export var own_heavy: bool = false
@export var needs_contact: bool = true
@export var leaves_gap: bool = true
@export var from_link: int = 0
@export var to_link: int = -1


func target(character: CharacterData) -> MoveData:
	return character.heavy if own_heavy else move


func opens_at(link: int) -> bool:
	return link >= from_link and (to_link < 0 or link <= to_link)
