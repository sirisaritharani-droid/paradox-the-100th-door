class_name CellDoor
extends Interactable
## A cell door of World 3. It slides into the floor when used, once that door's lamp is lit. Using it sets door_0XX_entered.
## Children: the slab, its bars and its body, all of which go down together.

@export var number := 41

func open_flag() -> String:
	return "door_%03d_open" % number

func entered_flag() -> String:
	return "door_%03d_entered" % number

func _ready() -> void:
	if GameState.has_flag(entered_flag()):
		visible = false
		disable_collision()

func prompt_text() -> String:
	if GameState.has_flag(entered_flag()):
		return ""
	return "Open Door %03d" % number if GameState.has_flag(open_flag()) else "Sealed"

func use(_player: Player) -> void:
	if not GameState.has_flag(open_flag()):
		Audio.at("door_locked", global_position, -6.0)
		Narrative.think("The lamp over it is dark.")
		return
	GameState.set_flag(entered_flag())
	disable_collision()
	Audio.at("cell_open", global_position + Vector3.UP, -4.0)
	var t := create_tween()
	t.tween_property(self, "position:y", -3.6, 1.6).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func(): visible = false)
