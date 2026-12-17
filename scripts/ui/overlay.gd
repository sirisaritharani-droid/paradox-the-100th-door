class_name Overlay
extends Control
## Base for full-screen views. Frees the mouse while open and gives it back when the last one closes.

signal closed
var pauses := false

func _ready() -> void:
	UiKit.fill(self)
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("overlays")
	build()

func build() -> void:
	pass

func dim(alpha := 0.82) -> void:
	var back := ColorRect.new()
	back.color = Color(0.0, 0.004, 0.005, alpha)
	add_child(UiKit.fill(back))

func open() -> void:
	visible = true
	GameState.ui_open = true
	if pauses:
		get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func close() -> void:
	if not visible:
		return
	visible = false
	if pauses:
		get_tree().paused = false
	if get_tree().get_nodes_in_group("overlays").all(func(o): return not o.visible):
		GameState.ui_open = false
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	closed.emit()

func close_hint(text := "Esc   Close") -> void:
	var l := UiKit.label(text, 22, UiKit.DIM)
	l.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 36)
	l.grow_vertical = Control.GROW_DIRECTION_BEGIN
	add_child(l)

func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("pause") and _on_top():
		get_viewport().set_input_as_handled()
		close()

func _on_top() -> bool:
	for other in get_tree().get_nodes_in_group("overlays"):
		if other != self and other.visible and other.get_index() > get_index():
			return false
	return true
