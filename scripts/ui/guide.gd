class_name Guide
extends RefCounted
## What a new player is told. The words are in data/guide.json. Which parts a player has had is kept with the player
## (Profiles.has_seen), so a New game does not show them again.

static var _data := {}

static func data() -> Dictionary:
	if _data.is_empty():
		_data = LevelManager.read_json("res://data/guide.json")
	return _data

## A key drawn as a small box, with what it does beside it.
static func key_box(key: String, size := 26) -> PanelContainer:
	var box := PanelContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_stylebox_override("panel", UiKit.style(Color(1, 1, 1, 0.10), UiKit.TEXT, 2, Vector2(12, 1)))
	var l := UiKit.label(key, size, Color.WHITE, "bold")
	l.name = "Key"
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(l)
	return box

## The How to play page, shared by the main menu and the pause menu. It fits 1050 by 680.
static func how_to_play() -> Control:
	var page := UiKit.column(16)
	page.name = "HowToPlay"
	page.add_child(UiKit.label("How to play", 44, UiKit.TEXT, "bold"))
	var halves := UiKit.row(56)
	page.add_child(halves)
	var keys := GridContainer.new()
	keys.columns = 2
	keys.add_theme_constant_override("h_separation", 20)
	keys.add_theme_constant_override("v_separation", 14)
	for pair in data().controls:
		var box := key_box(pair[0], 24)
		box.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		keys.add_child(box)
		keys.add_child(UiKit.label(pair[1], 26))
	halves.add_child(keys)
	var words := UiKit.column(10)
	words.custom_minimum_size.x = 620
	for part in data().how_to_play:
		var section := UiKit.column(0)
		section.add_child(UiKit.label(part.title, 26, UiKit.TEXT, "bold"))
		var text := UiKit.label(part.text, 24, Color(0.72, 0.73, 0.69))
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		section.add_child(text)
		words.add_child(section)
	halves.add_child(words)
	return page
