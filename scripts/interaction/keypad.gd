class_name Keypad
extends Interactable

@export var code := "0000"
@export var flag := ""

func prompt_text() -> String:
	return "" if GameState.has_flag(flag) else prompt

func use(_player: Player) -> void:
	EventBus.open_keypad.emit(self)

func submit(entry: String) -> bool:
	if entry != code:
		return false
	GameState.set_flag(flag)
	return true
