class_name Inspect
extends Interactable
## Something to look at that only gives the player a thought.

@export_multiline var text := ""

func use(_player: Player) -> void:
	Narrative.think(text)
