class_name EngineRoom
extends TimeRoom
## Door 067: the little engine. Shunt the cars then into the order the old train stands in now.
## Children: Core, Past (Car1-6, Pull, Push, Undo, Again), Present (Old1-6).

const SOLVED := "train_ordered"

var train := Shunting.new()

func _ready() -> void:
	if GameState.has_flag(SOLVED):
		train.finish()
	super()
	_dress()

## Where a car stands: the far row is the new train, the middle the siding, the near one the waiting line.
static func spot(row: int, i: int) -> Vector3:
	return Vector3(-1.25 + 0.5 * i, 0.78, [-4.1, -3.55, -3.0][row])

func _dress() -> void:
	var rows := [train.train, train.siding, train.line]
	for row in 3:
		for i in rows[row].size():
			(get_node("Past/Car%d" % rows[row][i]) as Node3D).position = spot(row, i)

func prompt_for(what: String) -> String:
	var done := GameState.has_flag(SOLVED)
	match what:
		"pull":
			if done or train.line.is_empty():
				return ""
			return "Pull in the front car" if train.can_pull() else "The siding is full"
		"push":
			return "" if done or not train.can_push() else "Push out the last car in"
		"undo":
			return "" if done or not train.can_undo() else "Undo"
		"again":
			return "" if done or not train.can_undo() else "Start again"
	return super(what)

func press(what: String) -> void:
	var said := prompt_for(what)
	if said == "" or said == "The siding is full":
		return
	if what == "core":
		super(what)
		return
	match what:
		"pull": train.pull()
		"push": train.push()
		"undo": train.undo()
		"again":
			EventBus.puzzle_failed.emit()
			train.again()
	Audio.sfx("wagon_roll", -8.0)
	_dress()
	if train.solved():
		Audio.sfx("toy_bell", -6.0)
		GameState.set_flag(SOLVED)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	var start := [train.line, train.siding, train.train]
	var first := {str(start): ""}
	var queue := [start]
	var key := "engine%s" % str(start)
	while not queue.is_empty():
		var s: Array = queue.pop_front()
		for what in ["pull", "push"]:
			var next: Array = s.duplicate(true)
			if what == "pull":
				if next[0].is_empty() or next[1].size() >= Shunting.HOLDS:
					continue
				next[1].append(next[0].pop_front())
			else:
				if next[1].is_empty():
					continue
				next[2].append(next[1].pop_back())
			if first.has(str(next)):
				continue
			first[str(next)] = what if first[str(s)] == "" else first[str(s)]
			if next[2] == Shunting.DONE:
				var go: String = first[str(next)]
				return _tap(go, "Pull in the front car." if go == "pull" else "Push out the last car in.", key)
			queue.append(next)
	return _tap("undo", "Undo.", key)
