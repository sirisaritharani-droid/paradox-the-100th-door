class_name FinalCard
extends Control
## The card at the end of the game, and the credits. Straight after an ending the card has one button, on to the credits;
## after them (and on Continue from a finished game) it offers another ending, the credits again, and the menu.

const CREDIT_SPEED := 62.0      ## pixels a second

var _card := Control.new()
var _roll: Control
var _names: VBoxContainer

func _ready() -> void:
	UiKit.fill(self)
	add_child(UiKit.fill(_card))
	_show_card(Endings.fresh)
	Endings.fresh = false

static func clock(seconds: int) -> String:
	if seconds < 3600:
		return "%d:%02d" % [seconds / 60, seconds % 60]
	return "%d:%02d:%02d" % [seconds / 3600, seconds / 60 % 60, seconds % 60]

func _show_card(first: bool) -> void:
	UiKit.clear(_card)
	var dim := Color(0.35, 0.36, 0.34)
	var back := ColorRect.new()
	back.color = Color(0.93, 0.92, 0.87)
	_card.add_child(UiKit.fill(back))
	var v := UiKit.column(8)
	v.name = "Column"
	v.position = Vector2(120, 64)
	_card.add_child(v)
	v.add_child(UiKit.label("PARADOX: THE 100TH DOOR", 28, dim, "bold"))
	var title := UiKit.label(GameState.last_ending, 128, UiKit.INK, "bold")
	title.name = "Ending"
	v.add_child(title)
	# the time in the save is the time of the real game: replays and this card add nothing to it
	var time := UiKit.label("Time played  %s" % clock(int(SaveManager.read().get("play_time", GameState.play_time))), 36, UiKit.INK)
	time.name = "Time"
	v.add_child(time)
	var evidence := UiKit.label("Evidence  %d of %d" % [Journal.evidence_count(), Journal.evidence_total()], 36, UiKit.INK)
	evidence.name = "Evidence"
	v.add_child(evidence)
	for w in Worlds.ids():
		var found := Journal.evidence_count(w)
		var all := Journal.evidence_total(w)
		var text := "World %d   %d of %d" % [w, found, all]
		if found < all:
			text += "    " + String(Worlds.info(w).missing_hint)
		v.add_child(UiKit.label(text, 24, dim))
	var seen := Endings.seen()
	var endings := UiKit.label("Endings seen  %d of %d" % [seen.size(), Endings.ALL.size()], 36, UiKit.INK)
	endings.name = "Endings"
	v.add_child(endings)
	var names := UiKit.label(",  ".join(seen), 28, dim)
	names.name = "Names"
	v.add_child(names)
	var gap := Control.new()
	gap.custom_minimum_size.y = 14
	v.add_child(gap)
	var row := UiKit.row(20)
	v.add_child(row)
	if first:
		row.add_child(_solid("GoOn", "Go on", _credits))
	else:
		row.add_child(_solid("Another", "See another ending", func(): Replay.start(LevelManager.levels.size())))
		row.add_child(_solid("Credits", "Credits", _credits))
		row.add_child(_solid("BackToMenu", "Back to the menu", SceneManager.main_menu))
	(row.get_child(0) as Button).grab_focus()

## Names rising up a dark screen. They stop by themselves, or at a press of the button.
func _credits() -> void:
	if _roll:
		return
	Audio.ambience("credits", -8.0, 1.5)
	_card.visible = false
	_roll = Control.new()
	_roll.name = "Roll"
	add_child(UiKit.fill(_roll))
	var back := ColorRect.new()
	back.color = UiKit.INK
	_roll.add_child(UiKit.fill(back))
	_names = UiKit.column(10)
	_names.name = "Names"
	_roll.add_child(_names)
	for entry in LevelManager.read_json("res://data/credits.json").credits:
		var big: bool = entry == LevelManager.read_json("res://data/credits.json").credits[0]
		_line(entry[0], 96 if big else 34, UiKit.TEXT if big or entry[1].is_empty() else UiKit.DIM, "bold")
		for line in entry[1]:
			_line(line, 44 if big else 40, UiKit.DIM if big else UiKit.TEXT, "regular")
		var gap := Control.new()
		gap.custom_minimum_size.y = 70
		_names.add_child(gap)
	_names.size.x = size.x
	_names.position = Vector2(0, size.y)
	var skip := UiKit.button("Skip", _end_credits, 30)
	skip.name = "Skip"
	skip.custom_minimum_size = Vector2(150, 72)
	skip.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 36)
	skip.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	skip.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_roll.add_child(skip)
	skip.grab_focus()

func _line(text: String, letters: int, color: Color, face: String) -> void:
	var l := UiKit.label(text, letters, color, face)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_names.add_child(l)

func _process(delta: float) -> void:
	if not _roll:
		return
	_names.size.x = size.x
	_names.position.y -= CREDIT_SPEED * delta
	if _names.position.y + _names.size.y < 0.0:
		_end_credits()

func _end_credits() -> void:
	if not _roll:
		return
	_roll.queue_free()
	_roll = null
	Audio.stop_ambience("credits", 2.0)
	_card.visible = true
	_show_card(false)

func _solid(node_name: String, text: String, action: Callable) -> Button:
	var b := UiKit.button(text, action, 34)
	b.name = node_name
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.custom_minimum_size = Vector2(230, 80)
	b.add_theme_stylebox_override("normal", UiKit.style(UiKit.INK, UiKit.LINE, 2, Vector2(26, 10)))
	var hot := UiKit.style(Color(0.13, 0.15, 0.15), UiKit.YELLOW, 2, Vector2(26, 10))
	hot.border_width_left = 8
	for state in ["hover", "pressed", "focus", "hover_pressed"]:
		b.add_theme_stylebox_override(state, hot)
	return b
