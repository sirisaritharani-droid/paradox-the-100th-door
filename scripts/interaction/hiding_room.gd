class_name HidingRoom
extends Node3D
## The house floor in Door 008. It holds the notebook's state, and when she is found the shoe turns up and the pale wall sinks.
## Children it moves: Shoe (hidden until she is found) and Panel (the wall that sinks).

signal changed

const FOUND := "hiding_found"
const OPEN := "door_009_open"
var puzzle := DeductionPuzzle.new()
@onready var panel: Node3D = $Panel
@onready var shoe: Node3D = $Shoe

func _ready() -> void:
	shoe.visible = found()
	if found():
		panel.position.y -= 2.4
	else:
		shoe.disable_collision()
	EventBus.flag_set.connect(_on_flag)

func found() -> bool:
	return GameState.has_flag(FOUND)

## The notes the player has read so far, as clue ids.
func notes_read() -> Array:
	return DeductionPuzzle.statements().map(func(s): return s.id).filter(func(id): return id in Journal.found)

func toggle(place: String) -> void:
	puzzle.toggle(place)
	Audio.sfx("scribble", -6.0)
	changed.emit()

func guess(place: String) -> bool:
	if found():
		return false
	var ok := puzzle.guess(place)
	if ok:
		GameState.set_flag(FOUND)
	else:
		EventBus.puzzle_failed.emit()
		Audio.sfx("error", -8.0)
	changed.emit()
	return ok

func _on_flag(f: String) -> void:
	if f != FOUND:
		return
	shoe.visible = true
	for shape in shoe.find_children("*", "CollisionShape3D", true, false):
		shape.set_deferred("disabled", false)
	Audio.at("shoe_drop", shoe.global_position, 0.0)
	var t := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_interval(2.4)
	t.tween_callback(func(): Audio.at("panel_slide", panel.global_position, 0.0))
	t.tween_property(panel, "position:y", panel.position.y - 2.4, 3.2)
	t.tween_callback(func(): GameState.set_flag(OPEN))
	changed.emit()

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal == "flag:" + OPEN:
		return {"say": "Wait a moment. The wall is opening."}
	if goal != "flag:" + FOUND:
		return {}
	var read := notes_read()
	for s in DeductionPuzzle.statements():
		if s.id in read:
			continue
		if s.id == "hide_note_5" and not GameState.has_flag("cupboard_open"):
			return {"say": "Open the cupboard under the stairs.", "at": StepHelp.find(owner, func(n): return n is Openable and n.flag == "cupboard_open")}
		return {"say": "Read this note.", "at": StepHelp.find(owner, func(n): return n is Readable and n.clue == s.id)}
	return {"say": "Open the notebook.", "at": StepHelp.find(self, func(n): return n is Notebook)}
