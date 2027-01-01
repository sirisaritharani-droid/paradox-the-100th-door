class_name ThresholdRoom
extends FinalRoom
## Door 100, and the four ways it ends (docs/story_bible.md). SPOILERS.
## The handle opens it a hand's width; after that the handle, the flat of the door, the front door at the far end of the
## corridor and (with all the evidence) a second handle each ask one question. Nothing is timed and nothing can fail.
## The endings play here, and then the final card shows. A replay plays them just the same, and only the ending seen is kept.
## Children: Pivot (Handle, Face), Second, Ring0-13, Lamp1-5 (Lens), Drawing, Veil, Gold, Spill, Light, Mara, Far, Dark, Door001,
## FrontDoor (LeafL, LeafR, Strip, Exit), Outside, Tape12, Ambience.

const ENTERED := "door_100_entered"
const CHOSEN := "door_100_chosen"
const DONE := "world5_complete"
const AJAR := -19.0               ## degrees: towards the player, so that pushing shuts it
const DEPTH := 8.0
const FRONT := 129.0              ## the front door, in this room's frame
const FIRST_ROOM_AT := Vector3(80, 0, 0)
const RING := 14
const LAB := "res://scenes/worlds/world_01_laboratory/laboratory.tscn"

var playing := ""       ## the ending under way
var knocks := -1        ## counts once the player is asked to knock
var card_due := false   ## the ending is over and the final card is next
var _second := false
var _lamps := []        ## the lamps over the corridor's doors
var _walking := false   ## Mara's step
var _stride := 0.0

func _ready() -> void:
	GameState.flags.erase(CHOSEN)       # a game left in the middle of an ending comes back to the choice
	_pivot().rotation_degrees.y = AJAR if _open() else 0.0
	_glow(_open())
	for w in range(1, 6):
		var lit := Journal.evidence_count(w) == Journal.evidence_total(w)
		(get_node("Lamp%d/Lens" % w) as MeshInstance3D).material_override = load("res://assets/materials/time_lamp_%s.tres" % ("on" if lit else "off"))
	for n in ["Second", "Mara", "Outside", "Tape12", "Dark", "Door001"]:
		(get_node(n) as Node3D).visible = false
	for i in RING:
		(get_node("Ring%d" % i) as Node3D).visible = false
	(get_node("Far") as OmniLight3D).light_energy = 0.0
	(get_node("FrontDoor/Strip") as Node3D).visible = _open()
	_settle.call_deferred()

## A game saved while an ending was playing must not start in a place there is no way out of.
func _settle() -> void:
	for lamp in get_parent().find_children("DoorLamp*", "MeshInstance3D", true, false):
		_lamps.append(lamp)
	var at := player_at()
	if at.z < -DEPTH + 0.3 or at.z > FRONT + 0.1 or absf(at.x) > 14.0:
		var t := Replay.start_transform(100)
		player().global_position = Vector3(t[0], t[1], t[2])
		player().rotation.y = t[3]

func _open() -> bool:
	return GameState.has_flag(ENTERED)

func _pivot() -> Node3D:
	return get_node("Pivot")

func _glow(on: bool) -> void:
	(get_node("Veil") as Node3D).visible = on
	(get_node("Gold") as OmniLight3D).light_energy = 2.4 if on else 0.0
	(get_node("Spill") as OmniLight3D).light_energy = 1.6 if on else 0.0

func prompt_for(what: String) -> String:
	if playing != "":
		return "Knock" if what == "knock" and knocks >= 0 and knocks < 3 else ""
	if what == "handle":
		if not GameState.has_flag("door_100_open"):
			return "It will not open yet"
		return "Open it all the way" if _open() else "Open Door 100"
	if what == "face":
		return "Push it shut" if _open() else ""
	if what == "second":
		return "Take the second handle" if _second else ""
	if what == "exit":
		return "Leave by the front door" if _open() else "Locked"
	if what == "drawing":
		return "Look at the drawing"
	if what.begins_with("lamp"):
		var w := int(what.right(1))
		return "" if Journal.evidence_count(w) == Journal.evidence_total(w) else "Look at the dark lamp"
	return ""

