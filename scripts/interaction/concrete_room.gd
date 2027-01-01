class_name ConcreteRoom
extends Node3D
## Door 016: the new wing, with its floor just poured. Plastic sheets move in a draught. Two handprints lie in the floor, one
## large and one small. Kneel at the large one and the player's hand fits it; the draught stops and the sheets fall still.
## The node stands at the world origin. Children it uses: Sheet_0 to Sheet_4, Knee (a Marker3D), LargePrint, Ambience.

const MATCHED := "hand_matched"
const OPEN := "door_017_open"
const EYE := 0.7              ## the eye, kneeling
const QUIET := -40.0          ## the building site's sound once it is still

var busy := false
var draught := 1.0            ## 1 while the sheets move, 0 when they are still
var _time := 0.0
var _flap_in := 2.0
var _sheets: Array[Node3D] = []
@onready var knee: Marker3D = $Knee
@onready var large: Node3D = $LargePrint
@onready var ambience: RoomAmbience = $Ambience

func _ready() -> void:
	for c in get_children():
		if c.name.begins_with("Sheet_"):
			_sheets.append(c)
	if matched():
		draught = 0.0
		ambience.loudness = QUIET
	EventBus.flag_set.connect(_on_flag)

func matched() -> bool:
	return GameState.has_flag(MATCHED)

func _process(delta: float) -> void:
	_time += delta
	for i in _sheets.size():
		var s := _sheets[i]
		s.rotation.x = draught * (sin(_time * 1.3 + i * 1.7) * 0.09 + sin(_time * 3.1 + i) * 0.025)
		s.rotation.z = draught * sin(_time * 0.9 + i * 2.3) * 0.03
	_flap_in -= delta
	if _flap_in <= 0.0:
		_flap_in = randf_range(3.5, 6.5)
		if draught > 0.2 and not _sheets.is_empty():
			Audio.at("plastic_flap", _sheets[randi() % _sheets.size()].global_position, -9.0)

func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout

## Called by the large print. Kneel, lay a hand in it, and it fits.
func match_hand(p: Player) -> void:
	if busy or matched():
		return
	busy = true
	GameState.cutscene = true
	p.velocity = Vector3.ZERO
	p.global_position = knee.global_position
	p.eye_override = EYE
	await get_tree().physics_frame
	p.look_toward(large.global_position + Vector3(0.06, 0.0, 0.0))
	Audio.sfx("kneel", -3.0)
	await _wait(1.8)
	Narrative.think("Your hand fits. Every finger.")
	await _wait(2.2)
	GameState.set_flag(MATCHED)
	await _wait(3.0)
	p.eye_override = -1.0
	GameState.cutscene = false
	busy = false
	Audio.sfx("paper", -6.0, 0.8)
	EventBus.open_document.emit("evidence_handprints")
	Journal.add("evidence_handprints")
	await _wait(2.5)
	GameState.set_flag(OPEN)

func _on_flag(f: String) -> void:
	if f != MATCHED:
		return
	create_tween().tween_property(self, "draught", 0.0, 2.5).set_trans(Tween.TRANS_SINE)
	create_tween().tween_property(ambience, "loudness", QUIET, 3.0)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal == "flag:" + MATCHED:
		return {"say": "Lay your hand in the large print.", "at": large}
	if goal == "flag:" + OPEN and matched():
		return {"say": "Wait a moment."}
	return {}
