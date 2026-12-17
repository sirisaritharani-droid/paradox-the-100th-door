class_name Interactable
extends Node3D
## Base for everything the player can use. Put a StaticBody3D with a shape anywhere below it.

@export var prompt := "Use"
@export var needs := ""            ## condition, for example "flag:power_on" or "item:archive_card"
@export var denied_text := ""      ## what the player thinks when the condition is not met

func prompt_text() -> String:
	return prompt

func interact(player: Player) -> void:
	if needs != "" and not GameState.check(needs):
		denied()
		return
	use(player)

func denied() -> void:
	Audio.at("door_locked", global_position, -6.0)
	if denied_text != "":
		Narrative.think(denied_text)

## Override this in each object.
func use(_player: Player) -> void:
	pass

func disable_collision() -> void:
	for shape in find_children("*", "CollisionShape3D", true, false):
		shape.set_deferred("disabled", true)
