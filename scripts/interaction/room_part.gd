class_name RoomPart
extends Node3D
## A moving part of a FinalRoom, such as the leaf of a door: what is tapped on it is answered by the room it belongs to.

func prompt_for(what: String) -> String:
	return get_parent().call("prompt_for", what)

func press(what: String) -> void:
	get_parent().call("press", what)
