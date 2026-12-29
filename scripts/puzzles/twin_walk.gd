class_name TwinWalk
extends RefCounted
## Rules for Door 042, with no drawing code. Two walkers on two floors move at the same press. Up and down are the same
## for both; left and right are swapped for the second. A walker that meets a block or the edge stays put.
## Both on their lights at once is the goal. The floors are in data/twin_walk.json. Cells are Vector2i(column, row), row 0 the far one.

const DIRS := {"up": Vector2i(0, -1), "down": Vector2i(0, 1), "left": Vector2i(-1, 0), "right": Vector2i(1, 0)}
const MIRRORED := {"up": "up", "down": "down", "left": "right", "right": "left"}

var size := 5
var blocks: Array = []     ## for each of the two floors, its blocked cells
var start: Array = []
var goal: Array = []
var at: Array = []         ## where the two walkers stand

func _init() -> void:
	var data := LevelManager.read_json("res://data/twin_walk.json")
	size = int(data.size)
	var cell := func(c: Array) -> Vector2i: return Vector2i(int(c[0]), int(c[1]))
	for floor_data in data.floors:
		blocks.append(floor_data.blocks.map(cell))
		start.append(cell.call(floor_data.start))
		goal.append(cell.call(floor_data.goal))
	reset()

func reset() -> void:
	at = start.duplicate()

func solved() -> bool:
	return at == goal

## Presses one arrow. Gives back which of the two moved.
func press(dir: String) -> Array:
	if not DIRS.has(dir):
		return [false, false]
	var next := _step(at, dir)
	var moved := [next[0] != at[0], next[1] != at[1]]
	at = next
	return moved

func _step(from: Array, dir: String) -> Array:
	var out := []
	for i in 2:
		var to: Vector2i = from[i] + DIRS[dir if i == 0 else MIRRORED[dir]]
		var free: bool = to.x >= 0 and to.y >= 0 and to.x < size and to.y < size and not to in blocks[i]
		out.append(to if free else from[i])
	return out

## The shortest run of arrows from how they stand now (breadth-first search). Empty if already there, or if there is none.
func solution() -> Array:
	var path := {str(at): []}
	var queue := [at]
	while not queue.is_empty():
		var s: Array = queue.pop_front()
		if s == goal:
			return path[str(s)]
		for dir in DIRS:
			var n := _step(s, dir)
			if not path.has(str(n)):
				path[str(n)] = path[str(s)] + [dir]
				queue.append(n)
	return []

## The fewest presses.
func par() -> int:
	return solution().size()
