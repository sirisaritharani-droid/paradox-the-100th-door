class_name TapBoard
extends Node3D
## A tilted board of RoomTaps that belongs to a room further up: passes their questions and taps on to it.

func prompt_for(what: String) -> String:
	return get_parent().call("prompt_for", what)

func press(what: String) -> void:
	get_parent().call("press", what)
