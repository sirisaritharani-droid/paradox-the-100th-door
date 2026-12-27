class_name StrokePoint
extends Interactable
## Door 034: one point of the house.

@export var index := 0

func drawing() -> StrokeFloor:
	return get_parent() as StrokeFloor

func prompt_text() -> String:
	return drawing().prompt_for(index)

func use(_player: Player) -> void:
	drawing().tap(index)
