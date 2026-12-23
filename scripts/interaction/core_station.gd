class_name CoreStation
extends Interactable
## Door 020, part 2: one of the three things on the console in the round room: the badge reader, the hand scanner, the printer.

@export var kind := "badge"

func use(_player: Player) -> void:
	(get_parent() as SecurityCore).station_used(kind)
