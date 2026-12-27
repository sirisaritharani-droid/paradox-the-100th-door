class_name MirrorStop
extends Interactable
## Door 040: a plate in the floor where the chosen mirror can stand.

@export var number := 0      ## which of the five stops of the chosen mirror's rail

func room() -> GuardianRoom:
	return get_parent().get_parent() as GuardianRoom

func prompt_text() -> String:
	return "Slide the mirror here" if room().can_slide_to(number) else ""

func use(_player: Player) -> void:
	room().slide_to(number)
