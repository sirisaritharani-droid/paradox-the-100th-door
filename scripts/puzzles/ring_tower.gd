class_name RingTower
extends RefCounted
## Door 035: rings on three poles, a bigger one never on a smaller one. No drawing here.

const POLES := 3
const RINGS := 4

var poles: Array = [[4, 3, 2, 1], [], []]     ## ring sizes, bottom first
var lifted := -1             ## the pole whose top ring is in the air
var moves := 0

## Takes up the top ring of a pole.
func lift(pole: int) -> bool:
	if lifted >= 0 or poles[pole].is_empty():
		return false
	lifted = pole
	return true

static func fits(state: Array, from: int, to: int) -> bool:
	return not state[from].is_empty() and (state[to].is_empty() or state[to][-1] > state[from][-1])

## Sets the lifted ring down. False, and it goes back where it was, if the ring under it is smaller.
func drop(pole: int) -> bool:
	if lifted < 0:
		return false
	var from := lifted
	lifted = -1
	if pole == from:
		return true
	if not fits(poles, from, pole):
		return false
	poles[pole].append(poles[from].pop_back())
	moves += 1
	return true

func solved() -> bool:
	return lifted < 0 and poles[POLES - 1].size() == RINGS

## The fewest moves from the start to the finish, found by searching every position.
func par() -> int:
	var goal := str([[], [], [4, 3, 2, 1]])
	var edge: Array = [[[4, 3, 2, 1], [], []]]
	var seen := {str(edge[0]): true}
	var steps := 0
	while not edge.is_empty():
		var next: Array = []
		for state in edge:
			if str(state) == goal:
				return steps
			for from in POLES:
				for to in POLES:
					if from == to or not fits(state, from, to):
						continue
					var after: Array = state.duplicate(true)
					after[to].append(after[from].pop_back())
					if not seen.has(str(after)):
						seen[str(after)] = true
						next.append(after)
		edge = next
		steps += 1
	return -1
