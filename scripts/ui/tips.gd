class_name Tips
extends Control
## One small tip at a time at the bottom of the screen. In Doors 1 to 3 a new player is shown each control when it is first
## useful, until they have used it. In any door, someone who has made no progress for a while is reminded of the journal's hints.
## Settings > Tips turns both off.

const LAST_DOOR := 3
const STUCK_EARLY := 90.0     ## seconds without progress in Doors 1 to 3
const STUCK := 180.0          ## and in every later door
const STUCK_SHOWN := 14.0     ## how long the reminder stays. It comes back after as long again without progress
const WALK := 1.0             ## metres, and
const TURN := 300.0           ## mouse movement, that count as having tried it
const PAUSE_BETWEEN := 0.8

var player: Player
var pause_view: PauseView
var showing := ""             ## the id of the tip on screen, "stuck", or nothing
var idle := 0.0               ## seconds since the last progress
var _todo: Array = []         ## ids of the tips this player has still to be shown
var _walked := 0.0
var _turned := 0.0
var _last := Vector3.INF
var _gap := 1.0
var _shown_for := 0.0
var _box := PanelContainer.new()
var _row := UiKit.row(14)

func _ready() -> void:
	UiKit.fill(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.add_theme_stylebox_override("panel", UiKit.style(Color(0.0, 0.004, 0.005, 0.72), Color.TRANSPARENT, 0, Vector2(18, 7)))
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_box.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_box.offset_top = -12
	_box.offset_bottom = -12
	_box.add_child(_row)
	_box.visible = false
	add_child(_box)
	if not Replay.active:
		_todo = Guide.data().tips.map(func(t): return t.id).filter(func(id): return not Profiles.has_seen("tip_" + id))
	EventBus.flag_set.connect(func(_f): _progress())
	EventBus.item_added.connect(func(_i): _progress())
	EventBus.clue_added.connect(func(_c): _progress())

func _progress() -> void:
	idle = 0.0
	if showing == "stuck":
		_show("")

func _door() -> int:
	return int(LevelManager.current_level().get("id", 0))

func _learning() -> bool:
	return not _todo.is_empty() and _door() >= 1 and _door() <= LAST_DOOR

func _process(delta: float) -> void:
	if GameState.ui_open or GameState.cutscene:
		_box.visible = false
		_last = Vector3.INF
		if GameState.ui_open:      # a puzzle on the screen: being stuck in it counts, but the reminder waits until it is shut
			idle += delta
		return
	_measure()
	idle += delta
	if not Settings.values.tips:
		_show("")
		return
	_gap -= delta
	_shown_for += delta
	if showing == "stuck":
		if _shown_for > STUCK_SHOWN:
			idle = 0.0
			_show("")
	elif _is_stuck():
		_show("stuck")
	else:
		var want := _due() if _learning() else ""
		if want == "" or _gap <= 0.0:
			_show(want)
	_box.visible = showing != ""

func _is_stuck() -> bool:
	var door := _door()
	if door == 0 or idle < (STUCK_EARLY if door <= LAST_DOOR else STUCK):
		return false
	return pause_view == null or not pause_view.hint_shown()

## The first tip whose moment has come. A tip about something in reach goes before the rest: it is only useful right now.
func _due() -> String:
	if "interact" in _todo and player.focus and player.focus.prompt_text() != "":
		return "interact"
	for id in _todo:
		match id:
			"move", "look":
				return id
			"inventory":
				if not Inventory.items.is_empty():
					return id
			"journal":
				if not Journal.found.is_empty() or GameState.has_flag("power_on"):
					return id
			"pause":
				if GameState.has_flag("door_001_open"):
					return id
	return ""

func _show(id: String) -> void:
	if id == showing:
		return
	showing = id
	_shown_for = 0.0
	_box.visible = id != ""
	if id == "":
		return
	UiKit.clear(_row)
	var tip: Dictionary = Guide.data().stuck
	for t in Guide.data().tips:
		if t.id == id:
			tip = t
	_row.add_child(Guide.key_box(tip.key))
	_row.add_child(UiKit.label(tip.text, 28))
	_box.reset_size()
	_box.modulate.a = 0.0
	create_tween().tween_property(_box, "modulate:a", 1.0, 0.4)

## The player has done it: that tip is finished with, whether it was on the screen or not.
func _did(id: String) -> void:
	if not id in _todo or not _learning():
		return
	_todo.erase(id)
	Profiles.mark_seen("tip_" + id)
	if showing == id:
		_show("")
	_gap = PAUSE_BETWEEN

func _measure() -> void:
	var at := player.global_position
	if _last != Vector3.INF and Input.get_vector("move_left", "move_right", "move_forward", "move_back") != Vector2.ZERO:
		_walked += minf(Vector2(at.x - _last.x, at.z - _last.z).length(), 0.5)
		if _walked >= WALK:
			_did("move")
	_last = at

func _input(event: InputEvent) -> void:
	if not player or not player.active():
		return
	if event is InputEventMouseMotion:
		_turned += event.relative.length()
		if _turned >= TURN:
			_did("look")
	elif event.is_action_pressed("interact"):
		if player.focus and player.focus.prompt_text() != "":
			_did("interact")
	elif event.is_action_pressed("journal"):
		_did("journal")
		if showing == "stuck":
			idle = 0.0
			_show("")
	elif event.is_action_pressed("inventory"):
		_did("inventory")
	elif event.is_action_pressed("pause"):
		_did("pause")
