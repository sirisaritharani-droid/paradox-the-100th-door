class_name GreatSheet
extends Interactable
## Door 040: the drawing on its stand in the middle of the Archive.

func room() -> GuardianRoom:
	return get_parent() as GuardianRoom

func prompt_text() -> String:
	return "Look at the great sheet" if GameState.has_flag(GuardianRoom.SEEN) else ""

func use(_player: Player) -> void:
	room().read_sheet()
