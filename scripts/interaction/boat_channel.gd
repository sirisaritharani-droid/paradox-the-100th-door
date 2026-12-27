class_name BoatChannel
extends Interactable
## Door 025: the head of the channel, where the boat goes in.

func prompt_text() -> String:
	return "Put the boat in the water" if Inventory.has("paper_boat") else ""

func use(_player: Player) -> void:
	(get_parent() as BoatRun).launch()
