class_name BeadRoom
extends Node3D
## Door 054: the tray of beads, tilted up to be seen. Children: Board (a TapBoard with Bead_x_y, Knob_x_y, Undo, Again).

const SOLVED := "beads_sorted"
const SPACE := 0.2
const HIGH := 0.04       ## the beads above the tray

var puzzle := BeadTurns.new()

static func spot(cell: Vector2i) -> Vector3:
	return Vector3((cell.x - 1.5) * SPACE, HIGH, (cell.y - 1.5) * SPACE)

func _ready() -> void:
	if GameState.has_flag(SOLVED):
		puzzle.finish()
	_show()

func _bead(cell: Vector2i) -> MeshInstance3D:
	return get_node("Board/Bead_%d_%d" % [cell.x, cell.y])

func _show() -> void:
	for y in puzzle.SIZE:
		for x in puzzle.SIZE:
			_bead(Vector2i(x, y)).material_override = load("res://assets/materials/%s.tres" % puzzle.rows[puzzle.at(Vector2i(x, y))])

func prompt_for(what: String) -> String:
	if GameState.has_flag(SOLVED):
		return ""
	if what == "undo":
		return "Take it back" if puzzle.taken.size() else ""
	return "Start again" if what == "again" else "Turn these four"

func press(what: String) -> void:
	if GameState.has_flag(SOLVED):
		return
	var board: Node3D = get_node("Board")
	if what == "again":
		EventBus.puzzle_failed.emit()
		puzzle.reset()
		Audio.at("bead_rattle", board.global_position, -2.0)
		_show()
		return
	var knob: Vector2i
	var from := 3            ## where each bead of the block comes from, going round
	if what == "undo":
		if puzzle.taken.is_empty():
			return
		knob = puzzle.taken.back()
		puzzle.undo()
		from = 1
	else:
		knob = Vector2i(int(what.get_slice("_", 0)), int(what.get_slice("_", 1)))
		puzzle.turn(knob)
	Audio.at("turn_click", board.global_position, -2.0)
	Audio.at("bead_rattle", board.global_position, -12.0)
	_show()
	var cells := puzzle.round_knob(knob)
	var slide := create_tween().set_parallel()
	for i in 4:
		var bead := _bead(cells[i])
		bead.position = spot(cells[(i + from) % 4])
		slide.tween_property(bead, "position", spot(cells[i]), 0.22)
	if puzzle.solved():
		GameState.set_flag(SOLVED)
		Audio.at("settled_chime", board.global_position, 0.0)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	var want := puzzle.back.duplicate()
	want.reverse()
	var key := "beads%s" % [puzzle.beads]
	for i in puzzle.taken.size():
		if i >= want.size() or puzzle.taken[i] != want[i]:
			return {"say": "Take the last turn back.", "at": StepHelp.tap_of(self, "undo"), "key": key}
	if puzzle.taken.size() >= want.size():
		return {}
	var knob: Vector2i = want[puzzle.taken.size()]
	return {"say": "Turn these four.", "at": StepHelp.tap_of(self, "%d_%d" % [knob.x, knob.y]), "key": key}
