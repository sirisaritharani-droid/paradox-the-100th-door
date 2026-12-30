class_name TwoFloors
extends RefCounted
## Door 062: a floor of one-metre tiles with gaps that differ in the two times. No drawing here.
## A cell is (column, row): column 0 is on the left, row 0 is nearest the door.

const COLS := 5
## Nearest row first. '#' floor in both times, 'N' only now, 'T' only then, '.' a gap in both, 'S' a core stand (floor in both).
const ROWS := ["#NNNN", "S#N.T", ".#.TN", ".T#TT", "NNNNS", "N.##N", "NNTN.", "S.N.T", "T#.T."]
const STANDS := [Vector2i(0, 1), Vector2i(4, 4), Vector2i(0, 7)]
const START := Vector2i(2, -1)     ## the strip inside the door
const GOAL := Vector2i(2, 9)       ## the far side

static func floor_at(cell: Vector2i, past: bool) -> bool:
	if cell.y < 0 or cell.y >= ROWS.size():
		return true
	return ROWS[cell.y][cell.x] in ["#", "S", "T" if past else "N"]

static func _next(cell: Vector2i) -> Array:
	var out := []
	if cell == START:
		for x in COLS:
			out.append(Vector2i(x, 0))
		return out
	for step in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		var c: Vector2i = cell + step
		if c.x >= 0 and c.x < COLS and c.y >= 0 and c.y < ROWS.size():
			out.append(c)
	if cell.y == 0:
		out.append(START)
	if cell.y == ROWS.size() - 1:
		out.append(GOAL)
	return out

## The way across with the fewest swaps: a list of cells to step on, with a stand's number (int) where to swap.
## Empty if there is no way using these stands.
static func solve(stands: Array = STANDS) -> Array:
	var queue := [[START, false, []]]
	var later := []                    # reached with one swap more
	var seen := {}
	while not queue.is_empty() or not later.is_empty():
		if queue.is_empty():
			queue = later
			later = []
		var state: Array = queue.pop_front()
		var cell: Vector2i = state[0]
		var past: bool = state[1]
		if seen.has([cell, past]):
			continue
		seen[[cell, past]] = true
		if cell == GOAL:
			return state[2]
		for c in _next(cell):
			if floor_at(c, past):
				queue.append([c, past, state[2] + [c]])
		if cell in stands:
			later.append([cell, not past, state[2] + [STANDS.find(cell)]])
	return []
