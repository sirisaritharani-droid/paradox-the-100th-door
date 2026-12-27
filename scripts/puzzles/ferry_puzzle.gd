class_name FerryPuzzle
extends RefCounted
## Door 028: the ferryman, one seat, and three who cannot all be left together. No drawing here.
## Banks are 0 (where they start) and 1. In data/ferry.json, "eats" lists pairs: [who eats, who is eaten].

const PATH := "res://data/ferry.json"

var names: Array = []
var eats: Array = []
var banks: Array[int] = []    ## which bank each one is at, aboard or not
var aboard := -1
var boat := 0
var crossings := 0
var meal: Array = []          ## the pair that made the last crossing fail

func _init() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	names = data.names
	for pair in data.eats:
		eats.append([int(pair[0]), int(pair[1])])
	banks.resize(names.size())

func board(i: int) -> bool:
	if aboard != -1 or i < 0 or i >= banks.size() or banks[i] != boat:
		return false
	aboard = i
	return true

func land() -> bool:
	if aboard == -1:
		return false
	aboard = -1
	return true

## The pair that would be alone together on `side` once the ferryman is away, or nothing.
func unsafe(side: int) -> Array:
	for pair in eats:
		if pair.all(func(i): return banks[i] == side and i != aboard):
			return pair
	return []

## Rows to the other bank. False, and nothing changes, if someone left behind would be eaten.
func cross() -> bool:
	meal = unsafe(boat)
	if not meal.is_empty():
		return false
	boat = 1 - boat
	if aboard != -1:
		banks[aboard] = boat
	crossings += 1
	return true

func solved() -> bool:
	return aboard == -1 and banks.all(func(b): return b == 1)

## Puts everyone across, for a game loaded with the door already done.
func finish() -> void:
	banks.fill(1)
	boat = 1
	aboard = -1

## The fewest crossings that bring everyone over, found by trying them all.
func par() -> int:
	var n := names.size()
	var all := (1 << n) - 1
	var seen := {0: 0}
	var queue := [0]     # low bits: who is across. Bit n: where the boat is.
	while not queue.is_empty():
		var state: int = queue.pop_front()
		if state & all == all:
			return seen[state]
		var side := state >> n
		for load in range(-1, n):
			if load >= 0 and (state >> load & 1) != side:
				continue
			var bad := eats.any(func(pair): return pair.all(func(i): return i != load and (state >> i & 1) == side))
			if bad:
				continue
			var next: int = state ^ (1 << n)
			if load >= 0:
				next ^= 1 << load
			if not seen.has(next):
				seen[next] = seen[state] + 1
				queue.append(next)
	return -1
