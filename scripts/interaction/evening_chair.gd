class_name EveningChair
extends Interactable
## Door 019: the chair across the table from the yellow coat. One tap sits the player down.

func room() -> EveningRoom:
	return get_parent() as EveningRoom

func prompt_text() -> String:
	return "" if room().sat() else "Sit down"

func use(player: Player) -> void:
	room().sit(player)
