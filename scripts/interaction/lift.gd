class_name Lift
extends Node3D
## The lift between the rings: a platform by the tower. It is always on the player's level, since riding it is the only
## way between the rings. It runs once the first door above is open. Children: the deck, its rails, its arm and Button.

const HEIGHT := 8.0                  ## from ring 1 to ring 2
const OPENS := "door_046_open"
const SECONDS := 5.0

var riding := false

func _physics_process(_delta: float) -> void:
	if riding:
		return
	var player: Player = get_tree().get_first_node_in_group("player")
	position.y = HEIGHT if player.global_position.y > HEIGHT * 0.5 else 0.0

func ride(player: Player) -> void:
	if riding:
		return
	riding = true
	GameState.cutscene = true
	Audio.at("lift_ride", global_position + Vector3.UP, 0.0)
	var from := position.y
	var to := HEIGHT - from
	var began := player.global_position
	var t := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	t.tween_method(func(k: float):
		position.y = lerpf(from, to, smoothstep(0.0, 1.0, k))
		var flat := began.lerp(global_position, minf(k * 5.0, 1.0))      # to the middle of the deck first
		player.global_position = Vector3(flat.x, position.y + 0.02, flat.z)
		player.velocity = Vector3.ZERO, 0.0, 1.0, SECONDS)
	await t.finished
	GameState.cutscene = false
	riding = false
