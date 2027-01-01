class_name SunNiche
extends Interactable
## Door 021: the clay sun on its little stand, at a child's height. Once taken it stays taken, even after it goes into the gate.

const TAKEN := "sun_taken"

func _ready() -> void:
	if GameState.has_flag(TAKEN):
		$Sun.visible = false

func prompt_text() -> String:
	return "" if GameState.has_flag(TAKEN) else "Take the clay sun"

func use(_player: Player) -> void:
	GameState.set_flag(SunGate.ENTERED)      # before the sun, so a replay of this door starts with the sun still here
	GameState.set_flag(TAKEN)
	Audio.at("clay_lift", global_position, -2.0)
	$Sun.visible = false
	Inventory.add("clay_sun")

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal == "flag:" + SunGate.ENTERED:
		return {"say": "Walk to the arch whose eye is lit.", "at": self}
	return {"say": "Take the clay sun.", "at": self} if goal == "flag:" + TAKEN else {}
