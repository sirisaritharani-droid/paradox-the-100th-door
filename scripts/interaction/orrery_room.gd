class_name OrreryRoom
extends Node3D
## Door 015: the director's office by day, and the brass orrery on his desk. Three cranks turn the rings.
## When all three planets stand at the star, the desk drawer clicks open and Door 016 opens.
## The node stands at the middle of the orrery. Children it uses: Ring_0 to Ring_2, Crank_0 to Crank_2, Drawer.

const SOLVED := "orrery_aligned"
const OPEN := "door_016_open"
const STEP_ANGLE := TAU / 6.0
const TURN_TIME := 0.45
const DRAWER_OUT := 0.3

var puzzle := OrreryPuzzle.new()
var busy := false
var _angle: Array[float] = [0.0, 0.0, 0.0]       ## where each ring has been turned to in all, so it never spins backwards
@onready var drawer: Node3D = $Drawer

func ring(i: int) -> Node3D:
	return get_node("Ring_%d" % i)

func crank(i: int) -> Node3D:
	return get_node("Crank_%d" % i)

func solved() -> bool:
	return GameState.has_flag(SOLVED)

func _ready() -> void:
	if solved():
		puzzle.pos = [0, 0, 0]
		drawer.position.x += DRAWER_OUT
	for i in 3:
		_angle[i] = puzzle.pos[i] * STEP_ANGLE
		ring(i).rotation.y = _angle[i]
	EventBus.flag_set.connect(_on_flag)

func turn(c: int) -> void:
	if busy or solved() or not puzzle.turn(c):
		return
	busy = true
	Audio.at("crank_turn", crank(c).global_position, -4.0)
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(crank(c).get_node("Arm"), "rotation:y", crank(c).get_node("Arm").rotation.y - PI * 0.5, TURN_TIME)
	for r in OrreryPuzzle.rings_of(c):
		_angle[r] += STEP_ANGLE
		t.tween_property(ring(r), "rotation:y", _angle[r], TURN_TIME)
	t.chain().tween_callback(func():
		for r in OrreryPuzzle.rings_of(c):
			Audio.at("ring_tick", ring(r).global_position, -6.0, 1.0 + 0.1 * r)
		busy = false
		if puzzle.solved():
			GameState.set_flag(SOLVED))

func _on_flag(f: String) -> void:
	if f != SOLVED:
		return
	Narrative.think("All three on the star. Somewhere in the desk, a catch clicks.")
	var t := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_interval(1.0)
	t.tween_callback(func(): Audio.at("drawer_click", drawer.global_position, 0.0))
	t.tween_property(drawer, "position:x", drawer.position.x + DRAWER_OUT, 1.2)
	t.tween_callback(func(): GameState.set_flag(OPEN))

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal == "flag:" + OPEN and solved():
		return {"say": "Wait a moment. The drawer is opening."}
	if goal != "flag:" + SOLVED:
		return {}
	if busy:
		return {"say": "Wait a moment."}
	var queue: Array = [[puzzle.pos, -1]]
	var seen := {puzzle.pos: true}
	while not queue.is_empty():
		var s: Array = queue.pop_front()
		for c in OrreryPuzzle.crank_count():
			var n := OrreryPuzzle.step(s[0], c)
			var first: int = c if s[1] < 0 else s[1]
			if OrreryPuzzle.is_home(n):
				return {"say": "Turn this crank once.", "at": crank(first), "key": "orrery%s" % [puzzle.pos]}
			if not seen.has(n):
				seen[n] = true
				queue.append([n, first])
	return {}
