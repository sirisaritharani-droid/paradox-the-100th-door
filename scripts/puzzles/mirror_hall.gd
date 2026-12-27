class_name MirrorHall
extends RefCounted
## Door 040: the Guardian's light, and stone mirrors on rails. No drawing here; the layouts are in data/mirror_hall.json.
## The floor is 7 by 7. A cell is (column, row): column to the right, row away from the entrance.

const SIZE := 7

var stages: Array = []
var stage := 0
var at: Array[int] = []       ## where each mirror stands: its place along its own rail
var moves := 0

func _init() -> void:
	stages = LevelManager.read_json("res://data/mirror_hall.json").stages
	start(0)

## Sets the mirrors out for a stage.
func start(n: int) -> void:
	stage = n
	moves = 0
	at.clear()
	for m in stages[n].mirrors:
		at.append(int(m.start))

func mirrors() -> Array:
	return stages[stage].mirrors

func crystals() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for c in stages[stage].crystals:
		out.append(Vector2i(c[0], c[1]))
	return out

func pillars() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for c in stages[stage].pillars:
		out.append(Vector2i(c[0], c[1]))
	return out

func entry() -> Vector2i:
	return Vector2i(stages[stage].entry[0][0], stages[stage].entry[0][1])

func heading() -> Vector2i:
	return Vector2i(stages[stage].entry[1][0], stages[stage].entry[1][1])

## The cell of mirror i when it stands at `stop` (a place along its rail).
func cell(i: int, stop: int) -> Vector2i:
	var m: Dictionary = mirrors()[i]
	return Vector2i(stop, int(m.line)) if m.axis == "row" else Vector2i(int(m.line), stop)

func mirror_cell(i: int) -> Vector2i:
	return cell(i, at[i])

## Slides mirror i. false (and no move counted) if it is there already, the stop is not on its rail, or another mirror is.
func slide(i: int, stop: int) -> bool:
	if stop == at[i] or not mirrors()[i].stops.any(func(s): return int(s) == stop):
		return false
	for j in at.size():
		if j != i and mirror_cell(j) == cell(i, stop):
			return false
	at[i] = stop
	moves += 1
	return true

## The beam as it is: "points" are the cells where it starts, turns and ends (the last may be one past the edge),
## "lit" the crystals it passes.
func trace() -> Dictionary:
	var here := entry()
	var dir := heading()
	var points: Array[Vector2i] = [here]
	var lit: Array[Vector2i] = []
	var seen := {}
	var glass := crystals()
	var solid := pillars()
	while here.x >= 0 and here.x < SIZE and here.y >= 0 and here.y < SIZE:
		var key := [here, dir]
		if seen.has(key) or here in solid:
			break
		seen[key] = true
		if here in glass and not here in lit:
			lit.append(here)
		for i in at.size():
			if mirror_cell(i) == here:
				dir = Vector2i(dir.y, dir.x) if mirrors()[i].kind == "/" else Vector2i(-dir.y, -dir.x)
				points.append(here)
		here += dir
	points.append(here)
	return {"points": points, "lit": lit}

func solved() -> bool:
	return trace().lit.size() == crystals().size()

## The fewest moves that solve this stage from how it was set out. -1 if it cannot be done.
func par() -> int:
	var keep := at.duplicate()
	var best := -1
	var list := mirrors()
	for n in int(pow(5, list.size())):
		var k := n
		var changed := 0
		var cells := {}
		for i in list.size():
			at[i] = int(list[i].stops[k % 5])
			k /= 5
			cells[mirror_cell(i)] = true
			if at[i] != int(list[i].start):
				changed += 1
		if cells.size() == list.size() and (best < 0 or changed < best) and solved():
			best = changed
	at.assign(keep)
	return best
