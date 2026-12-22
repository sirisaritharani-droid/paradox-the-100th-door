class_name CoatOnHook
extends Interactable
## Door 013: the long white coat on the back of the inner door, there once the lamp is on.
## Reading it files the evidence and opens the way on.

func prompt_text() -> String:
	return "Look at the coat" if visible else ""

func use(_player: Player) -> void:
	Audio.sfx("paper", -6.0, 0.7)
	EventBus.open_document.emit("evidence_coat")
	Journal.add("evidence_coat")
	if not GameState.has_flag(CoatRoom.OPEN):
		Narrative.think("It is your size. Exactly.")
		GameState.set_flag(CoatRoom.OPEN)
