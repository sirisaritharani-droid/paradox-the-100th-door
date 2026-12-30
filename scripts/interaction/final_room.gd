class_name FinalRoom
extends Node3D
## Base for the rooms of World 5. The RoomTaps below a room ask it what to say (prompt_for) and tell it when used (press).
## A room with a board on its wall lets the player tap a little further while they are in it.

@export var far_reach := Player.REACH
var _inside := false

func prompt_for(_what: String) -> String:
	return ""

func press(_what: String) -> void:
	pass

func player() -> Player:
	return get_tree().get_first_node_in_group("player")

## Where the player is, in the room's own frame: -z goes in from the doorway.
func player_at() -> Vector3:
	return to_local(player().global_position)

func inside() -> bool:
	var at := player_at()
	return is_visible_in_tree() and at.z < 0.0 and at.z > -20.0 and absf(at.x) < 6.0

func _process(delta: float) -> void:
	var here := inside()
	if here != _inside:
		_inside = here
		player().reach = far_reach if here else Player.REACH
	if here:
		tick(delta)

## Called every frame while the player is in the room.
func tick(_delta: float) -> void:
	pass
