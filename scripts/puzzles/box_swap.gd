class_name BoxSwap
extends RefCounted
## Rules for Door 056, with no drawing code. A rabbit goes into one box, the boxes change places two at a time, and the
## box with the rabbit has to be tapped. A wrong box starts the round again with new swaps. Data in data/box_swap.json.

var rounds: Array = []
var turn := 0             ## rounds done
var first := 0            ## the box the rabbit goes into
var swaps: Array = []     ## pairs of places, in order

func _init() -> void:
	rounds = LevelManager.read_json("res://data/box_swap.json").rounds
	deal()

func boxes() -> int:
	return int(rounds[mini(turn, rounds.size() - 1)][0])

func solved() -> bool:
	return turn >= rounds.size()

## New swaps. No pair twice running, and the first one always moves the rabbit's box.
func deal() -> void:
	if solved():
		return
	first = randi() % boxes()
	swaps = []
	var last := Vector2i(-1, -1)
	while swaps.size() < int(rounds[turn][1]):
		var a := first if swaps.is_empty() else randi() % boxes()
		var b := (a + 1 + randi() % (boxes() - 1)) % boxes()
		var pair := Vector2i(mini(a, b), maxi(a, b))
		if pair != last:
			swaps.append(pair)
			last = pair

## Where the rabbit is after the swaps.
func where() -> int:
	var at := first
	for pair in swaps:
		at = pair.y if at == pair.x else (pair.x if at == pair.y else at)
	return at

func tap(box: int) -> bool:
	if solved():
		return false
	var right := box == where()
	if right:
		turn += 1
	deal()
	return right

func finish() -> void:
	turn = rounds.size()
