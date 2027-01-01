class_name SeesawPuzzle
extends RefCounted
## Door 032: nine pebbles, one heavier, a limited number of weighings. No drawing here.

const COUNT := 9
const LIMIT := 3

var heavy := 0
var used := 0
var shown: Array = []     ## what each weighing showed, as [left, right, result]

func _init(which := -1) -> void:
	heavy = which if which >= 0 else randi() % COUNT

func can_weigh() -> bool:
	return used < LIMIT

## -1 the left side is heavier, 1 the right side, 0 level.
func weigh(left: Array, right: Array) -> int:
	if not can_weigh() or (left.is_empty() and right.is_empty()):
		return 0
	used += 1
	var result := _compare(left, right)
	shown.append([left.duplicate(), right.duplicate(), result])
	return result

func _compare(left: Array, right: Array) -> int:
	if left.size() != right.size():
		return -1 if left.size() > right.size() else 1     # a pebble more outweighs the small difference
	if heavy in left:
		return -1
	return 1 if heavy in right else 0

## Naming a pebble. A wrong name starts again with another heavy one, so names cannot be tried in turn.
func guess(i: int) -> bool:
	if i == heavy:
		return true
	heavy = (i + 1 + randi() % (COUNT - 1)) % COUNT
	used = 0
	shown.clear()
	return false

## The pebbles that could still be the heavy one, going only by what the player has been shown.
func maybe() -> Array:
	return range(COUNT).filter(func(i):
		return shown.all(func(w):
			if w[0].size() != w[1].size():
				return true
			return (-1 if i in w[0] else (1 if i in w[1] else 0)) == w[2]))
