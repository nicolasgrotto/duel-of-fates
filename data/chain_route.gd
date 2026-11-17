class_name ChainRoute
extends Resource

enum Trigger { LIGHT, HEAVY, SPECIAL, AUTO }

@export var trigger: Trigger = Trigger.HEAVY
@export var move: MoveData
@export var own_heavy: bool = false
@export var needs_contact: bool = true
@export var leaves_gap: bool = true
@export var from_link: int = 0


func target(character: CharacterData) -> MoveData:
	return character.heavy if own_heavy else move


func opens_after(fighter: FighterState) -> bool:
	return fighter.chain_index >= from_link and (fighter.move_landed or not needs_contact)


func command() -> int:
	match trigger:
		Trigger.LIGHT:
			return Intent.Command.LIGHT
		Trigger.HEAVY:
			return Intent.Command.HEAVY
	return Intent.Command.SPECIAL


func action() -> FighterState.Action:
	match trigger:
		Trigger.LIGHT:
			return FighterState.Action.LIGHT
		Trigger.HEAVY:
			return FighterState.Action.HEAVY
	return FighterState.Action.SPECIAL
