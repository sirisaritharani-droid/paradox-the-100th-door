class_name LiftButton
extends Interactable
## One of the two buttons on the lift. Its parent is the Lift.

@export var step := 1     ## 1 up, -1 down

func prompt_text() -> String:
	var lift := get_parent() as Lift
	if lift.riding:
		return ""
	if lift.can_go(step):
		return "Go up" if step > 0 else "Go down"
	return "The lift is still" if step > 0 and lift.level() == 0 else ""

func use(player: Player) -> void:
	var lift := get_parent() as Lift
	if lift.can_go(step):
		lift.ride(player, step)
	elif step > 0 and lift.level() == 0:
		Audio.at("door_locked", global_position, -6.0)
		Narrative.think("It has no power.")
