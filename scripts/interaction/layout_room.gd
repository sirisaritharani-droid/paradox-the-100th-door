class_name LayoutRoom
extends Node3D
## Door 010: the dollhouse, the real room beyond the glass, and the pale wall.
## Pick up a miniature, set it in a cell of the house, and its twin moves in the real room, turned round.
## The node stands at the room's middle row. Children it uses: M_<piece> and R_<piece> (model and real), Figure, Light, Panel.

signal changed

const SOLVED := "dollhouse_solved"
const OPEN := "door_011_open"
const MODEL_X := 3.84        ## model: row 0 is at this x, rows step MODEL_DX towards the glass
const MODEL_DX := 0.16
const MODEL_DZ := 0.21
const MODEL_Y := 0.82
const REAL_X := 5.30
const REAL_DX := 0.80
const REAL_DZ := 1.05
const LIFT := 0.09

var puzzle := LayoutPuzzle.new()
var held := ""
var models := {}
var reals := {}
@onready var figure: Node3D = $Figure
@onready var light: OmniLight3D = $RealLight
@onready var panel: Node3D = $Panel

static func model_pos(cell: Vector2i) -> Vector3:
	return Vector3(MODEL_X + cell.y * MODEL_DX, MODEL_Y, (cell.x - 1.5) * MODEL_DZ)

static func real_pos(cell: Vector2i) -> Vector3:
	return Vector3(REAL_X + cell.y * REAL_DX, 0.0, (cell.x - 1.5) * REAL_DZ)

func _ready() -> void:
	for id in LayoutPuzzle.pieces():
		models[id] = get_node("M_" + id)
		reals[id] = get_node("R_" + id)
	if solved():
		for id in LayoutPuzzle.pieces():
			puzzle.cells[id] = LayoutPuzzle.twin(LayoutPuzzle.target(id))
		panel.position.y -= 2.4
	for id in models:
		_snap(id)
	_light_up(solved(), 0.0)
	EventBus.flag_set.connect(_on_flag)

func solved() -> bool:
	return GameState.has_flag(SOLVED)

func _snap(id: String) -> void:
	models[id].position = model_pos(puzzle.cells[id])
	reals[id].position = real_pos(puzzle.real_cell(id))

func _light_up(on: bool, seconds: float) -> void:
	figure.visible = on
	var to := 3.2 if on else 0.35
	if seconds <= 0.0:
		light.light_energy = to
	else:
		create_tween().tween_property(light, "light_energy", to, seconds)

func hold(id: String) -> void:
	if solved() or held != "":
		return
	held = id
	Audio.at("piece_lift", models[id].global_position, -4.0)
	create_tween().tween_property(models[id], "position:y", MODEL_Y + LIFT, 0.15)
	changed.emit()

func release() -> void:
	if held == "":
		return
	var id := held
	held = ""
	Audio.at("piece_set", models[id].global_position, -8.0)
	create_tween().tween_property(models[id], "position:y", MODEL_Y, 0.15)
	changed.emit()

func place(cell: Vector2i) -> bool:
	if held == "":
		return false
	var id := held
	if not puzzle.place(id, cell):
		EventBus.puzzle_failed.emit()
		Audio.sfx("error", -8.0)
		return false
	held = ""
	Audio.at("piece_set", models[id].global_position, -2.0)
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(models[id], "position", model_pos(cell), 0.3)
	t.tween_property(reals[id], "position", real_pos(puzzle.real_cell(id)), 0.9)
	t.chain().tween_callback(func(): Audio.at("piece_set", reals[id].global_position, 2.0))
	changed.emit()
	if puzzle.solved():
		t.chain().tween_callback(func(): GameState.set_flag(SOLVED))
	return true

func _on_flag(f: String) -> void:
	if f != SOLVED:
		return
	Audio.at("glass_chime", figure.global_position, 0.0)
	_light_up(true, 2.4)
	var t := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_interval(5.0)
	t.tween_callback(func(): Audio.at("panel_slide", panel.global_position, 0.0))
	t.tween_property(panel, "position:y", panel.position.y - 2.4, 3.2)
	t.tween_callback(func(): GameState.set_flag(OPEN))
	changed.emit()

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal == "flag:" + OPEN:
		return {"say": "Wait a moment. The wall is opening."}
	if goal != "flag:" + SOLVED:
		return {}
	var wrong: Array = LayoutPuzzle.pieces().filter(func(id): return not LayoutPuzzle.is_locked(id) and puzzle.cells[id] != LayoutPuzzle.twin(LayoutPuzzle.target(id)))
	if wrong.is_empty():
		return {"say": "Wait a moment."}
	var free := wrong.filter(func(id): return puzzle.at(LayoutPuzzle.twin(LayoutPuzzle.target(id))) == "")
	var piece := func(id: String): return StepHelp.find(self, func(n): return n is LayoutPiece and n.id == id)
	var slot := func(cell: Vector2i): return StepHelp.find(self, func(n): return n is LayoutSlot and n.cell == cell)
	if held == "":
		var id: String = free[0] if not free.is_empty() else wrong[0]
		return {"say": "Pick up the %s." % LayoutPuzzle.piece_name(id), "at": piece.call(id)}
	if held in free:
		return {"say": "Set the %s down here." % LayoutPuzzle.piece_name(held), "at": slot.call(LayoutPuzzle.twin(LayoutPuzzle.target(held)))}
	if not free.is_empty():
		return {"say": "Put the %s back for now." % LayoutPuzzle.piece_name(held), "at": piece.call(held)}
	for s in find_children("*", "Node3D", true, false):
		if s is LayoutSlot and puzzle.at(s.cell) == "" and s.cell != puzzle.cells[held]:
			return {"say": "Set the %s here for a moment." % LayoutPuzzle.piece_name(held), "at": s}
	return {}
