class_name SunGate
extends Interactable
## Door 021: the stone gate with a round hollow. Set the clay sun in it and the gate sinks into the floor.
## Children: Stone (a Node3D holding the slab, its body and the carving) with Stone/SetSun, the sun once it is in the hollow.

const ENTERED := "door_021_entered"
const OPEN := "door_022_open"

@onready var stone: Node3D = $Stone

func _ready() -> void:
	$Stone/SetSun.visible = false
	if GameState.has_flag(OPEN):
		stone.visible = false
		disable_collision()

func prompt_text() -> String:
	if GameState.has_flag(OPEN):
		return ""
	return "Set the sun in the gate" if Inventory.has("clay_sun") else "Look at the gate"

func use(_player: Player) -> void:
	GameState.set_flag(ENTERED)
	if not Inventory.has("clay_sun"):
		Narrative.think("A round hollow, about as wide as my hand.")
		return
	Inventory.remove("clay_sun")
	$Stone/SetSun.visible = true
	Audio.at("clay_lift", global_position, -4.0, 0.8)
	disable_collision()
	GameState.set_flag(OPEN)
	var t := create_tween()
	t.tween_interval(0.8)
	t.tween_callback(func():
		Audio.at("gate_grind", global_position, -2.0)
		Narrative.say("eva_021"))
	t.tween_property(stone, "position:y", -3.6, 2.4).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func(): stone.visible = false)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	return {"say": "Set the sun in the gate.", "at": self} if goal == "flag:" + OPEN and Inventory.has("clay_sun") else {}
