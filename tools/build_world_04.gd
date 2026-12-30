extends TimeKit
## Builds scenes/worlds/world_04_timeline/timeline.tscn.
## Run:  timeout 120 godot --headless res://tools/build_world_04.tscn
## It OVERWRITES that scene. Once you start moving things by hand in the editor, stop running it.
## It does not touch Worlds 1 to 3: it only writes the time materials, the prison ones it shares, and timeline.tscn.

const BUILT := [61, 62]          ## the doors that open: each has a room behind it
const FIRST := 61
const LAST := 80
const NEAR_END := 7.0      ## the hall runs from here, behind the arrival spot
const FAR_END := -124.0

func _ready() -> void:
	make_time_materials()
	_world()
	get_tree().quit()

func _environment(at: Node) -> void:
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.01, 0.012, 0.02)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.62, 0.68, 0.78)
	e.ambient_light_energy = 1.3
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	e.tonemap_exposure = 1.15
	e.ssao_enabled = true
	e.ssao_radius = 0.8
	e.glow_enabled = true
	e.glow_intensity = 0.45
	e.glow_hdr_threshold = 1.1
	e.adjustment_enabled = true
	e.adjustment_contrast = 1.05
	var w := WorldEnvironment.new()
	w.environment = e
	put(at, w, "WorldEnvironment")

func _world() -> void:
	root = Node3D.new()
	root.name = "Timeline"
	root.set_script(load("res://scripts/worlds/world_04.gd"))
	_environment(root)
	_hall(group(root, "Hall"))
	_room_061()
	_room_062()
	var arrival: Array = Worlds.info(4).arrival
	var spawn := Marker3D.new()
	put(root, spawn, "Spawn", Vector3(arrival[0], arrival[1], arrival[2]), Vector3(0, rad_to_deg(arrival[3]), 0))
	DirAccess.make_dir_recursive_absolute("res://scenes/worlds/world_04_timeline")
	finish("res://scenes/worlds/world_04_timeline/timeline.tscn")

## The hallway: a house hallway stretched until it is a street long, its clocks all stopped at different times.
func _hall(h: Node3D) -> void:
	var length := NEAR_END - FAR_END
	var mid := (NEAR_END + FAR_END) * 0.5
	block(h, "Floor", Vector3(HALL * 2 + 0.6, 0.2, length), Vector3(0, -0.1, mid), "time_floor_now")
	box(h, "Runner", Vector3(1.5, 0.012, length - 1.0), Vector3(0, 0.006, mid), "time_wood_old", 0.002)
	for x in [-0.78, 0.78]:
		box(h, "Edge", Vector3(0.04, 0.014, length - 1.0), Vector3(x, 0.007, mid), "time_steel", 0.002)
	box(h, "Roof", Vector3(HALL * 2 + 0.6, 0.2, length), Vector3(0, HALL_H + 0.1, mid), "time_dark", 0.01)
	for end in [NEAR_END + 0.15, FAR_END - 0.15]:
		block(h, "EndWall", Vector3(HALL * 2 + 0.6, HALL_H, WALL), Vector3(0, HALL_H * 0.5, end), "time_wall_now")
	for s in [-1.0, 1.0]:
		var x: float = s * (HALL + WALL * 0.5)
		var from := NEAR_END
		for n in range(FIRST, LAST + 1):
			if side(n) != s:
				continue
			var near := door_z(n) + DOOR_W * 0.5
			_wall(h, x, from, near)
			box(h, "Above", Vector3(WALL, HALL_H - DOOR_H, DOOR_W), Vector3(x, DOOR_H + (HALL_H - DOOR_H) * 0.5, door_z(n)), "time_wall_now", 0.004)
			solid(h, Vector3(WALL, HALL_H - DOOR_H, DOOR_W), Vector3(x, DOOR_H + (HALL_H - DOOR_H) * 0.5, door_z(n)))
			from = door_z(n) - DOOR_W * 0.5
		_wall(h, x, from, FAR_END)
	for n in range(FIRST, LAST + 1):
		hall_door(h, n, n in BUILT)
		# a clock across the hall from each door, each stopped somewhere else
		stopped_clock(h, Vector3(-side(n) * (HALL - 0.03), 2.1, door_z(n)), 90.0 * side(n), (n * 5) % 12 + 0.3, (n * 17) % 60)
	var z := 2.0
	while z > FAR_END + 2.0:
		box(h, "Strip", Vector3(1.2, 0.03, 0.14), Vector3(0, HALL_H - 0.02, z), "time_moon", 0.01)
		z -= 6.0
	for k in 4:
		var light := OmniLight3D.new()
		light.light_color = Color(0.68, 0.78, 0.95)
		light.light_energy = 0.8
		light.omni_range = 16.0
		put(h, light, "Light", Vector3(0, 3.0, -12.0 - 30.0 * k))

