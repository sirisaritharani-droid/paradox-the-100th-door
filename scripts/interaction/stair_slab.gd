class_name StairSlab
extends Node3D
## The stone across a stair between terraces. It goes down when `flag` is set, and stays down.

@export var flag := ""

func _ready() -> void:
	if GameState.has_flag(flag):
		_open(true)
	else:
		EventBus.flag_set.connect(_on_flag)

func _on_flag(set_flag: String) -> void:
	if set_flag == flag:
		_open(false)

func _open(at_once: bool) -> void:
	for shape in find_children("*", "CollisionShape3D", true, false):
		shape.set_deferred("disabled", true)
	if at_once:
		visible = false
		return
	Audio.at("gate_grind", global_position, -4.0)
	var t := create_tween()
	t.tween_property(self, "position:y", position.y - 3.6, 2.0).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func(): visible = false)
