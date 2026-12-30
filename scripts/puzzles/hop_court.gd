class_name HopCourt
extends PuzzleState
## Door 084: chalk squares. From a square you jump exactly as far as its dots say, up, down or sideways.
## now[0] is the square stood on; squares are numbered along the rows from the top left.

const SIDE := 4

func start_of(b: Dictionary) -> Variant:
	return [int(b.start)]

func dots(cell: int) -> int:
	return int(board().dots[cell])

func home() -> int:
	return int(board().home)

func targets() -> Array:
	var at: int = now[0]
	var d := dots(at)
	var here := Vector2i(at % SIDE, at / SIDE)
	var out := []
	for way in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
		var to: Vector2i = here + way * d
		if to.x >= 0 and to.x < SIDE and to.y >= 0 and to.y < SIDE:
			out.append(to.y * SIDE + to.x)
	return out

func apply(move: Variant) -> bool:
	if not int(move) in targets():
		return false
	change([int(move)])
	return true

func is_solved() -> bool:
	return now[0] == home()
