class_name CratePush
extends RefCounted
## Door 078: three crates on a floor of 5 by 5. A crate is pushed one square, so the square it goes to must be
## free, and so must the square behind it, where you push from. Put a crate on every mark.
## A square is (column, row): row 0 is the far one.

const SIZE := 5
const BLOCKS: Array[Vector2i] = [Vector2i(1, 3), Vector2i(2, 4), Vector2i(3, 3)]
const START: Array[Vector2i] = [Vector2i(2, 2), Vector2i(3, 1), Vector2i(4, 1)]
const MARKS: Array[Vector2i] = [Vector2i(0, 2), Vector2i(0, 4), Vector2i(4, 4)]
const WAYS := {"left": Vector2i(-1, 0), "right": Vector2i(1, 0), "away": Vector2i(0, -1), "near": Vector2i(0, 1)}

var crates: Array[Vector2i] = START.duplicate()
var _past: Array = []

func is_free(square: Vector2i) -> bool:
	return square.x >= 0 and square.y >= 0 and square.x < SIZE and square.y < SIZE and square not in BLOCKS and square not in crates

func can_push(crate: int, way: String) -> bool:
	var at := crates[crate]
	return is_free(at + WAYS[way]) and is_free(at - WAYS[way])

func push(crate: int, way: String) -> void:
	if can_push(crate, way):
		_past.append(crates.duplicate())
		crates[crate] += WAYS[way]

func can_undo() -> bool:
	return not _past.is_empty()

func undo() -> void:
	if can_undo():
		crates.assign(_past.pop_back())

func again() -> void:
	crates = START.duplicate()
	_past.clear()

func finish() -> void:
	crates = MARKS.duplicate()

func solved() -> bool:
	return MARKS.all(func(m): return m in crates)
