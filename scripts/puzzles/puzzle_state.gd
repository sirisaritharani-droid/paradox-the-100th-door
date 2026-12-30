class_name PuzzleState
extends RefCounted
## The rules side of a World 5 puzzle: a few small boards in turn, each with Undo and Again. No drawing here.
## A puzzle overrides start_of (the state a board starts in), is_solved, and apply (a move as written in the data).

var boards: Array = []     ## from data/world5_puzzles.json
var stage := 0
var now: Variant
var _history: Array = []

func _init(data: Array = []) -> void:
	boards = data
	if not boards.is_empty():
		load_board()

func board() -> Dictionary:
	return boards[stage]

func start_of(_board: Dictionary) -> Variant:
	return []

func is_solved() -> bool:
	return false

## Makes one move. Returns whether it was allowed.
func apply(_move: Variant) -> bool:
	return false

## Every move goes through here, so that Undo can take it back.
func change(next: Variant) -> void:
	_history.append(now.duplicate(true))
	now = next

func can_undo() -> bool:
	return not _history.is_empty()

func undo() -> void:
	if can_undo():
		now = _history.pop_back()

func again() -> void:
	load_board()

func load_board() -> void:
	now = start_of(board())
	_history.clear()

## On to the next board, if there is one.
func advance() -> bool:
	if stage + 1 >= boards.size():
		return false
	stage += 1
	load_board()
	return true

## The last board, solved: how a finished room looks when it is loaded again.
func finish() -> void:
	stage = boards.size() - 1
	load_board()
	for move in board().solution:
		apply(move)
	_history.clear()

static func ints(a: Array) -> Array:
	return a.map(func(x): return ints(x) if x is Array else int(x))
