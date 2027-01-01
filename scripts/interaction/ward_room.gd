class_name WardRoom
extends Node3D
## Door 017: a ward at night. In the mirror over the sink, the player's reflection moves a moment too late, and each time the
## player looks away and back it stands a step nearer the glass (three steps at most, see MirrorWatch). It never comes out.
## A white coat hung over the mirror ends it: the monitor slows, the night light comes on, and her band can be found.
## If the player never looks at the mirror, nothing frightening happens. The node stands at the world origin.
## Children it uses: Mirror (WardMirror, with Figure and Cover), Monitor, NightBulb, NightLight, Band, Curtain, Ambience.

const COVERED := "mirror_covered"
const OPEN := "door_018_open"
const DARK := 0.16
const INSIDE := AABB(Vector3(-7.4, 0.0, -66.1), Vector3(5.6, 3.0, 5.0))
const SCALES := [0.5, 0.68, 0.84, 1.0]       ## how big the figure looks, by step
const ALPHAS := [0.32, 0.46, 0.66, 0.9]
const THOUGHTS := ["", "The reflection is nearer than it was.", "Nearer again.", "It is standing against the glass."]

var watch := MirrorWatch.new()
var _player: Player
var _world: Node
var _noticed := 0
var _dimmed := false
var _beep_in := 1.0
var _figure_mat: StandardMaterial3D
@onready var mirror: Node3D = $Mirror
@onready var figure: Node3D = $Mirror/Figure
@onready var cover_coat: Node3D = $Mirror/Cover
@onready var monitor: Node3D = $Monitor
@onready var night_bulb: MeshInstance3D = $NightBulb
@onready var night_light: OmniLight3D = $NightLight
@onready var band: Node3D = $Band

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")
	_world = owner
	night_bulb.material_override = night_bulb.material_override.duplicate()
	_figure_mat = figure.get_child(0).material_override.duplicate()
	for m in figure.find_children("*", "MeshInstance3D", true, false):
		if m.name != "Smear":
			m.material_override = _figure_mat
	_show_step(0, false)
	var done := covered()
	cover_coat.visible = done
	figure.visible = not done
	_show_band(done)
	_lit(done)
	EventBus.flag_set.connect(_on_flag)

func covered() -> bool:
	return GameState.has_flag(COVERED)

func _inside() -> bool:
	return _player != null and INSIDE.has_point(_player.global_position + Vector3.UP)

func _lit(on: bool) -> void:
	night_light.light_energy = 0.9 if on else 0.0
	night_bulb.material_override.emission_energy_multiplier = 4.0 if on else 0.0

func _show_band(on: bool) -> void:
	band.visible = on
	for s in band.find_children("*", "CollisionShape3D", true, false):
		s.set_deferred("disabled", not on)

func _show_step(i: int, animated: bool) -> void:
	var s: float = SCALES[i]
	if not animated:
		figure.scale = Vector3(s, s, 1)
		_figure_mat.albedo_color.a = ALPHAS[i]
		return
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	t.tween_property(figure, "scale", Vector3(s, s, 1), 0.25)
	t.tween_property(_figure_mat, "albedo_color:a", ALPHAS[i], 0.25)

## Is the player looking at the mirror, near enough to see it?
func looking_at_mirror() -> bool:
	if _player == null or GameState.cutscene or GameState.ui_open or covered():
		return false
	var cam := _player.camera
	var to := mirror.global_position - cam.global_position
	return to.length() < 6.0 and to.normalized().dot(-cam.global_basis.z) > 0.78

func _process(delta: float) -> void:
	var here := _inside()
	if _world and _world.get("environment") and GameState.has_flag("power_on"):
		var env: Environment = _world.environment
		if here and not covered():
			_dimmed = true
			env.ambient_light_energy = move_toward(env.ambient_light_energy, DARK, delta * 1.5)
		elif _dimmed:      # only put back what this room took, other rooms dim the light themselves
			env.ambient_light_energy = move_toward(env.ambient_light_energy, 0.75, delta * 1.5)
			_dimmed = env.ambient_light_energy < 0.75
	if not covered():
		var looking := looking_at_mirror()
		if watch.update(looking, delta):
			_step_closer()
		if looking and _noticed < watch.step:
			_noticed = watch.step
			Narrative.think(THOUGHTS[watch.step])
		# the reflection copies the player's side to side movement, a moment late
		var side := clampf(-(_player.global_position.z - mirror.global_position.z) * 0.5, -0.3, 0.3)
		figure.position.x = lerpf(figure.position.x, side, 1.0 - exp(-2.2 * delta))
	_beep_in -= delta
	if _beep_in <= 0.0:
		_beep_in = 2.8 if covered() else 1.3
		if here:
			Audio.at("monitor_beep", monitor.global_position, -12.0)

func _step_closer() -> void:
	_show_step(watch.step, true)
	Audio.at("curtain_rail", Vector3(-4.9, 1.6, -63.6), -8.0)

func _on_flag(f: String) -> void:
	if f != COVERED:
		return
	cover_coat.visible = true
	figure.visible = false
	Audio.at("coat_hang", mirror.global_position, -2.0)
	create_tween().tween_method(func(v): night_light.light_energy = v, 0.0, 0.9, 2.0)
	night_bulb.material_override.emission_energy_multiplier = 4.0
	_show_band(true)
	var t := create_tween()
	t.tween_interval(3.0)
	t.tween_callback(func(): GameState.set_flag(OPEN))

## Called by the mirror. The coat goes over the glass.
func cover(_p: Player) -> void:
	if covered():
		return
	Inventory.remove("lab_coat")
	GameState.set_flag(COVERED)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal == "flag:" + OPEN and covered():
		return {"say": "Wait a moment."}
	if goal != "flag:" + COVERED:
		return {}
	if not Inventory.has("lab_coat"):
		var hook := StepHelp.find(owner, func(n): return n is Pickup and n.item == "lab_coat")
		if hook:
			return {"say": "Take the white coat.", "at": hook}
	return {"say": "Hang the coat over the mirror.", "at": mirror}
