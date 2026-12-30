class_name TestBase
extends Node
## Shared helpers for every test suite. A suite extends this, overrides run(only), and uses check(), walk(), use() and friends.
## The playthrough walks with the real movement keys and only uses what is under the crosshair,
## so it fails if a wall, a prop or a missing condition would stop a real player.

const WAIT_LIMIT := 20.0   # seconds for any single wait
var run_limit := 1800.0    # seconds for this whole suite (each suite sets its own)
var suite_name := "suite"
var _step := "starting"    # the last thing the test said it was doing
var _started := 0
var _done := false
var _dog := Thread.new()
var _failed := 0
var _passed := 0
var game: Node
var player: Player

## Called by the runner. `only` is a door number, or 0 for the whole suite.
func run(_only: int) -> void:
	pass

func begin() -> void:
	_started = Time.get_ticks_msec()
	_dog.start(_watchdog)

func finish() -> void:
	DirAccess.remove_absolute(SaveManager.path())
	_done = true
	_dog.wait_to_finish()

func _timeout(what: String) -> void:
	printerr("TIMEOUT  stuck at: ", _step, "  (", what, ")")
	get_tree().quit(1)
	OS.kill(OS.get_process_id())

func _watchdog() -> void:
	# Backstop on its own thread, in case the main loop itself is stuck.
	var waited := 0
	while waited < int(run_limit * 1000.0):
		if _done:
			return
		OS.delay_msec(100)
		waited += 100
	printerr("TIMEOUT  whole run passed %d s, stuck at: %s" % [int(run_limit), _step])
	OS.kill(OS.get_process_id())

func _tick(what: String, since: int) -> bool:
	## true if this wait has run out of time (and quits with an error)
	if Time.get_ticks_msec() - since > WAIT_LIMIT * 1000.0 or Time.get_ticks_msec() - _started > run_limit * 1000.0:
		_timeout(what)
		return true
	return false

func check(ok: bool, what: String) -> void:
	_step = "after check: " + what
	if ok:
		_passed += 1
	else:
		_failed += 1
		printerr("FAIL  ", what)

func _is_yellow(c: Color) -> bool:
	return c.s > 0.35 and c.v > 0.25 and c.h > 0.09 and c.h < 0.21

## The real game, as it stands on reaching door n (every earlier door done, door n not opened yet).
func _progress_at(n: int, pos := Vector3(0.0, 0.02, -37.0)) -> void:
	SaveManager.new_game()
	Replay.headless = true
	Replay.finish_delay = 14.0
	GameState.flags["intro"] = true
	for level in LevelManager.levels:      # the flags in the order the doors are played: each door's objectives, then what it finishes with
		if level.id >= n:
			break
		for o in level.objectives:
			for part in o.done.split(","):
				if part.begins_with("flag:"):
					GameState.flags[part.trim_prefix("flag:")] = true
		GameState.flags[level.complete.trim_prefix("flag:")] = true
	Inventory.items = ["flashlight", "power_cell", "archive_card", "fuse_card", "tide_key"]
	Journal.found = ["note_password", "evidence_coat"]
	GameState.play_time = 4321.0
	GameState.player_transform = [pos.x, pos.y, pos.z, 1.57]

## The real game with World 2 just finished and its end card not yet left. The flags are in the order a player sets them.
func _progress_after_world2() -> void:
	_progress_at(21)
	for f in ["world1_complete", "world2_started", "world2_arrived"]:
		GameState.flags[f] = true
	for level in LevelManager.levels:
		if Worlds.of_door(int(level.id)) != 2:
			continue
		for o in level.objectives:
			for part in o.done.split(","):
				if part.begins_with("flag:"):
					GameState.flags[part.trim_prefix("flag:")] = true
		GameState.flags[level.complete.trim_prefix("flag:")] = true
	GameState.flags["world2_complete"] = true
	Inventory.add("crayon_stub")

func _test_data() -> void:
	var flags := {}
	for level in LevelManager.levels:
		for o in level.objectives:
			check(o.has("hint") and o.hint != "", "hint for: " + o.text)
			for part in o.done.split(","):
				check(part.begins_with("flag:") or Inventory.catalog.has(part.trim_prefix("item:")), "known condition " + part)
		flags[level.id] = true
	check(flags.size() == LevelManager.levels.size() and flags.size() >= 20 and range(1, flags.size() + 1).all(func(n): return flags.has(n) or flags.has(float(n))), "the doors are numbered without gaps")
	check(load("res://scripts/ui/ending.gd").doors_left() == 100 - LevelManager.levels.size(), "ending card counts doors left from built doors")
	for id in Narrative.lines:
		check(ResourceLoader.exists("res://assets/audio/voice/%s.ogg" % id), "voice file " + id)
	for id in Journal.catalog:
		var c: Dictionary = Journal.catalog[id]
		check(c.kind != "picture" or ResourceLoader.exists("res://assets/textures/%s.png" % c.image), "picture for " + id)

