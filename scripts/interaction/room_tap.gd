class_name RoomTap
extends Interactable
## Anything to tap in a World 3 room whose words change: it asks its parent what to say and tells it when used.
## The parent has prompt_for(what) -> String and press(what).

@export var what := ""

func prompt_text() -> String:
	return get_parent().call("prompt_for", what) if visible else ""

func use(_player: Player) -> void:
	get_parent().call("press", what)
