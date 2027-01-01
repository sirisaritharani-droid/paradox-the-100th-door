class_name WatcherHall
extends Node3D
## Door 024: the hall of watching figures. Children: Figure0 to Figure7, each with a Head that turns.
## The node's frame is the room group's. Nothing here can hurt: the walk to the far arch is always open.

const PASSED := "watchers_passed"
const FAR_X := 19.6           ## this far along the hall is through

var rules := WatcherRules.new(8)
var heads: Array = []
var dimmed := false
var _facing: Array = []       ## each head's yaw when it looks across the hall
var _ground: Array = []       ## true once a turning head has been heard
var _sigh_wait := 0.0

func _ready() -> void:
	for i in rules.turned.size():
		var head: Node3D = get_node("Figure%d/Head" % i)
		heads.append(head)
		_facing.append(head.rotation.y)
		_ground.append(false)

func _physics_process(delta: float) -> void:
	var player: Player = get_tree().get_first_node_in_group("player")
	if player == null or GameState.has_flag(PASSED) or GameState.ui_open:
		return
	var at := to_local(player.global_position)
	if at.x < 3.75 or at.x > 21.75 or at.y > -2.0 or absf(at.z + 7.5) > 3.0:
		return
	if at.x > FAR_X:
		_pass()
		return
	_sigh_wait -= delta
	var seen := _seen(player.camera)
	var before: Array = rules.turned.duplicate()
	if rules.step(delta, seen):
		_catch()
		return
	for i in heads.size():
		if not seen[i] and rules.turned[i] != before[i]:
			var to := heads[i].get_parent().to_local(player.camera.global_position) - heads[i].position as Vector3
			heads[i].rotation.y = lerp_angle(_facing[i], atan2(-to.x, -to.z), rules.turned[i])
			if not _ground[i]:
				_ground[i] = true
				Audio.at("watcher_grind", heads[i].global_position, -16.0, randf_range(0.85, 1.1))
		elif seen[i] and rules.turned[i] > 0.6 and _ground[i] and _sigh_wait <= 0.0:
			_ground[i] = false
			_sigh_wait = 7.0
			Audio.sfx("held_breath", -14.0)

func _seen(camera: Camera3D) -> Array:
	var size := get_viewport().get_visible_rect().size
	var tan_v := tan(deg_to_rad(camera.fov) * 0.5)
	var tan_h := tan_v * size.x / maxf(size.y, 1.0)
	var view := camera.global_transform
	return heads.map(func(h: Node3D):
		var head := h.global_position
		return WatcherRules.in_view(view, head, tan_h, tan_v) or WatcherRules.in_view(view, head + Vector3.DOWN, tan_h, tan_v))

## Every head has turned. The light goes for a second and they are all as they were. With Calm scares it stays on.
func _catch() -> void:
	var calm: bool = Settings.values.calm_scares
	Audio.sfx("flicker_thump", -4.0)
	if not calm:
		dimmed = true
		for light in _lights():
			light.visible = false
	_rest()
	if calm:
		return
	await get_tree().create_timer(1.1, false).timeout
	dimmed = false
	for light in _lights():
		light.visible = true

func _lights() -> Array:
	return get_parent().find_children("*Light", "OmniLight3D", false, false)

func _rest() -> void:
	for i in heads.size():
		heads[i].rotation.y = _facing[i]
		_ground[i] = false

func _pass() -> void:
	GameState.set_flag(PASSED)
	rules.turned.fill(0.0)
	for i in heads.size():
		create_tween().tween_property(heads[i], "rotation:y", _facing[i], 2.5).set_trans(Tween.TRANS_SINE)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + PASSED:
		return {}
	return {"say": "Walk to the far end. If a head starts to turn, look at it.", "at": to_global(Vector3(FAR_X + 0.6, -2.95, -7.5))}
