class_name PlateRoom
extends TimeRoom
## Door 071: the toy plates. They are stacked then; the picture of how they should be is on the wall then.
## Children: Core, Past (Plate1-5 by size, Undo, Again), Present (Old1-5).

const SOLVED := "plates_stacked"
const HIGH := 0.17      ## height of one plate
const BASE := 0.55

var plates := FlipStack.new()

func _ready() -> void:
	if GameState.has_flag(SOLVED):
		plates.finish()
	super()
	_dress()

static func spot(i: int) -> Vector3:
	return Vector3(0, BASE + HIGH * i, -3.5)

func _dress() -> void:
	for i in 5:
		(get_node("Past/Plate%d" % plates.stack[i]) as Node3D).position = spot(i)
		(get_node("Present/Old%d" % plates.stack[i]) as Node3D).position = spot(i)

func prompt_for(what: String) -> String:
	var done := GameState.has_flag(SOLVED)
	if what.begins_with("plate"):
		return "Flip from here up" if not done and plates.can_flip(plates.stack.find(int(what.right(1)))) else ""
	if what == "undo":
		return "" if done or not plates.can_undo() else "Undo"
	if what == "again":
		return "" if done or not plates.can_undo() else "Start again"
	return super(what)

func press(what: String) -> void:
	if prompt_for(what) == "":
		return
	if what == "core":
		super(what)
		return
	if what == "undo":
		plates.undo()
	elif what == "again":
		EventBus.puzzle_failed.emit()
		plates.again()
	else:
		plates.flip(plates.stack.find(int(what.right(1))))
	Audio.sfx("plate_clack", -8.0)
	_dress()
	if plates.solved():
		GameState.set_flag(SOLVED)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	var way := plates.shortest()
	if way.is_empty():
		return {}
	return _tap("plate%d" % plates.stack[way[0]], "Flip from this plate up.", "plates%s" % [plates.stack])
