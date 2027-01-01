class_name CoatRoom
extends Node3D
## Door 013: her father's office at night. Footsteps stop behind the inner door, it opens, and a tall shape with no face
## stands in the doorway. Hide under the blanket on the camp bed and keep still. When the lamp comes on, it was his coat.
## Nothing here can hurt the player. If they do not hide, or walk up to it, the light flickers and it all starts again.
## The node stands at the world origin, so its children are placed in world coordinates.
## Children it uses: Shape, InnerDoor/Pivot (with Leaf/Glass and Leaf/Coat), Behind, Lamp, LampBulb, Blocker, Beyond, Ambience.

const SEEN := "coat_seen"
const OPEN := "door_014_open"
const ENTERED := "door_013_entered"
const INSIDE := AABB(Vector3(-7.4, 0.0, -53.7), Vector3(5.6, 3.0, 5.0))
const DARK := 0.06            ## ambient light in here at night
const DOOR_OPEN := -80.0      ## degrees the inner door swings into the office
const PATIENCE := 25.0        ## seconds the shape waits for the player to hide
const TOO_CLOSE := 1.8
const STILL := 8.0            ## seconds to keep still under the blanket
const HIDE_AT := Vector3(-4.2, 0.0, -50.25)    ## beside the camp bed, on the floor
const HIDE_EYE := 0.5

enum {IDLE, COMING, THERE, HIDING, OVER}
var state := IDLE
var _run := 0                 ## goes up whenever the moment is cut short, so old timers stop
var _waited := 0.0
var _player: Player
var _world: Node
var _blanket: Array[MeshInstance3D] = []

@onready var shape: Node3D = $Shape
@onready var pivot: Node3D = $InnerDoor/Pivot
@onready var glass: MeshInstance3D = $InnerDoor/Pivot/Leaf/Glass
@onready var coat: Interactable = $InnerDoor/Pivot/Leaf/Coat
@onready var behind: OmniLight3D = $Behind
@onready var lamp: OmniLight3D = $Lamp
@onready var bulb: MeshInstance3D = $LampBulb
@onready var blocker: CollisionShape3D = $Blocker/Shape
@onready var beyond: Node3D = $Beyond

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")
	_world = owner
	glass.material_override = glass.material_override.duplicate()
	bulb.material_override = bulb.material_override.duplicate()
	shape.visible = false
	var seen := GameState.has_flag(SEEN)
	var open := GameState.has_flag(OPEN)
	state = OVER if seen else IDLE
	_shut(open)
	_lit(seen)
	_show_coat(seen)
	if open:
		_coat_solid(false)
	beyond.visible = open
	blocker.disabled = open
	EventBus.flag_set.connect(_on_flag)

func doorway() -> Vector3:
	return Vector3(-7.75, 1.6, -51.2)

func _shut(open: bool) -> void:
	pivot.rotation.y = deg_to_rad(DOOR_OPEN) if open else 0.0

## The office before (dark, cold light through the glass) and after (the desk lamp on).
func _lit(on: bool) -> void:
	lamp.light_energy = 1.3 if on else 0.0
	bulb.material_override.emission_energy_multiplier = 4.0 if on else 0.0
	_glass(0.0 if on else 1.0)
	behind.light_energy = 0.0 if on else 0.9

func _glass(level: float) -> void:
	glass.material_override.emission_energy_multiplier = 0.9 * level

func _show_coat(on: bool) -> void:
	coat.visible = on
	_coat_solid(on)

## The coat rides on the door leaf. Once the door swings open it must not sweep the player into the corner.
func _coat_solid(on: bool) -> void:
	for s in coat.find_children("*", "CollisionShape3D", true, false):
		s.set_deferred("disabled", not on)

func _inside() -> bool:
	return _player != null and INSIDE.has_point(_player.global_position + Vector3.UP)

func _process(delta: float) -> void:
	var here := _inside()
	if _world and _world.get("environment") and not GameState.has_flag(SEEN) and GameState.has_flag("power_on"):
		var env: Environment = _world.environment
		if here:
			env.ambient_light_energy = move_toward(env.ambient_light_energy, DARK, delta * 1.5)
		elif env.ambient_light_energy < 0.75:
			env.ambient_light_energy = move_toward(env.ambient_light_energy, 0.75, delta * 1.5)
	if state == IDLE and here and GameState.has_flag(ENTERED):
		_come()
	elif state == THERE:
		_waited += delta
		var flat := Vector2(_player.global_position.x - doorway().x, _player.global_position.z - doorway().z)
		if _waited > PATIENCE or flat.length() < TOO_CLOSE:
			_again()

