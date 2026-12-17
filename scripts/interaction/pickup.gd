class_name Pickup
extends Interactable

@export var item := ""
@export var thought := ""

func _ready() -> void:
	if Inventory.has(item):
		queue_free()

func use(_player: Player) -> void:
	Audio.sfx("pickup")
	Inventory.add(item)
	if thought != "":
		Narrative.think(thought)
	queue_free()
