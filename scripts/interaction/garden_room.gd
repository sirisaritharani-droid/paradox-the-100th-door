class_name GardenRoom
extends Node3D
## Door 033: the night garden. Children: Loose (GardenFlower), Vase (GardenVase, with Set inside), Lamp0 to Lamp3.
## The node's frame is the room group's.

const TAKEN := "flower_taken"
const PLACED := "flower_placed"

func _ready() -> void:
	$Loose.visible = not GameState.has_flag(TAKEN)
	if GameState.has_flag(TAKEN):
		$Loose.disable_collision()
	$Vase/Set.visible = GameState.has_flag(PLACED)
	if GameState.has_flag(PLACED):
		for lamp in lamps():
			lamp.rotation.y = toward_vase(lamp)

func lamps() -> Array:
	return range(4).map(func(i): return get_node("Lamp%d" % i))

## The yaw at which a lamp's face (its local -z) looks at the vase.
func toward_vase(lamp: Node3D) -> float:
	var to: Vector3 = $Vase.position - lamp.position
	return atan2(-to.x, -to.z)

func take() -> void:
	GameState.set_flag(TAKEN)
	Audio.at("pickup", $Loose.global_position, -4.0)
	$Loose.visible = false
	$Loose.disable_collision()
	Inventory.add("stone_flower")

func place() -> void:
	Inventory.remove("stone_flower")
	$Vase/Set.visible = true
	Audio.at("vase_ring", $Vase.global_position, -2.0)
	GameState.set_flag(PLACED)
	var t := create_tween()
	t.tween_interval(1.0)
	for lamp in lamps():
		var from: float = lamp.rotation.y
		var to := from + wrapf(toward_vase(lamp) - from, -PI, PI)
		t.tween_callback(func(): Audio.at("flower_chime", lamp.global_position, -6.0, 0.9 + 0.08 * (lamp.get_index() % 4)))
		t.tween_property(lamp, "rotation:y", to, 0.7).set_trans(Tween.TRANS_SINE)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + PLACED:
		return {}
	if not Inventory.has("stone_flower"):
		return {"say": "Pick up the flower.", "at": $Loose}
	return {"say": "Put the flower in the vase.", "at": StepHelp.find(self, func(n): return n is GardenVase)}
