class_name GuardianRoom
extends Node3D
## Door 040: the Guardian's hall. He sits with his lamp dark until the player crosses to him, and only ever turns and looks:
## he never comes toward anyone. Children: Guardian (Skirt, Torso/Head/Glow, LampLight under the head).

const WOKEN := "guardian_woken"
const WAKE_Z := -15.5                 ## crossing this line wakes the lamp
const HIP := [0.7, 1.2, 2.0]          ## how high he is at each stage
const FACING := [0.0, 90.0, -90.0]    ## which way his head turns at each stage, in degrees: toward the door, right, left
const TURN := 0.35                    ## radians a second: always slowly

@onready var skirt: Node3D = $Guardian/Skirt
@onready var torso: Node3D = $Guardian/Torso
@onready var neck: Node3D = $Guardian/Torso/Head
@onready var glow: MeshInstance3D = $Guardian/Torso/Head/Glow
@onready var lamp: OmniLight3D = $Guardian/Torso/Head/LampLight

var player: Player

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	_hip(HIP[0])
	_light(GameState.has_flag(WOKEN), true)
	neck.rotation.x = 0.0 if GameState.has_flag(WOKEN) else 0.35

func _hip(h: float) -> void:
	torso.position.y = h
	skirt.scale.y = h + 0.15

func _light(on: bool, at_once := false) -> void:
	glow.material_override = load("res://assets/materials/%s.tres" % ("moon_fire" if on else "ruin_eye_off"))
	if at_once:
		lamp.light_energy = 1.4 if on else 0.0
	else:
		create_tween().tween_property(lamp, "light_energy", 1.4 if on else 0.0, 2.0)

## Where the player stands, in this room's frame.
func at() -> Vector3:
	return to_local(player.global_position)

func inside() -> bool:
	var p := at()
	return is_visible_in_tree() and p.x > 3.75 and p.y < -2.0

func _physics_process(delta: float) -> void:
	if not inside():
		return
	if not GameState.has_flag(WOKEN):
		if at().z < WAKE_Z:
			wake()
		else:
			_look(at(), delta)     # his head follows, very slowly

func _look(point: Vector3, delta: float) -> void:
	var from: Vector3 = $Guardian.position
	var yaw := clampf(atan2(point.x - from.x, point.z - from.z), -1.0, 1.0)
	neck.rotation.y = move_toward(neck.rotation.y, yaw, TURN * delta)

func wake() -> void:
	GameState.set_flag(WOKEN)
	Audio.at("lamp_flame", glow.global_position, 0.0)
	Audio.at("guardian_move", glow.global_position, -4.0)
	_light(true)
	var t := create_tween().set_parallel()
	t.tween_property(neck, "rotation", Vector3(0, deg_to_rad(FACING[0]), 0), 2.5).set_trans(Tween.TRANS_SINE)
