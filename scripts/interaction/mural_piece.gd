class_name MuralPiece
extends Interactable
## Door 026: one loose piece of the mural. Using it takes it in hand, or puts it back.

@export var index := 0

func room() -> MuralRoom:
	return get_parent() as MuralRoom

func prompt_text() -> String:
	if room().puzzle.placed[index]:
		return ""
	return "Put it back" if room().held == index else "Pick up the piece"

func use(_player: Player) -> void:
	room().pick(index)
