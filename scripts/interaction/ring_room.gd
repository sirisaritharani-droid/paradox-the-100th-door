class_name RingRoom
extends Node3D
## Door 035: the stone table with three poles. Children: Pole0 to Pole2 (RingPole), Ring1 to Ring4 (1 is smallest), Count.
## The player faces +x, so pole 0 is on the left (-z).

const DONE := "rings_moved"
const TABLE_X := 8.0
const TOP := -2.15           ## the table top, in the room's frame
const THICK := 0.085
const HOVER := 0.66          ## how far above the table a lifted ring waits

var puzzle := RingTower.new()
var fewest := 0
var moving := false

static func pole_spot(p: int) -> Vector3:
	return Vector3(TABLE_X, TOP, -7.5 + 0.65 * (p - 1))

func _ready() -> void:
	fewest = puzzle.par()
	if GameState.has_flag(DONE):
		puzzle.poles = [[], [], [4, 3, 2, 1]]
	for size in range(1, RingTower.RINGS + 1):
		ring(size).position = rest(size)
	_count()

func ring(size: int) -> Node3D:
	return get_node("Ring%d" % size)

func pole_of(size: int) -> int:
	for p in RingTower.POLES:
		if size in puzzle.poles[p]:
			return p
	return -1

## Where a ring lies, on its pole.
func rest(size: int) -> Vector3:
	var p := pole_of(size)
	return pole_spot(p) + Vector3(0, THICK * (puzzle.poles[p].find(size) + 0.5), 0)

func busy() -> bool:
	return moving or GameState.has_flag(DONE)

func tap(pole: int) -> void:
	if busy():
		return
	if puzzle.lifted < 0:
		if puzzle.lift(pole):
			var size: int = puzzle.poles[pole][-1]
			Audio.at("ring_clack", ring(size).global_position, -8.0, 1.25 - 0.1 * size)
			_move(size, [pole_spot(pole) + Vector3(0, HOVER, 0)])
		return
	var from := puzzle.lifted
	var size: int = puzzle.poles[from][-1]
	var over := pole_spot(pole) + Vector3(0, HOVER, 0)
	if puzzle.drop(pole):
		_move(size, [over, rest(size)])
		Audio.at("ring_down", to_global(rest(size)), -6.0, 1.3 - 0.12 * size)
	else:      # a bigger ring will not sit on a smaller one: over, back, and down where it was
		_move(size, [over, pole_spot(from) + Vector3(0, HOVER, 0), rest(size)])
		Audio.at("ring_clack", to_global(over), -10.0, 0.7)
	_count()
	if puzzle.solved():
		_finish()

func _move(size: int, points: Array) -> void:
	moving = true
	var t := create_tween()
	for p in points:
		t.tween_property(ring(size), "position", p, 0.16).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func(): moving = false)

func _finish() -> void:
	GameState.set_flag(DONE)
	var t := create_tween()
	for size in [4, 3, 2, 1]:
		t.tween_interval(0.35)
		t.tween_callback(func(): Audio.at("ring_chime", ring(size).global_position, -4.0, 1.0 + 0.19 * (4 - size)))

func _count() -> void:
	$Count.text = "Moves: %d\nFewest possible: %d" % [puzzle.moves, fewest]

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + DONE:
		return {}
	if moving:
		return {"say": "Wait a moment."}
	var move := _next_move(RingTower.RINGS, RingTower.POLES - 1)
	if move.is_empty():
		return {}
	var pole := func(i: int): return StepHelp.find(self, func(n): return n is RingPole and n.index == i)
	var key := "rings%d%d" % [puzzle.moves, puzzle.lifted]
	if puzzle.lifted < 0:
		return {"say": "Lift the top ring here.", "at": pole.call(move[0]), "key": key}
	if puzzle.lifted != move[0]:
		return {"say": "Put the ring back.", "at": pole.call(puzzle.lifted), "key": key}
	return {"say": "Set the ring here.", "at": pole.call(move[1]), "key": key}

## The next [from, to] on the way to stacking rings 1..size on the target pole.
func _next_move(size: int, target: int) -> Array:
	if size == 0:
		return []
	var from := pole_of(size)
	if from == target:
		return _next_move(size - 1, target)
	var other := 3 - from - target
	for smaller in range(1, size):
		if pole_of(smaller) != other:
			return _next_move(size - 1, other)
	return [from, target]
