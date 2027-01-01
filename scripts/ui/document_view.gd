class_name DocumentView
extends Overlay
## Shows a note, a printout or a picture.

const SHEET := Vector2(640, 820)   ## the paper's width, and the tallest it can be (the screen is 900)
const SHORTEST := 520.0
const MARGIN := 56

var _holder := CenterContainer.new()

static func _text_height(text: String, face: String, size: int) -> float:
	var breaks := TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	return UiKit.font(face).get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, SHEET.x - MARGIN * 2, size, -1, breaks).y

func build() -> void:
	dim(0.80)
	add_child(UiKit.fill(_holder))
	close_hint()
	EventBus.open_document.connect(show_clue)

func show_clue(id: String) -> void:
	UiKit.clear(_holder)
	var clue: Dictionary = Journal.catalog[id]
	var v := UiKit.column(22)
	if clue.kind == "picture":
		var t := TextureRect.new()
		t.texture = load("res://assets/textures/%s.png" % clue.image)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.custom_minimum_size = Vector2(760, 560)
		v.add_child(t)
		var l := UiKit.label(clue.text, 30)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 900
		v.add_child(l)
	else:
		var sheet := TextureRect.new()
		sheet.name = "Sheet"
		sheet.texture = load("res://assets/textures/paper.png")
		sheet.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		var by_hand: bool = clue.kind == "note"
		var face := "hand" if by_hand else "mono"
		# the largest writing that fits, on paper as tall as it needs
		var size := 40 if by_hand else 26
		var smallest := 28 if by_hand else 16
		while size > smallest and _text_height(clue.text, face, size) > SHEET.y - MARGIN * 2:
			size -= 1
		var height := clampf(_text_height(clue.text, face, size) + MARGIN * 2, SHORTEST, SHEET.y)
		sheet.custom_minimum_size = Vector2(SHEET.x, height)
		var l := UiKit.label(clue.text, size, Color(0.10, 0.11, 0.20) if by_hand else Color(0.10, 0.10, 0.10), face)
		l.name = "Text"
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_constant_override("line_spacing", 0)
		sheet.add_child(UiKit.fill(l, MARGIN))
		v.add_child(sheet)
	_holder.add_child(v)
	open()

func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("interact") or (event is InputEventMouseButton and event.pressed)):
		get_viewport().set_input_as_handled()
		close()

# --- Show me the next step (StepHelp) ---
func help_step() -> Dictionary:
	return {"say": "Read it, then close it (Esc).", "act": close}
