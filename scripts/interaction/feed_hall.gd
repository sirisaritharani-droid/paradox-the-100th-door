class_name FeedHall
extends Node3D
## Door 043: screens down a dark passage show it from behind. Later ones show a tall shape behind the player, and on the
## last it lifts a hand. Nothing here can fail or hurt: the far door is always open.
## Children: Screen<i>_<side>, LastScreen and FarDoor. The group sits at the cell's own frame, x running down the passage.

const DONE := "feed_passed"
const PAIRS := [8.5, 12.3, 16.1, 19.9, 23.7]     ## where each pair of screens hangs
const SHAPE := [0.0, 0.0, 0.5, 0.66, 0.82]        ## how tall the shape is on each pair: not there at first
const AHEAD := 6.0                               ## a screen comes on when the player is this near to it
const RAISE_AT := 24.0                           ## this far down, the last shape lifts its hand

var following := false     ## steps are coming along behind
var raising := false
var ended := false         ## the last screen has gone dark, and the others with it
var _step := 0.0

func _ready() -> void:
	ended = GameState.has_flag(DONE)
	for screen in _screens():
		_show(screen, false)

func _screens() -> Array:
	return get_children().filter(func(c): return c.name.begins_with("Screen") or c.name == "LastScreen")

func is_on(screen: Node3D) -> bool:
	return screen.get_node("Picture").visible

func _show(screen: Node3D, on: bool) -> void:
	screen.get_node("Picture").visible = on
	screen.get_node("Lamp").visible = on

func _physics_process(delta: float) -> void:
	var player: Player = get_tree().get_first_node_in_group("player")
	var at := to_local(player.global_position)
	var inside := is_visible_in_tree() and at.x > 4.2 and at.z < -5.0
	if not inside or ended:
		following = false
		return
	var shape_seen := false
	for screen in _screens():
		if not is_on(screen) and at.x > screen.position.x - (9.0 if screen.name == "LastScreen" else AHEAD):
			_show(screen, true)
			Audio.at("screen_tick", screen.global_position, -6.0)
		shape_seen = shape_seen or (is_on(screen) and screen.get_node("Picture").has_node("Shape"))
	# a second set of steps, which stops when the player does
	following = shape_seen and Vector2(player.velocity.x, player.velocity.z).length() > 0.5
	if not following:
		_step = 0.3
	else:
		_step += delta
		if _step > 0.55:
			_step = 0.0
			var behind := player.global_position - player.velocity.normalized() * 2.2
			Audio.at("feed_step", behind, -14.0 if Settings.values.calm_scares else -7.0)
	if not raising and at.x > RAISE_AT:
		_raise()

func _raise() -> void:
	raising = true
	var arm: Node3D = $LastScreen/Picture/Shape/Arm
	var t := create_tween()
	t.tween_property(arm, "rotation:z", 2.5, 1.6).set_trans(Tween.TRANS_SINE)
	t.tween_interval(0.7)
	t.tween_callback(_end)

func _end() -> void:
	ended = true
	following = false
	Audio.at("screen_off", $LastScreen.global_position, -4.0)
	for screen in _screens():
		_show(screen, false)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + DONE:
		return {}
	return {"say": "Walk down the hall and go through the far door.", "at": StepHelp.find(get_parent(), func(n): return n is FeedDoor and n.done == DONE), "frames": 60}