func _wall(h: Node3D, x: float, from: float, to: float) -> void:
	if from - to > 0.05:
		block(h, "Wall", Vector3(WALL, HALL_H, from - to), Vector3(x, HALL_H * 0.5, (from + to) * 0.5), "time_wall_now")
		box(h, "Skirting", Vector3(WALL + 0.03, 0.14, from - to), Vector3(x, 0.07, (from + to) * 0.5), "time_wood_old", 0.004)

## Door 061: a small study. Now: a fallen beam across it. Then: whole, with his chair and her drawing on the desk.
func _room_061() -> void:
	var r := time_room(root, 61, StudyRoom.new(), 7.0, 8.0, "bed_study")
	var shelf: Node3D = interactive(r, RoomTap.new(), "Shelf", {"what": "shelf"}, Vector3(1.9, 1.05, -0.45))
	box(shelf, "Gem", Vector3(0.1, 0.18, 0.1), Vector3(0, 0.1, 0), "time_glow", 0.04)
	solid(shelf, Vector3(0.3, 0.3, 0.3), Vector3(0, 0.1, 0))
	box(r, "Ledge", Vector3(0.6, 0.05, 0.3), Vector3(1.9, 1.02, -0.2), "time_steel", 0.006)
	core_stand(r, Vector3(-1.5, 0, -1.9))
	var then: Node3D = r.get_node("Past")
	var now: Node3D = r.get_node("Present")
	# the desk, his chair, a clock, books: whole then
	block(then, "Desk", Vector3(1.8, 0.75, 0.8), Vector3(0, 0.375, -6.8), "time_wood")
	box(then, "Seat", Vector3(0.6, 0.1, 0.6), Vector3(-1.4, 0.48, -6.3), "time_blue", 0.04)
	box(then, "Back", Vector3(0.6, 0.8, 0.12), Vector3(-1.4, 0.92, -6.6), "time_blue", 0.04)
	box(then, "Stem", Vector3(0.1, 0.48, 0.1), Vector3(-1.4, 0.22, -6.3), "time_wood", 0.02)
	stopped_clock(then, Vector3(0, 2.3, -7.93), 0.0, 7.2, 10, 0.34)
	for i in 9:
		box(then, "Book", Vector3(0.09, 0.36 + 0.05 * (i % 3), 0.22), Vector3(2.2 + 0.11 * i, 1.4, -7.82), ["time_red", "time_green", "time_blue"][i % 3], 0.008)
	box(then, "BookShelf", Vector3(1.2, 0.05, 0.26), Vector3(2.65, 1.2, -7.82), "time_wood", 0.006)
	var drawing: Node3D = interactive(then, RoomTap.new(), "Drawing", {"what": "drawing"}, Vector3(0.25, 0.76, -6.7))
	box(drawing, "Page", Vector3(0.42, 0.006, 0.3), Vector3.ZERO, "time_white", 0.001)
	for x in [-0.08, 0.08]:
		rod(drawing, "Body", Vector3(x, 0.006, -0.02), Vector3(x, 0.006, 0.08 - x * 0.4), 0.006, "time_blue", 6)
		rod(drawing, "Head", Vector3(x, 0.002, -0.06), Vector3(x, 0.01, -0.06), 0.025, "time_blue", 10)
	solid(drawing, Vector3(0.46, 0.06, 0.34), Vector3(0, 0.02, 0))
	# now: the beam down across the room, rubble under it, the desk on its side far back
	box(now, "Beam", Vector3(7.2, 0.3, 0.34), Vector3(0, 1.0, -4.0), "time_wood_old", 0.03, Vector3(0, 4, 9))
	for i in 11:
		var x := -3.2 + 0.64 * i
		box(now, "Rubble", Vector3(0.66, 0.3 + 0.18 * (i % 3), 0.5), Vector3(x, 0.15 + 0.09 * (i % 3), -4.0 + 0.12 * (i % 2)), "time_wall_now", 0.06, Vector3(0, i * 23, (i % 3) * 6))
	solid(now, Vector3(7.0, 2.0, 0.55), Vector3(0, 1.0, -4.0))
	box(now, "FallenDesk", Vector3(0.8, 0.5, 1.6), Vector3(0.6, 0.25, -6.9), "time_wood_old", 0.03, Vector3(0, 25, 8))

