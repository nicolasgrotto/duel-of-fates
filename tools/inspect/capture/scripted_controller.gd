extends FighterController

var command: int = 0
var held: int = 0
var move_x: int = 0


func produce(_sim: MatchSimulation, _index: int, intent: Intent) -> void:
	intent.clear()
	intent.pressed = command
	intent.held = held | command
	intent.move_x = move_x
	command = 0
