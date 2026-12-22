class_name TiltPuzzle
extends RefCounted
## Door 014: the marble board. A 6 by 6 board with pegs and one hole. Tip it one way and the marble rolls until a peg or the
## edge stops it. If it rolls over the hole, it falls in. Cells are (row, column), row 0 at the far edge. Nothing here draws.
## The layout is in data/marble_board.json. par() is the fewest tips that get the marble home (breadth-first search).

const DATA := "res://data/marble_board.json"
const DIRS := {"up": Vector2i(-1, 0), "down": Vector2i(1, 0), "left": Vector2i(0, -1), "right": Vector2i(0, 1)}
static var _data := {}

var marble := Vector2i.ZERO
var tips := 0
var home := false

static func data() -> Dictionary:
	if _data.is_empty():
		_data = LevelManager.read_json(DATA)
	return _data

static func size() -> int:
	return int(data().size)

static func cell(key: String) -> Vector2i:
	var a: Array = data()[key]
	return Vector2i(int(a[0]), int(a[1]))

static func hole() -> Vector2i:
	return cell("hole")

static func start() -> Vector2i:
	return cell("start")

static func pegs() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for p in data().pegs:
		out.append(Vector2i(int(p[0]), int(p[1])))
	return out

static func has_peg(c: Vector2i) -> bool:
	return c in pegs()

func _init() -> void:
	reset()

func reset() -> void:
	marble = start()
	tips = 0
	home = false

func solved() -> bool:
	return home

## Where a marble at `from` goes when the board is tipped: {"path": cells it passes, "fell": did it drop into the hole}.
## The path leaves out the cell it started on. An empty path means the tip changes nothing.
static func roll(from: Vector2i, dir: String) -> Dictionary:
	var path: Array[Vector2i] = []
	if not DIRS.has(dir):
		return {"path": path, "fell": false}
	var step: Vector2i = DIRS[dir]
	var at := from
	while true:
		var next := at + step
		if next.x < 0 or next.y < 0 or next.x >= size() or next.y >= size() or has_peg(next):
			break
		at = next
		path.append(at)
		if at == hole():
			return {"path": path, "fell": true}
	return {"path": path, "fell": false}

## Tip the board. Returns the same dictionary as roll(), and moves the marble.
func tip(dir: String) -> Dictionary:
	if home:
		return {"path": [] as Array[Vector2i], "fell": false}
	var result := roll(marble, dir)
	if not result.path.is_empty():
		marble = result.path[-1]
		tips += 1
		home = result.fell
	return result

## The fewest tips from the start to the hole. -1 if it cannot be done.
static func par() -> int:
	var seen := {start(): 0}
	var queue: Array[Vector2i] = [start()]
	while not queue.is_empty():
		var s: Vector2i = queue.pop_front()
		for d in DIRS:
			var r := roll(s, d)
			if r.path.is_empty():
				continue
			if r.fell:
				return seen[s] + 1
			var n: Vector2i = r.path[-1]
			if not seen.has(n):
				seen[n] = seen[s] + 1
				queue.append(n)
	return -1

## How many different shortest answers there are (the layout is chosen so that there is exactly one).
static func shortest_answers() -> int:
	var best := par()
	var count := 0
	var frontier: Array = [[start(), 0]]
	while not frontier.is_empty():
		var item: Array = frontier.pop_front()
		var s: Vector2i = item[0]
		var depth: int = item[1]
		if depth >= best:
			continue
		for d in DIRS:
			var r := roll(s, d)
			if r.path.is_empty():
				continue
			if r.fell:
				if depth + 1 == best:
					count += 1
				continue
			frontier.append([r.path[-1], depth + 1])
	return count
