class_name TileTrap
extends RefCounted
## Rules for Door 060, with no drawing code. Delete a tile; then the Administrator steps one tile toward the nearest way out.
## He is trapped when no tiles lead from him to any way out. A cell is row * size + column. Data in data/tile_trap.json.

var stages: Array = []
var stage := 0
var size := 0
var exits := 0            ## a bit for each way out
var present := 0          ## a bit for each tile still there, the ways out included
var at := 0               ## where he is
var history: Array = []   ## [present, at] before each delete
var _left := 0            ## bits not in the first column
var _right := 0           ## bits not in the last column
var _seen := {}

func _init() -> void:
	stages = LevelManager.read_json("res://data/tile_trap.json").stages
	load_stage(0)

func load_stage(n: int) -> void:
	stage = n
	var rows: Array = stages[n].rows
	size = rows.size()
	exits = 0
	present = 0
	history = []
	_left = 0
	_right = 0
	for r in size:
		for c in size:
			var bit := 1 << (r * size + c)
			if c > 0:
				_left |= bit
			if c < size - 1:
				_right |= bit
			var ch: String = String(rows[r])[c]
			if ch != ".":
				present |= bit
			if ch == "E":
				exits |= bit
			if ch == "A":
				at = r * size + c

func there(cell: int) -> bool:
	return present & (1 << cell) != 0

func is_exit(cell: int) -> bool:
	return exits & (1 << cell) != 0

## His next tile on a board, or -1 if nothing leads out. Equal ways go up, right, down, left.
func step(tiles: int, from: int) -> int:
	var me := 1 << from
	var seen := exits & tiles
	if seen & me:
		return from
	var layer := seen
	while true:
		var grown := layer | (layer << size) | (layer >> size) | ((layer & _left) >> 1) | ((layer & _right) << 1)
		var fresh := grown & tiles & ~seen
		if fresh == 0:
			return -1
		if fresh & me:
			break
		seen |= fresh
		layer = fresh
	var x := from % size
	var y := from / size
	if y > 0 and layer & (1 << (from - size)):
		return from - size
	if x < size - 1 and layer & (1 << (from + 1)):
		return from + 1
	if y < size - 1 and layer & (1 << (from + size)):
		return from + size
	return from - 1

func next_step() -> int:
	return step(present, at)

func trapped() -> bool:
	return next_step() < 0

func can_delete(cell: int) -> bool:
	return cell >= 0 and cell < size * size and cell != at and there(cell) and not is_exit(cell) and not trapped()

## Deletes a tile and moves him. "trapped", "moved", "escaped" (he stands on a way out), or "" if it cannot be done.
func delete(cell: int) -> String:
	if not can_delete(cell):
		return ""
	history.append([present, at])
	present &= ~(1 << cell)
	var next := next_step()
	if next < 0:
		return "trapped"
	at = next
	return "escaped" if is_exit(at) else "moved"

func undo() -> void:
	if not history.is_empty():
		var was: Array = history.pop_back()
		present = was[0]
		at = was[1]

func reset() -> void:
	load_stage(stage)

## Whether this board can be won with this many deletes or fewer. For the tests.
func wins_within(deletes: int) -> bool:
	_seen = {}
	return _search(present, at, deletes)

func _search(tiles: int, from: int, left: int) -> bool:
	var key := "%d,%d,%d" % [tiles, from, left]
	if _seen.has(key):
		return false
	_seen[key] = true
	# with one delete left it has to fall on the way he means to take
	var only := -1
	if left == 1:
		only = 0
		var walk := from
		while not is_exit(walk):
			walk = step(tiles, walk)
			only |= 1 << walk
	for cell in size * size:
		var bit := 1 << cell
		if not tiles & bit or exits & bit or cell == from or not only & bit:
			continue
		var next := step(tiles & ~bit, from)
		if next < 0:
			return true
		if left > 1 and not is_exit(next) and _search(tiles & ~bit, next, left - 1):
			return true
	return false
