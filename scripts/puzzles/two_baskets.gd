class_name TwoBaskets
extends PuzzleState
## Door 096: two baskets on one rope, one up and one down. Pulling the lever swaps them, and what is in them, but only
## when the top basket is heavier than the bottom one by exactly one. Get the rabbit down.
## now is {"low": [at the bottom floor?], "in": [in the basket on its floor?], "a_top": which basket is up}.
## A move 0-3 puts that thing in or takes it out; PULL works the lever.

const WEIGHTS: Array[int] = [1, 2, 3, 7]     ## ball, duck, block, rabbit
const RABBIT := 3
const PULL := 4

func start_of(_b: Dictionary) -> Variant:
	return {"low": [false, false, false, false], "in": [false, false, false, false], "a_top": true, "pulls": 0}

## What the top or bottom basket weighs.
func load_of(low: bool) -> int:
	var sum := 0
	for i in 4:
		if now["in"][i] and now.low[i] == low:
			sum += WEIGHTS[i]
	return sum

func can_pull() -> bool:
	return load_of(false) - load_of(true) == 1

func apply(move: Variant) -> bool:
	var m := int(move)
	var next: Dictionary = now.duplicate(true)
	if m == PULL:
		if not can_pull():
			return false
		for i in 4:
			if next["in"][i]:
				next.low[i] = not next.low[i]
		next.a_top = not next.a_top
		next.pulls += 1
	else:
		next["in"][m] = not next["in"][m]
	change(next)
	return true

func is_solved() -> bool:
	return now.low[RABBIT]
