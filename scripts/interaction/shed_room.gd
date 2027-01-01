class_name ShedRoom
extends TimeRoom
## Door 078: tidy the shed. The crates can be pushed only then; now shows where they ended up.
## Children: Core, Past (Crate0-2, Left, Right, Away, Near, Undo, Again), Present (Old0-2).

const SOLVED := "shed_tidied"
const CELL := 0.56
const LONG_REACH := 4.5      ## the far crates can be tapped from the near side

var shed := CratePush.new()
var chosen := -1
var _reaching := false

func _ready() -> void:
	if GameState.has_flag(SOLVED):
		shed.finish()
	super()
	_dress(false)

static func spot(square: Vector2i) -> Vector3:
	return Vector3((square.x - 2) * CELL, 0, -5.0 + square.y * CELL)

func _dress(slide: bool) -> void:
	for i in 3:
		var crate: Node3D = get_node("Past/Crate%d" % i)
		var to := spot(shed.crates[i])
		if slide:
			create_tween().tween_property(crate, "position", to, 0.25)
		else:
			crate.position = to
		(crate.get_node("Ring") as Node3D).visible = i == chosen
		(get_node("Present/Old%d" % i) as Node3D).position = to

func prompt_for(what: String) -> String:
	var done := GameState.has_flag(SOLVED)
	if what.begins_with("crate"):
		return "" if done or int(what.right(1)) == chosen else "Choose this crate"
	if CratePush.WAYS.has(what):
		return "Push " + what if not done and chosen >= 0 and shed.can_push(chosen, what) else ""
	if what == "undo":
		return "" if done or not shed.can_undo() else "Undo"
	if what == "again":
		return "" if done or not shed.can_undo() else "Start again"
	return super(what)

func press(what: String) -> void:
	if prompt_for(what) == "":
		return
	if what == "core":
		super(what)
		return
	if what.begins_with("crate"):
		chosen = int(what.right(1))
		Audio.sfx("button_take", -10.0)
	elif what == "undo":
		shed.undo()
		Audio.sfx("crate_push", -10.0)
	elif what == "again":
		EventBus.puzzle_failed.emit()
		shed.again()
		chosen = -1
		Audio.sfx("crate_push", -10.0)
	else:
		shed.push(chosen, what)
		Audio.sfx("crate_push", -6.0)
	_dress(true)
	if shed.solved():
		chosen = -1
		_dress(true)
		GameState.set_flag(SOLVED)

func _physics_process(delta: float) -> void:
	super(delta)
	var player: Player = get_tree().get_first_node_in_group("player")
	var at := to_local(player.global_position)
	var inside := is_visible_in_tree() and absf(at.x) < 3.0 and at.z < -0.4 and at.z > -6.0
	if inside != _reaching:
		_reaching = inside
		player.reach = LONG_REACH if inside else Player.REACH

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	var key := "shed%s%d" % [shed.crates, chosen]
	var trial := CratePush.new()
	var start: Array = shed.crates.duplicate()
	var first := {start: []}
	var queue := [start]
	while not queue.is_empty():
		var s: Array = queue.pop_front()
		trial.crates.assign(s)
		if trial.solved():
			var move: Array = first[s]
			if chosen != move[0]:
				return _tap("crate%d" % move[0], "Choose this crate.", key)
			return _tap(move[1], "Push it this way.", key)
		for i in s.size():
			for way in CratePush.WAYS:
				if not trial.can_push(i, way):
					continue
				var next: Array = s.duplicate()
				next[i] += CratePush.WAYS[way]
				if not first.has(next):
					first[next] = first[s] if not first[s].is_empty() else [i, way]
					queue.append(next)
	return _tap("undo", "Undo.", key)
