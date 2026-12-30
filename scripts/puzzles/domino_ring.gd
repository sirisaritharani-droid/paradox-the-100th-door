class_name DominoRing
extends PuzzleState
## Door 093: eight dominoes of animals round a ring. Where two touch, the animal must be the same, all the way round.
## now is eight places clockwise, each [domino, turned], or [-1, 0] when empty.
## A move is [domino, place] to lay one from the tray, or [-1, place] to tap one that lies there: once turns it, again takes it back.

const PLACES := 8

func start_of(_b: Dictionary) -> Variant:
	var empty := []
	for i in PLACES:
		empty.append([-1, 0])
	return empty

func place_of(domino: int) -> int:
	for p in PLACES:
		if now[p][0] == domino:
			return p
	return -1

## The animals of a lying domino, going clockwise.
func ends(place: int) -> Array:
	var tile := PuzzleState.ints(board().tiles[now[place][0]])
	if now[place][1] == 1:
		tile.reverse()
	return tile

func apply(move: Variant) -> bool:
	var domino := int(move[0])
	var p := int(move[1])
	var next: Array = now.duplicate(true)
	if domino < 0:
		if now[p][0] < 0:
			return false
		next[p] = [now[p][0], 1] if now[p][1] == 0 else [-1, 0]
	else:
		if now[p][0] >= 0 or place_of(domino) >= 0:
			return false
		next[p] = [domino, 0]
	change(next)
	return true

## Whether the dominoes in this place and the next one round agree.
func meets(place: int) -> bool:
	var after := (place + 1) % PLACES
	return now[place][0] >= 0 and now[after][0] >= 0 and ends(place)[1] == ends(after)[0]

func is_solved() -> bool:
	return range(PLACES).all(func(p): return meets(p))
