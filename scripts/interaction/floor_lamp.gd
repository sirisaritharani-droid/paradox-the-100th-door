class_name FloorLamp
extends Interactable
## Door 022: one of the nine lamps. Using it presses it.

@export var index := 0

func room() -> LampRoom:
	return get_parent() as LampRoom

func prompt_text() -> String:
	if GameState.has_flag(LampRoom.SOLVED):
		return ""
	return "Put out the lamp" if room().puzzle.lit[index] else "Light the lamp"

func use(_player: Player) -> void:
	room().press(index)
