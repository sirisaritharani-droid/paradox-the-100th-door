class_name KnockView
extends Overlay
## Door 007: listen to the door, then knock it back. A ring pulses with every knock, so it also works on mute.
## Taps are timed here and judged in RhythmPuzzle. tap(seconds) lets a test give exact times.

var room: KnockRoom
var _taps: Array = []
var _pulse := 0.0
var _status: Label
var _round: Label
var _ring := Ring.new()
var _knock: Button
var _listen: Button

class Ring extends Control:
	var strength := 0.0
	func _init() -> void:
		custom_minimum_size = Vector2(260, 260)
	func _draw() -> void:
		var c := size / 2.0
		draw_arc(c, 90.0, 0.0, TAU, 64, UiKit.LINE, 4.0)
		draw_circle(c, 30.0 + 60.0 * strength, Color(UiKit.PHOSPHOR, 0.15 + 0.7 * strength))

func build() -> void:
	dim(0.78)
	var holder := CenterContainer.new()
	add_child(UiKit.fill(holder))
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", UiKit.style(Color(0.10, 0.105, 0.11), UiKit.LINE, 1, Vector2(40, 28)))
	holder.add_child(frame)
	var v := UiKit.column(16)
	frame.add_child(v)
	v.add_child(UiKit.label("THE STUDY DOOR", 38, UiKit.PHOSPHOR, "bold"))
	_round = UiKit.label("", 28, UiKit.TEXT, "mono")
	v.add_child(_round)
	_ring.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(_ring)
	_status = UiKit.label("", 26, UiKit.DIM)
	v.add_child(_status)
	_listen = UiKit.button("Listen again", func(): _hear(), 26)
	_listen.custom_minimum_size = Vector2(260, 70)
	v.add_child(_listen)
	_knock = UiKit.button("KNOCK", func(): pass, 44)
	_knock.custom_minimum_size = Vector2(420, 130)
	_knock.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_listen.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_knock.focus_mode = Control.FOCUS_NONE
	_knock.button_down.connect(func(): tap())      # on press, not on release
	v.add_child(_knock)
	close_hint("Click, E or Space   Knock      Esc   Close")
	EventBus.open_knock.connect(func(r): _show(r))

func _show(r: KnockRoom) -> void:
	if room and room.changed.is_connected(_refresh):
		room.changed.disconnect(_refresh)
		room.beat.disconnect(_on_beat)
	room = r
	room.changed.connect(_refresh)
	room.beat.connect(_on_beat)
	_taps.clear()
	_refresh()
	open()
	if not room.playing:
		room.play()

func _hear() -> void:
	_taps.clear()
	room.play()

func _refresh() -> void:
	if room.solved() or room.puzzle.done():
		_round.text = "Round %d of %d" % [RhythmPuzzle.rounds(), RhythmPuzzle.rounds()]
		_status.text = "The bolt slides back."
		_knock.disabled = true
		_listen.disabled = true
		await get_tree().create_timer(1.6, false).timeout
		close()
		return
	_round.text = "Round %d of %d" % [room.puzzle.round + 1, RhythmPuzzle.rounds()]
	_status.text = "Listen..." if room.playing else ("Now you. %d knocks." % RhythmPuzzle.knock_count(room.puzzle.round))
	_knock.disabled = room.playing
	_listen.disabled = room.playing

func _on_beat(_i: int) -> void:
	_pulse = 1.0

func tap(at := -1.0) -> void:
	if not visible or room == null or room.playing or room.solved() or room.puzzle.done():
		return
	var t := at if at >= 0.0 else Time.get_ticks_msec() / 1000.0
	if not _taps.is_empty() and t - _taps[-1] > RhythmPuzzle.idle():
		_taps.clear()
	_taps.append(t)
	Audio.sfx("knock_hit", -5.0, 1.15)
	_pulse = 0.6
	if _taps.size() >= RhythmPuzzle.knock_count(room.puzzle.round):
		var ok := room.submit(_taps.duplicate())
		_taps.clear()
		_status.text = "Yes." if ok else "Not quite. Listen again."

func _process(delta: float) -> void:
	if not visible:
		return
	_pulse = move_toward(_pulse, 0.0, delta * 3.0)
	_ring.strength = _pulse
	_ring.queue_redraw()
	if not _taps.is_empty() and Time.get_ticks_msec() / 1000.0 - _taps[-1] > RhythmPuzzle.idle():
		_taps.clear()
		_status.text = "Too slow. Listen again."

func _input(event: InputEvent) -> void:
	super._input(event)
	if visible and (event.is_action_pressed("interact") or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE)):
		get_viewport().set_input_as_handled()
		tap()

# --- Show me the next step (StepHelp) ---
func help_step() -> Dictionary:
	if room.solved() or room.puzzle.done():
		return {"say": "Wait a moment."}
	if room.playing:
		return {"say": "Listen to the knocks first."}
	var times: Array = RhythmPuzzle.times(room.puzzle.round)
	var gaps: Array = []
	for i in range(1, times.size()):
		gaps.append(times[i] - times[i - 1])
	var words := gaps.map(func(g): return "a short wait" if g <= gaps.min() * 1.4 else "a long wait")
	return {"say": "Knock %d times, with %s between." % [times.size(), ", then ".join(words)], "at": _knock,
		"key": "knock%d" % room.puzzle.round, "act": func(): room.submit(times)}
