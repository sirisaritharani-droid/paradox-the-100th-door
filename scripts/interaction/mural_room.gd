class_name MuralRoom
extends Node3D
## Door 026: the broken mural. Children: Piece0 to Piece5 (MuralPiece, on the ledge), Slot0 to Slot5 (MuralSlot, on the wall), Tape.
## Tap a piece, then tap its place. A right one stays; a wrong one drops back to the ledge.

const SOLVED := "mural_done"
const CELL := 0.72          ## one piece on the wall
const TRAY_SCALE := 0.6     ## the loose pieces are smaller, so all six stand side by side

var puzzle := MuralPieces.new()
var held := -1              ## the piece in hand, or -1
var _home: Array[Vector3] = []

static func placed_flag(i: int) -> String:
	return "mural_piece_%d" % i

func _ready() -> void:
	for i in puzzle.placed.size():
		_home.append(_piece(i).position)
		if GameState.has_flag(placed_flag(i)) or GameState.has_flag(SOLVED):
			puzzle.placed[i] = true
			_piece(i).position = _on_wall(i)
			_piece(i).scale = Vector3.ONE
			_piece(i).disable_collision()

func _piece(i: int) -> MuralPiece:
	return get_node("Piece%d" % i) as MuralPiece

func _on_wall(i: int) -> Vector3:
	return get_node("Slot%d" % puzzle.slot_of(i)).position

func pick(i: int) -> void:
	var before := held
	if before >= 0:
		_lift(before, false)
	held = -1 if before == i else i
	if held >= 0:
		_lift(held, true)
	Audio.at("mural_click", _piece(i).global_position, -12.0, 1.3)

func _lift(i: int, up: bool) -> void:
	_piece(i).get_node("Glow").visible = up
	_move(i, _home[i] + (Vector3(-0.06, 0.05, 0) if up else Vector3.ZERO), TRAY_SCALE, 0.12)

func _move(i: int, to: Vector3, size: float, seconds: float) -> void:
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	t.tween_property(_piece(i), "position", to, seconds)
	t.tween_property(_piece(i), "scale", Vector3.ONE * size, seconds)

func put_in(slot: int) -> void:
	if held < 0:
		return
	var i := held
	held = -1
	_piece(i).get_node("Glow").visible = false
	if not puzzle.place(i, slot):
		_move(i, _home[i], TRAY_SCALE, 0.4)
		Audio.at("paper_rip", _piece(i).global_position, -8.0)
		return
	_piece(i).disable_collision()
	_move(i, _on_wall(i), 1.0, 0.3)
	Audio.at("mural_click", get_node("Slot%d" % slot).global_position, -4.0)
	GameState.set_flag(placed_flag(i))
	if puzzle.solved():
		GameState.set_flag(SOLVED)
		var t := create_tween()
		t.tween_interval(0.4)
		t.tween_callback(func(): Audio.at("warm_chord", global_position + Vector3.UP, 0.0))

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	if held >= 0:
		return {"say": "Set the piece here.", "at": get_node("Slot%d" % puzzle.slot_of(held))}
	var i := puzzle.placed.find(false)
	return {"say": "Pick up this piece.", "at": _piece(i)} if i >= 0 else {}
