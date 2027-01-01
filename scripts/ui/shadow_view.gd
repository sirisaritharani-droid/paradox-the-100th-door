class_name ShadowView
extends Overlay
## The assist view for Door 006: the same lamp and cut-outs as in the room, moved with big buttons.
## It draws the shadow on a little wall and shows the match, but not the rabbit: finding the shape is still the puzzle.
## Everything goes through ShadowRoom, so the room and this view never disagree.

var room: ShadowRoom
var _holder := CenterContainer.new()

## A small copy of the pale wall that the shadows fall on.
class WallPreview extends Control:
	var puzzle: ShadowPuzzle
	const U := Vector2(-1.7, 1.7)
	const V := Vector2(-0.2, 2.9)

	func _init() -> void:
		custom_minimum_size = Vector2(420, 440)
		clip_contents = true

	func _at(p: Vector2) -> Vector2:
		return Vector2(remap(p.x, U.x, U.y, 0, size.x), remap(p.y, V.y, V.x, 0, size.y))

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.80, 0.79, 0.73))
		draw_rect(Rect2(_at(Vector2(-0.85, 2.2)), _at(Vector2(0.85, 0.0)) - _at(Vector2(-0.85, 2.2))), Color(0.93, 0.92, 0.86))    # the pale square
		for i in ShadowPuzzle.piece_count():
			var pts := PackedVector2Array()
			for p in puzzle.shadow_polygon(i):
				pts.append(_at(p))
			draw_colored_polygon(pts, Color(0.04, 0.045, 0.05, 0.9))
		draw_rect(Rect2(Vector2.ZERO, size), UiKit.LINE, false, 2.0)

func build() -> void:
	dim(0.72)
	add_child(UiKit.fill(_holder))
	close_hint("Click   Move the lamp or turn a cut-out      Esc   Close")
	EventBus.open_shadow.connect(func(r): _show(r))
	EventBus.flag_set.connect(func(f): if f == ShadowRoom.SOLVED and visible: _leave())

func _show(r: ShadowRoom) -> void:
	if room and room.changed.is_connected(_refresh):
		room.changed.disconnect(_refresh)
	room = r
	room.changed.connect(_refresh)
	_refresh()
	open()

func _leave() -> void:
	await get_tree().create_timer(1.0, false).timeout
	close()

func _refresh() -> void:
	UiKit.clear(_holder)
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", UiKit.style(Color(0.10, 0.105, 0.11), UiKit.LINE, 1, Vector2(30, 24)))
	_holder.add_child(frame)
	var v := UiKit.column(14)
	frame.add_child(v)
	v.add_child(UiKit.label("LAMP AND CUT-OUTS", 38, UiKit.PHOSPHOR, "bold"))
	var h := UiKit.row(30)
	v.add_child(h)
	var wall := WallPreview.new()
	wall.puzzle = room.puzzle
	h.add_child(wall)
	var side := UiKit.column(12)
	h.add_child(side)
	side.add_child(UiKit.label("Match  %d%%" % room.puzzle.match_percent(), 34, UiKit.TEXT, "mono"))
	side.add_child(_lamp_controls())
	for i in ShadowPuzzle.piece_count():
		side.add_child(_piece_controls(i))
	var again := UiKit.button("Start again", func(): room.puzzle.reset(); room.refresh(), 24)
	again.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	v.add_child(again)

func _lamp_controls() -> Control:
	var box := _panel()
	var col := UiKit.column(6)
	box.add_child(col)
	var spot := room.puzzle.lamp
	var n := ShadowPuzzle.lamp_spots()
	col.add_child(UiKit.label("LAMP    place %d of %d along   %d of %d away" % [spot.x + 1, n.x, spot.y + 1, n.y], 26, UiKit.TEXT, "bold"))
	var buttons := UiKit.row(10)
	col.add_child(buttons)
	for m in [["Left", Vector2i(-1, 0)], ["Right", Vector2i(1, 0)], ["Closer", Vector2i(0, -1)], ["Further", Vector2i(0, 1)]]:
		var b := _big(m[0], func(): room.move_lamp(room.puzzle.lamp + m[1]))
		b.disabled = not _can(room.puzzle.lamp + m[1])
		buttons.add_child(b)
	return box

func _can(spot: Vector2i) -> bool:
	var n := ShadowPuzzle.lamp_spots()
	return spot.x >= 0 and spot.y >= 0 and spot.x < n.x and spot.y < n.y

func _piece_controls(i: int) -> Control:
	var box := _panel()
	var row := UiKit.row(10)
	box.add_child(row)
	var name_label := UiKit.label("%s    turn %d of %d" % [ShadowPuzzle.piece_name(i).to_upper(), room.puzzle.rolls[i], ShadowPuzzle.steps()], 26, UiKit.TEXT, "bold")
	name_label.custom_minimum_size = Vector2(250, 0)
	row.add_child(name_label)
	row.add_child(_big("Turn back", func(): room.turn_piece(i, -1)))
	row.add_child(_big("Turn", func(): room.turn_piece(i, 1)))
	return box

func _panel() -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UiKit.style(Color(0.07, 0.08, 0.085), UiKit.LINE, 1, Vector2(14, 10)))
	return p

## A button big enough for a finger.
func _big(text: String, action: Callable) -> Button:
	var b := UiKit.button(text, action, 26)
	b.custom_minimum_size = Vector2(110, 60)
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	return b

# --- Show me the next step (StepHelp) ---
func help_step() -> Dictionary:
	if room.solved() or room.puzzle.solved():
		return {"say": "Wait a moment."}
	var lamp := room.puzzle.lamp
	var want := ShadowPuzzle.solution_lamp()
	if lamp != want:
		var way: String = "Left" if lamp.x > want.x else ("Right" if lamp.x < want.x else ("Closer" if lamp.y > want.y else "Further"))
		return {"say": "Move the lamp: press %s." % way, "at": StepHelp.button(_holder, way), "key": "lamp%s" % lamp}
	for i in ShadowPuzzle.piece_count():
		var r: int = int(room.puzzle.rolls[i]) % ShadowPuzzle.steps()
		if r != 0:
			var text := "Turn back" if r <= ShadowPuzzle.steps() / 2 else "Turn"
			return {"say": "Press %s for the %s." % [text, ShadowPuzzle.piece_name(i)], "at": StepHelp.button(_holder, text, i), "key": "roll%d_%d" % [i, r]}
	return {}
