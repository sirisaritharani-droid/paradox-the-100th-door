class_name CrayonStub
extends Interactable
## Door 036: the one very small thing in the box.

func prompt_text() -> String:
	return "" if GameState.has_flag(CrayonRoom.TAKEN) else "Take the yellow stub"

func use(_player: Player) -> void:
	(get_parent() as CrayonRoom).take()
