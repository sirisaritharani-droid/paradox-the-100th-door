class_name JarRoom
extends PuzzleRoom
## Door 085: six jars on a sill. Children: Jar0-5 (RoomTaps, each with a Lid), Marble0-15, Undo, Again.
## Each colour has its own mark as well (rings), so colour is never the only clue.

const SOLVED := "marbles_sorted"
const SILL := 1.05
const STEP := 0.145
const COLOURS := ["final_teal", "final_rose", "final_cream", "final_slate"]

func solved_flag() -> String:
	return SOLVED

func make(data: Array) -> PuzzleState:
	return MarbleJars.new(data)

static func jar_at(i: int) -> Vector3:
	return Vector3(-1.15 + 0.46 * i, SILL, -5.7)

func dress() -> void:
	var jars: MarbleJars = puzzle
	var used := 0
	for i in 6:
		var held: Array = jars.now[i]
		for k in held.size():
			var marble: MeshInstance3D = get_node("Marble%d" % used)
			var up := Vector3(0, 0.08 + STEP * k, 0)
			if i == picked and k == held.size() - 1:
				up.y = 0.08 + STEP * MarbleJars.HOLDS + 0.1
			marble.position = jar_at(i) + up
			marble.material_override = load("res://assets/materials/%s.tres" % COLOURS[held[k]])
			(marble.get_node("RingA") as Node3D).visible = held[k] == 1 or held[k] == 3
			(marble.get_node("RingB") as Node3D).visible = held[k] == 2 or held[k] == 3
			used += 1
		(get_node("Jar%d/Lid" % i) as Node3D).visible = jars.full(i)

func tap_prompt(what: String) -> String:
	var i := int(what.right(1))
	var jars: MarbleJars = puzzle
	if picked < 0:
		return "Take the top marble" if not jars.now[i].is_empty() and not jars.full(i) else ""
	if i == picked:
		return "Put it back"
	return "Drop it in" if jars.can_move(picked, i) else "It does not go there"

func tap(what: String) -> void:
	var i := int(what.right(1))
	if picked < 0:
		picked = i
		Audio.sfx("marble_up", -8.0)
	elif i == picked:
		picked = -1
	elif (puzzle as MarbleJars).can_move(picked, i):
		puzzle.apply([picked, i])
		picked = -1
		Audio.sfx("marble_in", -6.0)

# --- Show me the next step (StepHelp) ---
func tap_for(move: Variant) -> Dictionary:
	return two_taps(move, "jar", "Take the top marble here.", "Drop it in this jar.")
