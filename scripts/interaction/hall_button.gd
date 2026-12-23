class_name HallButton
extends Interactable
## Door 020: a button under the booth monitor. `by` 1 shows the hall one click further ahead, 0 shows it as it is now.

@export var by := 1

func use(_player: Player) -> void:
	(get_parent() as SecurityHall).preview(by)
