class_name StepHelp
extends CanvasLayer
## "Show me the next step". After three failures, or two minutes without progress, a prompt offers it; H (or the button) then
## lights up the next single thing to do, with a short sentence. It never does anything for the player.
##
## Where a step comes from, first that answers: an open screen's help_step(), then help_step(goal) on anything in the world that
## has one (`goal` is what the current objective waits for, such as "flag:lamps_lit"), then the general cases here (open the next
## door, pick an item up). A step is {"say": String, "at": what to light up, "key": String}; "at" is a node, a point, a Rect2, a
## Callable giving one of those, or nothing. A new key means the step was done, and the light goes out.

const FAILS := 3
const STUCK := 120.0
const SHOWN := 9.0

var world: Node
var player: Player
var pause_view: PauseView
var fails := 0
var idle := 0.0
var step := {}               ## the step lit up now, or nothing
var _left := 0.0
var _check := 0.0
var _offer := Button.new()
var _say := UiKit.shadowed(UiKit.label("", 30, Color.WHITE, "bold"))
var _marks := Marks.new()

func _ready() -> void:
	layer = 5
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("step_help")
	_marks.help = self
	add_child(UiKit.fill(_marks))
	_marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_say.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_say.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_say.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_say.offset_top = -126
	_say.offset_bottom = -90
	add_child(_say)
	_offer = UiKit.button("Stuck? Press H to see the next step.", show_next, 24)
	_offer.name = "Offer"
	_offer.focus_mode = Control.FOCUS_NONE
	_offer.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_offer.add_theme_stylebox_override("normal", UiKit.style(Color(0.0, 0.004, 0.005, 0.8), UiKit.LINE, 2, Vector2(18, 8)))
	_offer.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_offer.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_offer.offset_right = -32
	_offer.offset_left = -32
	_offer.offset_top = 28
	_offer.visible = false
	add_child(_offer)
	EventBus.flag_set.connect(func(_f): _progress())
	EventBus.item_added.connect(func(_i): _progress())
	EventBus.puzzle_failed.connect(func(): fails += 1)

func _progress() -> void:
	fails = 0
	idle = 0.0

func enabled() -> bool:
	return Settings.values.step_help and not LevelManager.current_level().is_empty()

func offered() -> bool:
	return enabled() and (fails >= FAILS or idle >= STUCK)

## The next single thing to do from how things stand now. Empty if there is nothing to say.
func next_step() -> Dictionary:
	var goal: String = LevelManager.current_objective().get("done", "")
	if goal == "":
		return {}
	var views := get_tree().get_nodes_in_group("overlays").filter(func(o): return o.visible and o != pause_view)
	if not views.is_empty():
		var top: Node = views[-1]
		if top.has_method("help_step"):
			var s: Dictionary = top.help_step()
			return _keyed(s)
		return _keyed({"say": "Close this screen (Esc).", "act": top.close})
	for node in _helpers():
		var s: Dictionary = node.help_step(goal)
		if not s.is_empty():
			return _keyed(s)
	return _keyed(_general(goal))

func _keyed(s: Dictionary) -> Dictionary:
	if not s.is_empty() and not s.has("key"):
		var at = s.get("at")
		s["key"] = "%s|%s" % [s.say, at.get_path() if at is Node and at.is_inside_tree() else (str(at) if at is Vector3 else "")]
	return s

func _helpers() -> Array:
	return world.find_children("*", "Node3D", true, false).filter(func(n): return n.has_method("help_step")) + ([world] if world.has_method("help_step") else [])

## Opening the next door, and picking up something that is lying about.
func _general(goal: String) -> Dictionary:
	var flag := goal.trim_prefix("flag:")
	var behind: String = {"item:power_cell": "locker_open", "item:archive_card": "cabinet_open"}.get(goal, "")
	if behind != "" and not GameState.has_flag(behind):
		flag = behind
		goal = "flag:" + behind
	for n in world.find_children("*", "Node3D", true, false):
		if goal.begins_with("item:"):
			if n is Pickup and n.item == goal.trim_prefix("item:"):
				return {"say": "Pick this up.", "at": n}
		elif n is Door and n.opens_flag == flag:
			return {"say": "Open Door %03d." % n.number, "at": n}
		elif n is Openable and n.flag == flag:
			return {"say": "Open this.", "at": n}
		elif (n is RuinGate or n is CellDoor) and n.entered_flag() == flag:
			return {"say": "Open Door %03d." % n.number, "at": n}
	return {}

