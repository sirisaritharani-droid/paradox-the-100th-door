class_name Player
extends CharacterBody3D
## First-person movement, looking, flashlight and interaction.

const WALK := 2.5
const RUN := 4.3
const CROUCH := 1.3
const REACH := 2.1
const EYE := 1.64
const EYE_CROUCHED := 0.95

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera
@onready var light: SpotLight3D = $Flashlight
@onready var shape: CollisionShape3D = $Shape

var focus: Node = null       ## the interactable under the crosshair
var light_out := false       ## a scene has put the torch out and it will not come on (Door 027)
var move_locked := false     ## a scene holds the feet still but not the eyes (Door 020: the player steps by tapping plates)
var reach := REACH           ## a scene with a wide board lets the player tap further (Door 060)
var eye_override := -1.0     ## when 0 or more, a scene holds the eye at this height (Door 013: under the blanket)
var pitch := 0.0
var _crouched := false
var _stride := 0.0
var _foot := 0

func _ready() -> void:
	add_to_group("player")
	shape.shape = shape.shape.duplicate()
	light.top_level = true
	light.visible = false
	if GameState.player_transform.size() == 4:
		var t := GameState.player_transform
		global_position = Vector3(t[0], t[1], t[2])
		rotation.y = t[3]
		light.visible = Inventory.has("flashlight") and not GameState.has_flag("power_on")
	light.global_transform = camera.global_transform

func active() -> bool:
	return not GameState.ui_open and not GameState.cutscene

func _unhandled_input(event: InputEvent) -> void:
	if not active():
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var speed: float = 0.0021 * Settings.values.sensitivity
		rotate_y(-event.relative.x * speed)
		pitch = clampf(pitch - event.relative.y * speed, -1.5, 1.5)
	elif event.is_action_pressed("interact"):
		interact()
	elif event.is_action_pressed("flashlight") and Inventory.has("flashlight") and not light_out:
		light.visible = not light.visible
		Audio.sfx("switch", -8.0)

func interact() -> void:
	if focus and focus.prompt_text() != "":
		focus.interact(self)

func _physics_process(delta: float) -> void:
	var wish := Vector3.ZERO
	if active() and not move_locked:
		var v := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
		wish = global_basis * Vector3(v.x, 0, v.y)
	_crouch(active() and Input.is_action_pressed("crouch"), delta)
	var speed := CROUCH if _crouched else (RUN if Input.is_action_pressed("run") else WALK)
	var goal := wish * speed
	var flat := Vector3(velocity.x, 0, velocity.z).lerp(goal, 1.0 - exp(-11.0 * delta))
	velocity = Vector3(flat.x, velocity.y - 14.0 * delta, flat.z)
	if is_on_floor() and velocity.y < 0.0:
		velocity.y = -0.5
	move_and_slide()
	_walk_cycle(delta)
	_look_for_focus()

func _process(delta: float) -> void:
	head.rotation.x = pitch
	# The beam trails slightly behind the view, like a hand-held light.
	var target := camera.global_transform.translated_local(Vector3(0.16, -0.14, 0.0))
	light.global_position = target.origin
	light.global_basis = light.global_basis.orthonormalized().slerp(target.basis.orthonormalized(), 1.0 - exp(-14.0 * delta))

func _crouch(want: bool, delta: float) -> void:
	if want:
		_crouched = true
	elif _crouched:
		var up := KinematicCollision3D.new()
		_crouched = test_move(global_transform, Vector3.UP * 0.75, up)
	var capsule: CapsuleShape3D = shape.shape
	capsule.height = 1.0 if _crouched else 1.78
	shape.position.y = capsule.height * 0.5
	var eye := eye_override if eye_override >= 0.0 else (EYE_CROUCHED if _crouched else EYE)
	head.position.y = lerpf(head.position.y, eye, 1.0 - exp(-10.0 * delta))

func _walk_cycle(delta: float) -> void:
	var speed := Vector2(velocity.x, velocity.z).length()
	if is_on_floor() and speed > 0.4:
		_stride += speed * delta
		var step := 0.95 if speed > 3.2 else 0.78
		if _stride > step:
			_stride -= step
			_foot = (_foot + 1 + randi() % 3) % 4
			Audio.sfx("step_%d" % _foot, -20.0 if _crouched else (-9.0 if speed > 3.2 else -13.0), randf_range(0.92, 1.06))
		var phase := _stride / step * PI
		camera.position = camera.position.lerp(Vector3(0, -sin(phase) * 0.028, 0), 0.3)
	else:
		camera.position = camera.position.lerp(Vector3.ZERO, 0.1)

func _look_for_focus() -> void:
	focus = null
	if not active():
		return
	var from := camera.global_position
	var query := PhysicsRayQueryParameters3D.create(from, from - camera.global_basis.z * reach, 1, [get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	var node: Node = hit.get("collider")
	while node and not node is Interactable:
		node = node.get_parent()
	focus = node

func look_toward(point: Vector3) -> void:
	var d := point - camera.global_position
	rotation.y = atan2(-d.x, -d.z)
	pitch = atan2(d.y, Vector2(d.x, d.z).length())
	head.rotation.x = pitch
