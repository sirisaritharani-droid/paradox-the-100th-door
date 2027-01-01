class_name TiltRoom
extends Node3D
## Door 014: the workshop, and the marble board on the bench. Four pads tip it, a fifth puts the marble back.
## When the marble is home, the little drawer in the bench slides out with the marble in it, and Door 015 opens.
## The node stands at the middle of the board. Children it uses: Board (with Marble), Drawer.

signal moved

const SOLVED := "marble_home"
const OPEN := "door_015_open"
const CELL := 0.095           ## one square of the board
const R := 0.022              ## the marble's radius
const LEAN := 0.13            ## radians the board tips
const STEP := 0.085           ## seconds per square the marble rolls
const DRAWER_OUT := 0.34

var puzzle := TiltPuzzle.new()
var busy := false
@onready var board: Node3D = $Board
@onready var marble: Node3D = $Board/Marble
@onready var drawer: Node3D = $Drawer

## Where a square is, relative to the Board node (its surface, in the middle).
static func cell_pos(c: Vector2i) -> Vector3:
	return Vector3((2.5 - c.x) * CELL, 0.0, (c.y - 2.5) * CELL)

func _ready() -> void:
	if solved():
		marble.visible = false
		drawer.position.x -= DRAWER_OUT
		puzzle.home = true
	else:
		marble.position = cell_pos(puzzle.marble) + Vector3(0, R, 0)
	EventBus.flag_set.connect(_on_flag)

func solved() -> bool:
	return GameState.has_flag(SOLVED)

static func lean(dir: String) -> Vector3:
	match dir:
		"up":
			return Vector3(0, 0, -LEAN)       # the far edge goes down
		"down":
			return Vector3(0, 0, LEAN)
		"left":
			return Vector3(-LEAN, 0, 0)
		_:
			return Vector3(LEAN, 0, 0)

func tip(dir: String) -> void:
	if busy or solved():
		return
	var result := puzzle.tip(dir)
	var path: Array = result.path
	busy = true
	var t := create_tween()
	t.tween_property(board, "rotation", lean(dir), 0.16).set_trans(Tween.TRANS_SINE)
	if path.is_empty():
		Audio.at("marble_tap", board.global_position, -10.0)
	else:
		t.tween_callback(func(): Audio.at("marble_roll", marble.global_position, -4.0, 0.9 + 0.04 * path.size()))
		for c in path:
			t.tween_property(marble, "position", cell_pos(c) + Vector3(0, R, 0), STEP)
		if result.fell:
			t.tween_callback(func(): Audio.at("marble_home", marble.global_position, -2.0))
			t.tween_property(marble, "position:y", -0.06, 0.18).set_ease(Tween.EASE_IN)
			t.tween_callback(func(): marble.visible = false)
		else:
			t.tween_callback(func(): Audio.at("marble_tap", marble.global_position, -4.0))
	t.tween_property(board, "rotation", Vector3.ZERO, 0.3).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func():
		busy = false
		moved.emit()
		if puzzle.solved():
			GameState.set_flag(SOLVED))

## Put the marble back where it started.
func reset() -> void:
	if busy or solved():
		return
	EventBus.puzzle_failed.emit()
	puzzle.reset()
	marble.visible = true
	create_tween().tween_property(marble, "position", cell_pos(puzzle.marble) + Vector3(0, R, 0), 0.25)
	Audio.at("marble_tap", marble.global_position, -8.0, 0.8)
	moved.emit()

func _on_flag(f: String) -> void:
	if f != SOLVED:
		return
	Narrative.think("Home. Somewhere under the bench, a catch lets go.")
	var t := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_interval(1.2)
	t.tween_callback(func(): Audio.at("panel_slide", drawer.global_position, -6.0))
	t.tween_property(drawer, "position:x", drawer.position.x - DRAWER_OUT, 1.4)
	t.tween_callback(func(): GameState.set_flag(OPEN))

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal == "flag:" + OPEN and solved():
		return {"say": "Wait a moment. The drawer is opening."}
	if goal != "flag:" + SOLVED:
		return {}
	if busy or puzzle.solved():
		return {"say": "Wait a moment."}
	var button := func(d: String): return StepHelp.find(self, func(n): return n is TiltButton and n.dir == d)
	var came := {puzzle.marble: ""}
	var queue: Array[Vector2i] = [puzzle.marble]
	while not queue.is_empty():
		var s: Vector2i = queue.pop_front()
		for d in TiltPuzzle.DIRS:
			var r := TiltPuzzle.roll(s, d)
			if r.path.is_empty():
				continue
			var first: String = d if came[s] == "" else came[s]
			if r.fell:
				return {"say": "Tip the board %s." % first, "at": button.call(first), "key": "tilt%s" % puzzle.marble}
			if not came.has(r.path[-1]):
				came[r.path[-1]] = first
				queue.append(r.path[-1])
	return {"say": "Put the marble back.", "at": button.call("reset")}
