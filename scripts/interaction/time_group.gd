class_name TimeGroup
extends Node3D
## The "Past" or "Present" half of a World 4 room. Taps inside it are passed up to the room.

func prompt_for(what: String) -> String:
	return get_parent().call("prompt_for", what)

func press(what: String) -> void:
	get_parent().call("press", what)
