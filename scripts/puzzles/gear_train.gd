class_name GearTrain
extends RefCounted
## Door 069: the kitchen clock. Fit gears on pegs so the winding wheel turns the hand wheel.
## Places are metres on the clock's board, from its middle. Gears turn each other only when their edges touch.

const RADII := [0.15, 0.22, 0.30, 0.38]                     ## small, middle, large, biggest
const PEGS := [Vector2(-0.567, 0.25), Vector2(-0.117, -0.01), Vector2(-0.5, -0.36), Vector2(0.02, 0.5)]
const DRIVE := Vector2(-1.0, 0.0)
const DRIVE_R := 0.2
const HANDS := Vector2(0.309, 0.189)
const HANDS_R := 0.25
const SLACK := 0.02
const ANSWER := [-1, 1, 0, -1]                              ## the peg of each gear, -1 for the tray

static func touches(a: Vector2, ra: float, b: Vector2, rb: float) -> bool:
	return absf(a.distance_to(b) - ra - rb) < SLACK

static func _bites(a: Vector2, ra: float, b: Vector2, rb: float) -> bool:
	return a.distance_to(b) < ra + rb - SLACK

## Whether gear g can go on a peg, with the others where `at` says.
static func fits(at: Array, g: int, peg: int) -> bool:
	var here: Vector2 = PEGS[peg]
	if _bites(here, RADII[g], DRIVE, DRIVE_R) or _bites(here, RADII[g], HANDS, HANDS_R):
		return false
	for other in at.size():
		if other == g or at[other] < 0:
			continue
		if at[other] == peg or _bites(here, RADII[g], PEGS[at[other]], RADII[other]):
			return false
	return true

## Whether the winding wheel reaches the hand wheel through touching gears.
static func joined(at: Array) -> bool:
	var reached := [[DRIVE, DRIVE_R]]
	var left := []
	for g in at.size():
		if at[g] >= 0:
			left.append([PEGS[at[g]], RADII[g]])
	var i := 0
	while i < reached.size():
		var from: Array = reached[i]
		if touches(from[0], from[1], HANDS, HANDS_R):
			return true
		for gear in left.duplicate():
			if touches(from[0], from[1], gear[0], gear[1]):
				reached.append(gear)
				left.erase(gear)
		i += 1
	return false
