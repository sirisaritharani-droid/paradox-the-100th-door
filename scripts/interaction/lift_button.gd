class_name LiftButton
extends Interactable
## The button on the lift. Its parent is the Lift.

func prompt_text() -> String:
	var lift := get_parent() as Lift
	if lift.riding:
		return ""
	if not GameState.has_flag(Lift.OPENS):
		return "The lift is still"
	return "Go down" if lift.position.y > 1.0 else "Go up"

func use(player: Player) -> void:
	if not GameState.has_flag(Lift.OPENS):
		Audio.at("door_locked", global_position, -6.0)
		Narrative.think("It has no power.")
		return
	(get_parent() as Lift).ride(player)