func press(what: String) -> void:
	var said := prompt_for(what)
	if said in ["", "It will not open yet", "Locked"]:
		if said != "":
			Audio.sfx("door_locked", -8.0)
		return
	match what:
		"handle":
			if _open():
				EventBus.ask_choice.emit("Open it, and stay?", _begin.bind(Endings.TRUTH))
			else:
				_open_a_little()
		"face": EventBus.ask_choice.emit("Close it?", _begin.bind(Endings.REPETITION))
		"second": EventBus.ask_choice.emit("Close it together?", _begin.bind(Endings.UNKNOWN))
		"exit": EventBus.ask_choice.emit("Leave?", _begin.bind(Endings.FREEDOM))
		"drawing":
			Audio.sfx("paper")
			EventBus.open_document.emit("drawing_last")
			Journal.add("drawing_last")
		"knock": _knock()
		_: Narrative.think(Worlds.info(int(what.right(1))).missing_hint)

func _open_a_little() -> void:
	GameState.set_flag(ENTERED)
	(get_node("FrontDoor/Strip") as Node3D).visible = true
	Audio.at("hundred_open", _pivot().global_position + Vector3(0.8, 1.3, 0), 2.0)
	_glow(true)
	create_tween().tween_property(_pivot(), "rotation_degrees:y", AJAR, 2.2).set_trans(Tween.TRANS_SINE)
	Narrative.say("mara_stop")
	Narrative.say("eva_100")

## With every piece of evidence found: the light runs round the frame and there is a handle for him too.
func _offer_second() -> void:
	_second = true
	(get_node("Second") as Node3D).visible = true
	Narrative.say("mara_no")
	for i in RING:
		(get_node("Ring%d" % i) as Node3D).visible = true
		Audio.sfx("ring_tick", -16.0)
		await _wait(0.12)

func _process(delta: float) -> void:
	super(delta)
	if _walking:
		_step(delta)
	if playing != "" or not _open():
		return
	# going back up the corridor, each door's lamp goes out as it is passed; turning round lights them again
	var here := player().global_position.z
	for lamp: MeshInstance3D in _lamps:
		lamp.visible = lamp.global_position.z > here - 0.4
	if not _second and Endings.all_found() and player_at().z < 0.0 and not GameState.ui_open:
		_offer_second()

# --- the endings ----------------------------------------------------------------------------------------------------

func _begin(ending: String) -> void:
	if playing != "":
		return
	playing = ending
	GameState.set_flag(CHOSEN)
	GameState.cutscene = true
	Narrative.clear()
	var p := player()
	p.velocity = Vector3.ZERO
	p.light.visible = false
	p.light_out = true
	match ending:
		Endings.FREEDOM: await _freedom(p)
		Endings.REPETITION: await _repetition(p)
		Endings.TRUTH: await _truth(p)
		Endings.UNKNOWN: await _unknown(p)
	card_due = true
	owner.finished.emit()

## The ending is reached: noted in the player's own save. After a replay, only that is kept.
func _reached() -> void:
	Endings.see(playing)
	Endings.fresh = true
	if Replay.active:
		Replay.restore()
		GameState.cutscene = true
		SaveManager.save_game()
	else:
		player().global_position = to_global(Vector3(0, 0.02, 3.0))
		GameState.set_flag(DONE)
		SaveManager.save_game(player())

## A. Out by the front door, into an ordinary morning.
func _freedom(p: Player) -> void:
	var door: Node3D = get_node("FrontDoor")
	(get_node("Outside") as Node3D).visible = true
	_fade_ambience()
	Narrative.say("eva_morning")
	await _look(p, door.to_global(Vector3(0, 1.5, 2.0)), 1.0)
	await _wait(2.6)
	Audio.at("door_open", door.global_position + Vector3.UP, -2.0)
	(door.get_node("Exit") as Interactable).disable_collision()
	var env: Environment = owner.environment
	var sun := DirectionalLight3D.new()
	sun.light_color = Color(1.0, 0.97, 0.93)
	sun.light_energy = 0.0
	sun.rotation_degrees = Vector3(-38, 150, 0)
	get_node("Outside").add_child(sun)
	env.background_color = Color(0.70, 0.82, 0.92)
	Audio.ambience("morning", -8.0, 2.0)
	Audio.ambience("end_soft", -14.0, 4.0)
	var t := create_tween().set_parallel()
	t.tween_property(door.get_node("LeafL"), "rotation_degrees:y", -105.0, 2.0).set_trans(Tween.TRANS_SINE)
	t.tween_property(door.get_node("LeafR"), "rotation_degrees:y", 105.0, 2.0).set_trans(Tween.TRANS_SINE)
	t.tween_property(sun, "light_energy", 1.0, 2.0)
	await t.finished
	await _go(p, door.to_global(Vector3(0, 0.02, 7.5)), 5.5)
	# he stops, as if he has left something on
	Narrative.think("I have left something on.")
	await _wait(1.6)
	await _look(p, door.to_global(Vector3(0.0, 1.5, 0.0)), 2.2)
	await _wait(1.8)
	Narrative.think("I can't think what.")
	await _wait(1.8)
	await _look(p, door.to_global(Vector3(0, 1.6, 30.0)), 2.0)
	_go(p, door.to_global(Vector3(0, 0.02, 15.0)), 6.0)
	await _wait(2.5)
	owner.fade = Color.WHITE
	await SceneManager.fade_out(Color.WHITE, 3.2)
	_reached()

