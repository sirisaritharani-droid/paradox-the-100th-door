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
