class_name Generator
extends Interactable
## Takes the power cell and turns on the lights.

func _ready() -> void:
	$Cell.visible = GameState.has_flag("power_on")

func prompt_text() -> String:
	if GameState.has_flag("power_on"):
		return ""
	return "Insert power cell" if Inventory.has("power_cell") else "Inspect generator"

func use(_player: Player) -> void:
	$Cell.visible = true
	Audio.at("power_up", global_position, 3.0)
	GameState.cutscene = true
	await get_tree().create_timer(1.9, false).timeout
	GameState.cutscene = false
	GameState.set_flag("power_on")

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:power_on":
		return {}
	return {"say": "Put the power cell in the generator.", "at": self}
