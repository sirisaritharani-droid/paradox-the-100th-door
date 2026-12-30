class_name PotatoPrints
extends RefCounted
## Door 074: four stamps, each used once. A later print covers an earlier one.

const STAMPS := [   ## red, blue, green, purple: the squares of the 4 by 4 paper each one covers
	["###.", "###.", "#...", "...."],
	["....", "####", "####", "...."],
	[".##.", ".##.", ".##.", ".##."],
	["..##", "...#", "...#", "..##"],
]
const ANSWER := [3, 1, 0, 2]   ## the only order that makes her picture

var order: Array[int] = []

static func covers(stamp: int, cell: int) -> bool:
	return STAMPS[stamp][cell / 4][cell % 4] == "#"

## The sixteen squares after these prints: the stamp that shows, or -1 for bare paper.
static func paint(prints: Array) -> Array:
	var out := []
	out.resize(16)
	out.fill(-1)
	for stamp: int in prints:
		for cell in 16:
			if covers(stamp, cell):
				out[cell] = stamp
	return out

func stamp(s: int) -> void:
	if s not in order:
		order.append(s)

func undo() -> void:
	order.pop_back()

func again() -> void:
	order.clear()

func solved() -> bool:
	return order.size() == STAMPS.size() and paint(order) == paint(ANSWER)
