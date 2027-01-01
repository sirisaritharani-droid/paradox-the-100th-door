class_name EveningRoom
extends Node3D
## Door 019: the canteen on the last ordinary evening. Nothing to solve. The player sits in the second chair (one tap); the view
## settles, the rain gets louder and the radio fades out. Then small wet footprints appear one by one from the other chair to the
## back door. Her drawing on the table opens the way on. The node stands at the world origin.
## Children it uses: Rain and Radio (RoomAmbience), Prints (Print0.. footprints), SeatAt, DripAt, LookAt (Marker3D), Chair.

const SAT := "evening_sat"
const SEEN := "evening_seen"
const OPEN := "door_020_open"
const DRAWING := "evidence_big_door"
const EYE := 1.12
const RAIN_DB := -24.0
const RAIN_LOUD_DB := -14.0
const RADIO_DB := -22.0

var _player: Player
var _opening := false
var _drip_in := 1.5
@onready var rain: RoomAmbience = $Rain
@onready var radio: RoomAmbience = $Radio
@onready var prints: Node3D = $Prints
@onready var seat_at: Node3D = $SeatAt
@onready var drip_at: Node3D = $DripAt
@onready var look_at_point: Node3D = $LookAt

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")
	var seen := GameState.has_flag(SEEN)
	rain.loudness = RAIN_LOUD_DB if seen else RAIN_DB
	radio.loudness = -60.0 if seen else RADIO_DB
	for p in prints.get_children():
		p.visible = seen

func sat() -> bool:
	return GameState.has_flag(SAT)

func _process(delta: float) -> void:
	_drip_in -= delta
	if _drip_in <= 0.0:
		_drip_in = 1.9
		if _player and AABB(Vector3(-7.4, 0, -72.3), Vector3(5.6, 3, 5.0)).has_point(_player.global_position + Vector3.UP):
			Audio.at("drip", drip_at.global_position, -12.0)
	if GameState.has_flag(SEEN) and not GameState.has_flag(OPEN) and not _opening and DRAWING in Journal.found:
		_opening = true
		await _wait(1.5)
		GameState.set_flag(OPEN)

func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout

## Called by the chair.
func sit(p: Player) -> void:
	if sat() or GameState.cutscene:
		return
	GameState.cutscene = true
	GameState.set_flag(SAT)
	Audio.at("chair_scrape", seat_at.global_position, -4.0)
	p.global_position = seat_at.global_position
	p.eye_override = EYE
	p.look_toward(look_at_point.global_position)
	var t := create_tween().set_parallel()
	t.tween_property(rain, "loudness", RAIN_LOUD_DB, 4.0)
	t.tween_property(radio, "loudness", -60.0, 7.0)
	await _wait(9.0)
	for pr in prints.get_children():
		pr.visible = true
		Audio.at("drip", pr.global_position, -10.0, 0.8)
		await _wait(0.9)
	await _wait(2.0)
	GameState.set_flag(SEEN)
	Narrative.say("eva_evening")
	await _wait(1.5)
	p.eye_override = -1.0
	GameState.cutscene = false

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal == "flag:" + SAT:
		return {"say": "Sit down in the empty chair.", "at": StepHelp.find(owner, func(n): return n is EveningChair)}
	if goal == "flag:" + SEEN:
		return {"say": "Stay in your chair and watch."}
	if goal == "flag:" + OPEN and GameState.has_flag(SEEN):
		if DRAWING in Journal.found:
			return {"say": "Wait a moment."}
		return {"say": "Look at the drawing on the table.", "at": StepHelp.find(owner, func(n): return n is Readable and n.clue == DRAWING)}
	return {}
