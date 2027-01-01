class_name StudyRoom
extends TimeRoom
## Door 061: the Chrono Core. Take it from the shelf, set it in the stand, and go back to a study that is whole.
## Children: Shelf, Core (RoomTaps), Past (with Drawing), Present (with the fallen beam).

const TAKEN := "core_taken"
const SET := "core_set"
const SOLVED := "drawing_taken"
const CLUE := "evidence_two_of_us"

func _ready() -> void:
	stranded_z = -3.8          # the far side of the beam
	past = GameState.has_flag(SOLVED)
	super()
	_dress()

func _dress() -> void:
	(get_node("Shelf") as Node3D).visible = not GameState.has_flag(TAKEN)
	(get_node("Core/Crystal") as Node3D).visible = GameState.has_flag(SET)
	for shape: CollisionShape3D in get_node("Shelf").find_children("*", "CollisionShape3D", true, false):
		shape.disabled = GameState.has_flag(TAKEN)

func prompt_for(what: String) -> String:
	if what == "shelf":
		return "Take the core" if not GameState.has_flag(TAKEN) else ""
	if what == "drawing":
		return "Take her drawing" if past else ""
	if what == "core" and not GameState.has_flag(SET):
		return "Set the core in the stand" if GameState.has_flag(TAKEN) else ""
	return super(what)

func press(what: String) -> void:
	if prompt_for(what) == "":
		return
	if what == "shelf":
		GameState.set_flag(TAKEN)
		Audio.sfx("core_set", -10.0)
		_dress()
	elif what == "drawing":
		Audio.sfx("paper")
		GameState.set_flag(SOLVED)
		EventBus.open_document.emit(CLUE)
		Journal.add(CLUE)
	elif not GameState.has_flag(SET):
		GameState.set_flag(SET)
		Audio.sfx("core_set", -2.0)
		_dress()
	else:
		super(what)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	if not GameState.has_flag(TAKEN):
		return _tap("shelf", "Take the core.")
	if not GameState.has_flag(SET):
		return _tap("core", "Set the core in the stand.")
	return _tap("drawing", "Take her drawing.")
