class_name ChoiceView
extends Overlay
## Asks one question before something that cannot be taken back in the same scene (Door 100). "Not yet" is the safe answer:
## it has the focus, and Esc means it too. Nothing is timed.

var _question := UiKit.label("", 64, UiKit.TEXT, "bold")
var _yes: Button
var _no: Button
var _action := Callable()

func build() -> void:
	dim(0.72)
	var centre := CenterContainer.new()
	add_child(UiKit.fill(centre))
	var v := UiKit.column(40)
	centre.add_child(v)
	_question.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_question)
	var row := UiKit.row(28)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(row)
	_no = _boxed("NotYet", "Not yet", close)
	_yes = _boxed("Yes", "Yes", _accept)
	row.add_child(_no)
	row.add_child(_yes)
	EventBus.ask_choice.connect(ask)

func ask(question: String, action: Callable) -> void:
	_question.text = question
	_action = action
	open()
	_no.grab_focus()

func _accept() -> void:
	close()
	_action.call()

func _boxed(node_name: String, text: String, action: Callable) -> Button:
	var b := UiKit.button(text, action, 40)
	b.name = node_name
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.custom_minimum_size = Vector2(300, 100)
	b.add_theme_stylebox_override("normal", UiKit.style(Color(1, 1, 1, 0.06), UiKit.LINE, 2, Vector2(24, 12)))
	for state in ["hover", "pressed", "focus", "hover_pressed"]:
		b.add_theme_stylebox_override(state, UiKit.style(Color(1, 1, 1, 0.14), UiKit.YELLOW, 4, Vector2(24, 12)))
	return b
