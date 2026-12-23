class_name HallPlate
extends Interactable
## Door 020: one steel plate of the security hall floor. Tapping a plate next to the player steps onto it, tapping the plate the
## player stands on waits one click. The doorway plate (cell -1, 2) steps back out of the hall.

@export var cell := Vector2i.ZERO

func hall() -> SecurityHall:
	return get_parent().get_parent() as SecurityHall

func prompt_text() -> String:
	return hall().prompt_for(cell)

func use(_player: Player) -> void:
	hall().plate_used(cell)
