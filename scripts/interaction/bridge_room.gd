class_name BridgeRoom
extends PuzzleRoom
## Door 089: the bath islands, on the far wall. Children: Isle0-8 (RoomTaps, each with Dot0-2, Ring, Calm), Bar0-15, Undo, Again.

const SOLVED := "duck_walked"
const GAP := 0.72
const CENTRE := Vector3(0, 1.6, -5.9)

func solved_flag() -> String:
	return SOLVED

func make(data: Array) -> PuzzleState:
	return DuckBridges.new(data)

static func spot(cell: int) -> Vector3:
	var at := DuckBridges.at(cell)
	return CENTRE + Vector3((at.x - 1) * GAP, (1 - at.y) * GAP, 0)

func dress() -> void:
	var pond: DuckBridges = puzzle
	for i in 9:
		var isle: Node3D = get_node("Isle%d" % i)
		var used := i in pond.islands()
		isle.visible = used
		for shape: CollisionShape3D in isle.find_children("*", "CollisionShape3D", true, false):
			shape.disabled = not used
		if not used:
			continue
		var n := pond.dots(i)
		for k in 3:
			var dot: Node3D = isle.get_node("Dot%d" % k)
			dot.visible = k < n
			dot.position.x = (k - (n - 1) * 0.5) * 0.11
		(isle.get_node("Ring") as Node3D).visible = i == picked
		(isle.get_node("Calm") as Node3D).visible = pond.degree(i) == n
	var bar := 0
	for key in pond.now:
		var ends: PackedStringArray = key.split("-")
		var a := spot(int(ends[0]))
		var b := spot(int(ends[1]))
		var along := b - a
		var side := Vector3(-along.y, along.x, 0).normalized()
		for k in pond.now[key]:
			var plank: MeshInstance3D = get_node("Bar%d" % bar)
			var off := 0.0 if pond.now[key] == 1 else (-0.05 if k == 0 else 0.05)
			plank.visible = true
			plank.position = (a + b) * 0.5 + side * off - Vector3(0, 0, 0.02)
			plank.rotation = Vector3(0, 0, atan2(along.y, along.x))
			plank.scale = Vector3(along.length(), 1, 1)
			bar += 1
	for i in range(bar, 16):
		(get_node("Bar%d" % i) as Node3D).visible = false

func tap_prompt(what: String) -> String:
	var i := int(what.right(1))
	if picked < 0:
		return "Start a bridge here"
	if i == picked:
		return "Never mind"
	return "Bridge to here" if (puzzle as DuckBridges).can_lay(picked, i) else "No bridge that way"

func tap(what: String) -> void:
	var i := int(what.right(1))
	if picked < 0:
		picked = i
		Audio.sfx("plank_set", -14.0)
	elif i == picked:
		picked = -1
	elif puzzle.apply([picked, i]):
		picked = -1
		Audio.sfx("plank_set", -6.0)
		if puzzle.is_solved():
			Audio.sfx("duck", -8.0)

# --- Show me the next step (StepHelp) ---
func help_move() -> Dictionary:
	var trial := DuckBridges.new(puzzle.boards)
	trial.stage = puzzle.stage
	trial.load_board()
	for move in trial.board().solution:
		trial.apply(move)
	var ducks: DuckBridges = puzzle
	# bridges that should not be there come off first: they may be in the way of one that should
	for spare in [true, false]:
		for a in 9:
			for b in range(a + 1, 9):
				var have := ducks.count(a, b)
				var want := trial.count(a, b)
				if have != want and (have > want) == spare and ducks.can_lay(a, b):
					var pair := [b, a] if picked == b else [a, b]
					return two_taps(pair, "isle", "Start a bridge here.", "Lay the bridge to here.")
	return {}
