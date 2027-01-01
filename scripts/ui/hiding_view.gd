class_name HidingView
extends Overlay
## Door 008's notebook: the notes found so far, and one row per hiding place to cross off or pick.
## The player does the thinking. The book only keeps the marks.

var room: HidingRoom
var _holder := CenterContainer.new()
var _message := ""

func build() -> void:
	dim(0.76)
	add_child(UiKit.fill(_holder))
	close_hint("Click   Cross off or choose      Esc   Close")
	EventBus.open_hiding.connect(func(r): _show(r))
	EventBus.flag_set.connect(func(f): if f == HidingRoom.FOUND and visible: _leave())

func _show(r: HidingRoom) -> void:
	if room and room.changed.is_connected(_refresh):
		room.changed.disconnect(_refresh)
	room = r
	room.changed.connect(_refresh)
	_message = ""
	_refresh()
	open()

func _leave() -> void:
	await get_tree().create_timer(1.2, false).timeout
	close()

func _refresh() -> void:
	UiKit.clear(_holder)
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", UiKit.style(Color(0.13, 0.12, 0.10), UiKit.LINE, 1, Vector2(30, 24)))
	_holder.add_child(frame)
	var v := UiKit.column(12)
	frame.add_child(v)
	v.add_child(UiKit.label("WHERE IS SHE?", 38, UiKit.PHOSPHOR, "bold"))
	var h := UiKit.row(34)
	v.add_child(h)
	var notes := UiKit.column(8)
	notes.custom_minimum_size = Vector2(520, 0)
	h.add_child(notes)
	var read := room.notes_read()
	notes.add_child(UiKit.label("NOTES   %d of %d found" % [read.size(), DeductionPuzzle.statements().size()], 24, UiKit.DIM, "bold"))
	for s in DeductionPuzzle.statements():
		var l := UiKit.label(("•  " + Journal.catalog[s.id].text.split("\n")[0]) if s.id in read else "•  (not found yet)", 22, UiKit.TEXT if s.id in read else UiKit.DIM)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(520, 0)
		notes.add_child(l)
	var places := UiKit.column(8)
	h.add_child(places)
	places.add_child(UiKit.label("PLACES", 24, UiKit.DIM, "bold"))
	for id in DeductionPuzzle.places():
		places.add_child(_row(id))
	v.add_child(UiKit.label(_message, 24, UiKit.TEXT))
	var found := room.found()
	if found:
		v.add_child(UiKit.label("Found her.", 30, UiKit.PHOSPHOR, "bold"))

func _row(id: String) -> Control:
	var row := UiKit.row(10)
	var crossed: bool = room.puzzle.crossed.get(id, false)
	var name_label := UiKit.label(("✗  " if crossed else "☐  ") + DeductionPuzzle.place_name(id), 28, UiKit.DIM if crossed else UiKit.TEXT)
	name_label.custom_minimum_size = Vector2(330, 0)
	row.add_child(name_label)
	var cross := UiKit.button("Uncross" if crossed else "Cross off", func(): room.toggle(id), 22)
	cross.custom_minimum_size = Vector2(140, 60)
	row.add_child(cross)
	var pick := UiKit.button("She's here", func(): _pick(id), 22)
	pick.custom_minimum_size = Vector2(150, 60)
	pick.disabled = room.found()
	row.add_child(pick)
	return row

func _pick(id: String) -> void:
	if room.guess(id):
		_message = ""
	else:
		_message = "Not there. Read the notes again."
		_refresh()

# --- Show me the next step (StepHelp) ---
func help_step() -> Dictionary:
	if room.found():
		return {"say": "Wait a moment."}
	if room.notes_read().size() < DeductionPuzzle.statements().size():
		return {"say": "Close this (Esc). There are more notes to read.", "act": close}
	var answer := DeductionPuzzle.answer()
	var row := 0
	for id in DeductionPuzzle.places():
		if room.puzzle.crossed.get(id, false):
			continue
		if id != answer:
			return {"say": "The notes rule out %s. Cross it off." % DeductionPuzzle.place_name(id), "at": StepHelp.button(_holder, "Cross off", row)}
		row += 1
	return {"say": "Only one place is left. Choose it.", "at": StepHelp.button(_holder, "She's here", DeductionPuzzle.places().find(answer))}
