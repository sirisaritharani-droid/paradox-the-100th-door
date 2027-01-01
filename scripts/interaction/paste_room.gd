class_name PasteRoom
extends Node3D
## Door 052: the gap in the block bridge, drawn on a tilted board, with the two pieces to copy beside it.
## Children: Board (with Tile_x_y, Sample_straight, Sample_corner, Turn, Again, all RoomTaps under Board, which passes
## what they say and do to here), Span and Train (the bridge on the far wall).

const SOLVED := "bridge_mended"
const SQUARE := 0.17
const SAMPLE := 0.095
const COLOURS := ["prison_paint_blue", "prison_paint_green", "prison_paint_pink", "prison_white"]

var puzzle := PasteFill.new()

static func spot(cell: Vector2i) -> Vector3:
	return Vector3((cell.x - 2.5) * SQUARE, 0.0, (cell.y - 1.5) * SQUARE)

func _ready() -> void:
	if GameState.has_flag(SOLVED):
		puzzle.finish()
		get_node("Train").position.z = get_node("Train").get_meta("there")
	else:
		get_node("Span").visible = false
	_show()

func prompt_for(what: String) -> String:
	if GameState.has_flag(SOLVED):
		return ""
	if what.begins_with("sample_"):
		return "Copy this piece"
	if what == "turn":
		return "Turn it"
	if what == "again":
		return "Start again"
	return "Delete this piece" if puzzle.at(_cell(what)) >= 0 else "Paste here"

func _cell(what: String) -> Vector2i:
	return Vector2i(int(what.get_slice("_", 0)), int(what.get_slice("_", 1)))

func press(what: String) -> void:
	if GameState.has_flag(SOLVED):
		return
	var board: Node3D = get_node("Board")
	if what.begins_with("sample_"):
		puzzle.pick(what.trim_prefix("sample_"))
		Audio.at("copy_blip", board.global_position, -6.0)
	elif what == "turn":
		puzzle.turn()
		Audio.at("turn_click", board.global_position, -4.0)
	elif what == "again":
		EventBus.puzzle_failed.emit()
		puzzle.reset()
		Audio.at("restore_shimmer", board.global_position, -8.0)
	elif puzzle.delete(_cell(what)):
		Audio.at("copy_blip", board.global_position, -10.0)
	elif puzzle.paste(_cell(what)):
		Audio.at("block_clack", board.global_position, -2.0)
		if puzzle.solved():
			GameState.set_flag(SOLVED)
			_mend()
	else:
		Audio.at("soft_wrong", board.global_position, -6.0)
	_show()

func _mend() -> void:
	var span: Node3D = get_node("Span")
	var train: Node3D = get_node("Train")
	var y := span.position.y
	span.position.y = y + 0.7
	span.visible = true
	Audio.at("bridge_settle", span.global_position, 0.0)
	var t := create_tween()
	t.tween_property(span, "position:y", y, 1.2).set_trans(Tween.TRANS_SINE)
	t.tween_property(train, "position:z", float(train.get_meta("there")), 3.0).set_trans(Tween.TRANS_SINE)

func _paint(node: MeshInstance3D, material: String) -> void:
	node.material_override = load("res://assets/materials/%s.tres" % material)

func _show() -> void:
	var board: Node3D = get_node("Board")
	# every piece takes a colour that none of its neighbours has
	var used: Array = []
	for i in puzzle.pasted.size():
		var taken := {}
		for c in puzzle.pasted[i].cells:
			for step in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var j := puzzle.at(c + step)
				if j >= 0 and j < i:
					taken[used[j]] = true
		var free := COLOURS.filter(func(name): return not taken.has(name))
		used.append(free[0] if free.size() else COLOURS[0])
	for y in puzzle.height:
		for x in puzzle.width:
			var i := puzzle.at(Vector2i(x, y))
			_paint(board.get_node("Tile_%d_%d/Face" % [x, y]), used[i] if i >= 0 else "prison_dark")
	for kind in puzzle.shapes:
		var sample: Node3D = board.get_node("Sample_" + kind)
		var cells := puzzle.shape(kind)
		var middle := Vector2.ZERO
		for c in cells:
			middle += Vector2(c) / cells.size()
		for k in cells.size():
			var at := (Vector2(cells[k]) - middle) * SAMPLE
			(sample.get_node("Block%d" % k) as Node3D).position = Vector3(at.x, 0.025, at.y)
			if cells[k] == Vector2i.ZERO:
				(sample.get_node("Dot") as Node3D).position = Vector3(at.x, 0.052, at.y)
		(sample.get_node("Mark") as Node3D).visible = puzzle.picked == kind and not puzzle.solved()
		(sample.get_node("Left") as Label3D).text = str(puzzle.left(kind))

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	var answer := puzzle.solution()     # each: kind, quarter turns, the square tapped
	var covers := {}
	var trial := PasteFill.new()
	for tap in answer:
		trial.turns[tap[0]] = tap[1]
		var cells: Array = trial.shape(tap[0]).map(func(p): return tap[2] + p)
		cells.sort()
		covers[[tap[0], cells]] = tap
	var key := "paste%d%s%s" % [puzzle.pasted.size(), puzzle.picked, puzzle.turns]
	var button := func(what: String): return StepHelp.tap_of(self, what)
	for piece in puzzle.pasted:
		var cells: Array = piece.cells.duplicate()
		cells.sort()
		if not covers.has([piece.kind, cells]):
			return {"say": "Delete this piece.", "at": button.call("%d_%d" % [cells[0].x, cells[0].y]), "key": key}
		covers.erase([piece.kind, cells])
	for left in covers:
		var tap: Array = covers[left]
		var kind: String = tap[0]
		if puzzle.picked != kind:
			return {"say": "Copy this piece.", "at": button.call("sample_" + kind), "key": key}
		var now := puzzle.shape(kind).map(func(p): return tap[2] + p)
		now.sort()
		if now != left[1]:
			return {"say": "Turn it.", "at": button.call("turn"), "key": key}
		return {"say": "Paste it here.", "at": button.call("%d_%d" % [tap[2].x, tap[2].y]), "key": key}
	return {}
