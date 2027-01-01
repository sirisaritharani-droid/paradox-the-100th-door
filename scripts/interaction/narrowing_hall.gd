class_name NarrowingHall
extends Node3D
## Door 031: the hall that narrows. Children: WallL and WallR (StaticBody3D), Ceiling, Glow.
## The node's frame is the room group's. Nothing here can hurt: the walls stop short of the player and never push.

const DONE := "narrow_crossed"
const MID := -7.5             ## the middle of the hall, in z
const OPEN := 4.2             ## half the hall's width as built
const TIGHT := 0.38           ## half the width at the far end: a hand's width outside the player's shoulders
const ROOM := 0.36            ## a wall never comes nearer the player's middle than this
const FROM := 6.0             ## the walls start to move here,
const TO := 27.0              ## and are closest here
const END := 29.6             ## this far along is at the lit door
const HIGH := 4.8             ## the ceiling above the floor, as built
const LOW := 2.05             ## and at the far end
const THICK := 0.3

var progress := 0.0           ## the furthest the player has come, 0 to 1. Standing still or going back closes nothing.
var half := OPEN
var height := HIGH
var _moved := 0.0
var _pressed := false

## How far in the walls want to be, with the player `offset` from the middle line.
static func half_for(far: float, offset: float) -> float:
	return maxf(lerpf(OPEN, TIGHT, clampf(far, 0.0, 1.0)), absf(offset) + ROOM)

func _ready() -> void:
	_place()

func _physics_process(delta: float) -> void:
	var player: Player = get_tree().get_first_node_in_group("player")
	if player == null or GameState.ui_open:
		return
	var at := to_local(player.global_position)
	var inside := at.x > 3.75 and at.x < 32.0 and at.y < -2.0 and absf(at.z - MID) < 4.6
	var want := OPEN
	var want_high := HIGH
	if GameState.has_flag(DONE):
		pass
	elif inside:
		progress = maxf(progress, clampf((at.x - FROM) / (TO - FROM), 0.0, 1.0))
		want = half_for(progress, at.z - MID)
		want_high = lerpf(HIGH, LOW, progress)
		if progress > 0.3 and not _pressed:
			_pressed = true
			Audio.sfx("pressure_rise", -10.0)
		if at.x > END:
			_cross()
	else:
		progress = 0.0
		_pressed = false
	var before := half
	half = move_toward(half, want, delta * 1.4)
	height = move_toward(height, want_high, delta * 1.0)
	if half == before:
		return
	_place()
	_moved += absf(half - before)
	if _moved > 0.45:
		_moved = 0.0
		Audio.at("marble_slide", to_global(Vector3(at.x + 2.0, at.y + 1.0, MID)), -12.0, randf_range(0.85, 1.05))

func _place() -> void:
	$WallL.position.z = MID - half - THICK * 0.5
	$WallR.position.z = MID + half + THICK * 0.5
	$Ceiling.position.y = -3.0 + height + THICK * 0.5

func _cross() -> void:
	GameState.set_flag(DONE)
	Audio.sfx("long_breath", -4.0)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + DONE:
		return {}
	return {"say": "Walk on to the lit door.", "at": to_global(Vector3(END + 0.5, -2.95, MID))}
