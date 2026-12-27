class_name GardenFlower
extends Interactable
## Door 033: the loose flower lying in the grass.

func prompt_text() -> String:
	return "" if GameState.has_flag(GardenRoom.TAKEN) else "Pick up the flower"

func use(_player: Player) -> void:
	(get_parent() as GardenRoom).take()
