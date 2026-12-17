class_name RoomAmbience
extends Node3D
## A sound that belongs to one room: it fades in when the player is inside the box, and out again when they leave.
## (Walls do not stop sound in Godot, so the room is checked.) Door 006's music box.

@export var sound := "nursery"
@export var inside := AABB(Vector3(1.8, 0.0, -27.6), Vector3(5.6, 3.0, 6.0))
@export var loudness := -20.0
var _player: Node3D
var _out := AudioStreamPlayer.new()
var _level := 0.0

func _ready() -> void:
	var stream: AudioStreamOggVorbis = load("res://assets/audio/ambient/%s.ogg" % sound)
	stream.loop = true
	_out.stream = stream
	_out.bus = "Ambience"
	_out.volume_db = -80.0
	add_child(_out)
	_out.play()
	_player = get_tree().get_first_node_in_group("player")

func _process(delta: float) -> void:
	var here := _player != null and inside.has_point(_player.global_position + Vector3.UP)
	_level = move_toward(_level, 1.0 if here else 0.0, delta / 2.0)
	_out.volume_db = lerpf(-80.0, loudness, _level)
