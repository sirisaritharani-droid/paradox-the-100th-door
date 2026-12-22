class_name HiddenPresent
extends Interactable
## A small wrapped present on the floor of the party room in Door 009. Taking it hands its slip to the room.

@export var id := ""

func _ready() -> void:
	if PresentHunt.is_found(id):
		queue_free()

func use(_player: Player) -> void:
	var room := get_parent() as PartyRoom
	room.find_present(id)
	queue_free()
