class_name MirrorStone
extends Interactable
## Door 040: one of the mirrors. Tapping it chooses it; then one of its stops is tapped.

@export var index := 0

func room() -> GuardianRoom:
	return get_parent().get_parent() as GuardianRoom

func prompt_text() -> String:
	if not room().playing():
		return ""
	return "Chosen: tap a stop" if room().chosen == index else "Choose this mirror"

func use(_player: Player) -> void:
	room().choose(index)
