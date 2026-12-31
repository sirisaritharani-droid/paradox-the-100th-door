class_name WindowSlide
extends PuzzleState
## Door 097: a wall of 3 by 3 windows, some lit. A move slides one row or column round by one. Make it match the picture
## of home. now is nine 0s and 1s. Moves: 0-2 slide row 0-2 left, 3-5 right, 6-8 slide column 0-2 up, 9-11 down.

func start_of(b: Dictionary) -> Variant:
	return PuzzleState.ints(b.start)

## The squares of the row or column a move slides, in order.
static func line_of(move: int) -> Array:
	var k := move % 3
	return [3 * k, 3 * k + 1, 3 * k + 2] if move < 6 else [k, k + 3, k + 6]

func apply(move: Variant) -> bool:
	var m := int(move)
	var cells := line_of(m)
	var step := 1 if m / 3 == 0 or m / 3 == 2 else -1
	var next: Array = now.duplicate()
	for i in 3:
		next[cells[i]] = now[cells[posmod(i + step, 3)]]
	change(next)
	return true

func is_solved() -> bool:
	return now == PuzzleState.ints(board().goal)
