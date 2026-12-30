class_name FlipStack
extends RefCounted
## Door 071: a stack of plates. Tapping one flips it and everything above it, as one. Biggest belongs at the bottom.
## The stack is listed bottom first, by size 1 (smallest) to 5. No drawing here.

const START := [3, 1, 4, 2, 5]
const DONE := [5, 4, 3, 2, 1]

var stack := START.duplicate()
var _history := []

## Flips from position i (0 is the bottom) to the top. The top plate alone does not move.
func can_flip(i: int) -> bool:
	return i >= 0 and i < stack.size() - 1

func flip(i: int) -> void:
	if can_flip(i):
		_history.append(stack.duplicate())
		var upper := stack.slice(i)
		upper.reverse()
		stack = stack.slice(0, i) + upper

func can_undo() -> bool:
	return not _history.is_empty()

func undo() -> void:
	if can_undo():
		stack = _history.pop_back()

func again() -> void:
	stack = START.duplicate()
	_history = []

func finish() -> void:
	stack = DONE.duplicate()

func solved() -> bool:
	return stack == DONE

## The fewest flips from here, as plate positions to tap.
func shortest() -> Array:
	var queue := [[stack.duplicate(), []]]
	var seen := {stack.duplicate(): true}
	while not queue.is_empty():
		var state: Array = queue.pop_front()
		if state[0] == DONE:
			return state[1]
		for i in DONE.size() - 1:
			var upper: Array = state[0].slice(i)
			upper.reverse()
			var next: Array = state[0].slice(0, i) + upper
			if not seen.has(next):
				seen[next] = true
				queue.append([next, state[1] + [i]])
	return []