# --- real key presses and clicks ---------------------------------------------------
func _key(code: Key) -> void:
	_step = "key %s" % OS.get_keycode_string(code)
	for down in [true, false]:
		var e := InputEventKey.new()
		e.physical_keycode = code
		e.keycode = code
		e.pressed = down
		Input.parse_input_event(e)
		await get_tree().process_frame
		await get_tree().process_frame

func _click(c: Control) -> void:
	_step = "click %s" % c.name
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = get_viewport().get_screen_transform() * c.get_global_rect().get_center()
		e.global_position = e.position
		e.pressed = down
		Input.parse_input_event(e)
		await get_tree().process_frame
		await get_tree().process_frame

# --- playthrough -----------------------------------------------------------------
## The real game as it stands on arriving in World 4: every door of Worlds 1 to 3 done, and gone on.
func _progress_after_world3() -> void:
	_progress_after_world2()
	for f in ["world3_started", "world3_arrived"]:
		GameState.flags[f] = true
	for level in LevelManager.levels:
		if Worlds.of_door(int(level.id)) != 3:
			continue
		for o in level.objectives:
			for part in o.done.split(","):
				if part.begins_with("flag:"):
					GameState.flags[part.trim_prefix("flag:")] = true
		GameState.flags[level.complete.trim_prefix("flag:")] = true
	GameState.flags["world3_complete"] = true

## The real game as it stands on arriving in World 5: every door of Worlds 1 to 4 done, and gone on.
func _progress_after_world4() -> void:
	_progress_after_world3()
	for f in ["world4_started", "world4_arrived"]:
		GameState.flags[f] = true
	for level in LevelManager.levels:
		if Worlds.of_door(int(level.id)) != 4:
			continue
		for o in level.objectives:
			for part in o.done.split(","):
				if part.begins_with("flag:"):
					GameState.flags[part.trim_prefix("flag:")] = true
		GameState.flags[level.complete.trim_prefix("flag:")] = true
	GameState.flags["world4_complete"] = true

func _start() -> void:
	game = load("res://scenes/main/game_root.tscn").instantiate()
	add_child(game)
	player = game.player
	await _frames(10)

func _frames(n: int) -> void:
	var since := Time.get_ticks_msec()
	for i in n:
		if _tick("waiting %d frames" % n, since):
			return
		await get_tree().physics_frame

func _until(condition: Callable, seconds: float) -> bool:
	var since := Time.get_ticks_msec()
	var end := since + seconds * 1000.0
	while Time.get_ticks_msec() < end:
		if _tick("waiting for a condition", since):
			return false
		if condition.call():
			return true
		await get_tree().physics_frame
	return false

func reals_settled(lr: LayoutRoom) -> bool:
	for id in lr.reals:
		if lr.reals[id].position.distance_to(LayoutRoom.real_pos(lr.puzzle.real_cell(id))) > 0.01:
			return false
	return true

func walk(points: Array) -> void:
	for p in points:
		_step = "walking to %s" % [p]
		var goal := Vector3(p[0], 0, p[1])
		var arrived := false
		for i in 900:
			var flat := Vector3(player.global_position.x, 0, player.global_position.z)
			if flat.distance_to(goal) < 0.14:
				arrived = true
				break
			player.rotation.y = atan2(-(goal.x - flat.x), -(goal.z - flat.z))
			Input.action_press("move_forward")
			await get_tree().physics_frame
		Input.action_release("move_forward")
		var hit := ""
		for k in player.get_slide_collision_count():
			hit += " " + str(player.get_slide_collision(k).get_collider().get_path())
		check(arrived, "walk to (%.1f, %.1f), stopped at %v, touching%s" % [p[0], p[1], player.global_position, hit])
	await _frames(12)

func use(point: Vector3, expected: String) -> void:
	_step = "using '%s'" % expected
	player.look_toward(point)
	await _frames(3)
	var seen: String = player.focus.prompt_text() if player.focus else "(nothing)"
	check(seen.contains(expected), "crosshair finds '%s', got '%s'" % [expected, seen])
	player.interact()
	await _frames(3)
