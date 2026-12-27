class_name GardenVase
extends Interactable
## Door 033: the stone vase with one stalk cut.

func prompt_text() -> String:
	if GameState.has_flag(GardenRoom.PLACED):
		return ""
	return "Put the flower in the vase" if Inventory.has("stone_flower") else "Look at the vase"

func use(_player: Player) -> void:
	if Inventory.has("stone_flower"):
		(get_parent() as GardenRoom).place()
	else:
		Narrative.think("One stalk in here has been cut. The flower is missing.")
