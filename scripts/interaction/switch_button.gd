class_name SwitchButton
extends Interactable
## Door 041: the big button. Its parent is the SwitchRoom.

func prompt_text() -> String:
	return "" if GameState.has_flag(SwitchRoom.ON) else "Press the big button"

func use(_player: Player) -> void:
	(get_parent() as SwitchRoom).press()
