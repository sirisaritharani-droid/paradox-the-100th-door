class_name RollingSlot
extends Interactable
## Door 030: one place on the board.

@export var cell := Vector2i.ZERO

func board() -> RollingBoard:
	return get_parent() as RollingBoard

func prompt_text() -> String:
	var r := board()
	return "Place it here" if not r.busy() and r.held >= 0 and not r.puzzle.grid.has(cell) else ""

func use(_player: Player) -> void:
	board().tap_slot(cell)
