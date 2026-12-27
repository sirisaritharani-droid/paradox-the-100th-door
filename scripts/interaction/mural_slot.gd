class_name MuralSlot
extends Interactable
## Door 026: one empty place on the wall.

@export var index := 0

func room() -> MuralRoom:
	return get_parent() as MuralRoom

func prompt_text() -> String:
	return "Set it here" if room().held >= 0 else ""

func use(_player: Player) -> void:
	room().put_in(index)
