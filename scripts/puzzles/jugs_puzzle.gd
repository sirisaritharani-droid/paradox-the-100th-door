class_name JugsPuzzle
extends RefCounted
## Rules for the buckets in Door 005, with no drawing code, so it can be tested on its own.
## Two buckets, a tap and a drain. Fill one, empty one, or pour one into the other.
## The crab pool wants exactly TARGET in a bucket. par() is the fewest moves that can do it.

const CAPS := [7, 4]                       ## cups each bucket holds
const TARGET := 5                          ## cups the crab pool asks for
const MOVES := ["fill_0", "fill_1", "empty_0", "empty_1", "pour_0", "pour_1"]   ## pour_0 = bucket 0 into bucket 1

var level: Array = [0, 0]
var moves := 0

func reset() -> void:
	level = [0, 0]
	moves = 0

func solved() -> bool:
	return TARGET in level

## The state after one move, or the same state if the move changes nothing.
static func step(state: Array, move: String) -> Array:
	var s := state.duplicate()
	var i := int(move.get_slice("_", 1))
	var j := 1 - i
	match move.get_slice("_", 0):
		"fill":
			s[i] = CAPS[i]
		"empty":
			s[i] = 0
		"pour":
			var amount := mini(s[i], CAPS[j] - s[j])
			s[i] -= amount
			s[j] += amount
	return s

## Does this move change anything? Pouring an empty bucket, or into a full one, does not.
static func useful(state: Array, move: String) -> bool:
	return step(state, move) != state

func apply(move: String) -> bool:
	if not move in MOVES or solved() or not useful(level, move):
		return false
	level = step(level, move)
	moves += 1
	return true

## The fewest moves from empty to the target (breadth-first search). -1 if it cannot be done.
static func par() -> int:
	var start := [0, 0]
	var seen := {start: 0}
	var queue: Array = [start]
	while not queue.is_empty():
		var s: Array = queue.pop_front()
		if TARGET in s:
			return seen[s]
		for m in MOVES:
			var n := step(s, m)
			if not seen.has(n):
				seen[n] = seen[s] + 1
				queue.append(n)
	return -1
