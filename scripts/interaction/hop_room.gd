class_name HopRoom
extends PuzzleRoom
## Door 084: the court, drawn on the far wall. Children: Square0-15 (RoomTaps, each with a Lit), Marker, Undo, Again.

const SOLVED := "court_crossed"
const GAP := 0.5
const TOP := Vector3(-0.75, 2.35, -5.9)     ## the middle of the top left square

func solved_flag() -> String:
	return SOLVED

func make(data: Array) -> PuzzleState:
	return HopCourt.new(data)

static func spot(cell: int) -> Vector3:
	return TOP + Vector3((cell % HopCourt.SIDE) * GAP, -(cell / HopCourt.SIDE) * GAP, 0)

func dress() -> void:
	var court: HopCourt = puzzle
	var open: Array = [] if done() else court.targets()
	for i in 16:
		(get_node("Square%d/Lit" % i) as Node3D).visible = i in open
	(get_node("Marker") as Node3D).position = spot(court.now[0]) + Vector3(-0.13, -0.13, 0.05)

func tap_prompt(what: String) -> String:
	return "Jump here" if int(what.trim_prefix("square")) in (puzzle as HopCourt).targets() else ""

func tap(what: String) -> void:
	Audio.sfx("chalk_hop", -6.0)
	puzzle.apply(int(what.trim_prefix("square")))

# --- Show me the next step (StepHelp) ---
func tap_for(move: Variant) -> Dictionary:
	return {"say": "Jump here.", "what": "square%d" % int(move)}
