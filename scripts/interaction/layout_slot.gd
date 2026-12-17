class_name LayoutSlot
extends Interactable
## One cell of the dollhouse floor. With a miniature in hand, use it to set the miniature down here.

@export var cell := Vector2i.ZERO

func _room() -> LayoutRoom:
	return get_parent() as LayoutRoom

func prompt_text() -> String:
	var room := _room()
	if room.held == "" or room.solved() or room.puzzle.at(cell) != "":
		return ""
	return "Set the %s here" % LayoutPuzzle.piece_name(room.held)

func use(_player: Player) -> void:
	_room().place(cell)
