class_name ListeningRoom
extends Node3D
## Door 018: a listening room with a big valve radio. Four buttons turn the dial. The needle shows how near a station is and the
## hiss thins as it gets clearer, so it works with the sound off. Each station is a piece of Tape 09. After the third, the
## speaker plays the room itself. The node stands at the world origin.
## Children it uses: Needle, Marker, Marks (Mark0..2), Lamp (OmniLight3D), LampBulb, Hiss (RoomAmbience), DoorAt (Marker3D).

const FOUND := "station_%d_found"
const DONE := "stations_found"
const OPEN := "door_019_open"
const LINES := ["voss_tape_09a", "voss_tape_09b", "voss_tape_09c"]
const SWING := 55.0           ## degrees the needle moves either side of centre
const DIAL_Z := 0.72          ## the scale, in metres along the radio's face, from end to end

var puzzle := TuningPuzzle.new()
var scare_started := false
var _needle_value := 0.0
var _lamp_base := 1.6
var _base_z := 0.0
@onready var needle: Node3D = $Needle
@onready var marker: Node3D = $Marker
@onready var marks: Node3D = $Marks
@onready var lamp: OmniLight3D = $Lamp
@onready var hiss: RoomAmbience = $Hiss
@onready var door_at: Node3D = $DoorAt

func _ready() -> void:
	for i in puzzle.stations.size():
		if GameState.has_flag(FOUND % i):
			puzzle.mark_found(i)
	if GameState.has_flag(OPEN):
		scare_started = true
	_lamp_base = lamp.light_energy
	_base_z = marker.position.z
	_refresh(false)

func _scale_z(p: int) -> float:
	return (float(p) / puzzle.max_pos - 0.5) * DIAL_Z

func _refresh(animated: bool) -> void:
	var z := _base_z + _scale_z(puzzle.pos)
	var s := puzzle.current_strength()
	for i in marks.get_child_count():
		marks.get_child(i).visible = puzzle.found[i]
	if animated:
		create_tween().tween_property(marker, "position:z", z, 0.12)
	else:
		marker.position.z = z
	_needle_value = s

func _process(delta: float) -> void:
	var target := lerpf(-SWING, SWING, _needle_value)
	needle.rotation_degrees.x = lerpf(needle.rotation_degrees.x, target, 1.0 - exp(-10.0 * delta))
	if not scare_started:
		hiss.loudness = lerpf(-8.0, -30.0, _needle_value)

## Called by a button.
func turn(by: int, from: Vector3) -> void:
	if scare_started or GameState.cutscene:
		return
	Audio.at("dial_step", from, -4.0, 1.0 + 0.04 * signf(by))
	var hit := puzzle.move(by)
	_refresh(true)
	if hit >= 0:
		_found(hit)

func _found(i: int) -> void:
	GameState.set_flag(FOUND % i)
	Audio.sfx("station_lock", -4.0)
	Narrative.say(LINES[i])
	if puzzle.solved():
		_finish()

func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout

func _finish() -> void:
	scare_started = true
	Journal.add("tape_voss_09")
	await _wait(7.5)
	GameState.set_flag(DONE)
	# the needle swings to a place nobody tuned, and the hiss clears
	var t := create_tween().set_parallel()
	t.tween_property(self, "_needle_value", 0.18, 1.0)
	t.tween_property(hiss, "loudness", -60.0, 2.0)
	await _wait(2.2)
	# the speaker plays the room: the player's own clicks, footsteps, then knocking at the door behind them
	for k in 3:
		Audio.at("dial_step", Vector3(6.0, 1.0, -63.6), -2.0, 0.96)
		await _wait(0.5)
	await _wait(0.6)
	for k in 4:
		Audio.sfx("step_%d" % (k % 4), -8.0)
		await _wait(0.55)
	await _wait(0.8)
	for k in 3:
		Audio.at("knock_door", door_at.global_position, 2.0)
		await _wait(1.1)
	Audio.sfx("lamp_flicker", -2.0)
	var f := create_tween()
	for k in 6:
		f.tween_property(lamp, "light_energy", _lamp_base * 0.1, 0.06)
		f.tween_property(lamp, "light_energy", _lamp_base, 0.10)
	await _wait(1.4)
	Narrative.say("eva_today")
	await _wait(3.0)
	GameState.set_flag(OPEN)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal == "flag:" + OPEN and puzzle.solved():
		return {"say": "Stay still. When it is quiet, turn around."}
	if goal != "flag:" + DONE:
		return {}
	var want := -1
	for i in puzzle.stations.size():
		if not puzzle.found[i] and (want < 0 or absi(puzzle.stations[i] - puzzle.pos) < absi(want - puzzle.pos)):
			want = puzzle.stations[i]
	if want < 0:
		return {"say": "Wait and listen."}
	var way := signi(want - puzzle.pos)
	var best: Node = null
	for n in owner.find_children("*", "Node3D", true, false):
		if n is RadioButton and signi(n.by) == way:
			# the big step while it is far, the small one close in
			var fits: bool = absi(n.by) <= maxi(absi(want - puzzle.pos), 1)
			if best == null or (fits and (absi(n.by) > absi(best.by) or absi(best.by) > absi(want - puzzle.pos))):
				best = n
	return {"say": "Turn the radio dial here.", "at": best, "key": "radio%d" % puzzle.pos}
