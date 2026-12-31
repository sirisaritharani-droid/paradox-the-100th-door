class_name PedalFloor
extends PuzzleState
## Door 098: a rabbit on a 6 by 6 floor. Blocks are circles or squares; one shape stands and blocks the way, the other
## lies flat. Stepping on a pedal stands its own shape up and lays the other down. Reach the basket.
## now is {"at": cell, "up": the shape standing (0 circle, 1 square), "changes": how often that has changed}.
## A move is a direction: up, right, down, left.

const SIDE := 6
const STEPS: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]

func start_of(b: Dictionary) -> Variant:
	return {"at": int(b.start), "up": 0, "changes": 0}

func blocks(shape: int) -> Array:
	return PuzzleState.ints(board().blocks[shape])

func pedals(shape: int) -> Array:
	return PuzzleState.ints(board().pedals[shape])

## Where a step would end, or -1 off the floor or into a standing block.
func beside(dir: int) -> int:
	var to := Vector2i(int(now.at) % SIDE, int(now.at) / SIDE) + STEPS[dir]
	if to.x < 0 or to.x >= SIDE or to.y < 0 or to.y >= SIDE:
		return -1
	var n := to.y * SIDE + to.x
	return -1 if n in blocks(now.up) else n

func apply(move: Variant) -> bool:
	var to := beside(int(move))
	if to < 0:
		return false
	var next: Dictionary = now.duplicate()
	next.at = to
	for shape in 2:
		if to in pedals(shape) and next.up != shape:
			next.up = shape
			next.changes += 1
	change(next)
	return true

func is_solved() -> bool:
	return int(now.at) == int(board().goal)
