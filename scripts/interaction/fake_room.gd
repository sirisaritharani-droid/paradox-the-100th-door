class_name FakeRoom
extends Node3D
## Door 050: four screens. Tap the one that did not happen, three times over.
## Children: Screen0..3 (FakeScreens), Tap0..3 (RoomTaps), Done0..2 (lamps) and Press_again.

const SOLVED := "fake_found"

var puzzle := FakeScene.new()

func _ready() -> void:
	if GameState.has_flag(SOLVED):
		puzzle.finish()
	_show()

func prompt_for(_what: String) -> String:
	return "" if GameState.has_flag(SOLVED) else "This one did not happen"

func press(what: String) -> void:
	if GameState.has_flag(SOLVED):
		return
	if what == "again":
		EventBus.puzzle_failed.emit()
		puzzle.reset()
		Audio.at("screen_click", global_position, -4.0)
	elif puzzle.tap(int(what)):
		Audio.at("screen_click", get_node("Screen" + what).global_position, -2.0)
		Audio.at("restore_shimmer", get_node("Screen" + what).global_position, -4.0)
		if puzzle.solved():
			GameState.set_flag(SOLVED)
	else:
		Audio.at("soft_wrong", get_node("Screen" + what).global_position, -4.0)
	_show()

func _show() -> void:
	for i in 4:
		(get_node("Screen%d" % i) as FakeScreen).show_scene("" if puzzle.solved() else puzzle.scene_on(i))
	for i in 3:
		get_node("Done%d" % i).material_override = load("res://assets/materials/prison_lamp_%s.tres" % ("on" if puzzle.turn > i else "off"))

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	var screen := puzzle.fake_screen()
	return {"say": "Tap this screen: it did not happen.", "at": StepHelp.tap_of(self, str(screen)), "key": "fake%d%s" % [puzzle.turn, puzzle.order]}