## B. Pushed shut. The lights go, and it is the first night again. A picture of it: nothing in the save is undone.
func _repetition(p: Player) -> void:
	await _look(p, _pivot().to_global(Vector3(0.8, 1.4, 0)), 0.7)
	await _swing(0.0, 1.1)
	Audio.at("hundred_shut", _pivot().global_position + Vector3(0.8, 1.2, 0), 3.0)
	_glow(false)
	await _wait(1.4)
	await _look(p, to_global(Vector3(0, 1.5, 20.0)), 1.6)
	var lights: Array = get_parent().get_node("Hall").find_children("Light*", "OmniLight3D", true, false)
	lights.sort_custom(func(a, b): return a.global_position.z > b.global_position.z)      # from the far end, towards him
	lights.append(get_node("Light"))
	for light: OmniLight3D in lights:
		Audio.sfx("lamp_click", -4.0)
		light.visible = false
		_strips_out(light.global_position.z)
		owner.environment.ambient_light_energy *= 0.68
		await _wait(0.55)
	_fade_ambience()
	(get_parent().get_node("Hall/Line") as Node3D).visible = false
	await _wait(0.8)
	await SceneManager.fade_out(Color.BLACK, 0.8)
	_reached()
	var kept := [GameState.flags, Inventory.items]
	GameState.flags = {"intro": true}          # for as long as the picture lasts, so that the power is off: the save is already written
	Inventory.items = []
	var lab: Node = (load(LAB) as PackedScene).instantiate()
	var first: Node3D = lab.get_node("Room001_WakeLab")
	lab.remove_child(first)
	lab.free()
	first.position = FIRST_ROOM_AT
	get_parent().add_child(first)
	var tape: Node3D = get_node("Tape12")
	tape.visible = true
	tape.global_position = FIRST_ROOM_AT + Vector3(-3.5, 0.64, 4.05)
	var env: Environment = owner.environment
	env.ambient_light_energy = 0.35
	p.global_position = FIRST_ROOM_AT + Vector3(-1.6, 0.02, 4.4)
	p.look_toward(FIRST_ROOM_AT + Vector3(-3.4, 0.6, 5.9))       # the bed
	await _wait(1.0)
	await SceneManager.fade_in(1.6)
	await _wait(1.2)
	await _look(p, FIRST_ROOM_AT + Vector3(3.3, 1.0, 2.4), 2.6)  # the terminal
	await _wait(0.8)
	await _look(p, FIRST_ROOM_AT + Vector3(0, 1.2, 0), 2.0)      # Door 001
	await _wait(1.2)
	Audio.sfx("tape_button", -2.0)
	await _look(p, tape.global_position + Vector3(0, 0.05, 0), 1.6)
	await _go(p, FIRST_ROOM_AT + Vector3(-2.75, 0.02, 4.15), 1.4, tape.global_position + Vector3(0, 0.05, 0))
	await _say("voss_tape_12")
	await _wait(0.6)
	Audio.sfx("tape_button", -2.0)
	owner.fade = Color.BLACK
	await SceneManager.fade_out(Color.BLACK, 0.05)
	GameState.flags = kept[0]
	Inventory.items = kept[1]

