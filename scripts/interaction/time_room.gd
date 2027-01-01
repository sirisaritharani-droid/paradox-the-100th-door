class_name TimeRoom
extends Node3D
## A room of World 4. It is "now" (its Present child) or "then" (its Past child), and tapping the core stand swaps them.
## A room is always "now" when it is loaded. Its own script adds its puzzle by overriding prompt_for and press.

signal swapped

var past := false
var stranded_z := -999.0      ## if the player is found deeper than this on loading, they are put back by the door
var _placed := false

func _ready() -> void:
	show_time()

## Draws one half, and only that half can be walked into or tapped.
func show_time() -> void:
	for pair in [["Past", past], ["Present", not past]]:
		if not has_node(pair[0]):
			continue
		var half: Node3D = get_node(pair[0])
		half.visible = pair[1]
		for shape: CollisionShape3D in half.find_children("*", "CollisionShape3D", true, false):
			shape.disabled = not pair[1]

func swap() -> void:
	past = not past
	show_time()
	Audio.sfx("time_shift", -4.0)
	swapped.emit()

func prompt_for(what: String) -> String:
	if what == "core":
		return "Come back to now" if past else "Go back"
	return ""

func press(what: String) -> void:
	if what == "core" and prompt_for(what) != "":
		swap()

func _physics_process(_delta: float) -> void:
	if _placed or not is_visible_in_tree():
		return
	_placed = true
	var player: Player = get_tree().get_first_node_in_group("player")
	if to_local(player.global_position).z < stranded_z:
		player.global_position = to_global(Vector3(0, 0.02, -0.7))

## Whether the player is in this room, and where, in its own frame.
func player_at() -> Vector3:
	return to_local((get_tree().get_first_node_in_group("player") as Node3D).global_position)

# --- Show me the next step (StepHelp) ---
## Whether a thing can be touched in the time the room is showing.
func _here(node: Node) -> bool:
	var at := node
	while at != self and at != null:
		if (at.name == &"Past" and not past) or (at.name == &"Present" and past):
			return false
		at = at.get_parent()
	return true

## The step that goes to the other time.
func _cross(core := "core") -> Dictionary:
	var taps := find_children("*", "Node3D", true, false).filter(func(n): return "what" in n and n.what == core and _here(n))
	if taps.is_empty():
		return {}
	return {"say": "Come back to now." if past else "Go back in time.", "at": taps[0], "key": "cross%s%s" % [past, core]}

## A step that taps `what`, crossing to the time it is in first.
func _tap(what: String, say: String, key := "") -> Dictionary:
	var taps := find_children("*", "Node3D", true, false).filter(func(n): return "what" in n and n.what == what)
	for tap in taps:
		if _here(tap):
			return {"say": say, "at": tap, "key": key if key != "" else what + say}
	return _cross() if not taps.is_empty() else {}

## The next move across a floor that is different then and now: a tile to step on, or the core to use from a standing tile.
## `rules` is the puzzle script (it has floor_at, _next, STANDS and GOAL).
func _floor_step(rules: Script, cell: Vector2i, centre: Callable) -> Dictionary:
	var here := [cell, past]
	var first := {here: []}
	var queue := [here]
	var later := []
	while not queue.is_empty() or not later.is_empty():
		if queue.is_empty():
			queue = later
			later = []
		var state: Array = queue.pop_front()
		if state[0] == rules.GOAL:
			var step: Array = first[state]
			if step[0] == "walk":
				return {"say": "Step onto this tile.", "at": to_global(centre.call(step[1]) + Vector3(0, 0.05, 0)), "key": "floor%s%s" % [cell, past], "frames": 20}
			var crossing := _cross("core%d" % step[1])
			if not crossing.is_empty():
				crossing["key"] = "floorcross%s%s" % [cell, past]
			return crossing
		var moves := []
		for c in rules._next(state[0]):
			if rules.floor_at(c, state[1]):
				moves.append([[c, state[1]], ["walk", c], queue])
		if state[0] in rules.STANDS:
			moves.append([[state[0], not state[1]], ["cross", rules.STANDS.find(state[0])], later])
		for move in moves:
			if not first.has(move[0]):
				first[move[0]] = first[state] if not first[state].is_empty() else move[1]
				move[2].append(move[0])
	return {}
