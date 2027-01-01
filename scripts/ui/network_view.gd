class_name NetworkView
extends Control
## Draws the relay puzzle. The rules live in NetworkPuzzle.

signal solved
const CELL := 92.0
var puzzle: NetworkPuzzle
var _hover := Vector2i(-1, -1)
var _turning := {}        ## tile -> remaining turn in radians
var _done := false

func start(p: NetworkPuzzle) -> void:
	puzzle = p
	_done = false
	_turning.clear()
	custom_minimum_size = Vector2(p.width + 3, p.height) * CELL
	mouse_filter = Control.MOUSE_FILTER_STOP

func _origin() -> Vector2:
	return (size - Vector2(puzzle.width, puzzle.height) * CELL) * 0.5

func click(c: Vector2i) -> void:
	if _done or not puzzle.inside(c):
		return
	puzzle.turn(c)
	_turning[c] = -PI * 0.5
	Audio.sfx("switch", -8.0)
	if puzzle.solved():
		_done = true
		Audio.sfx("success")
		solved.emit()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouse:
		_hover = Vector2i(((event.position - _origin()) / CELL).floor())
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		click(_hover)

func _process(delta: float) -> void:
	for c in _turning.keys():
		_turning[c] = move_toward(_turning[c], 0.0, delta * 11.0)
		if _turning[c] == 0.0:
			_turning.erase(c)
	if is_visible_in_tree():
		queue_redraw()

func _draw() -> void:
	if puzzle == null:
		return
	var o := _origin()
	var lit := puzzle.powered()
	var off := Color(UiKit.PHOSPHOR, 0.26)
	var font := UiKit.font("mono")
	for y in puzzle.height:
		for x in puzzle.width:
			var c := Vector2i(x, y)
			var r := Rect2(o + Vector2(c) * CELL, Vector2(CELL, CELL)).grow(-3)
			draw_rect(r, Color(UiKit.PHOSPHOR, 0.10 if c == _hover and not _done else 0.035))
			var middle := r.get_center()
			var color := UiKit.PHOSPHOR if lit.has(c) else off
			draw_set_transform(middle, _turning.get(c, 0.0))
			var t := puzzle.tiles[puzzle.index(c)]
			for side in NetworkPuzzle.STEPS:
				if t & side:
					draw_line(Vector2.ZERO, Vector2(NetworkPuzzle.STEPS[side]) * CELL * 0.5, color, 7.0, true)
			draw_circle(Vector2.ZERO, 10.0 if t in [1, 2, 4, 8] else 5.0, color, true, -1.0, true)
			draw_set_transform(Vector2.ZERO)
	var s := o + Vector2(0, (puzzle.source.y + 0.5) * CELL)
	var e := o + Vector2(puzzle.width * CELL, (puzzle.target.y + 0.5) * CELL)
	draw_line(s - Vector2(34, 0), s, UiKit.PHOSPHOR, 7.0, true)
	draw_line(e, e + Vector2(34, 0), UiKit.PHOSPHOR if puzzle.solved() else off, 7.0, true)
	draw_string(font, s + Vector2(-128, 7), "SOURCE", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, UiKit.PHOSPHOR)
	draw_string(font, e + Vector2(44, 7), "ARCHIVE", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, UiKit.PHOSPHOR if puzzle.solved() else off)

# --- Show me the next step (StepHelp) ---
## The first tile on the way from SOURCE to ARCHIVE that is not turned right.
func help_step() -> Dictionary:
	var came := {puzzle.source: puzzle.source}
	var queue: Array[Vector2i] = [puzzle.source]
	while not queue.is_empty() and not came.has(puzzle.target):
		var c: Vector2i = queue.pop_front()
		for side in NetworkPuzzle.STEPS:
			var n: Vector2i = c + NetworkPuzzle.STEPS[side]
			if puzzle.answer[puzzle.index(c)] & side and puzzle.inside(n) and not came.has(n):
				came[n] = c
				queue.append(n)
	var way: Array[Vector2i] = [puzzle.target]
	while way[0] != puzzle.source:
		way.push_front(came[way[0]])
	for c in way:
		if puzzle.tiles[puzzle.index(c)] != puzzle.answer[puzzle.index(c)]:
			return {"say": "Turn this tile.", "key": "tile%s%d" % [c, puzzle.tiles[puzzle.index(c)]], "act": func(): click(c),
				"at": func(): return Rect2(global_position + _origin() + Vector2(c) * CELL, Vector2(CELL, CELL))}
	return {}
