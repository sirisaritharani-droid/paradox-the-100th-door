class_name ShadowMark
extends Interactable
## A mark on the floor where the lamp can stand. Using it slides the lamp there.

@export var along := 0
@export var away := 0

func prompt_text() -> String:
	var room := get_parent() as ShadowRoom
	return "" if GameState.has_flag(ShadowRoom.SOLVED) or room.puzzle.lamp == Vector2i(along, away) else "Move the lamp here"

func use(_player: Player) -> void:
	(get_parent() as ShadowRoom).move_lamp(Vector2i(along, away))
