class_name DrawingRoom
extends TimeRoom
## Door 075: one long drawing along the wall. Then it stops at the seventh picture; now it goes on.
## The note comes when the end has been looked at in both times, in either order.
## Children: Core, Past (EndThen, SaidThen), Present (EndNow, SaidNow).

const SOLVED := "long_drawing_seen"
const CLUE := "evidence_long_drawing"
const SIDES := {"end_then": "long_drawing_then", "end_now": "long_drawing_now"}

func _ready() -> void:
	super()
	_dress()

func _dress() -> void:
	(get_node("Past/SaidThen") as Node3D).visible = GameState.has_flag(SIDES.end_then)
	(get_node("Present/SaidNow") as Node3D).visible = GameState.has_flag(SIDES.end_now)

func prompt_for(what: String) -> String:
	if SIDES.has(what):
		return "Look at the last picture"
	return super(what)

func press(what: String) -> void:
	if not SIDES.has(what):
		super(what)
		return
	GameState.set_flag(SIDES[what])
	Audio.sfx("pencil_line", -8.0)
	_dress()
	if SIDES.values().all(func(f): return GameState.has_flag(f)):
		var first := not GameState.has_flag(SOLVED)
		GameState.set_flag(SOLVED)
		Journal.add(CLUE)
		if first or what == "end_now":
			EventBus.open_document.emit(CLUE)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	for side in SIDES:
		if not GameState.has_flag(SIDES[side]):
			return _tap(side, "Look at the last picture.")
	return _tap("end_now", "Look at the last picture.")
