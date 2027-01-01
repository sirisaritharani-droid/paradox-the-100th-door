class_name BasketRoom
extends PuzzleRoom
## Door 096: the tree house on the far wall, two ledges and a basket for each. Children: Ball, Duck, Block, RabbitToy
## (RoomTaps), BasketA, BasketB (each with a RopeA or RopeB beside them), Lever (RoomTap, with Handle), Count (label), Undo, Again.

const SOLVED := "rabbit_down"
const THINGS := ["Ball", "Duck", "Block", "RabbitToy"]
const NAMES := ["ball", "duck", "block", "rabbit"]
const TOP := 2.1
const BOTTOM := 0.85
const WHEEL := 3.25
const BASKET_X := 0.78
const SHELF := [-2.55, -1.95, 1.95, 2.55]       ## where each thing waits when it is in no basket
const SEAT := [-0.39, -0.13, 0.13, 0.39]        ## and where in a basket
const Z := -5.82

func solved_flag() -> String:
	return SOLVED

func make(data: Array) -> PuzzleState:
	return TwoBaskets.new(data)

func dress() -> void:
	var b: TwoBaskets = puzzle
	for side in 2:
		var low: bool = (side == 0) != bool(b.now.a_top)
		var x := -BASKET_X if side == 0 else BASKET_X
		var y := BOTTOM if low else TOP
		(get_node("Basket" + "AB"[side]) as Node3D).position = Vector3(x, y, Z)
		var rope: Node3D = get_node("Rope" + "AB"[side])
		rope.position = Vector3(x, (WHEEL + y + 0.55) * 0.5, Z - 0.02)
		rope.scale.y = WHEEL - y - 0.55
	for i in 4:
		var low: bool = b.now.low[i]
		var x: float = SHELF[i]
		if b.now["in"][i]:
			var left: bool = low != bool(b.now.a_top)      # basket A is the one on the left
			x = (-BASKET_X if left else BASKET_X) + SEAT[i]
		(get_node(String(THINGS[i])) as Node3D).position = Vector3(x, BOTTOM if low else TOP, Z + (0.04 if b.now["in"][i] else 0.0))
	(get_node("Count") as Label3D).text = "PULLS  %d" % b.now.pulls
	for milestone in [[1, "duck_down"], [2, "block_down"]]:
		if b.now.low[milestone[0]] and not done():
			GameState.set_flag(milestone[1])

func tap_prompt(what: String) -> String:
	if what == "lever":
		return "Pull the lever"
	var i := int(what.right(1))
	return ("Take the %s out" if puzzle.now["in"][i] else "Put the %s in") % NAMES[i]

func tap(what: String) -> void:
	var handle: Node3D = get_node("Lever/Handle")
	if what != "lever":
		puzzle.apply(int(what.right(1)))
		Audio.sfx("basket_creak", -10.0)
	elif puzzle.apply(TwoBaskets.PULL):
		Audio.sfx("pulley", -6.0)
		_swing(handle, 50.0)
	else:
		Audio.sfx("lever_stuck", -6.0)
		_swing(handle, 9.0)
		Narrative.think("It will not budge.")

func _swing(handle: Node3D, degrees: float) -> void:
	var t := create_tween()
	t.tween_property(handle, "rotation_degrees:x", degrees, 0.15)
	t.tween_property(handle, "rotation_degrees:x", 0.0, 0.25)

# --- Show me the next step (StepHelp) ---
func milestones() -> Array:
	return ["duck_down", "block_down"]

func tap_for(move: Variant) -> Dictionary:
	if int(move) == TwoBaskets.PULL:
		return {"say": "Pull the lever.", "what": "lever"}
	var i := int(move)
	return {"say": ("Take the %s out." if puzzle.now["in"][i] else "Put the %s in.") % NAMES[i], "what": "thing%d" % i}
