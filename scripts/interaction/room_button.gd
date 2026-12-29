class_name RoomButton
extends Interactable
## A big button in a World 3 puzzle room: it calls press(what) on its parent. It rests once the room is solved.

@export var what := ""
@export var label := ""
@export var solved := ""

func prompt_text() -> String:
	return "" if not visible or GameState.has_flag(solved) else label

func use(_player: Player) -> void:
	get_parent().call("press", what)
