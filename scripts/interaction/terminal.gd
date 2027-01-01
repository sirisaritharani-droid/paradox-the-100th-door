class_name Terminal
extends Interactable
## A computer. Everything it says comes from data/terminals/<id>.json.

@export var id := "lab"
@export var screen_text := ""

func _ready() -> void:
	EventBus.flag_set.connect(func(_f): _update())
	_update()

func _update() -> void:
	var on := GameState.has_flag("power_on")
	$Screen/Glow.visible = on
	$Screen/Text.visible = on
	$Screen.material_override = load("res://assets/materials/screen_%s.tres" % ("on" if on else "off"))

func use(_player: Player) -> void:
	EventBus.open_terminal.emit(self)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	var mine: Array = {"lab": ["flag:lab_login", "flag:door_001_unlocked"], "relay": ["flag:relay_solved"]}.get(id, [])
	return {"say": "Use the terminal.", "at": self} if goal in mine else {}
