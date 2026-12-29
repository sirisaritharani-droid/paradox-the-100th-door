class_name TwinButton
extends Interactable
## Door 042: one of the four arrows, or Start again. Its parent is the TwinRoom.

@export var dir := "up"    ## "up", "down", "left", "right" or "again"

func prompt_text() -> String:
	if GameState.has_flag(TwinRoom.SOLVED):
		return ""
	return "Start again" if dir == "again" else "Step %s" % dir

func use(_player: Player) -> void:
	(get_parent() as TwinRoom).press(dir)
