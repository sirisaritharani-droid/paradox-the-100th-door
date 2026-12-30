class_name MarbleJars
extends PuzzleState
## Door 085: marbles in jars. The top marble of one jar goes into another that is empty or has the same colour on top.
## now is a list of jars, each a list of colours from the bottom up.

const HOLDS := 4

func start_of(b: Dictionary) -> Variant:
	return PuzzleState.ints(b.jars)

func can_move(from: int, to: int) -> bool:
	if from == to or now[from].is_empty() or now[to].size() >= HOLDS:
		return false
	return now[to].is_empty() or now[to].back() == now[from].back()

func apply(move: Variant) -> bool:
	var from := int(move[0])
	var to := int(move[1])
	if not can_move(from, to):
		return false
	var next: Array = now.duplicate(true)
	next[to].append(next[from].pop_back())
	change(next)
	return true

## Full of one kind.
func full(jar: int) -> bool:
	var held: Array = now[jar]
	return held.size() == HOLDS and held.all(func(c): return c == held[0])

func is_solved() -> bool:
	return range(now.size()).all(func(i): return now[i].is_empty() or full(i))
