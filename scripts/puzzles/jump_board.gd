class_name JumpBoard
extends RefCounted
## Rules for Door 044, with no drawing code. A toy jumps two squares in a straight line, over another toy, into an empty
## square. The toy jumped over goes into the bin. One toy left is the goal. The board is in data/jump_board.json.

const DIRS := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

var size := 4
var start: Array = []      ## where each toy begins, by the toy's number
var at: Array = []         ## where each toy stands now; BINNED once it has been jumped over
var history: Array = []    ## the positions before each jump, for Undo

const BINNED := Vector2i(-1, -1)

func _init() -> void:
	var data := LevelManager.read_json("res://data/jump_board.json")
	size = int(data.size)
	start = data.toys.map(func(c): return Vector2i(int(c[0]), int(c[1])))
	reset()

func reset() -> void:
	at = start.duplicate()
	history.clear()

func toy_at(cell: Vector2i) -> int:
	return at.find(cell)

func left() -> int:
	return at.filter(func(c): return c != BINNED).size()

func solved() -> bool:
	return left() == 1

## The squares the toy can jump to.
func targets(toy: int) -> Array:
	var out := []
	if toy < 0 or at[toy] == BINNED:
		return out
	for d in DIRS:
		var over: Vector2i = at[toy] + d
		var to: Vector2i = at[toy] + d * 2
		if to.x >= 0 and to.y >= 0 and to.x < size and to.y < size and toy_at(over) >= 0 and toy_at(to) < 0:
			out.append(to)
	return out

## Jumps. Gives back the number of the toy that goes to the bin, or -1 if that jump cannot be made.
func jump(toy: int, to: Vector2i) -> int:
	if not to in targets(toy):
		return -1
	var over := toy_at((at[toy] + to) / 2)
	history.append(at.duplicate())
	at[toy] = to
	at[over] = BINNED
	return over

func undo() -> bool:
	if history.is_empty():
		return false
	at = history.pop_back()
	return true

## A run of [toy, square] jumps that wins from here. Empty if already won, or if there is none.
func solution() -> Array:
	if solved():
		return []
	for toy in at.size():
		for to in targets(toy):
			jump(toy, to)
			var rest := solution()
			var won := solved() or not rest.is_empty()
			var step := [toy, to]
			undo()
			if won:
				return [step] + rest
	return []

## The fewest jumps: every jump bins one toy.
func par() -> int:
	return start.size() - 1
