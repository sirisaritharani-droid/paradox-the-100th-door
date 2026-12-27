class_name RollingKnob
extends Interactable
## Door 030: the knob that lets the stone go.

func board() -> RollingBoard:
	return get_parent() as RollingBoard

func prompt_text() -> String:
	return "" if board().busy() else "Roll"

func use(_player: Player) -> void:
	board().roll()
