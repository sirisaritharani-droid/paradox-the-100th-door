class_name TwinRoom
extends Node3D
## Door 042: two floors with a glass wall between, and four arrows. Children: Walker0, Walker1 and the TwinButtons.

const SOLVED := "walkers_home"
const CELL := 0.85
const NEAR_X := 8.8                    ## the near edge of both floors
const MIDDLE_Z := [-9.95, -5.05]        ## the middle of each floor: the player's own, then the copy's

var puzzle := TwinWalk.new()

## The middle of a cell on floor i, in the room group's own frame (the player comes in along +x).
static func spot(i: int, cell: Vector2i) -> Vector3:
	return Vector3(NEAR_X + (4.5 - cell.y) * CELL, 0.0, MIDDLE_Z[i] + (cell.x - 2) * CELL)

func _ready() -> void:
	if GameState.has_flag(SOLVED):
		puzzle.at = puzzle.goal.duplicate()
	for i in 2:
		get_node("Walker%d" % i).position = spot(i, puzzle.at[i])

func press(dir: String) -> void:
	if GameState.has_flag(SOLVED):
		return
	if dir == "again":
		EventBus.puzzle_failed.emit()
		puzzle.reset()
		for i in 2:
			_move(i, 0.4)
		Audio.at("switch", global_position, -6.0, 0.7)
		return
	var moved := puzzle.press(dir)
	for i in 2:
		if moved[i]:
			_move(i, 0.22)
	if true in moved:
		Audio.at("step_tick", get_node("Walker0").global_position, -4.0)
	if puzzle.solved():
		GameState.set_flag(SOLVED)
		var t := create_tween()
		t.tween_interval(0.4)
		t.tween_callback(func(): Audio.at("twin_chord", global_position + Vector3.UP, 0.0))

func _move(i: int, seconds: float) -> void:
	create_tween().tween_property(get_node("Walker%d" % i), "position", spot(i, puzzle.at[i]), seconds).set_trans(Tween.TRANS_SINE)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	var button := func(dir: String): return StepHelp.find(self, func(n): return n is TwinButton and n.dir == dir)
	var path := {str(puzzle.at): ""}
	var queue := [puzzle.at]
	while not queue.is_empty():
		var s: Array = queue.pop_front()
		for dir in TwinWalk.DIRS:
			var n := puzzle._step(s, dir)
			if path.has(str(n)):
				continue
			var first: String = dir if path[str(s)] == "" else path[str(s)]
			if n == puzzle.goal:
				return {"say": "Step %s." % first, "at": button.call(first), "key": "twin%s" % [puzzle.at]}
			path[str(n)] = first
			queue.append(n)
	return {"say": "Start again.", "at": button.call("again")}
