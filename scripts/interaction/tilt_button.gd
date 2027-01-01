class_name TiltButton
extends Interactable
## Door 014: one of the pads on the bench. "up", "down", "left" and "right" tip the board; "reset" puts the marble back.

@export var dir := "up"

func room() -> TiltRoom:
	return get_parent() as TiltRoom

func prompt_text() -> String:
	if room().solved():
		return ""
	return "Put the marble back" if dir == "reset" else "Tip the board %s" % dir

func use(_player: Player) -> void:
	Audio.at("pickup", global_position, -16.0, 1.6)
	var r := room()
	if dir == "reset":
		EventBus.puzzle_failed.emit()
		r.reset()
	else:
		r.tip(dir)
