class_name PlayersPanel
extends Control
## "Who's playing?": a card for each player, with Rename and Delete, and a button for a new one.

signal chosen(id: int)     ## a card was pressed, or a new player made
signal back                ## the Back or Quit button

const CARD := Vector2(330, 190)     ## big enough for a finger, like every button here
const BUTTON_HEIGHT := 72.0

var can_go_back := false
var _body := UiKit.column(22)

func _init(show_back := false) -> void:
	can_go_back = show_back

func _ready() -> void:
	UiKit.fill(self)
	var shade := ColorRect.new()
	shade.color = Color(0.0, 0.004, 0.005, 0.78)
	add_child(UiKit.fill(shade))
	var scroll := ScrollContainer.new()
	UiKit.fill(scroll)
	scroll.offset_left = 90
	scroll.offset_top = 80
	scroll.offset_right = -60
	scroll.offset_bottom = -50
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_body)
	add_child(scroll)
	show_cards()

func show_cards() -> void:
	UiKit.clear(_body)
	if Profiles.list().is_empty():
		_welcome()
		return
	_body.add_child(UiKit.label("Who's playing?", 72, UiKit.TEXT, "bold"))
	var grid := GridContainer.new()
	grid.name = "Cards"
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 24)
	grid.add_theme_constant_override("v_separation", 28)
	_body.add_child(grid)
	for p in Profiles.list():
		grid.add_child(_card(p.id, p.name))
	var bottom := UiKit.row(20)
	bottom.add_child(_button("NewPlayer", "New player", func(): _ask_name(0), Vector2(CARD.x, BUTTON_HEIGHT)))
	bottom.add_child(_button("Back", "Back" if can_go_back else "Quit", func(): back.emit(), Vector2(200, BUTTON_HEIGHT)))
	_body.add_child(bottom)

func _card(id: int, player_name: String) -> Control:
	var s := Profiles.summary(id)
	var line := "Finished   %d of %d endings" % [s.endings, Endings.ALL.size()] if s.done else "Door %03d" % s.door
	var minutes := int(s.time) / 60
	var played := "%d min" % minutes if minutes < 60 else "%d h %02d min" % [minutes / 60, minutes % 60]
	var v := UiKit.column(8)
	v.name = "Player%d" % id
	var card := _button("Play", "%s\n%s\nPlayed %s" % [player_name, line, played], func(): chosen.emit(id), CARD, 30)
	if s.damaged:
		card.text = "%s\nThis save can't be read" % player_name
		card.disabled = true
	v.add_child(card)
	var tools := UiKit.row(8)
	var half := Vector2((CARD.x - 8) * 0.5, BUTTON_HEIGHT)
	tools.add_child(_button("Rename", "Rename", func(): _ask_name(id), half, 26))
	tools.add_child(_button("Delete", "Delete", func(): _ask_delete(id), half, 26))
	v.add_child(tools)
	return v

## id 0 makes a new player; otherwise that one is renamed.
func _ask_name(id: int) -> void:
	UiKit.clear(_body)
	_body.add_child(UiKit.label("New player" if id == 0 else "Rename %s" % Profiles.name_of(id), 56, UiKit.TEXT, "bold"))
	_body.add_child(UiKit.label("Name (up to %d characters)" % Profiles.NAME_LIMIT, 28, UiKit.DIM))
	_name_form(id, "Cancel", "Cancel", show_cards)

## Nobody has played on this computer: no empty list, just a greeting and the name.
func _welcome() -> void:
	can_go_back = false     # there is no menu to go back to without a player
	var hello := UiKit.label("Welcome to PARADOX", 72, UiKit.TEXT, "bold")
	hello.name = "Welcome"
	_body.add_child(hello)
	_body.add_child(UiKit.label("A hundred doors are waiting. What should we call you?", 34))
	_body.add_child(UiKit.label("Name (up to %d characters)" % Profiles.NAME_LIMIT, 28, UiKit.DIM))
	_name_form(0, "Back", "Quit", func(): back.emit())

## The name box with its two buttons. id 0 makes a new player.
func _name_form(id: int, other_name: String, other_text: String, other: Callable) -> void:
	var field := LineEdit.new()
	field.name = "NameField"
	field.max_length = Profiles.NAME_LIMIT
	field.text = Profiles.name_of(id)
	field.custom_minimum_size = Vector2(520, BUTTON_HEIGHT)
	field.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	field.add_theme_font_override("font", UiKit.font("bold"))
	field.add_theme_font_size_override("font_size", 38)
	_body.add_child(field)
	var wrong := UiKit.label("", 28, UiKit.RED)
	wrong.name = "Problem"
	_body.add_child(wrong)
	var accept := func():
		var problem := Profiles.name_problem(field.text, id)
		if problem != "":
			wrong.text = problem
		elif id == 0:
			var made := Profiles.add(field.text)
			if made > 0:
				chosen.emit(made)
			else:
				wrong.text = "The player could not be saved."
		else:
			Profiles.rename(id, field.text)
			show_cards()
	field.text_submitted.connect(func(_t): accept.call())
	var row := UiKit.row(20)
	row.add_child(_button("Accept", "Start" if id == 0 else "Save", accept, Vector2(250, BUTTON_HEIGHT)))
	row.add_child(_button(other_name, other_text, other, Vector2(250, BUTTON_HEIGHT)))
	_body.add_child(row)
	field.grab_focus()
	field.caret_column = field.text.length()

func _ask_delete(id: int) -> void:
	UiKit.clear(_body)
	var question := UiKit.label("Delete %s? This can't be undone." % Profiles.name_of(id), 48, UiKit.TEXT, "bold")
	question.name = "Question"
	_body.add_child(question)
	var row := UiKit.row(20)
	var keep := _button("Keep", "Keep", show_cards, Vector2(250, BUTTON_HEIGHT))
	row.add_child(keep)
	row.add_child(_button("Confirm", "Delete", func(): Profiles.remove(id); show_cards(), Vector2(250, BUTTON_HEIGHT)))
	_body.add_child(row)
	keep.grab_focus()

## A boxed button, so it reads as a button at rest.
func _button(node_name: String, text: String, action: Callable, least: Vector2, size := 32) -> Button:
	var b := UiKit.button(text, action, size)
	b.name = node_name
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.custom_minimum_size = least
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var rest := UiKit.style(Color(1, 1, 1, 0.07), UiKit.LINE, 2)
	var hot := UiKit.style(Color(1, 1, 1, 0.16), UiKit.YELLOW, 3)
	for state in ["normal", "disabled"]:
		b.add_theme_stylebox_override(state, rest)
	for state in ["hover", "pressed", "focus", "hover_pressed"]:
		b.add_theme_stylebox_override(state, hot)
	return b
