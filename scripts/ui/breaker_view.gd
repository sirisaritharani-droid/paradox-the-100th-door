class_name BreakerView
extends Overlay
## The breaker panel in Door 004. The rules live in LoadPuzzle.
## Click an appliance to pick it up, then click "Put on A / B / C". Click it again to unplug it.
## An appliance shows its draw only after the player has read its label in the room.

signal solved
var panel: BreakerPanel
var puzzle := LoadPuzzle.new()
var selected := ""
var _holder := CenterContainer.new()
var _done := false

func build() -> void:
	dim(0.78)
	add_child(UiKit.fill(_holder))
	close_hint("Click   Choose an appliance, then a circuit      Esc   Close")
	EventBus.open_breakers.connect(func(p): panel = p; selected = ""; _refresh(); open())

## What a tag says. The draw stays hidden until the label has been read.
func tag_text(appliance: String) -> String:
	var known := Journal.found.has("label_" + appliance)
	return "%s   %s" % [LoadPuzzle.NAMES[appliance], ("%d A" % LoadPuzzle.DRAWS[appliance]) if known else "? A"]

func choose(appliance: String) -> void:
	if _done:
		return
	if selected == appliance:
		puzzle.remove(appliance)
		selected = ""
	else:
		selected = appliance
	_refresh()

func put(circuit: int) -> void:
	if _done or selected == "":
		return
	if puzzle.place(selected, circuit):
		selected = ""
	_refresh()
	if puzzle.solved():
		_finish()

func _finish() -> void:
	_done = true
	Audio.sfx("success")
	await get_tree().create_timer(0.9).timeout
	if panel:
		panel.finish()
	solved.emit()
	close()

func _refresh() -> void:
	UiKit.clear(_holder)
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", UiKit.style(Color(0.10, 0.115, 0.12), UiKit.LINE, 1, Vector2(34, 28)))
	_holder.add_child(frame)
	var v := UiKit.column(18)
	frame.add_child(v)
	v.add_child(UiKit.label("BREAKER PANEL", 40, UiKit.PHOSPHOR, "bold"))
	var h := UiKit.row(26)
	v.add_child(h)
	h.add_child(_unplaced_column())
	for c in LoadPuzzle.CIRCUITS.size():
		h.add_child(_circuit_column(c))
	var status := _status()
	v.add_child(UiKit.label(status[0], 26, UiKit.RED if status[1] else UiKit.DIM, "mono"))

## [text, is it a fault]
func _status() -> Array:
	for c in LoadPuzzle.CIRCUITS.size():
		if puzzle.overloaded(c):
			return ["Circuit %s is overloaded." % LoadPuzzle.CIRCUITS[c], true]
	var clashes := puzzle.clashes()
	if not clashes.is_empty():
		return ["%s and %s cannot share a circuit." % [LoadPuzzle.NAMES[clashes[0][0]], LoadPuzzle.NAMES[clashes[0][1]]], true]
	var left := LoadPuzzle.APPLIANCES.size() - puzzle.placed.size()
	if left > 0:
		return ["%d unplugged." % left, false]
	return ["Every circuit is within its limit.", false]

func _unplaced_column() -> Control:
	var col := UiKit.column(8)
	col.custom_minimum_size.x = 250
	col.add_child(UiKit.label("UNPLUGGED", 26, UiKit.DIM, "mono"))
	for a in LoadPuzzle.APPLIANCES:
		if not puzzle.placed.has(a):
			col.add_child(_tag(a))
	return col

func _circuit_column(c: int) -> Control:
	var panel_box := PanelContainer.new()
	var over := puzzle.overloaded(c)
	panel_box.add_theme_stylebox_override("panel", UiKit.style(Color(0.07, 0.085, 0.09), UiKit.RED if over else UiKit.LINE, 1, Vector2(16, 12)))
	panel_box.custom_minimum_size = Vector2(250, 330)
	var col := UiKit.column(8)
	panel_box.add_child(col)
	col.add_child(UiKit.label("CIRCUIT %s" % LoadPuzzle.CIRCUITS[c], 30, UiKit.TEXT, "bold"))
	col.add_child(UiKit.label("%d / %d A" % [puzzle.load_on(c), LoadPuzzle.LIMITS[c]], 26, UiKit.RED if over else UiKit.PHOSPHOR, "mono"))
	var bar := ColorRect.new()
	bar.custom_minimum_size = Vector2(0, 10)
	bar.color = Color(UiKit.LINE, 0.5)
	col.add_child(bar)
	var fill := ColorRect.new()
	fill.color = UiKit.RED if over else UiKit.PHOSPHOR
	bar.add_child(fill)
	fill.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	fill.anchor_right = clampf(float(puzzle.load_on(c)) / LoadPuzzle.LIMITS[c], 0.0, 1.0)
	for a in LoadPuzzle.APPLIANCES:
		if puzzle.placed.get(a, -1) == c:
			col.add_child(_tag(a))
	var gap := Control.new()
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(gap)
	var put_here := UiKit.button("Put on %s" % LoadPuzzle.CIRCUITS[c], func(): put(c), 26)
	put_here.disabled = selected == ""
	col.add_child(put_here)
	return panel_box

func _tag(a: String) -> Control:
	var fixed := LoadPuzzle.FIXED.has(a)
	var b := UiKit.button(tag_text(a) + ("   (fixed)" if fixed else ""), func(): choose(a), 26)
	b.disabled = fixed
	if a == selected:
		b.add_theme_stylebox_override("normal", UiKit.style(Color(UiKit.YELLOW, 0.16), UiKit.YELLOW, 1))
	return b

# --- Show me the next step (StepHelp) ---
func help_step() -> Dictionary:
	if _done:
		return {"say": "Wait a moment."}
	var best: Dictionary = {}
	var most := -1
	for s in puzzle.solutions():
		var same := LoadPuzzle.APPLIANCES.filter(func(a): return puzzle.placed.get(a, -1) == s[a]).size()
		if same > most:
			most = same
			best = s
	for a in LoadPuzzle.APPLIANCES:
		if puzzle.placed.get(a, -1) == best[a]:
			continue
		var circuit: String = LoadPuzzle.CIRCUITS[best[a]]
		if selected == a:
			return {"say": "Put it on circuit %s." % circuit, "at": StepHelp.button(_holder, "Put on %s" % circuit)}
		return {"say": "Press the %s." % LoadPuzzle.NAMES[a], "at": StepHelp.button(_holder, tag_text(a))}
	return {}
