class_name Lift
extends Node3D
## The lift between the rings: a platform by the tower. It is always on the player's level, since riding it is the only
## way between the rings. Each ring above the first is reached once its first door is open.
## Children: the deck, its rails, its arm, Button (up) and ButtonDown.

const HEIGHT := 8.0                                  ## from one ring to the next
const OPENS := ["door_046_open", "door_051_open", "door_056_open"]    ## what lets it go up from rings 1, 2 and 3
const SECONDS := 5.0

var riding := false

## The ring it is at, 0 for the lowest.
func level() -> int:
	return clampi(roundi(position.y / HEIGHT), 0, OPENS.size())

func can_go(step: int) -> bool:
	var to := level() + step
	return to >= 0 and to <= OPENS.size() and (step < 0 or GameState.has_flag(OPENS[level()]))

func _physics_process(_delta: float) -> void:
	if riding:
		return
	var player: Player = get_tree().get_first_node_in_group("player")
	position.y = HEIGHT * clampi(roundi(player.global_position.y / HEIGHT), 0, OPENS.size())

func ride(player: Player, step: int) -> void:
	if riding or not can_go(step):
		return
	riding = true
	GameState.cutscene = true
	Audio.at("lift_ride", global_position + Vector3.UP, 0.0)
	var from := position.y
	var to := from + HEIGHT * step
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
