class_name FerryRoom
extends Node3D
## Door 028: the ferry on its great stone table. The node stands at the middle of the table, on the floor.
## The player comes in along +x, so bank 0 (-z) is on the left and bank 1 (+z) on the right.
## Children: Figure0 to Figure2 (FerryFigure), Bank0, Bank1 (FerryBank), Boat (with the ferryman).

const SOLVED := "ferry_done"
const TABLE_X := 9.5        ## where the table stands in the room group's frame
const TOP := 0.8            ## the height of the banks
const BOAT_Z := 0.31
const ROW_SECONDS := 1.2

var puzzle := FerryPuzzle.new()
var busy := false

func _ready() -> void:
	if GameState.has_flag(SOLVED):
		puzzle.finish()
	$Boat.position = boat_spot(puzzle.boat)
	for i in 3:
		_figure(i).position = home(i)

func _figure(i: int) -> Node3D:
	return get_node("Figure%d" % i)

func boat_spot(side: int) -> Vector3:
	return Vector3(0.0, TOP - 0.03, BOAT_Z * (side * 2 - 1))

## Where figure i belongs just now: in the boat, or at its own place on its bank.
func home(i: int) -> Vector3:
	if puzzle.aboard == i:
		return boat_spot(puzzle.boat) + Vector3(-0.17, 0.08, 0.0)
	return Vector3(0.16 if i == 1 else -0.14, TOP, (puzzle.banks[i] * 2 - 1) * (0.7 + 0.31 * i))

func _move(node: Node3D, to: Vector3, seconds: float) -> void:
	create_tween().tween_property(node, "position", to, seconds).set_trans(Tween.TRANS_SINE)

## A tap on a figure: into the boat, or out of it.
func tap(i: int) -> void:
	if busy:
		return
	if puzzle.aboard == i:
		puzzle.land()
	elif not puzzle.board(i):
		return
	Audio.at("mural_click", _figure(i).global_position, -10.0, 0.8)
	_move(_figure(i), home(i), 0.35)
	_check()

## A tap on the other bank: row there.
func row() -> void:
	if busy or puzzle.solved():
		return
	busy = true
	var from := puzzle.boat
	var ok := puzzle.cross()
	var to := puzzle.boat if ok else 1 - from
	Audio.at("oar_water", $Boat.global_position, -4.0)
	_move($Boat, boat_spot(to), ROW_SECONDS)
	var seat := Vector3(-0.17, 0.08, 0.0)
	if puzzle.aboard != -1:
		_move(_figure(puzzle.aboard), boat_spot(to) + seat, ROW_SECONDS)
	var t := create_tween()
	t.tween_interval(ROW_SECONDS)
	if not ok:      # the stone growls, and everything goes back to how it was
		t.tween_callback(func():
			Audio.at("stone_growl", global_position + Vector3.UP, -2.0)
			_move($Boat, boat_spot(from), ROW_SECONDS * 0.7)
			if puzzle.aboard != -1:
				_move(_figure(puzzle.aboard), boat_spot(from) + seat, ROW_SECONDS * 0.7))
		t.tween_interval(ROW_SECONDS * 0.7)
	t.tween_callback(func(): busy = false)

func _check() -> void:
	if puzzle.solved() and not GameState.has_flag(SOLVED):
		GameState.set_flag(SOLVED)
		Audio.at("ferry_sigh", global_position + Vector3.UP, 0.0)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	if busy:
		return {"say": "Wait a moment."}
	var load_who := _next_load()
	var figure := func(i: int): return StepHelp.find(self, func(n): return n is FerryFigure and n.index == i)
	var key := "ferry%d%d" % [puzzle.crossings, puzzle.aboard]
	if puzzle.aboard != load_who:
		if puzzle.aboard != -1:
			return {"say": "Put the %s ashore." % puzzle.names[puzzle.aboard], "at": figure.call(puzzle.aboard), "key": key}
		return {"say": "Put the %s on the boat." % puzzle.names[load_who], "at": figure.call(load_who), "key": key}
	return {"say": "Row across.", "at": StepHelp.find(self, func(n): return n is FerryBank and n.side != puzzle.boat), "key": key}

## Who to take on the next crossing (-1 for nobody), on a shortest way from how the banks stand now.
func _next_load() -> int:
	var n := puzzle.names.size()
	var start := puzzle.boat << n
	for i in n:
		start |= puzzle.banks[i] << i
	var first := {start: -2}
	var queue := [start]
	while not queue.is_empty():
		var state: int = queue.pop_front()
		var side := state >> n
		for load_who in range(-1, n):
			if load_who >= 0 and (state >> load_who & 1) != side:
				continue
			if puzzle.eats.any(func(pair): return pair.all(func(i): return i != load_who and (state >> i & 1) == side)):
				continue
			var next: int = state ^ (1 << n)
			if load_who >= 0:
				next ^= 1 << load_who
			if first.has(next):
				continue
			first[next] = load_who if first[state] == -2 else first[state]
			if next & ((1 << n) - 1) == (1 << n) - 1:
				return first[next]
			queue.append(next)
	return -1
