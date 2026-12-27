class_name SeesawPebble
extends Interactable
## Door 032: one of the nine pebbles.

@export var index := 0

func room() -> SeesawRoom:
	return get_parent() as SeesawRoom

func prompt_text() -> String:
	var r := room()
	if r.busy():
		return ""
	if r.where[index] != SeesawRoom.SHELF:
		return "Back to the shelf"
	return "Put it down" if r.held == index else "Pick up the pebble"

func use(_player: Player) -> void:
	room().tap_pebble(index)
