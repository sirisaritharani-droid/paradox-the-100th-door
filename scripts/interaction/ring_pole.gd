class_name RingPole
extends Interactable
## Door 035: one of the three poles.

@export var index := 0

func room() -> RingRoom:
	return get_parent() as RingRoom

func prompt_text() -> String:
	var r := room()
	if r.busy():
		return ""
	if r.puzzle.lifted < 0:
		return "" if r.puzzle.poles[index].is_empty() else "Lift the top ring"
	return "Put it back" if r.puzzle.lifted == index else "Set the ring here"

func use(_player: Player) -> void:
	room().tap(index)
