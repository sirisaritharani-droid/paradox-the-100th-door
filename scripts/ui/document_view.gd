class_name DocumentView
extends Overlay
## Shows a note, a printout or a picture.

var _holder := CenterContainer.new()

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
		v.add_child(l)
	else:
		var sheet := TextureRect.new()
		sheet.texture = load("res://assets/textures/paper.png")
		sheet.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sheet.custom_minimum_size = Vector2(580, 690)
		sheet.rotation_degrees = -0.8
		var by_hand: bool = clue.kind == "note"
		var l := UiKit.label(clue.text, 40 if by_hand else 21, Color(0.10, 0.11, 0.20) if by_hand else Color(0.10, 0.10, 0.10), "hand" if by_hand else "mono")
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sheet.add_child(UiKit.fill(l, 58))
		v.add_child(sheet)
	_holder.add_child(v)
	open()

func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("interact") or (event is InputEventMouseButton and event.pressed)):
		get_viewport().set_input_as_handled()
		close()
