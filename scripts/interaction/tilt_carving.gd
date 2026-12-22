class_name TiltCarving
extends Interactable
## Door 014: the carving underneath the board. It can be read once the marble is home.

func prompt_text() -> String:
	return "Read the carving underneath" if GameState.has_flag(TiltRoom.SOLVED) else ""

func use(_player: Player) -> void:
	Audio.sfx("paper", -6.0, 0.8)
	EventBus.open_document.emit("evidence_marble")
	Journal.add("evidence_marble")