func _on_flag(f: String) -> void:
	if f == SEEN and _world and _world.get("environment"):
		create_tween().tween_property(_world.environment, "ambient_light_energy", 0.75, 3.0)
	if f != OPEN:
		return
	Audio.at("door_creak", doorway(), -2.0)
	beyond.visible = true
	blocker.set_deferred("disabled", true)
	_coat_solid(false)
	create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).tween_property(pivot, "rotation:y", deg_to_rad(DOOR_OPEN), 2.2)

func _wait(seconds: float, run: int) -> bool:
	## true if the moment is still the same one after the wait
	await get_tree().create_timer(seconds, false).timeout
	return run == _run

## Footsteps behind the inner door. They stop. The light behind the glass goes out, the door opens, and it is standing there.
func _come() -> void:
	state = COMING
	var run := _run
	if not await _wait(2.5, run):
		return
	Audio.at("footsteps_stop", doorway() + Vector3(-1.0, -1.2, 0.0), 0.0)
	if not await _wait(4.0, run):
		return
	var t := create_tween().set_parallel()
	t.tween_method(_glass, 1.0, 0.0, 0.8)
	t.tween_property(behind, "light_energy", 0.0, 0.8)
	if not await _wait(1.8, run):
		return
	Audio.at("door_creak", doorway(), 0.0)
	behind.light_energy = 0.22
	shape.visible = true
	create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT).tween_property(pivot, "rotation:y", deg_to_rad(DOOR_OPEN), 2.4)
	_waited = 0.0
	state = THERE

## The player did not hide, or walked up to it. The light flickers, it is gone, and the footsteps come again.
func _again() -> void:
	_run += 1
	state = COMING
	Audio.sfx("flicker", -2.0)
	behind.light_energy = 0.0
	shape.visible = false
	_shut(false)
	if not await _wait(0.5, _run):
		return
	_glass(1.0)
	behind.light_energy = 0.9
	Narrative.think("Gone. The glass is lit again, as if nothing happened.")
	if await _wait(3.0, _run):
		_come()

func can_hide() -> bool:
	return state == THERE

## Called by the camp bed. Under the blanket, low, looking at the doorway through a gap. Nothing to press.
func hide_player(p: Player) -> void:
	if not can_hide():
		return
	_run += 1
	var run := _run
	state = HIDING
	GameState.cutscene = true
	p.global_position = HIDE_AT
	p.velocity = Vector3.ZERO
	p.eye_override = HIDE_EYE
	p.light.visible = false
	_cover(p, true)
	await get_tree().physics_frame
	p.look_toward(shape.global_position + Vector3(0, 1.6, 0))
	Audio.at("breath_door", shape.global_position + Vector3(0, 1.7, 0), -2.0)
	if not await _wait(STILL, run):
		return
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	t.tween_property(_blanket[0], "position:y", 0.09, 0.7)
	t.tween_property(_blanket[1], "position:y", -0.09, 0.7)
	if not await _wait(1.2, run):
		return
	shape.visible = false
	_shut(false)
	_show_coat(true)
	Audio.at("lamp_click", lamp.global_position, -2.0)
	_lit(true)
	GameState.set_flag(SEEN)
	if not await _wait(0.6, run):
		return
	_cover(p, false)
	p.eye_override = -1.0
	GameState.cutscene = false
	state = OVER

## Two folds of blanket at the top and bottom of the view, with a slit to look through.
func _cover(p: Player, on: bool) -> void:
	for m in _blanket:
		m.queue_free()
	_blanket.clear()
	if not on:
		return
	var cloth := StandardMaterial3D.new()        # her blanket, close to the eye: unlit, or it would be as black as the room
	cloth.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cloth.albedo_color = Color(0.16, 0.06, 0.03)
	for y in [0.2, -0.2]:
		var m := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(0.9, 0.3, 0.01)
		m.mesh = b
		m.material_override = cloth
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.position = Vector3(0, y, -0.2)
		p.camera.add_child(m)
		_blanket.append(m)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	var bed := StepHelp.find(self, func(n): return n is CampBed)
	if goal == "flag:" + SEEN:
		if state == THERE:
			return {"say": "Hide under the blanket on the camp bed.", "at": bed}
		return {"say": "Wait beside the camp bed.", "at": bed.global_position, "frames": 60}
	if goal == "flag:" + OPEN:
		return {"say": "Look at the coat behind the door.", "at": coat}
	return {}
