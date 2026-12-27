class_name SeesawSpot
extends Interactable
## Door 032: a pan, or the bell where a pebble is named.

@export var side := 1

func room() -> SeesawRoom:
	return get_parent() as SeesawRoom

func prompt_text() -> String:
	var r := room()
	if r.busy() or r.held < 0:
		return ""
	return "Name it the heavy one" if side == SeesawRoom.BELL else "Put it in the pan"

func use(_player: Player) -> void:
	room().tap_spot(side)
