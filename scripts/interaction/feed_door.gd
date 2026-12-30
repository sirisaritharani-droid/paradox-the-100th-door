class_name FeedDoor
extends Interactable
## The far door of a long scary room (Doors 043 and 049). It is never locked, and it comes out where the passage
## began, facing the way out.

@export var done := "feed_passed"      ## the flag going through it sets
@export var sigh := ""                 ## a sound on the way through, if any

var _going := false

func prompt_text() -> String:
	return "" if _going else "Go through the far door"

func use(player: Player) -> void:
	_going = true
	GameState.cutscene = true
	Audio.at("far_door", global_position + Vector3.UP, -4.0, 1.2)
	if sigh != "":
		Audio.at(sigh, global_position + Vector3.UP, -4.0)
	await SceneManager.fade_out(Color.BLACK, 0.8)
	var room: Node3D = get_parent().get_parent()
	player.global_position = room.to_global(Vector3(0.0, 0.05, -2.0))
	player.velocity = Vector3.ZERO
	player.rotation.y = room.global_rotation.y + PI
	player.pitch = 0.0
	GameState.set_flag(done)
	await SceneManager.fade_in(0.8)
	GameState.cutscene = false
	_going = false
