class_name EchoRoom
extends PuzzleRoom
## Door 099: three rooms drawn in turn on the far wall. Children: Tile0-34 (each with Floor, PlateA, PlateB, GateA, GateB,
## Exit), Me, Ghost, Arrow0-3, Remember (RoomTaps), Count (label), Undo, Again.

const SOLVED := "waited_for"
const DONE := ["echo_one", "echo_two"]     ## rooms finished, which stay finished
const CELL := 0.36
const CENTRE := Vector3(0, 1.75, -5.9)
const NAMES := ["up", "right", "down", "left"]

var _open := [false, false]

func solved_flag() -> String:
	return SOLVED

func make(data: Array) -> PuzzleState:
	return EchoGrid.new(data)

func spot(cell: int) -> Vector3:
	var grid: EchoGrid = puzzle
	return CENTRE + Vector3((cell % EchoGrid.WIDE - (grid.width() - 1) * 0.5) * CELL, ((grid.height() - 1) * 0.5 - cell / EchoGrid.WIDE) * CELL, 0)

func _ready() -> void:
	super()
	if not done():
		for flag in DONE:
			if GameState.has_flag(flag):
				puzzle.advance()
		dress()

func dress() -> void:
	var grid: EchoGrid = puzzle
	var open := [false, false]
	for i in 35:
		var tile: Node3D = get_node("Tile%d" % i)
		var mark := grid.at(i)
		tile.visible = mark != "#"
		if mark == "#":
			continue
		tile.position = spot(i)
		var gate_open := mark in ["A", "B"] and (grid.open(i, grid.steps_taken()) or int(grid.now.me) == i)
		for k in 2:
			(tile.get_node("Plate" + "AB"[k]) as Node3D).visible = mark == "ab"[k]
			(tile.get_node("Gate" + "AB"[k]) as Node3D).visible = mark == "AB"[k]
			(tile.get_node("Gate" + "AB"[k] + "/Bars") as Node3D).visible = not gate_open
			if mark == "AB"[k]:
				open[k] = gate_open
		(tile.get_node("Exit") as Node3D).visible = mark == "E"
	if open != _open and is_inside_tree() and inside():
		Audio.sfx("gate_slide", -10.0)
	_open = open
	(get_node("Me") as Node3D).position = spot(int(grid.now.me)) + Vector3(0, 0, 0.07)
	var ghost: Node3D = get_node("Ghost")
	var there := grid.ghost_at(grid.steps_taken())
	ghost.visible = there >= 0
	if there >= 0:
		ghost.position = spot(there) + Vector3(0.05, 0.05, 0.04)
	(get_node("Count") as Label3D).text = "ROOM %d OF 3" % (grid.stage + 1)
	for i in mini(grid.stage, DONE.size()):
		GameState.set_flag(DONE[i])

func tap_prompt(what: String) -> String:
	var grid: EchoGrid = puzzle
	if what == "remember":
		return "Remember" if grid.can_remember() else "Walk somewhere first"
	var dir := int(what.right(1))
	return ("Step " if grid.beside(dir) >= 0 else "No way ") + NAMES[dir]

func tap(what: String) -> void:
	if what == "remember":
		if puzzle.apply(EchoGrid.REMEMBER):
			Audio.sfx("remember", -6.0)
	elif puzzle.apply(int(what.right(1))):
		Audio.sfx("hop", -10.0)

# --- Show me the next step (StepHelp) ---
func milestones() -> Array:
	return DONE

func tap_for(move: Variant) -> Dictionary:
	if int(move) == EchoGrid.REMEMBER:
		return {"say": "Press Remember.", "what": "remember"}
	return {"say": "Step %s." % NAMES[int(move)], "what": "arrow%d" % int(move)}
