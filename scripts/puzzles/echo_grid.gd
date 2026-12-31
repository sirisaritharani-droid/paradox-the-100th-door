class_name EchoGrid
extends PuzzleState
## Door 099: walk to the way out. Remember puts you back at the start, and your earlier self walks the same squares again,
## one for each one of yours, stepping first; then it stands where it ended. A gate is open while that self stands on its
## plate (or in the gate itself). Maps: '#' wall, S start, E way out, a and b plates, A and B their gates.
## now is {"me": cell, "trail": [cells walked], "ghost": [the trail remembered]}. Cells are y * WIDE + x.
## Moves: up, right, down, left, REMEMBER.

const WIDE := 7
const REMEMBER := 4
const STEPS: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]

func start_of(b: Dictionary) -> Variant:
	var s := _find(b, "S")
	return {"me": s, "trail": [s], "ghost": []}

static func _find(b: Dictionary, mark: String) -> int:
	for y in b.map.size():
		var x: int = String(b.map[y]).find(mark)
		if x >= 0:
			return y * WIDE + x
	return -1

func width() -> int:
	return String(board().map[0]).length()

func height() -> int:
	return board().map.size()

## What is on a square; a wall off the edge.
func at(cell: int) -> String:
	var x := cell % WIDE
	var y := cell / WIDE
	if cell < 0 or y >= height() or x >= width():
		return "#"
	return String(board().map[y])[x]

## Where the earlier self is after so many steps, or -1 if there is none.
func ghost_at(steps: int) -> int:
	return -1 if now.ghost.is_empty() else int(now.ghost[mini(steps, now.ghost.size() - 1)])

func steps_taken() -> int:
	return now.trail.size() - 1

## Whether a gate stands open for the earlier self at a given step.
func open(cell: int, steps: int) -> bool:
	var g := ghost_at(steps)
	return g >= 0 and (g == cell or at(g) == at(cell).to_lower())

## Where a step would end, or -1 into a wall or a shut gate.
func beside(dir: int) -> int:
	var x: int = int(now.me) % WIDE + STEPS[dir].x
	var y: int = int(now.me) / WIDE + STEPS[dir].y
	if x < 0 or x >= width() or y < 0 or y >= height():
		return -1
	var n := y * WIDE + x
	if at(n) == "#" or (at(n) in ["A", "B"] and not open(n, steps_taken() + 1)):
		return -1
	return n

func can_remember() -> bool:
	return steps_taken() > 0

func apply(move: Variant) -> bool:
	var m := int(move)
	var next: Dictionary = now.duplicate(true)
	if m == REMEMBER:
		if not can_remember():
			return false
		var s := _find(board(), "S")
		next.ghost = now.trail.duplicate()
		next.trail = [s]
		next.me = s
	else:
		var n := beside(m)
		if n < 0:
			return false
		next.me = n
		next.trail.append(n)
	change(next)
	return true

func is_solved() -> bool:
	return at(int(now.me)) == "E"
