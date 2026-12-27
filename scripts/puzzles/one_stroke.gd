class_name OneStroke
extends RefCounted
## Door 034: draw every line once without lifting. No drawing here; the shape is in data/one_stroke.json.

var points: Array = []      ## Vector2, across and up
var lines: Array = []       ## [a, b]
var path: Array = []        ## the points visited, from the start

func _init() -> void:
	var data: Dictionary = LevelManager.read_json("res://data/one_stroke.json")
	for p in data.points:
		points.append(Vector2(p[0], p[1]))
	for l in data.lines:
		lines.append([int(l[0]), int(l[1])])
	path = [int(data.start)]

func here() -> int:
	return path[-1]

## The line joining a and b, or -1.
func line_between(a: int, b: int) -> int:
	for i in lines.size():
		if (lines[i][0] == a and lines[i][1] == b) or (lines[i][0] == b and lines[i][1] == a):
			return i
	return -1

func drawn(line: int) -> bool:
	for i in range(1, path.size()):
		if line_between(path[i - 1], path[i]) == line:
			return true
	return false

func is_back(to: int) -> bool:
	return path.size() > 1 and path[-2] == to

func can_go(to: int) -> bool:
	var line := line_between(here(), to)
	return line >= 0 and not drawn(line)

## A tap on a point: draw to it, or step back if it is the one just come from.
func go(to: int) -> bool:
	if is_back(to):
		return back()
	if not can_go(to):
		return false
	path.append(to)
	return true

func back() -> bool:
	if path.size() < 2:
		return false
	path.pop_back()
	return true

func solved() -> bool:
	return path.size() == lines.size() + 1
