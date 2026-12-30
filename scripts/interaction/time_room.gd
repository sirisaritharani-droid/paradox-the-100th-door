class_name TimeRoom
extends Node3D
## A room of World 4. It is "now" (its Present child) or "then" (its Past child), and tapping the core stand swaps them.
## A room is always "now" when it is loaded. Its own script adds its puzzle by overriding prompt_for and press.

signal swapped

var past := false
var stranded_z := -999.0      ## if the player is found deeper than this on loading, they are put back by the door
var _placed := false

func _ready() -> void:
	show_time()

## Draws one half, and only that half can be walked into or tapped.
func show_time() -> void:
	for pair in [["Past", past], ["Present", not past]]:
		if not has_node(pair[0]):
			continue
		var half: Node3D = get_node(pair[0])
		half.visible = pair[1]
		for shape: CollisionShape3D in half.find_children("*", "CollisionShape3D", true, false):
			shape.disabled = not pair[1]

func swap() -> void:
	past = not past
	show_time()
	Audio.sfx("time_shift", -4.0)
	swapped.emit()

func prompt_for(what: String) -> String:
	if what == "core":
		return "Come back to now" if past else "Go back"
	return ""

func press(what: String) -> void:
	if what == "core" and prompt_for(what) != "":
		swap()

func _physics_process(_delta: float) -> void:
	if _placed or not is_visible_in_tree():
		return
	_placed = true
	var player: Player = get_tree().get_first_node_in_group("player")
	if to_local(player.global_position).z < stranded_z:
		player.global_position = to_global(Vector3(0, 0.02, -0.7))

## Whether the player is in this room, and where, in its own frame.
func player_at() -> Vector3:
	return to_local((get_tree().get_first_node_in_group("player") as Node3D).global_position)
