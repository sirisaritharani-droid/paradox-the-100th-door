class_name SlideCell
extends Interactable
## Door 023: one cell of the tray, in front of the stones, so a tap always lands on a cell.

@export var cell := Vector2i.ZERO

func room() -> SlideRoom:
	return get_parent() as SlideRoom

func prompt_text() -> String:
	var r := room()
	if r.puzzle.solved():
		return ""
	var there := r.puzzle.block_at(cell)
	if there != -1:
		return "Let go of the stone" if there == r.chosen else "Choose the stone"
	if r.chosen != -1 and r.puzzle.step_to(r.chosen, cell) != Vector2i.ZERO:
		return "Slide it here"
	return ""

func use(_player: Player) -> void:
	room().tap(cell)
