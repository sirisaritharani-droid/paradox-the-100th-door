extends TestBase
## World 2: the ruins scene, and (as doors are built) one playthrough function per door. `only=N` runs one door from the flags that lead to it.

const ARRIVAL_FLAGS := "world1_complete,door_021_open,world2_started,world2_arrived"

func _init() -> void:
	suite_name = "world_02"
	run_limit = 900.0

func run(only: int) -> void:
	begin()
	if only > 0:
		printerr("Door %d is not built yet" % only)
		_failed += 1
		finish()
		return
	await _test_scene()
	finish()

func _test_scene() -> void:
	SaveManager.new_game()
	for f in ARRIVAL_FLAGS.split(","):
		GameState.flags[f] = true
	await _start()
	var world: Node = game.world
	check(world.name == "Ruins", "World 2 loads from its flags")
	for n in [21, 22, 23, 24, 25]:
		check(world.find_child("Arch%03d" % n, true, false) != null, "arch %d is in the first court" % n)
	check(world.find_child("Eye", true, false) != null, "the arches have their eyes")
	# Yellow is Mara's. Nothing in the ruins may be yellow unless it is in the group mara_yellow.
	var yellow := 0
	for m in world.find_children("*", "MeshInstance3D", true, false):
		if m.is_in_group("mara_yellow"):
			continue
		var mats: Array = [m.material_override]
		for i in m.get_surface_override_material_count():
			mats.append(m.get_surface_override_material(i))
		for mat in mats:
			if mat is BaseMaterial3D and (_is_yellow(mat.albedo_color) or (mat.emission_enabled and _is_yellow(mat.emission))):
				yellow += 1
				printerr("  yellow: ", m.get_path())
	check(yellow == 0, "nothing in the ruins is yellow")
	for lamp in world.find_children("*", "Label3D", true, false):
		check(not _is_yellow(lamp.modulate), "labels are not yellow")
	Narrative.clear()
	game.free()

func _is_yellow(c: Color) -> bool:
	return c.s > 0.35 and c.v > 0.25 and c.h > 0.09 and c.h < 0.21
