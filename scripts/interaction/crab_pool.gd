class_name CrabPool
extends Interactable
## The crab pool in Door 005. Opens the bucket puzzle. When it is solved the water sinks.

@export var flag := "pools_solved"
@onready var water: Node3D = $Water
const SUNK := -0.3          ## the water ends up inside the floor, so the pool is dry

func _ready() -> void:
	if GameState.has_flag(flag):
		water.position.y += SUNK
		_open_up()
	EventBus.flag_set.connect(func(f): if f == flag: _sink())

func prompt_text() -> String:
	return "" if GameState.has_flag(flag) else prompt

func use(_player: Player) -> void:
	EventBus.open_pool.emit(self)

## Called by the view when a bucket holds the right amount.
func finish() -> void:
	GameState.set_flag(flag)

## The pool is only a crosshair target until it drains. Then the key on the bottom can be reached.
func _open_up() -> void:
	for shape in $Lid.find_children("*", "CollisionShape3D", true, false):
		shape.set_deferred("disabled", true)

func _sink() -> void:
	_open_up()
	Audio.at("door_open", global_position, -10.0, 1.6)
	create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).tween_property(water, "position:y", water.position.y + SUNK, 3.0)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	return {"say": "Use the crab pool.", "at": self} if goal == "flag:" + flag else {}
