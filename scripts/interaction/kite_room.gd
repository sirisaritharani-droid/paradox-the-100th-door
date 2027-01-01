class_name KiteRoom
extends PuzzleRoom
## Door 091: the sky on the far wall. Children: Kite, Ribbon0-2, Arrow0-3 (RoomTaps), Wind0-2 (arrows: now, next, after),
## Undo, Again. Trees and the post are built in place.

const SOLVED := "kite_home"
const CELL := 0.38
const CENTRE := Vector3(0, 1.75, -5.9)
const NAMES := ["up", "right", "down", "left"]

func solved_flag() -> String:
	return SOLVED

func make(data: Array) -> PuzzleState:
	return KiteSky.new(data)

static func spot(cell: int) -> Vector3:
	return CENTRE + Vector3((cell % KiteSky.SIDE - 2.5) * CELL, (2.5 - cell / KiteSky.SIDE) * CELL, 0)

func dress() -> void:
	var sky: KiteSky = puzzle
	(get_node("Kite") as Node3D).position = spot(int(sky.now.at)) + Vector3(0, 0, 0.05)
	var ribbons := PuzzleState.ints(sky.board().ribbons)
	for i in ribbons.size():
		(get_node("Ribbon%d" % i) as Node3D).visible = not ribbons[i] in PuzzleState.ints(sky.now.got)
	for i in 3:
		(get_node("Wind%d" % i) as Node3D).rotation.z = -PI * 0.5 * sky.wind(i)

func tap_prompt(what: String) -> String:
	var dir := int(what.right(1))
	return "Move " + NAMES[dir] if (puzzle as KiteSky).can_move(dir) else "No way " + NAMES[dir]

func tap(what: String) -> void:
	if puzzle.apply(int(what.right(1))):
		Audio.sfx("kite_flap", -8.0)
		Audio.sfx("gust", -14.0)

# --- Show me the next step (StepHelp) ---
func tap_for(move: Variant) -> Dictionary:
	return {"say": "Move %s." % NAMES[int(move)], "what": "arrow%d" % int(move)}
