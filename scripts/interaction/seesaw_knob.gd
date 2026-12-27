class_name SeesawKnob
extends Interactable
## Door 032: lets the seesaw go.

func room() -> SeesawRoom:
	return get_parent() as SeesawRoom

func prompt_text() -> String:
	var r := room()
	if r.busy():
		return ""
	return "Weigh" if r.puzzle.can_weigh() else "No weighings left. Name a pebble at the bell"

func use(_player: Player) -> void:
	room().weigh()