## Door 062: a long kitchen with a broken floor. The gaps are not in the same places now and then.
func _room_062() -> void:
	var r := time_room(root, 62, FloorRoom.new(), 5.4, 12.0, "bed_floor")
	for i in TwoFloors.STANDS.size():
		var at := FloorRoom.cell_centre(TwoFloors.STANDS[i])
		core_stand(r, Vector3(signf(at.x) * 2.55, 0, at.z), "Core%d" % i, "core%d" % i)
	for half in [["Present", false, "time_wood_old"], ["Past", true, "time_wood"]]:
		var g: Node3D = r.get_node(half[0])
		var gaps := group(g, "Gaps", Vector3.ZERO)
		for y in TwoFloors.ROWS.size():
			for x in TwoFloors.COLS:
				var cell := Vector2i(x, y)
				var at := FloorRoom.cell_centre(cell)
				if TwoFloors.floor_at(cell, half[1]):
					var stand := cell in TwoFloors.STANDS
					box(g, "Tile", Vector3(0.94, 0.014, 0.94), at + Vector3(0, 0.006, 0), "time_moon" if stand else half[2], 0.004)
					if not stand:
						for k in [-0.16, 0.16]:
							box(g, "Seam", Vector3(0.012, 0.004, 0.92), at + Vector3(k, 0.015, 0), "time_dark", 0.001)
				else:
					box(gaps, "Hole", Vector3(1.0, 0.006, 1.0), at + Vector3(0, 0.003, 0), "time_dark", 0.001)
					solid(gaps, Vector3(1.0, 0.5, 1.0), at + Vector3(0, 0.25, 0))
		# the kitchen at the far end
		var wood: String = half[2]
		block(g, "Counter", Vector3(3.6, 0.9, 0.55), Vector3(0, 0.45, -11.7), wood)
		box(g, "Top", Vector3(3.7, 0.06, 0.62), Vector3(0, 0.93, -11.69), "time_steel", 0.01)
		lathe(group(g, "Kettle", Vector3(-1.1 if half[1] else -0.3, 0.96, -11.65)), "Pot",
			[Vector2(0.001, 0.0), Vector2(0.14, 0.01), Vector2(0.15, 0.12), Vector2(0.06, 0.2), Vector2(0.001, 0.22)], "time_red" if half[1] else "time_steel")
		for i in 3:
			box(g, "Cupboard", Vector3(0.8, 0.7, 0.3), Vector3(-1.2 + 1.2 * i, 2.2, -11.82), "time_green" if half[1] else "time_wood_old", 0.02)
	stopped_clock(r.get_node("Past"), Vector3(1.9, 2.2, -11.93), 0.0, 7.2, 10, 0.26)
