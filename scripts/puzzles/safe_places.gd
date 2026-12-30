class_name SafePlaces
extends RefCounted
## Door 065: three treasures, six hiding places. Only some places are still standing and dry "now",
## and a treasure only goes where it fits. No drawing here.

const TREASURES := ["marble", "book", "bear"]
const SIZES := [1, 2, 3]
## 0 window seat, 1 wall nook, 2 drawer, 3 high shelf, 4 under the floorboard, 5 under the bed
const ROOM := [3, 2, 1, 3, 1, 2]                                ## the biggest size each place takes
const SURVIVES := [true, true, true, false, false, false]
const ANSWER := [2, 1, 0]                                       ## the place of each treasure

static func fits(treasure: int, place: int) -> bool:
	return SIZES[treasure] <= ROOM[place]

## `at` is each treasure's place, -1 for still on the table.
static func safe(at: Array) -> bool:
	for t in TREASURES.size():
		if at[t] < 0 or not SURVIVES[at[t]] or not fits(t, at[t]) or at.count(at[t]) > 1:
			return false
	return true