## C. He stays, and she goes. Then there is one door left in the dark, and somebody waking on the other side of it.
func _truth(p: Player) -> void:
	var mara: Node3D = get_node("Mara")
	mara.position = Vector3(0, 0, -9.8)
	mara.visible = true
	(get_node("Dark") as Node3D).visible = true
	(get_node("Door001") as Node3D).visible = true
	(get_node("Veil") as Node3D).visible = false
	(get_node("Far") as OmniLight3D).light_energy = 0.35
	await _go(p, to_global(Vector3(-0.5, 0.02, -5.4)), 1.6, to_global(Vector3(0.1, 1.5, -8.0)))
	Audio.at("hundred_open", _pivot().global_position + Vector3(0.8, 1.3, 0), 2.0, 0.92)
	await _swing(-112.0, 3.0)
	await _wait(2.4)
	# she steps out past him
	var head := func() -> Vector3: return mara.global_position + Vector3.UP * 1.5
	await _she_goes(p, mara, [Vector3(0.75, 0, -6.6), Vector3(0.75, 0, -3.4), Vector3(0.2, 0, -0.6)], head)
	await _wait(0.7)
	await _turn(mara, atan2(p.global_position.x - mara.global_position.x, p.global_position.z - mara.global_position.z), 0.9)
	await _wait(2.6)
	await _turn(mara, 0.0, 0.9)
	await _she_goes(p, mara, [Vector3(0, 0, 9.0)], head)
	for light in ["Gold", "Spill"]:
		create_tween().tween_property(get_node(light), "light_energy", 0.0, 3.0)
	await _wait(0.6)
	# he goes through
	await _look(p, to_global(Vector3(0, 1.3, -16.0)), 2.2)
	mara.visible = false
	await _go(p, to_global(Vector3(0, 0.02, -10.6)), 4.2)
	_fade_ambience()
	await _swing(0.0, 1.0)
	Audio.at("hundred_shut", _pivot().global_position + Vector3(0.8, 1.2, 0), 3.0)
	(get_node("Light") as OmniLight3D).visible = false
	owner.environment.ambient_light_energy = 0.12
	await _wait(2.0)
	await _go(p, to_global(Vector3(0, 0.02, -14.75)), 3.6)
	await _wait(1.6)
	Audio.at("wake_behind", to_global(Vector3(0, 1.0, -16.6)), 4.0)
	await _wait(6.2)
	# one thing left to do
	p.move_locked = true
	knocks = 0
	GameState.cutscene = false
	while knocks < 3:
		await get_tree().process_frame
	GameState.cutscene = true
	Narrative.clear()
	owner.fade = Color.BLACK
	await _wait(0.45)
	await SceneManager.fade_out(Color.BLACK, 0.25)
	_reached()
	await _wait(0.8)      # with the way to the card, about four seconds of nothing

func _knock() -> void:
	knocks += 1
	Audio.at("knock_one", to_global(Vector3(0, 1.2, -16.0)), 5.0)

## D. Nobody takes anybody's place: they shut it from both sides.
func _unknown(p: Player) -> void:
	var mara: Node3D = get_node("Mara")
	mara.position = Vector3(0.05, 0, -9.7)
	mara.visible = true
	(get_node("Dark") as Node3D).visible = true
	(get_node("Veil") as Node3D).visible = false
	Audio.ambience("end_soft", -12.0, 4.0)
	await _go(p, to_global(Vector3(0.8, 0.02, -5.9)), 1.4, to_global(Vector3(0.35, 1.4, -8.6)))
	Audio.at("hundred_open", _pivot().global_position + Vector3(0.8, 1.3, 0), -4.0)
	await _swing(-75.0, 2.4)
	await _wait(1.6)
	var arm: Node3D = mara.get_node("Knock")      # her hand goes to the handle inside
	create_tween().tween_property(arm, "rotation:x", -0.9, 1.0).set_trans(Tween.TRANS_SINE)
	await _wait(1.4)
	await _say("mara_together")
	await _wait(0.5)
	await _swing(0.0, 2.4)
	Audio.at("hundred_shut", _pivot().global_position + Vector3(0.8, 1.2, 0), 2.0)
	_glow(false)
	mara.visible = false
	await _wait(0.9)
	Audio.sfx("machine_quiet", -4.0)
	for i in range(RING - 1, -1, -1):
		(get_node("Ring%d" % i) as Node3D).visible = false
		await _wait(0.14)
	(get_node("Second/Lit") as Node3D).visible = false
	create_tween().tween_property(get_node("Light"), "light_energy", 0.35, 2.5)
	await _wait(2.0)
	await _say("eva_closed")
	await _wait(1.6)
	owner.fade = Color.BLACK
	await SceneManager.fade_out(Color.BLACK, 3.0)
	_reached()

