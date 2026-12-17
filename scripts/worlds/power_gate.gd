class_name PowerGate
extends Node3D
## The gate at the end of the near corridor. It has a motor and no power until the breakers are balanced.

@export var flag := "breakers_solved"
const LIFT := 2.75

func _ready() -> void:
	if GameState.has_flag(flag):
		position.y += LIFT
		_open_up()
	EventBus.flag_set.connect(_on_flag)

func _on_flag(f: String) -> void:
	if f != flag:
		return
	_open_up()
	Audio.at("door_open", global_position + Vector3.UP, 2.0)
	create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).tween_property(self, "position:y", position.y + LIFT, 3.2)

func _open_up() -> void:
	for shape in find_children("*", "CollisionShape3D", true, false):
		shape.set_deferred("disabled", true)
