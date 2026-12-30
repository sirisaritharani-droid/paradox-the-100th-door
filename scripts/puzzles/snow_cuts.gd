class_name SnowCuts
extends PuzzleState
## Door 087: a folded paper triangle with six places to snip, three on each edge. Tapping one cuts it or mends it.
## now is the list of places cut, in order of number.

const PLACES := 6

func start_of(_b: Dictionary) -> Variant:
	return []

func apply(move: Variant) -> bool:
	var place := int(move)
	if place < 0 or place >= PLACES:
		return false
	var next: Array = now.duplicate()
	if place in next:
		next.erase(place)
	else:
		next.append(place)
		next.sort()
	change(next)
	return true

func hers() -> Array:
	return PuzzleState.ints(board().hers)

func is_solved() -> bool:
	return now == hers()
