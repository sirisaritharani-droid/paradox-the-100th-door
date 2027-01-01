class_name Turnstile
extends Interactable
## Door 011: the turnstile in the glass barrier. It reads a visitor badge, but only once the visitor has signed in.
## Children it uses: Pivot (the arm), Reader (its light), Blocker (the body across the gap).

const BADGE := "visitor_badge"

@onready var pivot: Node3D = $Pivot
@onready var reader: MeshInstance3D = $Reader
@onready var blocker: CollisionShape3D = $Blocker/Shape

func _ready() -> void:
	needs = "item:%s,flag:%s" % [BADGE, VisitorBook.SIGNED]
	if is_open():
		pivot.rotation.y = deg_to_rad(90.0)
		blocker.disabled = true
	_light(is_open())

func is_open() -> bool:
	return GameState.has_flag(ReceptionRoom.PASSED)

func prompt_text() -> String:
	return "" if is_open() else "Show the badge"

func denied() -> void:
	Audio.at("door_locked", global_position, -8.0)
	if not Inventory.has(BADGE):
		Narrative.think("A badge reader on the post. It wants a badge.")
	else:
		Narrative.think("A small sign by the reader: VISITORS MUST SIGN IN.")

func use(_player: Player) -> void:
	Audio.at("badge_beep", reader.global_position, -2.0)
	_light(true)
	GameState.set_flag(ReceptionRoom.PASSED)
	var t := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_interval(0.25)
	t.tween_callback(func(): Audio.at("turnstile", pivot.global_position, 0.0))
	t.tween_property(pivot, "rotation:y", deg_to_rad(90.0), 0.8)
	t.tween_callback(func(): blocker.disabled = true)

func _light(on: bool) -> void:
	reader.material_override = load("res://assets/materials/%s.tres" % ("led" if on else "emergency"))

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	return {"say": "Show your badge at the turnstile.", "at": self} if goal == "flag:" + ReceptionRoom.PASSED else {}
