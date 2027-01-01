class_name BoatRun
extends Node3D
## Door 025: the paper boat in the channel. It floats on by itself, tips over the lip at the end into a basin, and once
## the player has followed it the slab at the head of the stair slides open.
## The node's frame is the room group's. Children: Boat, Step (BoatStep), Channel (BoatChannel), Side (BoatSide), Slab, Rain.

const TAKEN := "boat_taken"
const FLOATING := "boat_floating"
const ARRIVED := "boat_arrived"
const OPEN := "door_026_open"
const START := Vector3(1.2, 0.39, -3.5)
const LIP := Vector3(1.2, 0.39, -14.4)
const BASIN := Vector3(1.2, 0.17, -15.15)
const SPEED := 0.85          ## metres a second: slow enough to walk beside
const FOLLOWED := -12.0      ## this far down the arcade counts as having followed it

@onready var boat: Node3D = $Boat
@onready var slab: Node3D = $Slab
@onready var rain: GPUParticles3D = $Rain

func _ready() -> void:
	boat.visible = GameState.has_flag(FLOATING)
	if GameState.has_flag(ARRIVED):
		boat.position = BASIN
	elif GameState.has_flag(FLOATING):
		_float()
	if GameState.has_flag(OPEN):
		slab.visible = false
		_open_collision()

func launch() -> void:
	Inventory.remove("paper_boat")
	GameState.set_flag(FLOATING)
	boat.visible = true
	Audio.at("boat_splash", to_global(START), -4.0)
	Narrative.say("eva_025")
	_float()

func _float() -> void:
	boat.position = START
	var t := create_tween()
	t.tween_property(boat, "position", LIP, START.distance_to(LIP) / SPEED)
	t.tween_property(boat, "position", BASIN, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(boat, "rotation:x", -0.5, 0.3)
	t.tween_property(boat, "rotation:x", 0.0, 0.5).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func():
		Audio.at("boat_splash", to_global(BASIN), -6.0, 0.85)
		GameState.set_flag(ARRIVED))

func _physics_process(_delta: float) -> void:
	var player: Node3D = get_tree().get_first_node_in_group("player")
	if player == null:
		return
	var at := to_local(player.global_position)
	rain.emitting = absf(at.x) < 3.0 and at.z < 0.0 and at.z > -24.0
	if GameState.has_flag(ARRIVED) and not GameState.has_flag(OPEN) and at.z < FOLLOWED and absf(at.x) < 3.0:
		GameState.set_flag(OPEN)
		_open_collision()
		Audio.at("gate_grind", slab.global_position, 0.0)
		var t := create_tween()
		t.tween_property(slab, "position:y", slab.position.y - 3.6, 2.4).set_trans(Tween.TRANS_SINE)
		t.tween_callback(func(): slab.visible = false)

func _open_collision() -> void:
	for shape in slab.find_children("*", "CollisionShape3D", true, false):
		shape.set_deferred("disabled", true)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal == "flag:" + TAKEN:
		return {"say": "Take the paper boat.", "at": StepHelp.find(self, func(n): return n is BoatStep)}
	if goal == "flag:" + FLOATING:
		return {"say": "Put the boat in the water.", "at": StepHelp.find(self, func(n): return n is BoatChannel)}
	if goal != "flag:" + OPEN:
		return {}
	if not GameState.has_flag(ARRIVED):
		return {"say": "Walk beside the boat.", "at": boat, "frames": 90}
	return {"say": "Walk on to the end of the arcade.", "at": to_global(Vector3(0.0, 0.2, FOLLOWED - 1.0)), "frames": 30}
