class_name WardMirror
extends Interactable
## Door 017: the mirror over the sink. With the coat, hang it over the glass.

func room() -> WardRoom:
	return get_parent() as WardRoom

func prompt_text() -> String:
	if room().covered():
		return ""
	return "Hang the coat over the mirror" if Inventory.has("lab_coat") else "Look in the mirror"

func use(player: Player) -> void:
	if room().covered():
		return
	if Inventory.has("lab_coat"):
		room().cover(player)
	else:
		Narrative.think("Your own face, a little blurred. It lags a moment behind you. Something over the glass would end it.")
