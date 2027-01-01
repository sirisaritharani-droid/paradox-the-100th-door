class_name JugsView
extends Overlay
## The crab pool in Door 005. The rules live in JugsPuzzle.
## Each bucket has three big buttons: fill from the tap, empty down the drain, pour into the other.
## Numbers stay hidden until the player has read them in the room: the sizes on the buckets,
## and the amount on the tide marker. Nothing needs hover or a keyboard, so it works with touch.

signal solved
var pool: CrabPool
var puzzle := JugsPuzzle.new()
var _holder := CenterContainer.new()
var _done := false

func build() -> void:
	dim(0.78)
	add_child(UiKit.fill(_holder))
	close_hint("Click   Fill, empty or pour      Esc   Close")
	EventBus.open_pool.connect(func(p): pool = p; _refresh(); open())

func cap_known(i: int) -> bool:
	return Journal.found.has("label_bucket_%d" % JugsPuzzle.CAPS[i])

func target_known() -> bool:
	return Journal.found.has("tide_marker")

func cap_text(i: int) -> String:
	return "%d cups" % JugsPuzzle.CAPS[i] if cap_known(i) else "? cups"

func move(m: String) -> void:
	if _done:
		return
	if puzzle.apply(m):
		Audio.sfx("switch", -6.0, 1.3)
	_refresh()
	if puzzle.solved():
		_finish()

func _finish() -> void:
	_done = true
	Audio.sfx("success")
	await get_tree().create_timer(1.1).timeout
	if pool:
		pool.finish()
	solved.emit()
	close()

func _refresh() -> void:
	UiKit.clear(_holder)
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", UiKit.style(Color(0.10, 0.115, 0.12), UiKit.LINE, 1, Vector2(34, 28)))
	_holder.add_child(frame)
	var v := UiKit.column(18)
	frame.add_child(v)
	v.add_child(UiKit.label("CRAB POOL", 40, UiKit.PHOSPHOR, "bold"))
	var want := "%d cups" % JugsPuzzle.TARGET if target_known() else "? cups"
	v.add_child(UiKit.label("The pool wants exactly %s in one bucket." % want, 28, UiKit.TEXT))
	var h := UiKit.row(26)
	v.add_child(h)
	for i in 2:
		h.add_child(_bucket(i))
	var par_text := "Moves  %d      Fewest possible  %d" % [puzzle.moves, JugsPuzzle.par()]
	v.add_child(UiKit.label(par_text, 26, UiKit.DIM, "mono"))
	var again := UiKit.button("Start again", func(): puzzle.reset(); _refresh(), 24)
	again.disabled = _done
	again.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	v.add_child(again)

func _bucket(i: int) -> Control:
	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", UiKit.style(Color(0.07, 0.085, 0.09), UiKit.LINE, 1, Vector2(16, 12)))
	box.custom_minimum_size = Vector2(380, 0)
	var col := UiKit.column(10)
	box.add_child(col)
	col.add_child(UiKit.label("BUCKET  %s" % cap_text(i), 30, UiKit.TEXT, "bold"))
	var inside: String = ("%d in it" % puzzle.level[i]) if cap_known(i) else ("empty" if puzzle.level[i] == 0 else "some water")
	col.add_child(UiKit.label(inside, 26, UiKit.PHOSPHOR, "mono"))
	var tank := ColorRect.new()
	tank.custom_minimum_size = Vector2(0, 30 + 10 * JugsPuzzle.CAPS[i])
	tank.color = Color(UiKit.LINE, 0.35)
	col.add_child(tank)
	var water := ColorRect.new()
	water.color = Color(0.30, 0.62, 0.66, 0.85)
	tank.add_child(water)
	water.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	water.anchor_top = 1.0 - float(puzzle.level[i]) / JugsPuzzle.CAPS[i]
	water.offset_top = 0
	water.offset_bottom = 0
	for m in [["Fill from the tap", "fill_%d" % i], ["Empty down the drain", "empty_%d" % i], ["Pour into the other", "pour_%d" % i]]:
		var b := UiKit.button(m[0], func(): move(m[1]), 26)
		b.disabled = _done or not JugsPuzzle.useful(puzzle.level, m[1])
		col.add_child(b)
	return box

# --- Show me the next step (StepHelp) ---
func help_step() -> Dictionary:
	if _done:
		return {"say": "Wait a moment."}
	var came := {puzzle.level: []}
	var queue: Array = [puzzle.level]
	while not queue.is_empty():
		var s: Array = queue.pop_front()
		if JugsPuzzle.TARGET in s:
			var m: String = came[s][0]
			var i := int(m.get_slice("_", 1))
			var text: String = {"fill": "Fill from the tap", "empty": "Empty down the drain", "pour": "Pour into the other"}[m.get_slice("_", 0)]
			return {"say": "%s, on the %s bucket." % [text, ["left", "right"][i]], "at": StepHelp.button(_holder, text, i), "key": "jug%s%s" % [puzzle.level, m]}
		for m in JugsPuzzle.MOVES:
			var n := JugsPuzzle.step(s, m)
			if not came.has(n):
				came[n] = came[s] + [m]
				queue.append(n)
	return {}
