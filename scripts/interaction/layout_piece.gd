class_name LayoutPiece
extends Interactable
## A miniature in the dollhouse. Use it to pick it up, use it again to put it back. Glued ones do not move.

@export var id := ""

func _room() -> LayoutRoom:
	return get_parent() as LayoutRoom

func prompt_text() -> String:
	var room := _room()
	if room.solved():
		return ""
	if LayoutPuzzle.is_locked(id):
		return "Try the %s" % LayoutPuzzle.piece_name(id)
	if room.held == "":
		return "Pick up the %s" % LayoutPuzzle.piece_name(id)
	return "Put the %s back" % LayoutPuzzle.piece_name(id) if room.held == id else ""

func use(_player: Player) -> void:
	var room := _room()
	if LayoutPuzzle.is_locked(id):
		EventBus.puzzle_failed.emit()
		Audio.sfx("error", -10.0)
		Narrative.think("Glued down. A brass pin goes through the floor of the little house, and into the table.")
	elif room.held == id:
		room.release()
	else:
		room.hold(id)
