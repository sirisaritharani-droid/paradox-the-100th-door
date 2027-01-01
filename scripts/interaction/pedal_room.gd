class_name PedalRoom
extends PuzzleRoom
## Door 098: the floor drawn on the far wall. Children: Block<cell> (each with Up and Down), Rabbit, Arrow0-3, Undo, Again.

const SOLVED := "basket_reached"
const CELL := 0.38
const CENTRE := Vector3(0, 1.75, -5.9)
const NAMES := ["up", "right", "down", "left"]
const MILESTONES := [[1, "pedal_one"], [2, "pedal_two"]]

func solved_flag() -> String:
	return SOLVED

func make(data: Array) -> PuzzleState:
	return PedalFloor.new(data)

static func spot(cell: int) -> Vector3:
	return CENTRE + Vector3((cell % PedalFloor.SIDE - 2.5) * CELL, (2.5 - cell / PedalFloor.SIDE) * CELL, 0)

func dress() -> void:
	var floor_state: PedalFloor = puzzle
	for shape in 2:
		for cell in floor_state.blocks(shape):
			var up: bool = floor_state.now.up == shape
			(get_node("Block%d/Up" % cell) as Node3D).visible = up
			(get_node("Block%d/Down" % cell) as Node3D).visible = not up
	(get_node("Rabbit") as Node3D).position = spot(int(floor_state.now.at)) + Vector3(0, 0, 0.09)
	for milestone in MILESTONES:
		if floor_state.now.changes >= milestone[0] and not done():
			GameState.set_flag(milestone[1])

func tap_prompt(what: String) -> String:
	var dir := int(what.right(1))
	return ("Hop " if (puzzle as PedalFloor).beside(dir) >= 0 else "No way ") + NAMES[dir]

func tap(what: String) -> void:
	var before: int = puzzle.now.up
	if puzzle.apply(int(what.right(1))):
		Audio.sfx("pedal_clunk" if puzzle.now.up != before else "hop", -8.0)

# --- Show me the next step (StepHelp) ---
func milestones() -> Array:
	return MILESTONES.map(func(m): return m[1])

func tap_for(move: Variant) -> Dictionary:
	return {"say": "Hop %s." % NAMES[int(move)], "what": "arrow%d" % int(move)}
