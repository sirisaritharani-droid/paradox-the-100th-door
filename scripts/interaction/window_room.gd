class_name WindowRoom
extends PuzzleRoom
## Door 097: the windows on the far wall. Children: Win0-8 (each with Lit), Home0-8 (the picture, each with Lit),
## Arrow0-11 (RoomTaps, numbered as the moves), Count (label), Last (RoomTap on the last window), Undo, Again.

const SOLVED := "home_lit"
const FIRST_DONE := "home_first"      ## the first picture is finished and stays finished
const CELL := 0.52
const CENTRE := Vector3(0, 1.65, -5.9)

func solved_flag() -> String:
	return SOLVED

func make(data: Array) -> PuzzleState:
	return WindowSlide.new(data)

static func spot(cell: int) -> Vector3:
	return CENTRE + Vector3((cell % 3 - 1) * CELL, (1 - cell / 3) * CELL, 0)

func _ready() -> void:
	super()
	if not done() and GameState.has_flag(FIRST_DONE):
		puzzle.advance()
		dress()

func dress() -> void:
	var goal := PuzzleState.ints(puzzle.board().goal)
	for i in 9:
		(get_node("Win%d/Lit" % i) as Node3D).visible = puzzle.now[i] == 1
		(get_node("Home%d/Lit" % i) as Node3D).visible = goal[i] == 1
	(get_node("Count") as Label3D).text = "PICTURE %d OF 2" % (puzzle.stage + 1)
	if puzzle.stage >= 1:
		GameState.set_flag(FIRST_DONE)

func prompt_for(what: String) -> String:
	if what == "last":
		return "Look in the window" if done() else ""
	return super(what)

func press(what: String) -> void:
	if what == "last":
		if done():
			Audio.sfx("paper")
			EventBus.open_document.emit("evidence_window")
			Journal.add("evidence_window")
		return
	super(what)

func tap_prompt(what: String) -> String:
	var m := int(what.trim_prefix("arrow"))
	var k := m % 3
	if m < 6:
		return "Slide the %s row %s" % [["top", "middle", "bottom"][k], "left" if m < 3 else "right"]
	return "Slide the %s column %s" % [["left", "middle", "right"][k], "up" if m < 9 else "down"]

func tap(what: String) -> void:
	puzzle.apply(int(what.trim_prefix("arrow")))
	Audio.sfx("window_slide", -10.0)

# --- Show me the next step (StepHelp) ---
func milestones() -> Array:
	return [FIRST_DONE]

func tap_for(move: Variant) -> Dictionary:
	return {"say": tap_prompt("arrow%d" % int(move)) + ".", "what": "arrow%d" % int(move)}
