class_name OrreryPuzzle
extends RefCounted
## Door 015: the orrery. Three rings (inner, middle, outer), each with six positions, and a star mark at position 0.
## Three cranks each turn two rings one step on: crank 0 the inner and middle, crank 1 the middle and outer, crank 2 the
## outer and inner. Turning past 5 carries on round to 0, so nothing can get stuck. The goal is all three at the star.
## The start is in data/orrery.json. par() is the fewest turns (breadth-first search). Nothing here draws.

const DATA := "res://data/orrery.json"
static var _data := {}

var pos: Array = []
var turns := 0

static func data() -> Dictionary:
	if _data.is_empty():
		_data = LevelManager.read_json(DATA)
	return _data

static func positions() -> int:
	return int(data().positions)

static func start() -> Array:
	var out: Array = []
	for v in data().start:
		out.append(int(v))
	return out

## Which two rings a crank turns.
static func rings_of(crank: int) -> Array:
	var out: Array = []
	for v in data().cranks[crank]:
		out.append(int(v))
	return out

static func crank_count() -> int:
	return data().cranks.size()

func _init() -> void:
	reset()

func reset() -> void:
	pos = start()
	turns = 0

static func is_home(state: Array) -> bool:
	return state.all(func(v): return v == 0)

func solved() -> bool:
	return is_home(pos)

## The state after one turn of a crank.
static func step(state: Array, crank: int) -> Array:
	var s := state.duplicate()
	for ring in rings_of(crank):
		s[ring] = (s[ring] + 1) % positions()
	return s

## Turn a crank. False if there is no such crank, or the planets are already in a row.
func turn(crank: int) -> bool:
	if crank < 0 or crank >= crank_count() or solved():
		return false
	pos = step(pos, crank)
	turns += 1
	return true

## The fewest turns from `from` to all three at the star. -1 if it cannot be done.
static func par(from: Array = []) -> int:
	var begin: Array = from if not from.is_empty() else start()
	var seen := {begin: 0}
	var queue: Array = [begin]
	while not queue.is_empty():
		var s: Array = queue.pop_front()
		if is_home(s):
			return seen[s]
		for c in crank_count():
			var n := step(s, c)
			if not seen.has(n):
				seen[n] = seen[s] + 1
				queue.append(n)
	return -1
