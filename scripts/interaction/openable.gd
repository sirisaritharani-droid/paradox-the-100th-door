class_name Openable
extends Interactable
## A locker or cabinet door that swings open once. The moving part is the child node called Pivot.

@export var flag := ""
@export var angle := 105.0

func _ready() -> void:
	if GameState.has_flag(flag):
		$Pivot.rotation.y = deg_to_rad(angle)
		disable_collision()

func prompt_text() -> String:
	return "" if GameState.has_flag(flag) else prompt

func use(_player: Player) -> void:
	GameState.set_flag(flag)
	Audio.at("latch", global_position, 0.0)
	disable_collision()
	create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).tween_property($Pivot, "rotation:y", deg_to_rad(angle), 0.9)
