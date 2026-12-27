class_name BoatStep
extends Interactable
## Door 025: the paper boat waiting on its step. Child: Paper, the boat as it sits there.

func _ready() -> void:
	if GameState.has_flag(BoatRun.TAKEN):
		$Paper.visible = false

func prompt_text() -> String:
	return "" if GameState.has_flag(BoatRun.TAKEN) else "Take the paper boat"

func use(_player: Player) -> void:
	GameState.set_flag(BoatRun.TAKEN)
	Audio.at("paper_crumple", global_position, -4.0)
	$Paper.visible = false
	Inventory.add("paper_boat")
