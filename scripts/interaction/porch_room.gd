class_name PorchRoom
extends TimeRoom
## Door 070: one coat. Take the picture then; find it on the stool now.
## Children: Core, Past (Coat, Camera), Present (Photo).

const TAKEN := "photo_taken"
const SOLVED := "photo_found"
const CLUE := "evidence_one_coat"

func show_time() -> void:
	super()
	(get_node("Present/Photo") as Node3D).visible = GameState.has_flag(TAKEN)

func prompt_for(what: String) -> String:
	if what == "camera":
		return "Take a photograph" if not GameState.has_flag(TAKEN) else ""
	if what == "photo":
		return "Look at the photograph" if GameState.has_flag(TAKEN) else ""
	return super(what)

func press(what: String) -> void:
	if prompt_for(what) == "":
		return
	if what == "camera":
		GameState.set_flag(TAKEN)
		Audio.sfx("camera_shutter", -4.0)
	elif what == "photo":
		Audio.sfx("paper")
		GameState.set_flag(SOLVED)
		Journal.add(CLUE)
		EventBus.open_document.emit(CLUE)
	else:
		super(what)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	if not GameState.has_flag(TAKEN):
		return _tap("camera", "Take a photograph.")
	return _tap("photo", "Look at the photograph.")
