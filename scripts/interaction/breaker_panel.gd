class_name BreakerPanel
extends Interactable
## The panel behind the fuse cupboard door. Opens the breaker puzzle.

@export var flag := "breakers_solved"

func prompt_text() -> String:
	return "" if GameState.has_flag(flag) else prompt

func use(_player: Player) -> void:
	EventBus.open_breakers.emit(self)

## Called by the view when the assignment is valid.
func finish() -> void:
	GameState.set_flag(flag)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	return {"say": "Open the breaker panel.", "at": self} if goal == "flag:" + flag else {}
