class_name OrreryCrank
extends Interactable
## Door 015: one of the three cranks on the desk. Using it turns two rings of the orrery one step.

@export var index := 0
const NAMES := ["inner and middle", "middle and outer", "outer and inner"]

func room() -> OrreryRoom:
	return get_parent() as OrreryRoom

func prompt_text() -> String:
	return "" if room().solved() else "Turn the crank (%s rings)" % NAMES[index]

func use(_player: Player) -> void:
	room().turn(index)
