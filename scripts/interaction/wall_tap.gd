class_name WallTap
extends Interactable
## Door 038: a whole picture wall. Where on it the player points is worked out by the room.

@export var copy := false

func room() -> WallsRoom:
	return get_parent().get_parent() as WallsRoom

func prompt_text() -> String:
	return "" if GameState.has_flag(WallsRoom.DONE) else "Point at this"

func use(player: Player) -> void:
	room().tap(player, copy)
