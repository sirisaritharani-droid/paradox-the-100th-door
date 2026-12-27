class_name PinnedSpot
extends Interactable
## Door 039: the ledge, or the empty pin. The room says what a press does.

func prompt_text() -> String:
	return (get_parent() as PinnedRoom).prompt_at(name)

func use(_player: Player) -> void:
	(get_parent() as PinnedRoom).press(name)
