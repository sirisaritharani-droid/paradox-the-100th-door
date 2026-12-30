class_name WatchLines
extends RefCounted
## Rules for Door 048, with no drawing code. A doll lights its own square and its row and column as far as the first
## block. Every open square lit, with all the dolls down, is the goal. The floor is in data/watch_lines.json.

const AWAY := Vector2i(-1, -1)      ## a doll not on the floor
const DIRS := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

var size := 7
var blocks: Array = []
var at: Array = []       ## where each doll stands, or AWAY

func _init() -> void:
	var data := LevelManager.read_json("res://data/watch_lines.json")
	size = int(data.size)
	blocks = data.blocks.map(func(c): return Vector2i(int(c[0]), int(c[1])))
	for i in int(data.dolls):
		at.append(AWAY)

func reset() -> void:
	at.fill(AWAY)

func is_open(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < size and cell.y < size and not cell in blocks

func doll_at(cell: Vector2i) -> int:
	return at.find(cell)

func place(doll: int, cell: Vector2i) -> bool:
	if not is_open(cell) or doll_at(cell) >= 0:
		return false
	at[doll] = cell
	return true

func take(doll: int) -> void:
	at[doll] = AWAY

func sees(from: Vector2i) -> Array:
	var out := [from]
	for d in DIRS:
		var cell: Vector2i = from + d
		while is_open(cell):
			out.append(cell)
			cell += d
	return out

## Every square some doll can see, as a set.
func lit() -> Dictionary:
	var out := {}
	for cell in at:
		if cell != AWAY:
			for seen in sees(cell):
				out[seen] = true
	return out

func open_squares() -> Array:
	var out := []
	for y in size:
		for x in size:
			if is_open(Vector2i(x, y)):
				out.append(Vector2i(x, y))
	return out

func solved() -> bool:
	return not AWAY in at and lit().size() == open_squares().size()

## Every way of standing three dolls that lights the whole floor.
func solutions() -> Array:
	var squares := open_squares()
	var out := []
	for i in squares.size():
		for j in range(i + 1, squares.size()):
			for k in range(j + 1, squares.size()):
				var seen := {}
				for from in [squares[i], squares[j], squares[k]]:
					for cell in sees(from):
						seen[cell] = true
				if seen.size() == squares.size():
					out.append([squares[i], squares[j], squares[k]])
	return out
