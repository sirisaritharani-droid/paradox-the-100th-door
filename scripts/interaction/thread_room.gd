class_name ThreadRoom
extends PuzzleRoom
## Door 082: the cat's cradle frame. Children: Pin0-5 (RoomTaps), Thread0-6 (meshes), Undo, Again.

const SOLVED := "threads_free"
const CENTRE := Vector3(0, 1.55, -5.9)
const RADIUS := 0.85

func solved_flag() -> String:
	return SOLVED

func make(data: Array) -> PuzzleState:
	return ThreadTangle.new(data)

## Where place k of n is on the frame.
static func place(k: int, n: int) -> Vector3:
	var a := TAU * k / n
	return CENTRE + Vector3(sin(a), cos(a), 0) * RADIUS

func dress() -> void:
	var n: int = puzzle.now.size()
	for i in 6:
		var pin: Node3D = get_node("Pin%d" % i)
		pin.visible = i < n
		for shape: CollisionShape3D in pin.find_children("*", "CollisionShape3D", true, false):
			shape.disabled = i >= n
		if i < n:
			pin.position = place(puzzle.now[i], n)
			(pin.get_node("Ring") as Node3D).visible = i == picked
	var threads: Array = puzzle.threads()
	for i in 7:
		var thread: MeshInstance3D = get_node("Thread%d" % i)
		thread.visible = i < threads.size()
		if not thread.visible:
			continue
		var a := place(puzzle.now[threads[i][0]], n)
		var b := place(puzzle.now[threads[i][1]], n)
		var along := b - a
		thread.position = (a + b) * 0.5 - Vector3(0, 0, 0.03)
		thread.rotation = Vector3(0, 0, atan2(along.y, along.x))
		thread.scale = Vector3(along.length(), 1, 1)
		thread.material_override = load("res://assets/materials/final_%s.tres" % ("warn" if puzzle.crossed(i) else "glow"))

func tap_prompt(what: String) -> String:
	var i := int(what.right(1))
	if picked < 0:
		return "Pick up this pin"
	return "Put it back" if i == picked else "Swap with this pin"

func tap(what: String) -> void:
	var i := int(what.right(1))
	Audio.sfx("pin_click", -6.0)
	if picked < 0:
		picked = i
	else:
		puzzle.apply([picked, i])
		picked = -1

# --- Show me the next step (StepHelp) ---
func tap_for(move: Variant) -> Dictionary:
	return two_taps(move, "pin", "Pick up this pin.", "Swap it with this pin.")
