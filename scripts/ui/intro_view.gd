class_name IntroView
extends Overlay
## A few short screens before Door 001, shown once to each player. The game waits behind them. Next goes on (so do E, Enter and
## Space), Skip and Esc leave at any time.

var page := 0
var _title := UiKit.label("", 76, UiKit.TEXT, "bold")
var _text := UiKit.label("", 38)
var _count := UiKit.label("", 26, UiKit.DIM)
var _next: Button
var _skip: Button

func build() -> void:
	pauses = true
	dim(1.0)
	var centre := CenterContainer.new()
	add_child(UiKit.fill(centre))
	var v := UiKit.column(30)
	v.custom_minimum_size = Vector2(980, 0)
	centre.add_child(v)
	v.add_child(_count)
	v.add_child(_title)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size = Vector2(980, 230)      # the same on every page, so the buttons stay where they are
	v.add_child(_text)
	var row := UiKit.row(24)
	_next = _boxed("Next", next)
	_skip = _boxed("Skip", close)
	row.add_child(_next)
	row.add_child(_skip)
	v.add_child(row)

func open() -> void:
	super()
	_show(0)
	_next.grab_focus()

func next() -> void:
	if page + 1 >= Guide.data().intro.size():
		close()
	else:
		_show(page + 1)

func close() -> void:
	if visible:
		Profiles.mark_seen("intro")
	super()

func _show(n: int) -> void:
	page = n
	var pages: Array = Guide.data().intro
	_title.text = pages[n].title
	_text.text = pages[n].text
	_count.text = "%d of %d" % [n + 1, pages.size()]
	_next.text = "Start" if n + 1 == pages.size() else "Next"
	_skip.visible = n + 1 < pages.size()      # on the last one, Start is all there is left to do

func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		next()
	else:
		super(event)

func _boxed(node_name: String, action: Callable) -> Button:
	var b := UiKit.button(node_name, action, 36)
	b.name = node_name
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.custom_minimum_size = Vector2(220, 84)
	b.add_theme_stylebox_override("normal", UiKit.style(Color(1, 1, 1, 0.06), UiKit.LINE, 2, Vector2(24, 12)))
	for state in ["hover", "pressed", "focus", "hover_pressed"]:
		b.add_theme_stylebox_override(state, UiKit.style(Color(1, 1, 1, 0.14), UiKit.YELLOW, 4, Vector2(24, 12)))
	return b
