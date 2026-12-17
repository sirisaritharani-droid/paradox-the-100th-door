class_name SeaPipe
extends Node3D
## The sea, coming out of the intake pipe in Door 005. It loops from the pipe, gets louder as the
## player nears it, and is silent anywhere outside the tunnel (walls do not block sound, so the room is checked).

@export var inside := AABB(Vector3(-7.2, 0.0, -27.0), Vector3(5.4, 3.0, 4.8))   ## the tunnel
@export var loudness := -6.0
var _player: Node3D
var _sound := AudioStreamPlayer3D.new()
var _level := 0.0

func _ready() -> void:
	var stream: AudioStreamOggVorbis = load("res://assets/audio/ambient/sea.ogg")
	stream.loop = true
	_sound.stream = stream
	_sound.bus = "Ambience"
	_sound.unit_size = 2.0
	_sound.max_distance = 9.0
	_sound.volume_db = -80.0
	add_child(_sound)
	_sound.play()
	_player = get_tree().get_first_node_in_group("player")

func _process(delta: float) -> void:
	var here := _player != null and inside.has_point(_player.global_position + Vector3.UP)
	_level = move_toward(_level, 1.0 if here else 0.0, delta / 1.5)
	_sound.volume_db = lerpf(-80.0, loudness, _level)
