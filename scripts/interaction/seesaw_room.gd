class_name SeesawRoom
extends Node3D
## Door 032: the stone seesaw. The player faces +x, so +z is their right.
## Children: Pebble0 to Pebble8 (SeesawPebble), PanL, PanR and Bell (SeesawSpot), Knob (SeesawKnob), Beam, Count.

const DONE := "heavy_found"
const SHELF := 0
const LEFT := 1
const RIGHT := 2
const BELL := 3
const FLOOR := -3.0
const DIP := 0.18           ## how far a pan goes down or up
const HOLD := 2.2           ## how long the seesaw stays tipped

var puzzle := SeesawPuzzle.new()
var where: Array = []       ## each pebble: SHELF, LEFT, RIGHT or BELL
var held := -1
var weighing := false
var tilt := 0.0             ## -1 left down, 1 right down
var last := 0               ## what the last weighing showed

func _ready() -> void:
	where.resize(SeesawPuzzle.COUNT)
	where.fill(SHELF)
	_show_count()

static func shelf_spot(i: int) -> Vector3:
	return Vector3(7.7, FLOOR + 0.77, -7.5 + 0.2 * (i - 4))

static func pan_spot(side: int) -> Vector3:
	return Vector3(8.3, FLOOR + 1.12, -7.5 + (-0.7 if side == LEFT else 0.7))

static func bell_spot() -> Vector3:
	return Vector3(7.7, FLOOR + 0.95, -7.5 + 1.25)

func busy() -> bool:
	return weighing or GameState.has_flag(DONE)

func on(side: int) -> Array:
	return range(SeesawPuzzle.COUNT).filter(func(i): return where[i] == side)

func pebble(i: int) -> Node3D:
	return get_node("Pebble%d" % i)

func _target(i: int) -> Vector3:
	var side: int = where[i]
	if side == BELL:
		return bell_spot() + Vector3(0, 0.22, 0)
	if side == SHELF:
		return shelf_spot(i) + (Vector3(-0.07, 0.05, 0) if held == i else Vector3.ZERO)
	var n: int = on(side).find(i)
	# in rows toward the far side, so the near half of the pan can always be tapped
	var around := Vector3(0.02 + 0.13 * (n / 4), 0.07 + 0.05 * (n / 4), 0.15 * ((n % 4) - 1.5))
	return get_node("PanL" if side == LEFT else "PanR").position + around

func _process(delta: float) -> void:
	$Beam.rotation.x = tilt * 0.2
	$PanL.position = pan_spot(LEFT) + Vector3(0, DIP * tilt, 0)
	$PanR.position = pan_spot(RIGHT) - Vector3(0, DIP * tilt, 0)
	for i in SeesawPuzzle.COUNT:
		pebble(i).position = pebble(i).position.lerp(_target(i), minf(delta * 14.0, 1.0))

## A tap on a pebble: take it in hand, put it down again, or take it off a pan.
func tap_pebble(i: int) -> void:
	if busy():
		return
	if where[i] != SHELF:
		where[i] = SHELF
	else:
		held = -1 if held == i else i
	Audio.at("ramp_clack", pebble(i).global_position, -14.0, 1.6)

func tap_spot(side: int) -> void:
	if busy() or held < 0:
		return
	if side == BELL:
		_name(held)
		return
	where[held] = side
	Audio.at("ramp_clack", get_node("PanL" if side == LEFT else "PanR").global_position, -8.0, 1.1)
	held = -1

func weigh() -> void:
	var left := on(LEFT)
	var right := on(RIGHT)
	if busy() or not puzzle.can_weigh() or (left.is_empty() and right.is_empty()):
		return
	held = -1
	weighing = true
	last = puzzle.weigh(left, right)
	_show_count()
	Audio.at("seesaw_creak", to_global(Vector3(8.3, FLOOR + 0.6, -7.5)), -4.0)
	var t := create_tween()
	t.tween_property(self, "tilt", float(last), 0.7).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func(): Audio.at("stone_thump", to_global(Vector3(8.3, FLOOR + 0.3, -7.5 + 0.7 * last)), -6.0))
	t.tween_interval(HOLD)
	t.tween_property(self, "tilt", 0.0, 0.6).set_trans(Tween.TRANS_SINE)
	t.tween_callback(_weighed)

func _weighed() -> void:
	weighing = false
	if not puzzle.can_weigh():
		_clear()

## The pans are emptied and everything goes back on the shelf.
func _clear() -> void:
	held = -1
	where.fill(SHELF)

func _name(i: int) -> void:
	held = -1
	if puzzle.guess(i):
		_clear()
		where[i] = BELL
		GameState.set_flag(DONE)
		Audio.at("small_bell", to_global(bell_spot()), 0.0)
	else:
		_clear()
		Audio.at("stone_thump", to_global(bell_spot()), -8.0, 1.5)
		_show_count()
		$Count.text = "Not that one.\n" + $Count.text

func _show_count() -> void:
	$Count.text = "Weighings left: %d" % (SeesawPuzzle.LIMIT - puzzle.used)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + DONE:
		return {}
	if weighing:
		return {"say": "Wait a moment.", "frames": 30}
	var maybe := puzzle.maybe()
	var naming := maybe.size() == 1 or not puzzle.can_weigh()
	var share := 0 if naming else ceili(maybe.size() / 3.0)
	var want := {LEFT: maybe.slice(0, share), RIGHT: maybe.slice(share, share * 2)}
	var pebble_at := func(i: int): return StepHelp.find(self, func(n): return n is SeesawPebble and n.index == i)
	var spot_at := func(side: int): return StepHelp.find(self, func(n): return n is SeesawSpot and n.side == side)
	var key := "seesaw%d%s%d" % [puzzle.used, where, held]
	for i in SeesawPuzzle.COUNT:
		if where[i] != SHELF and not (want.has(where[i]) and i in want[where[i]]):
			return {"say": "Put this pebble back on the shelf.", "at": pebble_at.call(i), "key": key}
	if naming:
		if held != maybe[0]:
			return {"say": "Pick up this pebble.", "at": pebble_at.call(maybe[0]), "key": key}
		return {"say": "Name it at the bell.", "at": spot_at.call(BELL), "key": key}
	for side in want:
		for i in want[side]:
			if where[i] == side:
				continue
			if held != i:
				return {"say": "Pick up this pebble.", "at": pebble_at.call(i), "key": key}
			return {"say": "Put it in this pan.", "at": spot_at.call(side), "key": key}
	return {"say": "Weigh.", "at": StepHelp.find(self, func(n): return n is SeesawKnob), "key": key}
