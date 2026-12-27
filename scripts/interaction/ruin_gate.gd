class_name RuinGate
extends Interactable
## The stone in an arch of World 2. It goes down when the player uses it, once that door's eye is lit.
## Using it sets door_0XX_entered. Children: Stone (the slab and its body).

@export var number := 22

func open_flag() -> String:
	return "door_%03d_open" % number

func entered_flag() -> String:
	return "door_%03d_entered" % number

func _ready() -> void:
	if GameState.has_flag(entered_flag()):
		$Stone.visible = false
		disable_collision()

func prompt_text() -> String:
	if GameState.has_flag(entered_flag()):
		return ""
	return "Open Door %03d" % number if GameState.has_flag(open_flag()) else "Sealed"

func use(_player: Player) -> void:
	if not GameState.has_flag(open_flag()):
		Audio.at("door_locked", global_position, -6.0)
		Narrative.think("The eye above it is dark.")
		return
	GameState.set_flag(entered_flag())
	disable_collision()
	Audio.at("gate_grind", global_position, -4.0)
	var t := create_tween()
	t.tween_property($Stone, "position:y", -3.6, 1.6).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func(): $Stone.visible = false)
