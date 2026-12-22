class_name PaleWall
extends Node3D
## A pale panel in the wall of a room. When its flag is set it sinks into the floor and shows the white room behind it.
## The white room is the prototype's way out, and moves on each time a new door is built.

@export var flag := ""
@export var delay := 0.5
const DROP := 2.4

func _ready() -> void:
	if GameState.has_flag(flag):
		position.y -= DROP
	EventBus.flag_set.connect(_on_flag)

func _on_flag(f: String) -> void:
	if f != flag:
		return
	var t := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_interval(delay)
	t.tween_callback(func(): Audio.at("panel_slide", global_position, 0.0))
	t.tween_property(self, "position:y", position.y - DROP, 3.0)
