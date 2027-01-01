class_name PuzzleRoom
extends FinalRoom
## A World 5 room with a puzzle on its back wall and two posts, Undo and Again. A puzzle room names its solved flag,
## makes its rules (make), draws them (dress), says what a tap would do (tap_prompt) and does it (tap).

@export var number := 82
var puzzle: PuzzleState
var picked := -1     ## the thing tapped first, in puzzles that take two taps

func solved_flag() -> String:
	return ""

func make(_data: Array) -> PuzzleState:
	return null

func dress() -> void:
	pass

func tap_prompt(_what: String) -> String:
	return ""

func tap(_what: String) -> void:
	pass

func done() -> bool:
	return GameState.has_flag(solved_flag())

func _ready() -> void:
	puzzle = make(LevelManager.read_json("res://data/world5_puzzles.json")["%03d" % number])
	if done():
		puzzle.finish()
	dress()

func prompt_for(what: String) -> String:
	if done():
		return ""
	if what == "undo":
		return "Undo" if puzzle.can_undo() else ""
	if what == "again":
		return "Again" if puzzle.can_undo() else ""
	return tap_prompt(what)

func press(what: String) -> void:
	if prompt_for(what) == "":
		return
	if what == "undo":
		picked = -1
		puzzle.undo()
		Audio.sfx("key", -6.0)
	elif what == "again":
		picked = -1
		EventBus.puzzle_failed.emit()
		puzzle.again()
		Audio.sfx("key", -6.0)
	else:
		tap(what)
	_after()

func _after() -> void:
	if puzzle.is_solved():
		picked = -1
		Audio.sfx("board_done", -6.0)
		if not puzzle.advance():
			dress()
			GameState.set_flag(solved_flag())
			return
	dress()

# --- Show me the next step (StepHelp) ---
## Flags set on the way through this puzzle, besides the last one.
func milestones() -> Array:
	return []

func help_step(goal: String) -> Dictionary:
	var flag := goal.trim_prefix("flag:")
	if done() or not (flag == solved_flag() or flag in milestones()):
		return {}
	var step := help_move()
	if step.is_empty():
		step = {"say": "Undo.", "what": "undo"} if puzzle.can_undo() else {}
	if step.is_empty():
		return {}
	return {"say": step.say, "at": StepHelp.tap_of(self, step.what), "key": "%d%s%d%s" % [puzzle.stage, puzzle.now, picked, step.what]}

## The next tap as {"say", "what"}, or nothing if the board has to be taken back first. A room whose moves can be made in
## any order overrides this.
func help_move() -> Dictionary:
	var trial := make(puzzle.boards)
	trial.stage = puzzle.stage
	trial.load_board()
	var states := [trial.now]
	for move in trial.board().solution:
		trial.apply(move)
		states.append(trial.now)
	for k in range(states.size() - 2, -1, -1):
		if states[k] == puzzle.now:
			return tap_for(trial.board().solution[k])
	return {}

## A move of the solution as the tap that makes it (or that gets it ready).
func tap_for(_move: Variant) -> Dictionary:
	return {}

## For moves made of two taps: the first thing, then the second.
func two_taps(move: Array, thing: String, first: String, second: String) -> Dictionary:
	var a := int(move[0])
	var b := int(move[1])
	if picked < 0:
		return {"say": first, "what": thing + str(a)}
	if picked == a:
		return {"say": second, "what": thing + str(b)}
	return {"say": "Put that one back.", "what": thing + str(picked)}
