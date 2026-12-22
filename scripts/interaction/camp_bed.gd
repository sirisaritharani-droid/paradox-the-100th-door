class_name CampBed
extends Interactable
## Door 013: the camp bed in the office, with a child's blanket. When something is standing in the doorway, it is where to hide.

func room() -> CoatRoom:
	return get_parent() as CoatRoom

func prompt_text() -> String:
	var r := room()
	if r.can_hide():
		return "Hide under the blanket"
	return "" if GameState.has_flag(CoatRoom.SEEN) else "Look at the camp bed"

func use(player: Player) -> void:
	var r := room()
	if r.can_hide():
		Audio.sfx("paper", -10.0, 0.6)
		r.hide_player(player)
	else:
		Narrative.think("A camp bed with a child's blanket. Far too small for you.")
