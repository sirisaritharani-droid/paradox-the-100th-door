class_name SlideRoom
extends Node3D
## Door 023: the tray of stones in the far wall. Tap a stone, then the empty space beside it.
## Children: Block0 to Block5, Cell<x>_<y> (each a SlideCell), Counter. The node's frame is the room group's.

const SOLVED := "stone_free"
const CELL := 0.5
const FACE_X := 11.5          ## the front of the cells
const BOTTOM := -2.55         ## the lower edge of the tray
const MIDDLE_Z := -7.5
const ROOM_FLOOR := 3.0       ## how far below the court the room's floor is

var puzzle := StoneSlide.new()
var chosen := -1
var fewest := 0
var _looks: Array = []
@onready var counter: Label3D = $Counter

## The middle of a rectangle of cells, in the room's frame (x stays where it is given).
static func spot(x: float, y: float, w: float, h: float, depth_x: float) -> Vector3:
	return Vector3(depth_x, BOTTOM + CELL * (5.0 - y - h * 0.5), MIDDLE_Z + CELL * (x + w * 0.5 - 2.0))

func _ready() -> void:
	var way := puzzle.solution()
	fewest = way.size()
	for i in puzzle.blocks.size():
		_looks.append(get_node("Block%d/Stone" % i).material_override)
	if GameState.has_flag(SOLVED):
		for m in way:
			puzzle.move(m[0], m[1])
	for i in puzzle.blocks.size():
		get_node("Block%d" % i).position = _home(i)
	if GameState.has_flag(SOLVED):
		_lay_down(get_node("Block0"))
	_count()

func _home(i: int) -> Vector3:
	var b: Dictionary = puzzle.blocks[i]
	return spot(b.x, b.y, b.w, b.h, FACE_X + 0.12)

func _lay_down(sun: Node3D) -> void:
	sun.position = Vector3(FACE_X - 0.75, -ROOM_FLOOR + 0.1, MIDDLE_Z)
	sun.rotation.z = deg_to_rad(-90.0)

func _count() -> void:
	counter.text = "Moves %d   Fewest %d" % [puzzle.moves, fewest]

func _choose(i: int) -> void:
	chosen = i
	for k in puzzle.blocks.size():
		get_node("Block%d/Stone" % k).material_override = load("res://assets/materials/ruin_select.tres") if k == i else _looks[k]

func tap(c: Vector2i) -> void:
	if puzzle.solved():
		return
	var there := puzzle.block_at(c)
	if there != -1:
		_choose(-1 if there == chosen else there)
		Audio.at("clay_lift", get_node("Block%d" % there).global_position, -14.0, 0.6)
		return
	if chosen == -1:
		return
	var dir := puzzle.step_to(chosen, c)
	if dir == Vector2i.ZERO:
		return
	var i := chosen
	puzzle.move(i, dir)
	_choose(-1)
	_count()
	var stone: Node3D = get_node("Block%d" % i)
	Audio.at("stone_slide", stone.global_position, -4.0, randf_range(0.92, 1.06))
	create_tween().tween_property(stone, "position", _home(i), 0.25).set_trans(Tween.TRANS_SINE)
	if puzzle.solved():
		GameState.set_flag(SOLVED)
		var t := create_tween()
		t.tween_interval(0.5)
		t.tween_property(stone, "position", Vector3(FACE_X - 0.75, -ROOM_FLOOR + 0.1, MIDDLE_Z), 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.parallel().tween_property(stone, "rotation:z", deg_to_rad(-90.0), 0.6).set_ease(Tween.EASE_IN)
		t.tween_callback(func(): Audio.at("stone_boom", stone.global_position, 2.0))

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	var way := puzzle.solution()
	if way.is_empty():
		return {"say": "Wait a moment."}
	var i: int = way[0][0]
	var b: Dictionary = puzzle.blocks[i]
	var at_cell := func(c: Vector2i): return StepHelp.find(self, func(n): return n is SlideCell and n.cell == c)
	if chosen != i:
		return {"say": "Choose this stone.", "at": at_cell.call(Vector2i(b.x, b.y)), "key": "choose%d%d%d" % [puzzle.moves, b.x, b.y]}
	var moved := Rect2i(b.x + way[0][1].x, b.y + way[0][1].y, b.w, b.h)
	for x in moved.size.x:
		for y in moved.size.y:
			var c := moved.position + Vector2i(x, y)
			if puzzle.block_at(c) == -1:
				return {"say": "Slide it here.", "at": at_cell.call(c), "key": "slide%d%s" % [puzzle.moves, c]}
	return {}
