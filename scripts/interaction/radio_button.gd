class_name RadioButton
extends Interactable
## Door 018: one of the four big buttons under the radio dial. `by` is how far it turns the dial (-5, -1, 1, 5).

@export var by := 1

func use(_player: Player) -> void:
	var room := get_parent() as ListeningRoom
	if room:
		room.turn(by, global_position)
