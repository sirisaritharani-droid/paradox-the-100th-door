extends TestBase
## "Show me the next step": every door is started as a replay starts it, then played by doing only what the helper says.
##   godot --headless res://tests/run_tests.tscn -- help [only=23]

var _last_key := ""

func _init() -> void:
	suite_name = "help"
	run_limit = 3600.0

func run(only: int) -> void:
	begin()
	Settings.values.step_help = true
	var doors: Array = range(1, LevelManager.levels.size() + 1) if only == 0 else [only]
	var from := 0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("from="):
			from = int(a.get_slice("=", 1))
	for n in doors:
		if n >= from:
			await _door(n)
	finish()

## The game as it stands when every door has been played, with the flags set in the order a player sets them.
func _everything() -> void:
	SaveManager.new_game()
	var world := 1
	GameState.flags["intro"] = true
	for level in LevelManager.levels:
		var w := Worlds.of_door(int(level.id))
		if w != world:
			for f in ["world%d_complete" % world, "world%d_started" % w, "world%d_arrived" % w]:
				GameState.flags[f] = true
			world = w
		for o in level.objectives:
			for part in o.done.split(","):
				if part.begins_with("flag:"):
					GameState.flags[part.trim_prefix("flag:")] = true
		GameState.flags[level.complete.trim_prefix("flag:")] = true
	Inventory.items = Inventory.catalog.keys()
	for id in Journal.catalog:
		if not Journal.catalog[id].get("evidence", false):
			continue
		Journal.found.append(id)

func _door(n: int) -> void:
	Replay.headless = true
	Replay.finish_delay = 3600.0
	_everything()
	SaveManager.save_game()
	Replay.start(n, null, false)
	Journal.found = []
	await _start()
	game.intro_view.close()
	# a replay must start at this door: if the save it starts from could not be read, it starts the whole game again
	var early: Array = LevelManager.levels.slice(0, n - 1).filter(func(l): return not Replay.level_done(l, GameState.flags, Inventory.items))
	check(early.is_empty(), "door %d: the replay started with door %d not done (%d flags, %d kept aside)" % [n, int(early[0].id) if not early.is_empty() else 0, GameState.flags.size(), Replay.real_flags().size()])
	_last_key = ""
	var level: Dictionary = LevelManager.levels[n - 1]
	var said := 0
	var same := 0
	var trail: Array = []
	var began := Time.get_ticks_msec()
	while not Replay.level_done(level, GameState.flags, Inventory.items):
		if Time.get_ticks_msec() - began > 90000 or said > 300:
			break
		if GameState.cutscene:
			await _frames(10)
			continue
		var goal: String = LevelManager.current_objective().get("done", "")
		if goal == "flag:door_100_chosen":
			break      # the ending is the player's own choice; its helper is checked on its own
		if goal == "":
			await _frames(20)      # nothing left to do: the room is finishing by itself
			continue
		var s: Dictionary = game.step_help.next_step()
		if s.is_empty():
			await _frames(20)
			same += 1
			if same > 30:
				break
			continue
		said += 1
		if trail.is_empty() or trail[-1] != s.say:
			trail.append(s.say)
		same = same + 1 if s.key == _last_key else 0
		_last_key = s.key
		if same > 40:
			break
		if OS.get_cmdline_user_args().has("talk"):
			print("  ", said, " ", s.say, "  @", player.global_position)
		await _obey(s)
		if said in [4, 9] and OS.get_cmdline_user_args().has("mess"):
			await _mess(n * 100 + said)
	var done := Replay.level_done(level, GameState.flags, Inventory.items) or (n == 100 and GameState.has_flag("door_100_entered"))
	check(done, "door %d: stuck at '%s' after %d steps; said %s" % [n, LevelManager.current_objective().get("text", "?"), said, trail.slice(-6)])
	print("door %03d %s %d steps" % [n, "ok " if done else "BAD", said])
	Narrative.clear()
	Audio.stop_all()
	get_tree().paused = false
	game.free()
	Replay.restore()
	SaveManager.new_game()

## Plays badly for a moment: a few presses at random near the player, then an Undo or an Again if the room has one.
## The helper has to carry on from wherever that leaves things.
func _mess(seed_number: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_number
	for turn in 4:
		if GameState.cutscene or GameState.ui_open:
			return
		var near: Array = game.world.find_children("*", "Node3D", true, false).filter(func(t):
			return t is Interactable and t.is_visible_in_tree() and t.global_position.distance_to(player.global_position) < 6.0 and t.prompt_text() != "")
		var back: Array = near.filter(func(t): return "what" in t and t.what in ["undo", "again"])
		var pool: Array = back if turn == 3 and not back.is_empty() else near
		if pool.is_empty():
			return
		pool[rng.randi() % pool.size()].interact(player)
		await _frames(45)

## Does what a player would with the thing that is lit up.
func _obey(s: Dictionary) -> void:
	if s.has("act"):
		s.act.call()
		await _frames(int(s.get("frames", 8)))
		return
	var at = s.get("at")
	if at is Callable:
		at = at.call()
	if at is BaseButton:
		check(not at.disabled, "the lit button can be pressed: " + s.say)
		at.pressed.emit()
	elif at is Interactable:
		await _stand(at.global_position, at)
		if at.prompt_text() != "":
			at.interact(player)
	elif at is Node3D:
		await _stand(at.global_position, at)
	elif at is Vector3:
		await _stand(at, null)
	else:
		await _frames(40)      # "wait" or "listen"
	await _frames(int(s.get("frames", 8)))

## Puts the player next to a thing (on the side they came from), standing on the floor.
func _stand(at: Vector3, thing: Node3D) -> void:
	var away := player.global_position - at
	away.y = 0.0
	if thing != null and away.length() > 1.0:
		away = away.normalized()
	elif thing == null:
		away = Vector3.ZERO
	var to := at + away * (1.0 if thing != null else 0.0)
	var query := PhysicsRayQueryParameters3D.create(Vector3(to.x, at.y + 1.5, to.z), Vector3(to.x, at.y - 6.0, to.z), 1, [player.get_rid()])
	var hit := player.get_world_3d().direct_space_state.intersect_ray(query)
	to.y = hit.position.y + 0.02 if hit else at.y
	if player.global_position.distance_to(to) > 0.05:
		player.velocity = Vector3.ZERO
		player.global_position = to
	await _frames(4)
