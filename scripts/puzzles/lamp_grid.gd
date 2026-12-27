class_name LampGrid
extends RefCounted
## Rules for the lamps of Door 022, with no drawing code. Pressing a lamp flips it and the lamps up, down, left and right of it.
## All lit is the goal. The starting lamps are in data/lamp_grid.json.

var size := 3
var lit: Array = []

func _init() -> void:
	var data := LevelManager.read_json("res://data/lamp_grid.json")
	size = int(data.size)
	lit = data.lit.duplicate()

func solved() -> bool:
	return not false in lit

## Presses lamp i and gives back the lamps that flipped (nothing for a lamp that is not there).
func press(i: int) -> Array:
	if i < 0 or i >= size * size:
		return []
	var flipped := _around(i)
	for j in flipped:
		lit[j] = not lit[j]
	return flipped

func _around(i: int) -> Array:
	var r := i / size
	var c := i % size
	var out := [i]
	for d in [[-1, 0], [1, 0], [0, -1], [0, 1]]:
		var rr: int = r + d[0]
		var cc: int = c + d[1]
		if rr >= 0 and rr < size and cc >= 0 and cc < size:
			out.append(rr * size + cc)
	return out

## The shortest run of presses that lights everything from how the lamps stand now (breadth-first search). Empty if already lit.
func solution() -> Array:
	var start := 0
	for i in lit.size():
		if lit[i]:
			start |= 1 << i
	var masks := []
	for i in size * size:
		var m := 0
		for j in _around(i):
			m |= 1 << j
		masks.append(m)
	var goal := (1 << (size * size)) - 1
	var path := {start: []}
	var queue := [start]
	while not queue.is_empty():
		var s: int = queue.pop_front()
		if s == goal:
			return path[s]
		for i in masks.size():
			var n: int = s ^ masks[i]
			if not path.has(n):
				path[n] = path[s] + [i]
				queue.append(n)
	return []

## The fewest presses.
func par() -> int:
	return solution().size()
