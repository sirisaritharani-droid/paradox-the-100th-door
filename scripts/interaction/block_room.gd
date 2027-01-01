class_name BlockRoom
extends Node3D
## Door 058: a floor of squares over the dark, a tall block and a square hole. Four arrows tip the block over.
## Children: Block, Up, Down, Left, Right, Again (RoomTaps).

const SOLVED := "block_in_hole"
const CELL := 0.2
const TOP := 0.72              ## the top of the squares
const LONG := 0.38
const SHORT := 0.19
const TIP := 0.3               ## seconds for one tip
const WAYS := {"up": Vector3(1, 0, 0), "down": Vector3(-1, 0, 0), "left": Vector3(0, 0, -1), "right": Vector3(0, 0, 1)}
const PROMPTS := {"up": "Tip it away from you", "down": "Tip it towards you", "left": "Tip it left", "right": "Tip it right", "again": "Start again"}

var puzzle := RollingBlock.new()
var busy := false

func _ready() -> void:
	if GameState.has_flag(SOLVED):
		puzzle.finish()
	_lay()

## The middle of a square. The first row of the data is the far one.
static func square(x: float, y: float) -> Vector3:
	return Vector3(9.35 + (2.0 - y) * CELL, TOP, -7.5 + (x - 3.0) * CELL)

func _resting(s: Vector3i) -> Transform3D:
	var c := RollingBlock.covers(s)
	var at := (square(c[0].x, c[0].y) + square(c[-1].x, c[-1].y)) * 0.5
	var lie := Basis.IDENTITY                                      # its long side is its own up
	if s.z == RollingBlock.ACROSS:
		lie = Basis(Vector3.RIGHT, PI * 0.5)                       # along the room's z
	elif s.z == RollingBlock.ALONG:
		lie = Basis(Vector3.BACK, -PI * 0.5)                       # along the room's x
	at.y += (LONG if s.z == RollingBlock.STANDING else SHORT) * 0.5
	if s == Vector3i(puzzle.hole.x, puzzle.hole.y, RollingBlock.STANDING):
		at.y = TOP - LONG * 0.5 + 0.015                            # down in the hole
	return Transform3D(lie, at)

func _lay() -> void:
	(get_node("Block") as Node3D).transform = _resting(puzzle.state)

func prompt_for(what: String) -> String:
	if busy or puzzle.solved():
		return ""
	return PROMPTS[what]

func press(what: String) -> void:
	if prompt_for(what) == "":
		return
	var block: Node3D = get_node("Block")
	if what == "again":
		EventBus.puzzle_failed.emit()
		puzzle.reset()
		Audio.at("wood_thump", block.global_position, -6.0)
		_lay()
		return
	busy = true
	var before := puzzle.state
	var next := RollingBlock.tipped(before, what)
	var stays := puzzle.holds(next)
	await _roll(block, before, what)
	puzzle.tip(what)
	if not stays:
		# over the edge: it drops into the dark and is put back
		Audio.at("long_drop", block.global_position, 0.0)
		var fall := create_tween()
		fall.tween_property(block, "position:y", -0.6, 0.55).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		await fall.finished
		block.visible = false
		await _wait(0.7)
		_lay()
		block.visible = true
		Audio.at("wood_thump", block.global_position, -4.0)
	elif puzzle.solved():
		block.transform = Transform3D(Basis.IDENTITY, square(puzzle.hole.x, puzzle.hole.y) + Vector3(0, LONG * 0.5, 0))
		Audio.at("wood_thump", block.global_position, -2.0)
		await _wait(0.4)
		var sink := create_tween()
		sink.tween_property(block, "position:y", _resting(puzzle.state).origin.y, 0.5).set_ease(Tween.EASE_IN)
		await sink.finished
		Audio.at("box_lid", block.global_position, 2.0)
		GameState.set_flag(SOLVED)
	else:
		_lay()
		Audio.at("wood_thump", block.global_position, -3.0)
	busy = false

## Turns the block a quarter turn about its bottom edge on the side it is going.
func _roll(block: Node3D, from: Vector3i, what: String) -> void:
	var way: Vector3 = WAYS[what]
	var was := _resting(from)
	var lies_that_way := (from.z == RollingBlock.ACROSS and way.z != 0.0) or (from.z == RollingBlock.ALONG and way.x != 0.0)
	var edge := was.origin + way * (CELL if lies_that_way else CELL * 0.5)
	edge.y = TOP
	var axis := Vector3.UP.cross(way).normalized()
	var t := create_tween()
	t.tween_method(func(a: float):
		var turn := Basis(axis, a)
		block.transform = Transform3D(turn * was.basis, edge + turn * (was.origin - edge)), 0.0, PI * 0.5, TIP).set_ease(Tween.EASE_IN)
	await t.finished

func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	if busy or puzzle.solved():
		return {"say": "Wait a moment."}
	var goal_state := Vector3i(puzzle.hole.x, puzzle.hole.y, RollingBlock.STANDING)
	var first := {puzzle.state: ""}
	var queue: Array = [puzzle.state]
	while not queue.is_empty():
		var s: Vector3i = queue.pop_front()
		for dir in RollingBlock.DIRS:
			var next := RollingBlock.tipped(s, dir)
			if not puzzle.holds(next) or first.has(next):
				continue
			first[next] = dir if first[s] == "" else first[s]
			if next == goal_state:
				var way: String = first[next]
				return {"say": PROMPTS[way] + ".", "at": StepHelp.tap_of(self, way), "key": "block%s" % puzzle.state}
			queue.append(next)
	return {"say": "Start again.", "at": StepHelp.tap_of(self, "again")}
