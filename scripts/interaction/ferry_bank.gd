class_name FerryBank
extends Interactable
## Door 028: one bank of the river. Tapping the bank the boat is not at rows it there.

@export var side := 0

func room() -> FerryRoom:
	return get_parent() as FerryRoom

func prompt_text() -> String:
	var r := room()
	return "Row across" if not r.busy and not r.puzzle.solved() and r.puzzle.boat != side else ""

func use(_player: Player) -> void:
	room().row()
