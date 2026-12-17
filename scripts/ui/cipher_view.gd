class_name CipherView
extends Overlay
## Door 009: Mara's card. The message is a row of symbols. The player taps one, then taps a letter to put under it.
## The key on the back of the card, and the words seen in the room, sit beside it. Nothing here says which letter is right.

var room: PartyRoom
var selected := ""
var _holder := CenterContainer.new()

## One symbol of Mara's alphabet, drawn from the same data as the signs in the room.
class Tile extends Control:
	var symbol := ""
	var letter := ""
	var lit := false
	var small := false
	var pressed := Callable()
	func _init(s: String, l: String, is_small := false) -> void:
		symbol = s
		letter = l
		small = is_small
		custom_minimum_size = Vector2(34, 52) if small else Vector2(64, 108)
		mouse_filter = Control.MOUSE_FILTER_IGNORE if small else Control.MOUSE_FILTER_STOP
	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and pressed.is_valid():
			accept_event()
			pressed.call()
	func _draw() -> void:
		if not small:
			draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, 0.10 if lit else 0.03))
			draw_rect(Rect2(Vector2.ZERO, size), UiKit.YELLOW if lit else UiKit.LINE, false, 2.0 if lit else 1.0)
		var box := Rect2(Vector2(size.x * 0.2, 8), Vector2(size.x * 0.6, size.y * (0.8 if small else 0.58)))
		var at := func(v: Array) -> Vector2: return box.position + Vector2(v[0] / 2.0 * box.size.x, (1.0 - v[1] / 2.0) * box.size.y)
		var p: Array = MaraScript.path(symbol)
		var col := UiKit.YELLOW
		for i in p.size() - 1:
			draw_line(at.call(p[i]), at.call(p[i + 1]), col, 3.0 if not small else 2.0, true)
		var d = MaraScript.dot(symbol)
		if d != null:
			draw_circle(at.call(d), 2.5, col)
		if not small:
			var f := UiKit.font("bold")
			draw_string(f, Vector2(0, size.y - 8), letter if letter != "" else "_", HORIZONTAL_ALIGNMENT_CENTER, size.x, 34, UiKit.TEXT if letter != "" else UiKit.DIM)

func build() -> void:
	dim(0.78)
	add_child(UiKit.fill(_holder))
	close_hint("Click   Pick a symbol, then a letter      Esc   Close")
	EventBus.open_cipher.connect(func(r): _show(r))
	EventBus.flag_set.connect(func(f): if f == PartyRoom.SOLVED and visible: _leave())

func _show(r: PartyRoom) -> void:
	if room and room.changed.is_connected(_refresh):
		room.changed.disconnect(_refresh)
	room = r
	room.changed.connect(_refresh)
	selected = ""
	_refresh()
	open()

func _leave() -> void:
	await get_tree().create_timer(1.6, false).timeout
	close()

func select(symbol: String) -> void:
	selected = "" if selected == symbol else symbol
	_refresh()

## Put a letter under the chosen symbol.
func choose(letter: String) -> void:
	if selected != "":
		room.assign(selected, letter)

func _refresh() -> void:
	UiKit.clear(_holder)
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", UiKit.style(Color(0.13, 0.12, 0.10), UiKit.LINE, 1, Vector2(30, 20)))
	_holder.add_child(frame)
	var v := UiKit.column(10)
	frame.add_child(v)
	v.add_child(UiKit.label("MARA'S CARD", 36, UiKit.PHOSPHOR, "bold"))
	var h := UiKit.row(36)
	v.add_child(h)
	var left := UiKit.column(8)
	h.add_child(left)
	for line in _lines():
		var r := UiKit.row(26)
		left.add_child(r)
		for word in line:
			var w := UiKit.row(4)
			r.add_child(w)
			for ch in word:
				var t := Tile.new(ch, room.puzzle.guesses.get(ch, ""))
				t.lit = ch == selected
				t.pressed = func(): select(ch)
				w.add_child(t)
	var info := "Tap a symbol, then a letter." if selected == "" else ("This symbol is in the message %d time%s." % [CipherPuzzle.count(selected), "" if CipherPuzzle.count(selected) == 1 else "s"])
	if selected != "" and room.puzzle.is_known(selected):
		info = "The back of the card gives this one."
	left.add_child(UiKit.label(info, 22, UiKit.DIM))
	left.add_child(_keys())
	var right := UiKit.column(8)
	right.custom_minimum_size = Vector2(300, 0)
	h.add_child(right)
	right.add_child(UiKit.label("ON THE BACK OF THE CARD", 20, UiKit.DIM, "bold"))
	var key := UiKit.row(14)
	right.add_child(key)
	for k in CipherPuzzle.known():
		var pair := UiKit.row(2)
		pair.add_child(Tile.new(k, "", true))
		pair.add_child(UiKit.label("= " + k, 26, UiKit.TEXT, "bold"))
		key.add_child(pair)
	right.add_child(UiKit.label("The rest of the key was never drawn.", 20, UiKit.DIM))
	right.add_child(UiKit.label("SEEN IN THE ROOM", 20, UiKit.DIM, "bold"))
	for id in CipherPuzzle.sources():
		var s: Dictionary = CipherPuzzle.sources()[id]
		if not room.seen(id):
			right.add_child(UiKit.label("•  (not looked at yet)", 22, UiKit.DIM))
			continue
		right.add_child(UiKit.label("•  " + s.title, 22, UiKit.TEXT))
		var strip := UiKit.row(2)
		for ch in s.text:
			if ch == " ":
				var gap := Control.new()
				gap.custom_minimum_size = Vector2(16, 1)
				strip.add_child(gap)
			else:
				strip.add_child(Tile.new(ch, "", true))
		right.add_child(strip)
	if room.solved():
		v.add_child(UiKit.label("It says what it says.", 28, UiKit.PHOSPHOR, "bold"))

## The words packed into rows of at most twelve symbols.
func _lines() -> Array:
	var lines := [[]]
	var used := 0
	for word in CipherPuzzle.words():
		if used + word.length() > 12 and used > 0:
			lines.append([])
			used = 0
		lines[-1].append(word)
		used += word.length() + 1
	return lines

func _keys() -> Control:
	var grid := UiKit.column(4)
	var letters := "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
	for start in [0, 9, 18]:
		var r := UiKit.row(4)
		for i in range(start, mini(start + 9, 26)):
			var letter := letters[i]
			var b := UiKit.button(letter, func(): choose(letter), 26)
			b.custom_minimum_size = Vector2(60, 56)
			b.alignment = HORIZONTAL_ALIGNMENT_CENTER
			b.disabled = selected == "" or room.solved()
			if letter in room.puzzle.guesses.values():
				b.add_theme_color_override("font_color", UiKit.DIM)
			r.add_child(b)
		if start == 18:
			var erase := UiKit.button("Erase", func(): room.clear(selected), 22)
			erase.custom_minimum_size = Vector2(120, 56)
			erase.alignment = HORIZONTAL_ALIGNMENT_CENTER
			erase.disabled = selected == "" or room.solved()
			r.add_child(erase)
		grid.add_child(r)
	return grid
