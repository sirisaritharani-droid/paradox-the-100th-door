class_name ThreadTangle
extends PuzzleState
## Door 082: pins round a frame with threads between them. Swap two pins until no thread crosses another.
## now[pin] is the place round the frame where that pin is.

func start_of(b: Dictionary) -> Variant:
	return PuzzleState.ints(b.start)

func threads() -> Array:
	return PuzzleState.ints(board().threads)

func apply(move: Variant) -> bool:
	var a := int(move[0])
	var b := int(move[1])
	if a == b or a >= now.size() or b >= now.size():
		return false
	var next: Array = now.duplicate()
	next[a] = now[b]
	next[b] = now[a]
	change(next)
	return true

## Whether thread i crosses any other. Places are round a circle, so two threads cross when their ends take turns.
func crossed(i: int) -> bool:
	var all := threads()
	var a: Array = all[i]
	var low: int = mini(now[a[0]], now[a[1]])
	var high: int = maxi(now[a[0]], now[a[1]])
	for b in all:
		if a[0] in b or a[1] in b:
			continue
		if (now[b[0]] > low and now[b[0]] < high) != (now[b[1]] > low and now[b[1]] < high):
			return true
	return false

func is_solved() -> bool:
	return range(threads().size()).all(func(i): return not crossed(i))