## The nth button under root with this text, found again each time it is asked for (screens rebuild their buttons).
static func button(root: Node, text: String, nth := 0) -> Callable:
	return func():
		var found := root.find_children("*", "BaseButton", true, false).filter(func(b): return b.text == text and not b.is_queued_for_deletion())
		return found[nth] if nth < found.size() else null

## The thing to use: the node itself, or the first usable thing inside it.
static func usable(node: Node) -> Node:
	return node if node is Interactable else find(node, func(n): return n is Interactable)

## The room button or tap that says `what`.
static func tap_of(under: Node, what: String) -> Node:
	return find(under, func(n): return "what" in n and n.what == what)

## The first node in the world that passes the test.
static func find(under: Node, test: Callable) -> Node:
	for n in under.find_children("*", "Node3D", true, false):
		if test.call(n):
			return n
	return null

func show_next() -> void:
	if not enabled():
		return
	if pause_view and pause_view.visible:
		pause_view.close()
	var s := next_step()
	if s.is_empty():
		return
	step = s
	_left = SHOWN
	_check = 0.3
	_say.text = s.say
	Audio.sfx("key", -4.0)

func clear() -> void:
	step = {}
	_say.text = ""

func _process(delta: float) -> void:
	var busy := GameState.cutscene or (pause_view and pause_view.visible)
	if not get_tree().paused and not GameState.cutscene:
		idle += delta
	elif GameState.ui_open:
		idle += delta
	_offer.visible = offered() and step.is_empty() and not busy
	_offer.text = "Stuck? Click here to see the next step." if _typing() else "Stuck? Press H to see the next step."
	if not step.is_empty():
		_left -= delta
		_check -= delta
		var done := false
		if _check <= 0.0:
			_check = 0.3
			done = next_step().get("key", "") != step.key      # done, or the screen has changed
		if _left <= 0.0 or done or busy or not Settings.values.step_help:
			clear()
	_marks.queue_redraw()

func _typing() -> bool:
	return get_viewport().gui_get_focus_owner() is LineEdit

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("next_step") and not _typing() and enabled() and not GameState.cutscene:
		get_viewport().set_input_as_handled()
		show_next()

## Where on the screen the lit thing is: a rectangle for a button, a point for something in the room.
func target() -> Variant:
	var at = step.get("at")
	if at is Callable:
		at = at.call()
	if at is Control:
		return at.get_global_rect() if at.is_visible_in_tree() else null
	if at is Node3D:
		var shapes: Array = at.find_children("*", "CollisionShape3D", true, false)
		return shapes[0].global_position if not shapes.is_empty() else at.global_position
	return at

class Marks extends Control:
	const GLOW := Color(0.45, 0.95, 1.0)
	var help: StepHelp

	func _draw() -> void:
		if help.step.is_empty():
			return
		var at = help.target()
		var beat := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 150.0)
		if at is Rect2:
			for i in 4:
				draw_rect(at.grow(4.0 + i * 4.0 + beat * 4.0), Color(GLOW, 0.9 - i * 0.22), false, 4.0)
		elif at is Vector3:
			var camera := help.player.camera
			var centre := size * 0.5
			var p := camera.unproject_position(at)
			if camera.is_position_behind(at):
				p = centre + (centre - p).normalized() * size.length()
			var inner := Rect2(Vector2(60, 60), size - Vector2(120, 120))
			if inner.has_point(p):
				for i in 4:
					draw_arc(p, 26.0 + i * 7.0 + beat * 8.0, 0.0, TAU, 48, Color(GLOW, 0.85 - i * 0.2), 5.0, true)
				draw_circle(p, 8.0, Color(GLOW, 0.8))
			else:      # out of view: an arrow at the edge says which way to turn
				var way := (p - centre).normalized()
				var tip := centre + way * (minf(centre.x, centre.y) - 80.0)
				var side := way.orthogonal() * 26.0
				draw_colored_polygon(PackedVector2Array([tip + way * 44.0, tip + side, tip - side]), Color(GLOW, 0.6 + 0.4 * beat))
