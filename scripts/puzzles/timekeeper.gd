class_name Timekeeper
extends RefCounted
## Door 080: the three boards of the Timekeeper, each of a kind met before, and none of them the same. No drawing here.

# --- 1. the clock face: floor tiles that are there now, then, both or never
const COLS := 4
## Nearest row first. '#' floor in both times, 'N' only now, 'T' only then, '.' a gap in both, 'S' a core stand.
const ROWS := ["N.N#", "TTNS", "TTTT", "SNNT", "NNTN"]
const STANDS := [Vector2i(0, 3), Vector2i(3, 1)]      ## left, right
const START := Vector2i(1, -1)
const GOAL := Vector2i(1, 5)

# --- 2. the vines: steps of crate under each pot, and the seeds that make the tops climb 2, 3, 4
const BASES := [1, 0, 2]
const SEEDS := [1, 3, 2]

# --- 3. the gears: places are metres on the board, from its middle
const RADII := [0.15, 0.22, 0.30, 0.38]
const PEGS := [Vector2(-0.256, 0.432), Vector2(0.264, 0.532), Vector2(-0.855, 0.394), Vector2(0.057, 0.078)]
const DRIVE := Vector2(-1.0, 0.0)
const DRIVE_R := 0.2
const HANDS := Vector2(0.595, 0.307)
const HANDS_R := 0.25
const SLACK := 0.02
const ANSWER := [1, 2, -1, 0]        ## the peg of each gear, -1 for the table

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

## The way across with the fewest swaps: cells to step on, with a stand's number (int) where to swap.
static func way_across(stands: Array = STANDS) -> Array:
	var queue := [[START, false, []]]
	var later := []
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

static func vines_stand(planted: Array) -> bool:
	for i in BASES.size():
		if planted[i] == 0 or BASES[i] + planted[i] != i + 2:
			return false
	return true

static func _bites(a: Vector2, ra: float, b: Vector2, rb: float) -> bool:
	return a.distance_to(b) < ra + rb - SLACK

static func _touches(a: Vector2, ra: float, b: Vector2, rb: float) -> bool:
	return absf(a.distance_to(b) - ra - rb) < SLACK

static func fits(at: Array, g: int, peg: int) -> bool:
	var here: Vector2 = PEGS[peg]
	if _bites(here, RADII[g], DRIVE, DRIVE_R) or _bites(here, RADII[g], HANDS, HANDS_R):
		return false
	for other in at.size():
		if other == g or at[other] < 0:
			continue
		if at[other] == peg or _bites(here, RADII[g], PEGS[at[other]], RADII[other]):
			return false
	return true

static func joined(at: Array) -> bool:
	var reached := [[DRIVE, DRIVE_R]]
	var left := []
	for g in at.size():
		if at[g] >= 0:
			left.append([PEGS[at[g]], RADII[g]])
	var i := 0
	while i < reached.size():
		var from: Array = reached[i]
		if _touches(from[0], from[1], HANDS, HANDS_R):
			return true
		for gear in left.duplicate():
			if _touches(from[0], from[1], gear[0], gear[1]):
				reached.append(gear)
				left.erase(gear)
		i += 1
	return false
