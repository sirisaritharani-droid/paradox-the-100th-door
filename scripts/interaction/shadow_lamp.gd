class_name ShadowLamp
extends Interactable
## The lamp on its stand. Using it opens the assist view, for players who would rather use buttons than walk and turn things.

func prompt_text() -> String:
	return "" if GameState.has_flag(ShadowRoom.SOLVED) else prompt

func use(_player: Player) -> void:
	EventBus.open_shadow.emit(get_parent())
