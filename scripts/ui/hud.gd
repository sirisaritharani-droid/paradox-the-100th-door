extends Control
## Crosshair, prompt, goal, subtitles, tips and small notices. The goal stays in the corner; the rest goes when it is not needed.

var player: Player
var pause_view: PauseView
var tips := Tips.new()
var _dot := ColorRect.new()
var _prompt := UiKit.shadowed(UiKit.label("", 28, UiKit.TEXT, "bold"))
var _objective := UiKit.shadowed(UiKit.label("", 28))
var _door := UiKit.shadowed(UiKit.label("", 22, UiKit.DIM, "bold"))
var _subtitle := UiKit.shadowed(UiKit.label("", 32))
var _speaker := UiKit.shadowed(UiKit.label("", 22, UiKit.DIM, "bold"))
var _toasts := UiKit.column(6)
var _replay := UiKit.shadowed(UiKit.label("", 30, UiKit.TEXT, "bold"))
var _sub_until := 0.0
var _objective_tween: Tween

func _ready() -> void:
	UiKit.fill(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dot.size = Vector2(4, 4)
	_dot.color = Color(1, 1, 1, 0.55)
	_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dot.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_KEEP_SIZE)
	add_child(_dot)
	_place(_prompt, 0.5, 0.5, Vector2(-400, 34), Vector2(800, 40))
	_place(_subtitle, 0.5, 1.0, Vector2(-620, -150), Vector2(1240, 90))
	_subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_place(_speaker, 0.5, 1.0, Vector2(-620, -182), Vector2(1240, 30))
	var corner := UiKit.column(0)
	corner.position = Vector2(44, 36)
	corner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	corner.add_child(_door)
	corner.add_child(_objective)
	add_child(corner)
	_toasts.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_toasts.offset_left = -520
	_toasts.offset_right = -44
	_toasts.offset_top = 36
	_toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_toasts)
	_place(_replay, 0.5, 0.0, Vector2(-400, 14), Vector2(800, 40))
	tips.player = player
	tips.pause_view = pause_view
	add_child(tips)
	EventBus.subtitle.connect(_on_subtitle)
	EventBus.toast.connect(_on_toast)
	EventBus.objective_changed.connect(_on_objective)

func _place(l: Label, ax: float, ay: float, offset: Vector2, box: Vector2) -> void:
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.anchor_left = ax
	l.anchor_right = ax
	l.anchor_top = ay
	l.anchor_bottom = ay
	l.offset_left = offset.x
	l.offset_top = offset.y
	l.offset_right = offset.x + box.x
	l.offset_bottom = offset.y + box.y
	add_child(l)

func _process(_delta: float) -> void:
	_replay.text = "Replaying Door %03d" % Replay.door if Replay.active else ""
	var text := ""
	if player and player.focus:
		text = player.focus.prompt_text()
	_prompt.text = "" if text == "" else "E   " + text
	_objective.get_parent().visible = not GameState.ui_open and not GameState.cutscene
	_dot.visible = not GameState.ui_open and not GameState.cutscene
	_dot.color = UiKit.YELLOW if text != "" else Color(1, 1, 1, 0.55)
	if Time.get_ticks_msec() > _sub_until:
		_subtitle.text = ""
		_speaker.text = ""

func _on_subtitle(speaker: String, text: String, seconds: float) -> void:
	if speaker != "" and not Settings.values.subtitles:
		return
	_speaker.text = speaker
	_subtitle.text = text
	_subtitle.add_theme_color_override("font_color", UiKit.TEXT if speaker != "" else Color(0.78, 0.82, 0.80))
	_sub_until = Time.get_ticks_msec() + seconds * 1000.0

func _on_toast(text: String) -> void:
	var l := UiKit.shadowed(UiKit.label(text, 26, UiKit.YELLOW if text.begins_with("Evidence") else UiKit.TEXT))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_toasts.add_child(l)
	var t := l.create_tween()
	t.tween_interval(3.2)
	t.tween_property(l, "modulate:a", 0.0, 0.8)
	t.tween_callback(l.queue_free)

func _on_objective(text: String) -> void:
	if _objective_tween:
		_objective_tween.kill()
	var level := LevelManager.current_level()
	_door.text = "" if level.is_empty() else "DOOR %03d" % int(level.id)
	_objective.text = "" if text == "" else "Goal: " + text
	var corner: Control = _objective.get_parent()
	corner.modulate.a = 0.0
	_objective_tween = create_tween()
	_objective_tween.tween_property(corner, "modulate:a", 1.0, 0.8)
	_objective_tween.tween_interval(9.0)
	_objective_tween.tween_property(corner, "modulate:a", 0.8, 1.5)
