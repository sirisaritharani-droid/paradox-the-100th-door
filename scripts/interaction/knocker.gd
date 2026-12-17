class_name Knocker
extends Interactable
## The brass knocker on the study door. Using it opens the knocking view.

func prompt_text() -> String:
	return "" if GameState.has_flag(KnockRoom.SOLVED) else "Use the knocker"

func use(_player: Player) -> void:
	EventBus.open_knock.emit(find_parent("KnockDoor"))
