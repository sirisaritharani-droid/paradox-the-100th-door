class_name LosingRoom
extends FinalRoom
## Door 083: her bedroom. One thing goes each time the player is not looking at it. Where each stood, a mark stays.
## Children: Rabbit, Lamp, Bed, Window (the things), and Mark (a RoomTap where the rabbit was).

const SOLVED := "room_emptied"
const THINGS := ["Rabbit", "Lamp", "Bed", "Window"]
const HEIGHT := [0.3, 0.9, 0.5, 1.9]     ## where on each thing the eye would rest
const BETWEEN := 1.4                      ## seconds before the next one can go

var gone := 0
var _since := 0.0

func _ready() -> void:
	if GameState.has_flag(SOLVED):
		gone = THINGS.size()
	_dress()

func _dress() -> void:
	for i in THINGS.size():
		var thing: Node3D = get_node(THINGS[i])
		thing.visible = i >= gone
		for shape: CollisionShape3D in thing.find_children("*", "CollisionShape3D", true, false):
			shape.disabled = i < gone

## Whether the player is looking anywhere near a point in the room.
func seen(at: Vector3) -> bool:
	var camera := player().camera
	var to := to_global(at) - camera.global_position
	return (-camera.global_basis.z).angle_to(to) < deg_to_rad(55.0)

func tick(delta: float) -> void:
	_since += delta
	if gone >= THINGS.size() or _since < BETWEEN or player_at().z > -1.2:
		return
	var thing: Node3D = get_node(THINGS[gone])
	if seen(thing.position + Vector3.UP * HEIGHT[gone]):
		return
	gone += 1
	_since = 0.0
	Audio.sfx("thing_gone", -10.0)
	_dress()
	if gone == THINGS.size():
		GameState.set_flag(SOLVED)
		Narrative.say("eva_083")

func prompt_for(what: String) -> String:
	return "Read the label" if what == "mark" and gone > 0 else ""

func press(what: String) -> void:
	if prompt_for(what) != "":
		Audio.sfx("paper")
		EventBus.open_document.emit("evidence_less")
		Journal.add("evidence_less")

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED or gone >= THINGS.size():
		return {}
	var thing: Node3D = get_node(THINGS[gone])
	var at: Vector3 = thing.global_position + Vector3.UP * HEIGHT[gone]
	return {"say": "Stay in the room and look away from the %s." % THINGS[gone].to_lower(), "at": at, "key": "losing%d" % gone, "frames": 100, "act": func():
		var p := player()
		p.global_position = to_global(Vector3(0.0, 0.05, -3.0))
		p.velocity = Vector3.ZERO
		p.look_toward(p.camera.global_position * 2.0 - at)}
