class_name RollingPiece
extends Interactable
## Door 030: one of the loose ramps, or the bridge.

@export var index := 0

func board() -> RollingBoard:
	return get_parent() as RollingBoard

func prompt_text() -> String:
	var r := board()
	if r.busy():
		return ""
	if r.at_cell[index] != null:
		return "Take it back"
	var what := "bridge" if r.puzzle.tray[index] == "B" else "ramp"
	return "Put the %s back" % what if r.held == index else "Pick up the %s" % what

func use(_player: Player) -> void:
	board().tap_piece(index)
