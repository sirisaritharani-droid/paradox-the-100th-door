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

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	return {"say": "Enter the code on the keypad.", "at": self} if goal == "flag:" + flag else {}
