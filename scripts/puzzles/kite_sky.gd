class_name KiteSky
extends PuzzleState
## Door 091: a kite on a 6 by 6 sky. A move takes it one square, then the wind pushes it one square. The wind turns a
## quarter after every move. Pass all the ribbons and reach the post. now is {"at": cell, "turn": moves made, "got": [cells]}.

const SIDE := 6
const STEPS: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]     ## up, right, down, left

func start_of(b: Dictionary) -> Variant:
	return {"at": int(b.start), "turn": 0, "got": []}

## The wind `later` moves from now, as a direction.
func wind(later := 0) -> int:
	return (int(board().wind) + int(now.turn) + later) % 4

## The square one step from a cell, or -1 off the sky or into a tree.
func beside(cell: int, dir: int) -> int:
	var to := Vector2i(cell % SIDE, cell / SIDE) + STEPS[dir]
	if to.x < 0 or to.x >= SIDE or to.y < 0 or to.y >= SIDE:
		return -1
	var n := to.y * SIDE + to.x
	return -1 if n in PuzzleState.ints(board().trees) else n

func can_move(dir: int) -> bool:
	return beside(int(now.at), dir) >= 0

func apply(move: Variant) -> bool:
	var dir := int(move)
	if not can_move(dir):
		return false
	var next: Dictionary = now.duplicate(true)
	_fly(next, beside(int(now.at), dir))
	# home with everything: the wind does not get a last word
	if not _home(next):
		var pushed := beside(next.at, wind())
		if pushed >= 0:
			_fly(next, pushed)
	next.turn = int(next.turn) + 1
	change(next)
	return true

func _fly(state: Dictionary, cell: int) -> void:
	state.at = cell
	if cell in PuzzleState.ints(board().ribbons) and not cell in state.got:
		state.got.append(cell)

func _home(state: Dictionary) -> bool:
	return state.got.size() == board().ribbons.size() and int(state.at) == int(board().post)

func is_solved() -> bool:
	return _home(now)
