class_name DominoRoom
extends PuzzleRoom
## Door 093: the dominoes on a rug hung on the far wall. Children: Domino0-7 (RoomTaps, each with A and B icons),
## Slot0-7 (RoomTaps), Match0-7 (a mark where two neighbours agree), Undo, Again.

const SOLVED := "ring_closed"
const CENTRE := Vector3(0, 1.85, -5.9)
const RADIUS := 0.98

func solved_flag() -> String:
	return SOLVED

func make(data: Array) -> PuzzleState:
	return DominoRing.new(data)

## Places go clockwise from the top.
static func angle(place: float) -> float:
	return PI * 0.5 - TAU / 8.0 * place

static func spot(place: float, out := RADIUS) -> Vector3:
	return CENTRE + Vector3(cos(angle(place)), sin(angle(place)), 0) * out

static func tray(domino: int) -> Vector3:
	return Vector3(-1.9 if domino < 4 else 1.9, 2.6 - 0.45 * (domino % 4), -5.9)

func dress() -> void:
	var ring: DominoRing = puzzle
	for i in 8:
		var tile: Node3D = get_node("Domino%d" % i)
		var p := ring.place_of(i)
		var turn := 0.0
		if p < 0:
			tile.position = tray(i) + Vector3(0, 0, 0.08 if i == picked else 0.0)
		else:
			tile.position = spot(p)
			turn = angle(p) - PI * 0.5 + (PI if ring.now[p][1] == 1 else 0.0)
		tile.rotation.z = turn
		(tile.get_node("A") as Node3D).rotation.z = -turn     # the animals stay the right way up
		(tile.get_node("B") as Node3D).rotation.z = -turn
		(tile.get_node("Picked") as Node3D).visible = i == picked
		(get_node("Match%d" % i) as Node3D).visible = ring.meets(i)

func _place_in(what: String) -> int:
	var i := int(what.right(1))
	return i if what.begins_with("slot") else (puzzle as DominoRing).place_of(i)

func tap_prompt(what: String) -> String:
	var ring: DominoRing = puzzle
	var p := _place_in(what)
	if p < 0:
		return "Never mind" if int(what.right(1)) == picked else "Pick it up"
	if ring.now[p][0] >= 0:
		return "Turn it" if ring.now[p][1] == 0 else "Take it back"
	return "Lay it here" if picked >= 0 else "Pick a domino first"

func tap(what: String) -> void:
	var ring: DominoRing = puzzle
	var p := _place_in(what)
	if p < 0:
		var i := int(what.right(1))
		picked = -1 if i == picked else i
		Audio.sfx("wood_clack", -16.0)
		return
	var move := [-1, p] if ring.now[p][0] >= 0 else [picked, p]
	if ring.apply(move):
		if move[0] >= 0:
			picked = -1
		Audio.sfx("wood_clack", -7.0)
		if ring.is_solved():
			Audio.sfx("ring_chime", -6.0)

# --- Show me the next step (StepHelp) ---
func help_move() -> Dictionary:
	var trial := DominoRing.new(puzzle.boards)
	trial.stage = puzzle.stage
	trial.load_board()
	for move in trial.board().solution:
		trial.apply(move)
	var ring: DominoRing = puzzle
	for p in ring.now.size():
		if ring.now[p] != trial.now[p] and ring.now[p][0] >= 0:
			return {"say": "Turn it." if ring.now[p][1] == 0 else "Take it back.", "what": "slot%d" % p}
	for p in ring.now.size():
		if ring.now[p] == trial.now[p]:
			continue
		var domino: int = trial.now[p][0]
		if picked != domino:
			return {"say": "Pick up this domino.", "what": "domino%d" % domino}
		return {"say": "Lay it here.", "what": "slot%d" % p}
	return {}
