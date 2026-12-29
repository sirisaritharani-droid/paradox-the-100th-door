class_name ColourFlood
extends RefCounted
## Rules for Door 046, with no drawing code. The spill is the start square and every square of its colour that touches
## it. Pouring a colour turns the whole spill that colour, so it joins what touches it in that colour. One colour all
## over is the goal. There is no limit on pours. The floor is in data/colour_flood.json.

const COLOURS := 3

var size := 5
var start := 0                 ## the square the spill began on, counted along the rows
var first: Array = []          ## the floor as it begins
var at: Array = []             ## the colour of every square now
var history: Array = []        ## the floor before each pour, for Undo

func _init() -> void:
	var data := LevelManager.read_json("res://data/colour_flood.json")
	size = int(data.size)
	start = int(data.start[1]) * size + int(data.start[0])
	for row in data.floor:
		for colour in row:
			first.append(int(colour))
	reset()

func reset() -> void:
	at = first.duplicate()
	history.clear()

func pours() -> int:
	return history.size()

func solved() -> bool:
	return at.count(at[0]) == at.size()

func spill() -> Array:
	return _spill(at)

func _spill(floor_now: Array) -> Array:
	var seen := [start]
	var i := 0
	while i < seen.size():
		var square: int = seen[i]
		i += 1
		var x := square % size
		for next in [square - size, square + size, square - 1 if x > 0 else -1, square + 1 if x < size - 1 else -1]:
			if next >= 0 and next < floor_now.size() and floor_now[next] == floor_now[start] and not next in seen:
				seen.append(next)
	return seen

func _poured(floor_now: Array, colour: int) -> Array:
	var out := floor_now.duplicate()
	for square in _spill(floor_now):
		out[square] = colour
	return out

## Pours a colour on the spill. False if the spill is that colour already.
func pour(colour: int) -> bool:
	if colour < 0 or colour >= COLOURS or colour == at[start]:
		return false
	history.append(at)
	at = _poured(at, colour)
	return true

func undo() -> bool:
	if history.is_empty():
		return false
	at = history.pop_back()
	return true

## The shortest run of pours from here (breadth-first search). Empty if already one colour.
func solution() -> Array:
	var queue := [[at, []]]
	var seen := {str(at): true}
	while not queue.is_empty():
		var entry: Array = queue.pop_front()
		var floor_now: Array = entry[0]
		if floor_now.count(floor_now[0]) == floor_now.size():
			return entry[1]
		for colour in COLOURS:
			if colour == floor_now[start]:
				continue
			var next := _poured(floor_now, colour)
			if not seen.has(str(next)):
				seen[str(next)] = true
				queue.append([next, entry[1] + [colour]])
	return []

## The fewest pours.
func par() -> int:
	return solution().size()