# --- helpers --------------------------------------------------------------------------------------------------------

## Swings Door 100 to an angle.
func _swing(degrees: float, seconds: float) -> void:
	var t := create_tween()
	t.tween_property(_pivot(), "rotation_degrees:y", degrees, seconds).set_trans(Tween.TRANS_SINE)
	await t.finished

## Moves the player somewhere, looking ahead or at `watch`.
func _go(p: Player, to: Vector3, seconds: float, watch := Vector3.INF) -> void:
	if watch != Vector3.INF:
		_look(p, watch, minf(seconds, 1.2))
	var t := create_tween()
	t.tween_property(p, "global_position", to, seconds).set_trans(Tween.TRANS_SINE)
	var next := 0.4
	var since := 0.0
	while t.is_running():
		await get_tree().process_frame
		since += get_process_delta_time()
		if since > next and since < seconds - 0.2:
			next += 0.62
			Audio.sfx("step_%d" % (randi() % 4), -15.0)
	p.velocity = Vector3.ZERO

func _look(p: Player, point: Vector3, seconds: float) -> void:
	var d := point - p.camera.global_position
	var t := create_tween().set_parallel()
	t.tween_property(p, "rotation:y", p.rotation.y + angle_difference(p.rotation.y, atan2(-d.x, -d.z)), seconds).set_trans(Tween.TRANS_SINE)
	t.tween_property(p, "pitch", atan2(d.y, Vector2(d.x, d.z).length()), seconds).set_trans(Tween.TRANS_SINE)
	await t.finished

func _turn(who: Node3D, yaw: float, seconds: float) -> void:
	var t := create_tween()
	t.tween_property(who, "rotation:y", who.rotation.y + angle_difference(who.rotation.y, yaw), seconds).set_trans(Tween.TRANS_SINE)
	await t.finished

## Mara walks through the points, and the player's eyes go with her.
func _she_goes(p: Player, mara: Node3D, points: Array, head: Callable) -> void:
	_walking = true
	for point: Vector3 in points:
		var way := point - mara.position
		_turn(mara, atan2(way.x, way.z), 0.4)
		var t := create_tween()
		t.tween_property(mara, "position", point, way.length() / 1.25)
		while t.is_running():
			await get_tree().process_frame
			p.look_toward(p.camera.global_position + (-p.camera.global_basis.z).slerp((head.call() - p.camera.global_position).normalized(), 0.12))
	_walking = false
	for leg: Node3D in _legs():
		leg.rotation.x = 0.0

func _legs() -> Array:
	return get_node("Mara").find_children("Leg*", "MeshInstance3D", false, false)

func _step(delta: float) -> void:
	var before := _stride
	_stride += delta * 5.2
	var legs := _legs()
	for i in legs.size():
		legs[i].rotation.x = sin(_stride + PI * i) * 0.28
	if int(before / PI) != int(_stride / PI):
		Audio.at("soft_step", get_node("Mara").global_position, -4.0)

## The strips along the roof go with the lights: every one nearer the far end than `z` minus half the gap.
func _strips_out(z: float) -> void:
	for strip: Node3D in get_parent().get_node("Hall").find_children("Strip*", "MeshInstance3D", true, false):
		if strip.global_position.z > z - 15.0:
			strip.visible = false
	for lamp: Node3D in _lamps:
		if lamp.global_position.z > z - 15.0:
			lamp.visible = false

func _fade_ambience() -> void:
	Audio.stop_all()
	var bed := get_node_or_null("Ambience")
	if bed:
		bed.queue_free()

## A recording, heard out to the end.
func _say(line: String) -> void:
	Narrative.say(line)
	await _wait((load("res://assets/audio/voice/%s.ogg" % line) as AudioStream).get_length() + 0.3)

func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout

# --- Show me the next step (StepHelp) ---
## Nothing here says what to choose: the ending is the player's own.
func help_step(goal: String) -> Dictionary:
	if goal == "flag:" + ENTERED:
		return {"say": "Open Door 100.", "at": StepHelp.tap_of(self, "handle")}
	if goal != "flag:" + CHOSEN and goal != "flag:" + DONE:
		return {}
	if playing == "":
		return {"say": "Look around, then choose. This one is yours alone."}
	if knocks >= 0 and knocks < 3:
		return {"say": "Knock.", "at": StepHelp.tap_of(self, "knock")}
	return {"say": "Watch."}
