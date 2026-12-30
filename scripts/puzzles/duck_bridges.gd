class_name DuckBridges
extends PuzzleState
## Door 089: islands on a 3 by 3 pond. Tap two islands in a line for a bridge, again for a second, a third time to lift both.
## Every island needs as many bridges as it has dots, none may cross, and all must join. now is {"a-b": count}.

const SIDE := 3

func start_of(_b: Dictionary) -> Variant:
	return {}

func islands() -> Array:
	return PuzzleState.ints(board().islands)

func dots(island: int) -> int:
	return int(board().dots[islands().find(island)])

static func at(cell: int) -> Vector2i:
	return Vector2i(cell % SIDE, cell / SIDE)

static func key(a: int, b: int) -> String:
	return "%d-%d" % [mini(a, b), maxi(a, b)]

## In a straight line with no island between.
func in_line(a: int, b: int) -> bool:
	var p := at(a)
	var q := at(b)
	if a == b or (p.x != q.x and p.y != q.y):
		return false
	var step := (q - p).sign()
	var here := p + step
	while here != q:
		if here.y * SIDE + here.x in islands():
			return false
		here += step
	return true

func count(a: int, b: int) -> int:
	return int(now.get(key(a, b), 0))

func crosses(a: int, b: int, c: int, d: int) -> bool:
	var h1 := at(a).y == at(b).y
	if h1 == (at(c).y == at(d).y):
		return false
	var row := at(a) if h1 else at(c)
	var row_end := at(b) if h1 else at(d)
	var col := at(c) if h1 else at(a)
	var col_end := at(d) if h1 else at(b)
	return col.x > mini(row.x, row_end.x) and col.x < maxi(row.x, row_end.x) and row.y > mini(col.y, col_end.y) and row.y < maxi(col.y, col_end.y)

## A first bridge may not be laid across another.
func can_lay(a: int, b: int) -> bool:
	if not in_line(a, b):
		return false
	if count(a, b) > 0:
		return true
	for other in now:
		var ends: PackedStringArray = other.split("-")
		if crosses(a, b, int(ends[0]), int(ends[1])):
			return false
	return true

func apply(move: Variant) -> bool:
	var a := int(move[0])
	var b := int(move[1])
	if not can_lay(a, b):
		return false
	var next: Dictionary = now.duplicate()
	var n := (count(a, b) + 1) % 3
	if n == 0:
		next.erase(key(a, b))
	else:
		next[key(a, b)] = n
	change(next)
	return true

func degree(island: int) -> int:
	var n := 0
	for k in now:
		if str(island) in k.split("-"):
			n += now[k]
	return n

func is_solved() -> bool:
	var all := islands()
	if not all.all(func(i): return degree(i) == dots(i)):
		return false
	var reached := [all[0]]
	for i in reached:      # grows as it is walked
		for j in all:
			if not j in reached and count(i, j) > 0:
				reached.append(j)
	return reached.size() == all.size()
