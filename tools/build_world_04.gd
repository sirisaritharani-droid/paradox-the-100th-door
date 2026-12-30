extends TimeKit
## Builds scenes/worlds/world_04_timeline/timeline.tscn.
## Run:  timeout 120 godot --headless res://tools/build_world_04.tscn
## It OVERWRITES that scene. Once you start moving things by hand in the editor, stop running it.
## It does not touch Worlds 1 to 3: it only writes the time materials, the prison ones it shares, and timeline.tscn.

const BUILT := [61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80]          ## the doors that open: each has a room behind it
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
	_room_063()
	_room_064()
	_room_065()
	_room_066()
	_room_067()
	_room_068()
	_room_069()
	_room_070()
	_room_071()
	_room_072()
	_room_073()
	_room_074()
	_room_075()
	_room_076()
	_room_077()
	_room_078()
	_room_079()
	_room_080()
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

## Door 063: a sill garden. Plant bean seeds then, and climb what has grown now.
func _room_063() -> void:
	var r := time_room(root, 63, PotRoom.new(), 7.0, 7.0, "bed_garden")
	core_stand(r, Vector3(-2.7, 0, -1.3))
	var then: Node3D = r.get_node("Past")
	var now: Node3D = r.get_node("Present")
	var shelf := group(r, "Shelf", Vector3.ZERO)
	box(shelf, "Board", Vector3(0.7, 0.07, 1.0), Vector3(3.1, 2.05, -5.0), "time_steel", 0.01)
	for z in [-4.6, -5.4]:
		box(shelf, "Bracket", Vector3(0.3, 0.3, 0.05), Vector3(3.3, 1.88, z), "time_steel", 0.01)
	for i in 4:
		var x := -1.8 + 1.2 * i
		var rise: float = BeanPots.BASES[i] * BeanPots.STEP
		for k in BeanPots.BASES[i]:
			block(r, "Crate", Vector3(0.62, BeanPots.STEP - 0.01, 0.62), Vector3(x, BeanPots.STEP * (k + 0.5), -5.0), "time_wood_old")
		var pot: Node3D = interactive(then, RoomTap.new(), "Pot%d" % i, {"what": "pot%d" % i}, Vector3(x, rise, -5.0))
		var shape := [Vector2(0.001, 0.0), Vector2(0.17, 0.01), Vector2(0.23, BeanPots.POT), Vector2(0.19, BeanPots.POT), Vector2(0.001, BeanPots.POT - 0.04)]
		lathe(pot, "Clay", shape, "time_rose")
		solid(pot, Vector3(0.5, BeanPots.POT + 0.2, 0.5), Vector3(0, BeanPots.POT * 0.5 + 0.1, 0))
		lathe(group(now, "OldPot%d" % i, Vector3(x, rise, -5.0)), "Clay", shape, "time_wood_old")
		var vine := group(now, "Vine%d" % i, Vector3(x, rise + BeanPots.POT, -5.0))
		for s in range(1, 4):
			var sprout := group(pot, "Sprout%d" % s, Vector3(0, BeanPots.POT, 0))
			_leaves(sprout, s, 0.06)
			var v := group(vine, "V%d" % s, Vector3.ZERO)
			var h: float = s * BeanPots.STEP
			rod(v, "Stem", Vector3(0, -0.04, 0), Vector3(0, h, 0), 0.035, "time_green", 8)
			lathe(group(v, "Top", Vector3(0, h - 0.05, 0)), "Leaf", [Vector2(0.001, 0.0), Vector2(0.34, 0.03), Vector2(0.001, 0.05)], "time_green")
			for k in s * 2:
				var side_x := 0.11 if k % 2 == 0 else -0.11
				box(v, "Leaf", Vector3(0.18, 0.02, 0.1), Vector3(side_x, 0.08 + k * 0.14, 0), "time_green", 0.008, Vector3(0, k * 40, side_x * 180))
	for s in range(1, 4):
		var dish: Node3D = interactive(then, RoomTap.new(), "Seed%d" % s, {"what": "seed%d" % s}, Vector3(-2.0 + s, 0, -2.8))
		rod(dish, "Leg", Vector3(0, 0, 0), Vector3(0, 0.62, 0), 0.04, "time_wood", 8)
		lathe(group(dish, "Bowl", Vector3(0, 0.62, 0)), "Dish", [Vector2(0.001, 0.0), Vector2(0.2, 0.03), Vector2(0.22, 0.07), Vector2(0.001, 0.05)], "time_white")
		box(dish, "Bean", Vector3(0.11, 0.06, 0.07), Vector3(0, 0.71, 0.08), "time_wood", 0.028)
		# the picture on its card: how many leaves it grows
		box(dish, "Card", Vector3(0.34, 0.3, 0.02), Vector3(0, 0.95, -0.12), "time_white", 0.004)
		rod(dish, "Drawn", Vector3(0, 0.83, -0.105), Vector3(0, 1.06, -0.105), 0.008, "time_green", 6)
		for k in s:
			var lx := 0.055 if k % 2 == 0 else -0.055
			box(dish, "DrawnLeaf", Vector3(0.1, 0.045, 0.006), Vector3(lx, 0.88 + 0.07 * k, -0.105), "time_green", 0.002, Vector3(0, 0, lx * 500))
		solid(dish, Vector3(0.48, 1.1, 0.4), Vector3(0, 0.55, 0))
	var again: Node3D = interactive(then, RoomTap.new(), "Again", {"what": "again"}, Vector3(2.7, 0, -2.8))
	rod(again, "Handle", Vector3(0, 0.0, 0), Vector3(0, 0.8, 0), 0.03, "time_wood", 8)
	box(again, "Grip", Vector3(0.22, 0.05, 0.05), Vector3(0, 0.82, 0), "time_wood", 0.02)
	box(again, "Blade", Vector3(0.24, 0.28, 0.03), Vector3(0, 0.14, 0), "time_steel", 0.01)
	solid(again, Vector3(0.34, 0.9, 0.3), Vector3(0, 0.45, 0))
	var peg: Node3D = interactive(now, RoomTap.new(), "Peg", {"what": "peg"}, Vector3(2.9, 2.09, -5.0))
	_peg(peg)
	solid(peg, Vector3(0.3, 0.3, 0.4), Vector3(0, 0.12, 0))
	_peg(group(then, "PegThen", Vector3(2.9, 2.09, -5.0)))
	box(then, "Window", Vector3(3.2, 1.3, 0.02), Vector3(0, 2.4, -6.95), "time_moon", 0.004)
	for x in [-1.6, 0.0, 1.6]:
		box(then, "Frame", Vector3(0.07, 1.4, 0.06), Vector3(x, 2.4, -6.93), "time_wood", 0.006)

## A little plant with `count` leaves on it.
func _leaves(at: Node, count: int, step: float) -> void:
	rod(at, "Shoot", Vector3.ZERO, Vector3(0, 0.08 + count * step, 0), 0.012, "time_green", 6)
	for k in count:
		var x := 0.06 if k % 2 == 0 else -0.06
		box(at, "Leaf", Vector3(0.11, 0.015, 0.07), Vector3(x, 0.07 + k * step, 0), "time_green", 0.006, Vector3(0, 0, x * 450))

func _peg(at: Node) -> void:
	rod(at, "Shank", Vector3(0, 0.05, -0.14), Vector3(0, 0.05, 0.1), 0.022, "time_white", 8)
	box(at, "Bow", Vector3(0.05, 0.14, 0.09), Vector3(0, 0.08, 0.14), "time_white", 0.03)
	box(at, "Tooth", Vector3(0.03, 0.09, 0.03), Vector3(0, 0.02, -0.12), "time_white", 0.006)

## Door 064: a dim corridor and someone standing very still in it.
func _room_064() -> void:
	var r := time_room(root, 64, StillRoom.new(), 6.0, 14.0, "bed_still")
	(r.get_node("Present/Light") as OmniLight3D).light_energy = 1.3
	core_stand(r, Vector3(-2.6, 0, -1.6), "Core0", "core0")
	core_stand(r, Vector3(2.6, 0, -8.6), "Core1", "core1")
	# the far doorway
	for k in [-1.0, 1.0]:
		solid(r, Vector3(2.3, 3.6, 0.2), Vector3(k * 1.85, 1.8, -12.1))
		box(r, "Partition", Vector3(2.3, 3.6, 0.2), Vector3(k * 1.85, 1.8, -12.1), "time_wood_old", 0.02)
		box(r, "Post", Vector3(0.12, 2.6, 0.26), Vector3(k * 0.76, 1.3, -12.1), "time_steel", 0.02)
	box(r, "Head", Vector3(1.4, 1.0, 0.2), Vector3(0, 3.1, -12.1), "time_wood_old", 0.02)
	var far := group(r, "FarDoor", Vector3(0, 0, -12.1))
	box(far, "Slab", Vector3(1.4, 2.6, 0.08), Vector3(0, 1.3, 0), "time_blue", 0.02)
	box(far, "Knob", Vector3(0.07, 0.07, 0.07), Vector3(0.5, 1.05, 0.08), "time_steel", 0.03)
	solid(far, Vector3(1.4, 2.6, 0.2), Vector3(0, 1.3, 0))
	# side doors that stay shut, so the corridor has somewhere to stand in
	for half in ["Present", "Past"]:
		var g: Node3D = r.get_node(half)
		var wood := "time_wood_old" if half == "Present" else "time_wood"
		for z in [-4.0, -7.0, -10.0]:
			for k in [-1.0, 1.0]:
				box(g, "SideDoor", Vector3(0.06, 2.3, 1.0), Vector3(k * 2.93, 1.15, z), wood, 0.02)
	var then: Node3D = r.get_node("Past")
	for z in [-3.0, -6.0, -9.0]:
		box(then, "Rug", Vector3(1.6, 0.012, 1.8), Vector3(0, 0.006, z), "time_blue", 0.004)
	var now: Node3D = r.get_node("Present")
	var figure := group(now, "Figure", Vector3(0, 0, -11.6))
	var coat := group(figure, "Coat", Vector3.ZERO)
	lathe(coat, "Body", [Vector2(0.27, 0.22), Vector2(0.22, 0.62), Vector2(0.19, 0.92), Vector2(0.11, 1.03), Vector2(0.07, 1.06)], "raincoat")
	for x in [-1.0, 1.0]:
		lathe(coat, "Sleeve", [Vector2(0.06, -0.45), Vector2(0.055, -0.2), Vector2(0.07, 0.0), Vector2(0.01, 0.05)], "raincoat", Vector3(x * 0.21, 0.93, 0), Vector3(0, 0, x * 7))
	var hood := SphereMesh.new()
	hood.radius = 0.15
	hood.height = 0.32
	mesh(coat, "Hood", hood, "raincoat", Vector3(0, 1.17, 0))
	for m in coat.find_children("*", "MeshInstance3D", true, false):
		m.add_to_group("mara_yellow", true)
	var shade := SphereMesh.new()
	shade.radius = 0.11
	shade.height = 0.23
	mesh(figure, "Shade", shade, "time_dark", Vector3(0, 1.16, 0.07))
	for x in [-0.09, 0.09]:
		rod(figure, "Leg", Vector3(x, 0, 0), Vector3(x, 0.26, 0), 0.05, "time_dark", 8)
	var rabbit: Node3D = interactive(now, RoomTap.new(), "Rabbit", {"what": "rabbit"}, Vector3(0.75, 0, -5.0))
	box(rabbit, "Body", Vector3(0.2, 0.2, 0.24), Vector3(0, 0.11, 0), "time_wood", 0.08)
	box(rabbit, "Skull", Vector3(0.15, 0.14, 0.14), Vector3(0, 0.27, 0.07), "time_wood", 0.06)
	box(rabbit, "Ear", Vector3(0.04, 0.2, 0.03), Vector3(-0.04, 0.42, 0.06), "time_wood", 0.014, Vector3(0, 0, 8))
	box(rabbit, "WornEar", Vector3(0.04, 0.2, 0.03), Vector3(0.05, 0.41, 0.06), "time_white", 0.014, Vector3(0, 0, -14))
	solid(rabbit, Vector3(0.34, 0.55, 0.36), Vector3(0, 0.27, 0.02))

## Door 065: her bedroom. Hide three treasures then, so that they are still here now.
func _room_065() -> void:
	var r := time_room(root, 65, HideRoom.new(), 7.0, 7.0, "bed_hide")
	core_stand(r, Vector3(-2.7, 0, -1.2))
	var then: Node3D = r.get_node("Past")
	var now: Node3D = r.get_node("Present")
	# where each place is, and how big it is (the white pad shows it)
	var spots := [Vector3(-1.6, 0.55, -6.6), Vector3(-3.3, 1.0, -3.6), Vector3(3.0, 0.72, -2.2),
		Vector3(1.6, 1.75, -6.75), Vector3(0.0, 0.02, -4.6), Vector3(1.75, 0.02, -5.2)]
	for p in spots.size():
		var side_len: float = [0.22, 0.36, 0.52][SafePlaces.ROOM[p] - 1]
		var pad: Node3D = interactive(then, RoomTap.new(), "Place%d" % p, {"what": "place%d" % p}, spots[p])
		box(pad, "Pad", Vector3(side_len, 0.02, side_len), Vector3(0, -0.01, 0), "time_white", 0.003)
		solid(pad, Vector3(side_len, 0.06, side_len), Vector3(0, 0, 0))
		box(now, "Pad", Vector3(side_len, 0.02, side_len), spots[p] + Vector3(0, -0.01, 0), "time_steel", 0.003) if p < 3 else null
	for t in 3:
		var home := Vector3(-1.5 + 0.75 * t, 0.62, -2.4)
		var toy: Node3D = interactive(then, RoomTap.new(), "Treasure%d" % t, {"what": "treasure%d" % t}, home)
		_treasure(toy, t)
		var size: Vector3 = [Vector3(0.17, 0.17, 0.17), Vector3(0.3, 0.14, 0.24), Vector3(0.34, 0.5, 0.3)][t]
		solid(toy, size, Vector3(0, size.y * 0.5, 0))
		_treasure(group(now, "Kept%d" % t, home), t)
	block(then, "ToyTable", Vector3(2.0, 0.08, 0.6), Vector3(-0.75, 0.56, -2.4), "time_wood")
	for x in [-1.65, 0.15]:
		box(then, "TableLeg", Vector3(0.08, 0.54, 0.5), Vector3(x, 0.27, -2.4), "time_wood", 0.01)
	box(r, "Ledge", Vector3(0.14, 0.06, 0.66), Vector3(-3.42, 0.95, -3.6), "time_steel", 0.008)
	for k in [-0.33, 0.33]:
		box(r, "NookSide", Vector3(0.14, 0.62, 0.05), Vector3(-3.42, 1.25, -3.6 + k), "time_steel", 0.008)
	box(r, "NookHead", Vector3(0.14, 0.05, 0.71), Vector3(-3.42, 1.57, -3.6), "time_steel", 0.008)
	block(r, "Seat", Vector3(1.6, 0.52, 0.55), Vector3(-1.6, 0.26, -6.7), "time_steel")
	block(r, "Dresser", Vector3(0.4, 0.95, 0.9), Vector3(3.28, 0.47, -2.2), "time_wood_old")
	box(r, "Drawer", Vector3(0.3, 0.06, 0.6), Vector3(3.0, 0.68, -2.2), "time_wood_old", 0.008)
	# then: whole. now: the shelf down, the floor flooded, the bed collapsed
	box(then, "Window", Vector3(1.6, 1.3, 0.02), Vector3(-1.6, 1.9, -6.95), "time_moon", 0.004)
	box(then, "HighShelf", Vector3(0.9, 0.05, 0.36), Vector3(1.6, 1.7, -6.78), "time_wood", 0.006)
	box(then, "Board", Vector3(0.7, 0.012, 0.7), Vector3(0.0, 0.003, -4.6), "time_wood", 0.002)
	block(then, "Bed", Vector3(1.2, 0.3, 2.0), Vector3(2.7, 0.55, -5.2), "time_blue")
	for z in [-4.3, -6.1]:
		box(then, "BedLeg", Vector3(1.2, 0.4, 0.1), Vector3(2.7, 0.2, z), "time_wood", 0.01)
	box(now, "FallenShelf", Vector3(0.9, 0.05, 0.36), Vector3(1.5, 0.22, -6.6), "time_wood_old", 0.006, Vector3(24, 12, 32))
	box(now, "ShelfMark", Vector3(0.9, 0.04, 0.02), Vector3(1.6, 1.7, -6.95), "time_dark", 0.002)
	box(now, "Flood", Vector3(1.1, 0.014, 1.1), Vector3(0.0, 0.006, -4.6), "time_blue", 0.004)
	box(now, "BrokenBoard", Vector3(0.6, 0.04, 0.18), Vector3(0.45, 0.06, -4.2), "time_wood_old", 0.006, Vector3(0, 35, 12))
	block(now, "FallenBed", Vector3(1.2, 0.22, 2.0), Vector3(2.45, 0.11, -5.2), "time_wood_old")
	box(now, "Mattress", Vector3(1.1, 0.14, 1.9), Vector3(2.35, 0.27, -5.2), "time_wall_now", 0.05, Vector3(0, 6, -5))
	var again: Node3D = interactive(then, RoomTap.new(), "Again", {"what": "again"}, Vector3(1.4, 0, -2.4))
	lathe(again, "Basket", [Vector2(0.001, 0.0), Vector2(0.16, 0.01), Vector2(0.22, 0.4), Vector2(0.19, 0.4), Vector2(0.001, 0.08)], "time_wood")
	solid(again, Vector3(0.44, 0.5, 0.44), Vector3(0, 0.25, 0))

## A marble, a book or a bear, standing on its own origin.
func _treasure(at: Node, kind: int) -> void:
	if kind == 0:
		var ball := SphereMesh.new()
		ball.radius = 0.07
		ball.height = 0.14
		mesh(at, "Marble", ball, "time_glow", Vector3(0, 0.07, 0))
	elif kind == 1:
		box(at, "Cover", Vector3(0.28, 0.09, 0.22), Vector3(0, 0.045, 0), "time_red", 0.008)
		box(at, "Pages", Vector3(0.25, 0.06, 0.23), Vector3(0.02, 0.045, 0), "time_white", 0.003)
	else:
		box(at, "Tummy", Vector3(0.26, 0.24, 0.2), Vector3(0, 0.14, 0), "time_rose", 0.09)
		box(at, "Face", Vector3(0.22, 0.2, 0.18), Vector3(0, 0.34, 0), "time_rose", 0.085)
		for x in [-0.09, 0.09]:
			box(at, "Ear", Vector3(0.08, 0.08, 0.05), Vector3(x, 0.45, 0), "time_rose", 0.025)
			box(at, "Foot", Vector3(0.1, 0.08, 0.14), Vector3(x, 0.04, 0.09), "time_rose", 0.035)
		for x in [-0.04, 0.04]:
			box(at, "Dot", Vector3(0.025, 0.025, 0.01), Vector3(x, 0.36, 0.095), "time_dark", 0.004)

## Door 066: a door frame with her height on it.
func _room_066() -> void:
	var r := time_room(root, 66, HeightRoom.new(), 5.0, 6.0, "bed_marks")
	core_stand(r, Vector3(-1.8, 0, -1.5))
	var frame := group(r, "Frame", Vector3(0, 0, -4.2))
	for x in [-0.66, 0.66]:
		box(frame, "Post", Vector3(0.32, 2.35, 0.14), Vector3(x, 1.17, 0), "time_white", 0.012)
		solid(frame, Vector3(0.32, 2.35, 0.14), Vector3(x, 1.17, 0))
	box(frame, "Lintel", Vector3(1.64, 0.2, 0.14), Vector3(0, 2.45, 0), "time_white", 0.012)
	for half in [["Past", "MarksThen"], ["Present", "MarksNow"]]:
		var tap: Node3D = interactive(r.get_node(half[0]), RoomTap.new(), half[1], {"what": "marks"}, Vector3(0.66, 0, -4.1))
		solid(tap, Vector3(0.34, 1.4, 0.04), Vector3(0, 1.2, 0.02))
		for i in 7:
			var y := 0.62 + 0.095 * i
			box(tap, "Pencil", Vector3(0.14 + 0.02 * (i % 2), 0.012, 0.004), Vector3(-0.04, y, -0.026), "time_dark", 0.001)
		if half[0] == "Present":
			for i in 10:
				var y := 1.30 + 0.052 * i
				box(tap, "Crayon", Vector3(0.16 + 0.03 * (i % 3), 0.02, 0.004), Vector3(0.02, y, -0.026), "mara_crayon", 0.001).add_to_group("mara_yellow", true)
	var then: Node3D = r.get_node("Past")
	box(then, "Rug", Vector3(1.8, 0.012, 1.4), Vector3(0, 0.006, -3.0), "time_blue", 0.004)
	block(then, "Stool", Vector3(0.45, 0.4, 0.45), Vector3(1.6, 0.2, -3.6), "time_wood")
	box(then, "Pencil", Vector3(0.02, 0.012, 0.2), Vector3(1.6, 0.41, -3.6), "time_red", 0.005, Vector3(0, 30, 0))
	var now: Node3D = r.get_node("Present")
	box(now, "Stool", Vector3(0.45, 0.4, 0.45), Vector3(1.7, 0.16, -3.5), "time_wood_old", 0.03, Vector3(0, 20, 88))
	box(now, "Crayon", Vector3(0.025, 0.025, 0.16), Vector3(0.8, 0.02, -3.85), "mara_crayon", 0.01, Vector3(0, 55, 0)).add_to_group("mara_yellow", true)

## Door 067: a toy railway on a low table, with one siding.
func _room_067() -> void:
	var r := time_room(root, 67, EngineRoom.new(), 7.0, 6.0, "bed_engine")
	core_stand(r, Vector3(-2.7, 0, -1.2))
	var then: Node3D = r.get_node("Past")
	var now: Node3D = r.get_node("Present")
	for half in [then, now]:
		var wood := "time_wood" if half == then else "time_wood_old"
		block(half, "Table", Vector3(3.4, 0.08, 1.8), Vector3(0, 0.72, -3.55), wood)
		for x in [-1.6, 1.6]:
			for z in [-2.75, -4.35]:
				box(half, "Leg", Vector3(0.1, 0.68, 0.1), Vector3(x, 0.34, z), wood, 0.012)
		for row in 3:
			for k in [-0.09, 0.09]:
				box(half, "Rail", Vector3(3.1, 0.012, 0.018), Vector3(0, 0.766, EngineRoom.spot(row, 0).z + k), "time_steel", 0.002)
	# the old train, left as she left it
	for i in 6:
		_wagon(group(now, "Old%d" % (i + 1), EngineRoom.spot(0, i)), i + 1)
	for i in 6:
		_wagon(group(then, "Car%d" % (i + 1), EngineRoom.spot(2, i)), i + 1)
	var posts := [["Pull", "pull", "PULL IN"], ["Push", "push", "PUSH OUT"], ["Undo", "undo", "UNDO"], ["Again", "again", "AGAIN"]]
	for i in posts.size():
		var tap: Node3D = interactive(then, RoomTap.new(), posts[i][0], {"what": posts[i][1]}, Vector3(-1.05 + 0.7 * i, 0, -2.2))
		rod(tap, "Post", Vector3.ZERO, Vector3(0, 0.8, 0), 0.035, "time_steel", 10)
		box(tap, "Cap", Vector3(0.36, 0.05, 0.18), Vector3(0, 0.82, 0), "time_blue" if i < 2 else "time_dark", 0.015)
		label(tap, posts[i][2], Vector3(0, 0.848, 0), Vector3(-90, 0, 0), 0.075, Color(0.95, 0.97, 1.0))
		solid(tap, Vector3(0.38, 0.9, 0.2), Vector3(0, 0.45, 0))

## One car of the toy train, standing on its wheels at the origin and facing left. 1 engine ... 6 bell.
func _wagon(at: Node, kind: int) -> void:
	var colour: String = ["time_red", "time_white", "time_blue", "time_green", "time_rose", "time_steel"][kind - 1]
	box(at, "Bed", Vector3(0.4, 0.05, 0.22), Vector3(0, 0.055, 0), colour, 0.012)
	for x in [-0.13, 0.13]:
		for z in [-0.1, 0.1]:
			rod(at, "Wheel", Vector3(x, 0.035, z - 0.012), Vector3(x, 0.035, z + 0.012), 0.035, "time_dark", 10)
	match kind:
		1:
			box(at, "Boiler", Vector3(0.24, 0.14, 0.16), Vector3(-0.06, 0.15, 0), "time_red", 0.05)
			box(at, "Cab", Vector3(0.13, 0.2, 0.18), Vector3(0.12, 0.18, 0), "time_red", 0.02)
			rod(at, "Chimney", Vector3(-0.12, 0.2, 0), Vector3(-0.12, 0.34, 0), 0.03, "time_dark", 10)
		2:
			box(at, "Cow", Vector3(0.22, 0.13, 0.12), Vector3(0.02, 0.16, 0), "time_white", 0.04)
			box(at, "CowHead", Vector3(0.1, 0.1, 0.1), Vector3(-0.13, 0.22, 0), "time_white", 0.03)
			for x in [-0.01, 0.08]:
				box(at, "Spot", Vector3(0.06, 0.06, 0.125), Vector3(x, 0.18, 0), "time_dark", 0.02)
			for z in [-0.035, 0.035]:
				box(at, "Horn", Vector3(0.02, 0.06, 0.02), Vector3(-0.13, 0.3, z), "time_dark", 0.006)
		3:
			var moon := SphereMesh.new()
			moon.radius = 0.11
			moon.height = 0.22
			mesh(at, "Moon", moon, "time_moon", Vector3(0, 0.2, 0))
		4:
			rod(at, "Trunk", Vector3(0, 0.07, 0), Vector3(0, 0.14, 0), 0.025, "time_wood", 8)
			lathe(group(at, "Crown", Vector3(0, 0.13, 0)), "Leaves", [Vector2(0.001, 0.0), Vector2(0.13, 0.01), Vector2(0.001, 0.26)], "time_green")
		5:
			box(at, "Fish", Vector3(0.24, 0.13, 0.08), Vector3(-0.03, 0.18, 0), "time_rose", 0.055)
			box(at, "Tail", Vector3(0.09, 0.09, 0.03), Vector3(0.12, 0.18, 0), "time_rose", 0.006, Vector3(0, 0, 45))
			box(at, "Dot", Vector3(0.025, 0.025, 0.085), Vector3(-0.1, 0.2, 0), "time_dark", 0.006)
		6:
			lathe(group(at, "Bell", Vector3(0, 0.08, 0)), "Cup", [Vector2(0.001, 0.0), Vector2(0.12, 0.0), Vector2(0.09, 0.04), Vector2(0.065, 0.16), Vector2(0.001, 0.2)], "time_steel")
			box(at, "Loop", Vector3(0.05, 0.05, 0.025), Vector3(0, 0.3, 0), "time_steel", 0.012)

## Door 068: a bedroom at night, and somebody knocking from inside the wardrobe.
func _room_068() -> void:
	var r := time_room(root, 68, WaitingRoom.new(), 7.0, 8.0, "bed_waiting")
	(r.get_node("Present/Light") as OmniLight3D).light_energy = 1.0
	(r.get_node("Past/Light") as OmniLight3D).light_energy = 0.9
	core_stand(r, Vector3(-2.7, 0, -1.2))
	var then: Node3D = r.get_node("Past")
	var now: Node3D = r.get_node("Present")
	# the wardrobe, the same in both times
	var body := group(r, "Body", Vector3(1.6, 0, -7.55))
	box(body, "Back", Vector3(1.5, 2.3, 0.06), Vector3(0, 1.15, -0.3), "time_wood_old", 0.01)
	for x in [-0.72, 0.72]:
		box(body, "Side", Vector3(0.06, 2.3, 0.66), Vector3(x, 1.15, 0), "time_wood", 0.01)
	box(body, "Top", Vector3(1.6, 0.1, 0.72), Vector3(0, 2.32, 0), "time_wood", 0.02)
	box(body, "Base", Vector3(1.5, 0.12, 0.66), Vector3(0, 0.06, 0), "time_wood", 0.01)
	solid(body, Vector3(1.5, 2.3, 0.6), Vector3(0, 1.15, -0.03))
	for half in [[now, "Door", "knock"], [then, "Shut", ""]]:
		var shut := group(half[0], half[1], Vector3(1.6, 0, -7.2))
		for x in [-0.345, 0.345]:
			box(shut, "Leaf", Vector3(0.68, 2.14, 0.05), Vector3(x, 1.19, 0), "time_wood", 0.012)
			box(shut, "Knob", Vector3(0.05, 0.05, 0.05), Vector3(x * 0.2, 1.15, 0.05), "time_white", 0.022)
	var knock: Node3D = interactive(now, RoomTap.new(), "Knock", {"what": "knock"}, Vector3(1.6, 0, -7.15))
	solid(knock, Vector3(1.4, 2.1, 0.06), Vector3(0, 1.19, 0))
	var open := group(then, "Open", Vector3(1.6, 0, -7.2))
	for k in [-1.0, 1.0]:
		box(open, "Leaf", Vector3(0.05, 2.14, 0.68), Vector3(k * 0.72, 1.19, 0.34), "time_wood", 0.012)
	# scratched on the back board: two strokes, and one by itself
	for x in [-0.22, -0.12, 0.22]:
		box(open, "Scratch", Vector3(0.022, 0.3, 0.006), Vector3(x, 1.3, -0.605), "time_white", 0.002, Vector3(0, 0, 6))
	var inside: Node3D = interactive(then, RoomTap.new(), "Inside", {"what": "inside"}, Vector3(1.6, 0, -7.2))
	solid(inside, Vector3(1.3, 2.0, 0.06), Vector3(0, 1.19, -0.1))
	# then: her bed with the covers thrown back, and the lamp left on. now: the bare frame
	for half in [then, now]:
		var wood := "time_wood" if half == then else "time_wood_old"
		block(half, "Frame", Vector3(1.1, 0.24, 2.0), Vector3(-2.6, 0.24, -6.4), wood)
		for z in [-5.42, -7.38]:
			box(half, "End", Vector3(1.14, 0.75 if z < -6.0 else 0.5, 0.07), Vector3(-2.6, 0.4, z), wood, 0.02)
		block(half, "NightTable", Vector3(0.45, 0.55, 0.45), Vector3(-1.6, 0.275, -7.4), wood)
	box(then, "Mattress", Vector3(1.0, 0.16, 1.9), Vector3(-2.6, 0.44, -6.4), "time_white", 0.06)
	box(then, "Pillow", Vector3(0.6, 0.12, 0.35), Vector3(-2.6, 0.58, -7.05), "time_white", 0.05)
	box(then, "Covers", Vector3(1.08, 0.12, 0.9), Vector3(-2.52, 0.55, -5.85), "time_rose", 0.05, Vector3(0, 14, 0))
	lathe(group(then, "Lamp", Vector3(-1.6, 0.55, -7.4)), "Shade", [Vector2(0.001, 0.0), Vector2(0.06, 0.02), Vector2(0.02, 0.2), Vector2(0.14, 0.22), Vector2(0.08, 0.4), Vector2(0.001, 0.4)], "time_moon")
	for z in [-5.8, -6.2, -6.6, -7.0]:
		box(now, "Slat", Vector3(0.96, 0.03, 0.12), Vector3(-2.6, 0.38, z), "time_dark", 0.004)
	box(now, "Window", Vector3(1.2, 1.1, 0.02), Vector3(-0.9, 2.0, -7.95), "time_dark", 0.004)

## Door 069: the kitchen clock opened out on the wall.
func _room_069() -> void:
	var r := time_room(root, 69, ClockRoom.new(), 6.0, 6.0, "bed_clock")
	core_stand(r, Vector3(2.6, 0, -1.4))
	var then: Node3D = r.get_node("Past")
	var now: Node3D = r.get_node("Present")
	var board: Vector3 = ClockRoom.BOARD
	box(r, "Board", Vector3(2.8, 1.5, 0.04), board + Vector3(0, 0.05, -0.1), "time_dark", 0.01)
	_cog(group(r, "Drive", ClockRoom.on_board(GearTrain.DRIVE)), GearTrain.DRIVE_R, "time_red")
	_cog(group(r, "HandWheel", ClockRoom.on_board(GearTrain.HANDS)), GearTrain.HANDS_R, "time_blue")
	var face_at: Vector3 = board + Vector3(1.02, 0.3, -0.05)
	rod(r, "Shaft", ClockRoom.on_board(GearTrain.HANDS) + Vector3(0, 0, -0.06), face_at + Vector3(0, 0, -0.03), 0.022, "time_steel", 8)
	var face := CylinderMesh.new()
	face.top_radius = 0.3
	face.bottom_radius = 0.3
	face.height = 0.04
	mesh(r, "Face", face, "time_white", face_at, Vector3(90, 0, 0))
	var hands := group(r, "Hands", face_at + Vector3(0, 0, 0.035))
	for hand in [["Hour", 0.16, 0.035, 216.0], ["Minute", 0.25, 0.022, 60.0]]:
		var h := group(hands, hand[0], Vector3.ZERO)
		h.rotation.z = deg_to_rad(-hand[3])
		box(h, "Blade", Vector3(hand[2], hand[1], 0.008), Vector3(0, hand[1] * 0.5 - 0.02, 0), "time_dark", 0.003)
	for p in GearTrain.PEGS.size():
		var where: Vector3 = ClockRoom.on_board(GearTrain.PEGS[p])
		rod(r, "Pin", where + Vector3(0, 0, -0.08), where + Vector3(0, 0, 0.05), 0.024, "time_white", 10)
		var peg: Node3D = interactive(then, RoomTap.new(), "Peg%d" % p, {"what": "peg%d" % p}, where)
		solid(peg, Vector3(0.18, 0.18, 0.08), Vector3(0, 0, -0.03))
	# the gears, on a table by the left wall, the small one nearest the door
	var zs := [-2.9, -3.45, -4.1, -4.95]
	for half in [then, now]:
		var wood := "time_wood" if half == then else "time_wood_old"
		block(half, "GearTable", Vector3(0.85, 0.08, 2.9), Vector3(-2.52, 0.72, -3.95), wood)
		for z in [-2.6, -5.3]:
			box(half, "Leg", Vector3(0.7, 0.68, 0.08), Vector3(-2.52, 0.34, z), wood, 0.012)
	for g in 4:
		var radius: float = GearTrain.RADII[g]
		var home := Vector3(-2.52, 0.8, zs[g])
		var gear: Node3D = interactive(then, RoomTap.new(), "Gear%d" % g, {"what": "gear%d" % g}, home)
		_cog(group(gear, "Turn", Vector3.ZERO), radius, "time_steel")
		solid(gear, Vector3(radius * 1.4, radius * 1.4, 0.1), Vector3.ZERO)
		var copy := group(now, "Copy%d" % g, home)
		_cog(group(copy, "Turn", Vector3.ZERO), radius, "time_wood_old")
	box(then, "Window", Vector3(0.02, 1.2, 1.4), Vector3(2.95, 2.0, -3.6), "time_moon", 0.004)

## A toothed wheel facing +z, its teeth reaching its radius.
func _cog(at: Node, radius: float, material: String) -> void:
	var disc := CylinderMesh.new()
	disc.top_radius = radius - 0.035
	disc.bottom_radius = radius - 0.035
	disc.height = 0.05
	disc.radial_segments = 32
	mesh(at, "Disc", disc, material, Vector3.ZERO, Vector3(90, 0, 0))
	var teeth := int(round(radius * TAU / 0.085))
	for i in teeth:
		var a := TAU * i / teeth
		box(at, "Tooth", Vector3(0.05, 0.036, 0.05), Vector3(cos(a), sin(a), 0) * (radius - 0.025), material, 0.006, Vector3(0, 0, rad_to_deg(a)))
	for k in [0.0, 90.0]:
		box(at, "Spoke", Vector3(radius * 1.3, 0.03, 0.012), Vector3(0, 0, 0.028), "time_dark", 0.003, Vector3(0, 0, k))

## Door 070: a porch in the rain. His raincoat on its hook, and a camera.
func _room_070() -> void:
	var r := time_room(root, 70, PorchRoom.new(), 7.0, 6.0, "bed_porch")
	core_stand(r, Vector3(-2.7, 0, -1.2))
	var then: Node3D = r.get_node("Past")
	var now: Node3D = r.get_node("Present")
	for half in [then, now]:
		var wood := "time_wood" if half == then else "time_wood_old"
		block(half, "Stool", Vector3(0.55, 0.08, 0.55), Vector3(-0.3, 0.6, -3.8), wood)
		for x in [-0.52, -0.08]:
			for z in [-3.58, -4.02]:
				box(half, "Leg", Vector3(0.06, 0.56, 0.06), Vector3(x, 0.28, z), wood, 0.01)
		box(half, "Rail", Vector3(1.0, 0.1, 0.08), Vector3(1.6, 1.78, -5.9), wood, 0.012)
		rod(half, "Hook", Vector3(1.6, 1.76, -5.86), Vector3(1.6, 1.72, -5.72), 0.018, "time_steel", 8)
		box(half, "Window", Vector3(2.0, 1.3, 0.02), Vector3(-1.5, 1.9, -5.95), "time_moon" if half == then else "time_dark", 0.004)
		for x in [-2.5, -1.5, -0.5]:
			box(half, "Frame", Vector3(0.07, 1.4, 0.05), Vector3(x, 1.9, -5.93), wood, 0.008)
	for i in 34:      # the rain, run down the glass
		var x := -2.42 + fmod(i * 0.377, 1.84)
		var y := 1.35 + fmod(i * 0.531, 1.05)
		box(then, "Rain", Vector3(0.008, 0.07 + 0.015 * (i % 4), 0.004), Vector3(x, y, -5.925), "time_white", 0.002, Vector3(0, 0, -7))
	var coat := group(then, "Coat", Vector3(1.6, 0, -5.72))
	lathe(coat, "Body", [Vector2(0.34, 0.6), Vector2(0.27, 1.1), Vector2(0.24, 1.5), Vector2(0.12, 1.64), Vector2(0.02, 1.7)], "raincoat")
	for x in [-1.0, 1.0]:
		lathe(coat, "Sleeve", [Vector2(0.075, -0.68), Vector2(0.07, -0.3), Vector2(0.085, 0.0), Vector2(0.01, 0.06)], "raincoat", Vector3(x * 0.27, 1.48, 0), Vector3(0, 0, x * 6))
	var hood := SphereMesh.new()
	hood.radius = 0.15
	hood.height = 0.26
	mesh(coat, "Hood", hood, "raincoat", Vector3(0, 1.55, 0.1))
	for m in coat.find_children("*", "MeshInstance3D", true, false):
		m.add_to_group("mara_yellow", true)
	var opening := SphereMesh.new()
	opening.radius = 0.095
	opening.height = 0.17
	mesh(coat, "Shade", opening, "time_dark", Vector3(0, 1.54, 0.18))
	coat.scale.z = 0.6
	coat.position.z = -5.66
	var camera: Node3D = interactive(then, RoomTap.new(), "Camera", {"what": "camera"}, Vector3(-0.3, 0.64, -3.8))
	box(camera, "Case", Vector3(0.28, 0.17, 0.12), Vector3(0, 0.09, 0), "time_dark", 0.02)
	rod(camera, "Lens", Vector3(0, 0.09, 0.05), Vector3(0, 0.09, 0.13), 0.055, "time_steel", 16)
	box(camera, "Button", Vector3(0.04, 0.03, 0.04), Vector3(0.09, 0.19, 0), "time_red", 0.008)
	solid(camera, Vector3(0.34, 0.26, 0.24), Vector3(0, 0.12, 0))
	var photo: Node3D = interactive(now, RoomTap.new(), "Photo", {"what": "photo"}, Vector3(-0.3, 0.645, -3.8))
	box(photo, "Paper", Vector3(0.3, 0.006, 0.36), Vector3.ZERO, "time_white", 0.001, Vector3(0, 12, 0))
	box(photo, "Picture", Vector3(0.24, 0.004, 0.25), Vector3(0, 0.004, -0.03), "time_dark", 0.001, Vector3(0, 12, 0))
	# in the picture: one coat, two faces
	var copy := group(photo, "Print", Vector3(0, 0.007, -0.03), 12.0)
	box(copy, "Coat", Vector3(0.12, 0.002, 0.13), Vector3(0, 0, 0.035), "raincoat", 0.0008).add_to_group("mara_yellow", true)
	box(copy, "Hood", Vector3(0.12, 0.002, 0.08), Vector3(0, 0, -0.06), "raincoat", 0.0008).add_to_group("mara_yellow", true)
	for x in [-0.027, 0.027]:
		box(copy, "Face", Vector3(0.038, 0.002, 0.045), Vector3(x, 0.002, -0.058), "time_white", 0.0008)
	solid(photo, Vector3(0.36, 0.08, 0.4), Vector3(0, 0.02, 0))

## Door 071: a low table with a stack of toy plates.
func _room_071() -> void:
	var r := time_room(root, 71, PlateRoom.new(), 6.0, 6.0, "bed_plates")
	core_stand(r, Vector3(-2.4, 0, -1.2))
	var then: Node3D = r.get_node("Past")
	var now: Node3D = r.get_node("Present")
	for half in [then, now]:
		var wood := "time_wood" if half == then else "time_wood_old"
		block(half, "Table", Vector3(1.4, 0.1, 1.2), Vector3(0, PlateRoom.BASE - 0.05, -3.5), wood)
		for x in [-0.6, 0.6]:
			for z in [-3.0, -4.0]:
				box(half, "Leg", Vector3(0.09, PlateRoom.BASE - 0.1, 0.09), Vector3(x, (PlateRoom.BASE - 0.1) * 0.5, z), wood, 0.012)
	var colours := ["time_red", "time_blue", "time_steel", "time_green", "time_rose"]
	for s in range(1, 6):
		var plate: Node3D = interactive(then, RoomTap.new(), "Plate%d" % s, {"what": "plate%d" % s}, PlateRoom.spot(5 - s))
		_plate(plate, s, colours[s - 1])
		solid(plate, Vector3(0.94, PlateRoom.HIGH - 0.005, 0.94), Vector3(0, PlateRoom.HIGH * 0.5, 0))
		_plate(group(now, "Old%d" % s, PlateRoom.spot(5 - s)), s, colours[s - 1])
	_post(then, "Undo", "undo", "UNDO", Vector3(-1.35, 0, -2.3), "time_dark")
	_post(then, "Again", "again", "AGAIN", Vector3(1.35, 0, -2.3), "time_dark")
	# the picture she drew of it: biggest at the bottom, each in its own colour
	box(then, "Paper", Vector3(1.3, 1.1, 0.02), Vector3(0, 2.25, -5.95), "time_white", 0.006)
	for s in range(1, 6):
		box(then, "Drawn", Vector3(0.14 + 0.19 * s, 0.16, 0.01), Vector3(0, 1.83 + 0.18 * (5 - s), -5.935), colours[s - 1], 0.004)

## A toy plate of size 1 to 5, standing on its origin.
func _plate(at: Node, size: int, material: String) -> void:
	var r := 0.14 + 0.064 * size
	var h: float = PlateRoom.HIGH
	lathe(at, "Plate", [Vector2(0.001, 0.0), Vector2(r * 0.7, 0.0), Vector2(r, h - 0.035), Vector2(r, h - 0.01), Vector2(r * 0.78, h - 0.01), Vector2(0.001, h - 0.05)], material)

## A post with a word on its cap.
func _post(at: Node, node_name: String, what: String, word: String, pos: Vector3, cap: String) -> void:
	var tap: Node3D = interactive(at, RoomTap.new(), node_name, {"what": what}, pos)
	rod(tap, "Post", Vector3.ZERO, Vector3(0, 0.8, 0), 0.035, "time_steel", 10)
	box(tap, "Cap", Vector3(0.36, 0.05, 0.18), Vector3(0, 0.82, 0), cap, 0.015)
	label(tap, word, Vector3(0, 0.848, 0), Vector3(-90, 0, 0), 0.075, Color(0.95, 0.97, 1.0))
	solid(tap, Vector3(0.38, 0.9, 0.2), Vector3(0, 0.45, 0))

## Door 072: three jars of paint, an empty one, and a sky to match.
func _room_072() -> void:
	var r := time_room(root, 72, SkyRoom.new(), 6.0, 6.0, "bed_paint")
	core_stand(r, Vector3(-2.4, 0, -1.2))
	var then: Node3D = r.get_node("Past")
	var now: Node3D = r.get_node("Present")
	for half in [then, now]:
		var wood := "time_wood" if half == then else "time_wood_old"
		block(half, "Bench", Vector3(3.0, 0.08, 0.6), Vector3(0, 0.66, -3.7), wood)
		for x in [-1.4, 1.4]:
			box(half, "Leg", Vector3(0.1, 0.62, 0.5), Vector3(x, 0.31, -3.7), wood, 0.012)
	var colours := ["time_blue", "time_white", "time_green"]
	for i in 3:
		var jar: Node3D = interactive(then, RoomTap.new(), "Jar%d" % i, {"what": "jar%d" % i}, Vector3(-1.15 + 0.62 * i, 0.7, -3.7))
		lathe(jar, "Paint", [Vector2(0.001, 0.0), Vector2(0.16, 0.0), Vector2(0.18, 0.28), Vector2(0.001, 0.28)], colours[i])
		lathe(jar, "Rim", [Vector2(0.185, 0.27), Vector2(0.2, 0.33), Vector2(0.17, 0.33), Vector2(0.175, 0.28)], "time_steel")
		rod(jar, "Spoon", Vector3(0.04, 0.26, 0), Vector3(0.19, 0.5, 0), 0.016, "time_wood", 8)
		solid(jar, Vector3(0.42, 0.45, 0.42), Vector3(0, 0.22, 0))
	# the empty jar: four thin walls of glass, so the paint in it shows
	for x in [-0.19, 0.19]:
		for z in [-0.19, 0.19]:
			box(then, "Glass", Vector3(0.018, 0.56, 0.018), Vector3(1.0 + x, 0.98, -3.7 + z), "time_steel", 0.003)
	var liquid := CylinderMesh.new()
	liquid.top_radius = 0.17
	liquid.bottom_radius = 0.17
	liquid.height = 0.52
	var fill := mesh(then, "Liquid", liquid, "time_blue", Vector3(1.0, 0.71 + 0.26, -3.7))
	var stretched := ArrayMesh.new()       # it grows from its foot, so the origin goes to the bottom
	var arrays := liquid.get_mesh_arrays()
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	for i in points.size():
		points[i].y += 0.26
	arrays[Mesh.ARRAY_VERTEX] = points
	stretched.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	fill.mesh = stretched
	fill.position.y = 0.71
	_post(then, "Empty", "empty", "EMPTY", Vector3(1.75, 0, -3.0), "time_dark")
	# the sky she painted, and yours held up beside it
	box(then, "Frame", Vector3(2.5, 1.2, 0.02), Vector3(0, 2.15, -5.96), "time_wood", 0.006)
	for x in [["Sky", -0.6], ["Mine", 0.6]]:
		var card := BoxMesh.new()
		card.size = Vector3(1.1, 1.0, 0.012)
		mesh(then, x[0], card, "time_white", Vector3(x[1], 2.15, -5.94))
	box(now, "Frame", Vector3(2.5, 1.2, 0.02), Vector3(0, 2.15, -5.96), "time_wood_old", 0.006)
	box(now, "FadedSky", Vector3(1.1, 1.0, 0.012), Vector3(-0.6, 2.15, -5.94), "time_wall_now", 0.002)

## Door 073: a long passage of clocks. There is no stand: it swaps by itself.
func _room_073() -> void:
	var r := time_room(root, 73, NightRoom.new(), 6.0, 16.0, "bed_night")
	for half in ["Present", "Past"]:
		var g: Node3D = r.get_node(half)
		(g.get_node("Light") as OmniLight3D).light_energy = 1.1
		for i in 12:
			var side_x := -2.93 if i % 2 == 0 else 2.93
			var z := -2.0 - 1.15 * i
			var clock := group(g, "Clock%d" % i, Vector3(side_x, 1.6 + 0.5 * ((i / 2) % 2), z), 90.0 if side_x < 0 else -90.0)
			_dial(clock, 0.34, "time_white" if half == "Past" else "time_steel", i)
	var last: Node3D = interactive(r, RoomTap.new(), "LastClock", {"what": "clock"}, Vector3(0, 1.55, -15.85))
	_dial(last, 0.75, "time_white", 3)
	solid(last, Vector3(1.5, 1.5, 0.12), Vector3.ZERO)

## A clock face with two hands that can turn.
func _dial(at: Node3D, radius: float, face_material: String, start: int) -> void:
	var rim := CylinderMesh.new()
	rim.top_radius = radius + 0.05
	rim.bottom_radius = radius + 0.05
	rim.height = 0.04
	mesh(at, "Rim", rim, "time_wood_old", Vector3.ZERO, Vector3(90, 0, 0))
	var face := CylinderMesh.new()
	face.top_radius = radius
	face.bottom_radius = radius
	face.height = 0.02
	mesh(at, "Face", face, face_material, Vector3(0, 0, 0.03), Vector3(90, 0, 0))
	for k in 12:
		var a := TAU * k / 12.0
		box(at, "Tick", Vector3(radius * 0.04, radius * 0.12, 0.004), Vector3(sin(a), cos(a), 0) * radius * 0.84 + Vector3(0, 0, 0.042), "time_dark", 0.001, Vector3(0, 0, -30 * k))
	for hand in [["Hour", 0.55, 0.09], ["Minute", 0.82, 0.055]]:
		var h := group(at, hand[0], Vector3(0, 0, 0.05 if hand[0] == "Hour" else 0.058))
		h.rotation.z = -start * (0.9 if hand[0] == "Hour" else 2.3)
		box(h, "Blade", Vector3(radius * hand[2], radius * hand[1], 0.006), Vector3(0, radius * hand[1] * 0.45, 0), "time_dark", 0.002)

## Door 074: a paper on the wall, her picture beside it, and four potato stamps on a table.
func _room_074() -> void:
	var r := time_room(root, 74, PotatoRoom.new(), 6.0, 6.0, "bed_paint")
	core_stand(r, Vector3(-2.4, 0, -1.2))
	var then: Node3D = r.get_node("Past")
	var now: Node3D = r.get_node("Present")
	for half in [then, now]:
		var wood := "time_wood" if half == then else "time_wood_old"
		block(half, "Table", Vector3(2.6, 0.08, 0.7), Vector3(0, 0.74, -3.5), wood)
		for x in [-1.22, 1.22]:
			box(half, "Leg", Vector3(0.09, 0.7, 0.5), Vector3(x, 0.35, -3.5), wood, 0.012)
	box(r, "Paper", Vector3(1.12, 1.12, 0.02), Vector3(0.55, 1.75, -5.96), "time_white", 0.006)
	box(r, "Theirs", Vector3(0.82, 0.82, 0.02), Vector3(-1.05, 1.75, -5.96), "time_white", 0.006)
	label(r, "MAKE THIS", Vector3(-1.05, 2.3, -5.94), Vector3.ZERO, 0.11, Color(0.9, 0.93, 1.0))
	var want := PotatoPrints.paint(PotatoPrints.ANSWER)
	for cell in 16:
		var at := Vector3(cell % 4 - 1.5, 1.5 - cell / 4, 0.0)
		var square := BoxMesh.new()
		square.size = Vector3(0.25, 0.25, 0.008)
		mesh(r, "Cell%d" % cell, square, "time_white", Vector3(0.55, 1.75, -5.944) + at * 0.255)
		if want[cell] >= 0:
			var small := BoxMesh.new()
			small.size = Vector3(0.18, 0.18, 0.008)
			mesh(r, "Want%d" % cell, small, "time_white", Vector3(-1.05, 1.75, -5.944) + at * 0.185).material_override = PotatoRoom.ink(want[cell])
	for s in 4:
		var x: float = -0.93 + 0.62 * s
		var stamp: Node3D = interactive(then, RoomTap.new(), "Stamp%d" % s, {"what": "stamp%d" % s}, Vector3(x, 0.78, -3.5))
		lathe(stamp, "Potato", [Vector2(0.001, 0.0), Vector2(0.085, 0.01), Vector2(0.11, 0.07), Vector2(0.09, 0.13), Vector2(0.001, 0.15)], "time_wood")
		# the card above it shows which squares it covers
		var card := group(stamp, "Card", Vector3(0, 0.38, -0.08))
		card.rotation_degrees.x = -18.0
		box(card, "Back", Vector3(0.38, 0.38, 0.015), Vector3.ZERO, "time_dark", 0.004)
		for cell in 16:
			var tile := BoxMesh.new()
			tile.size = Vector3(0.075, 0.075, 0.008)
			var part := mesh(card, "Tile%d" % cell, tile, "time_steel", Vector3((cell % 4 - 1.5) * 0.085, (1.5 - cell / 4) * 0.085, 0.012))
			if PotatoPrints.covers(s, cell):
				part.material_override = PotatoRoom.ink(s)
		solid(stamp, Vector3(0.44, 0.6, 0.28), Vector3(0, 0.3, -0.03))
	_post(then, "Undo", "undo", "UNDO", Vector3(-1.8, 0, -2.6), "time_dark")
	_post(then, "Again", "again", "AGAIN", Vector3(1.8, 0, -2.6), "time_dark")

## Door 075: a long paper on the left wall, one figure for each year.
func _room_075() -> void:
	var r := time_room(root, 75, DrawingRoom.new(), 6.0, 12.0, "bed_paint")
	core_stand(r, Vector3(2.4, 0, -1.2))
	var then: Node3D = r.get_node("Past")
	var now: Node3D = r.get_node("Present")
	for half in [then, now]:
		var past: bool = half == then
		(half.get_node("Light") as OmniLight3D).light_energy = 1.3
		var count := 7 if past else 11
		var last := -2.2 - 0.8 * (count - 1)
		box(half, "Paper", Vector3(0.02, 1.3, 2.7 - 2.2 - last), Vector3(-2.95, 1.5, (-1.7 + last - 0.5) * 0.5), "time_white", 0.004)
		for i in count:
			_person(group(half, "Figure%d" % i, Vector3(-2.93, 0.98, -2.2 - 0.8 * i), 90.0), i, i == 10)
		var side: String = "Then" if past else "Now"
		var tap: Node3D = interactive(half, RoomTap.new(), "End" + side, {"what": "end_" + side.to_lower()}, Vector3(-2.9, 1.5, last))
		solid(tap, Vector3(0.1, 1.2, 0.72), Vector3.ZERO)
		var said := group(half, "Said" + side, Vector3(-2.93, 2.32, last), 90.0)
		label(said, "The paper stops here." if past else "It goes on past seven.", Vector3.ZERO, Vector3.ZERO, 0.09, Color(0.95, 0.96, 1.0))

## One drawn person, standing on the group's origin, facing out of the wall. Taller each year; the coat does not grow as fast.
func _person(g: Node3D, i: int, grown: bool) -> void:
	var h := 0.36 + 0.055 * i
	var coat := h * (0.46 - 0.016 * i)
	var shoulder := h * 0.7
	for x in [-1.0, 1.0]:
		box(g, "Leg", Vector3(0.018, shoulder - coat * 0.5, 0.004), Vector3(x * 0.035, (shoulder - coat * 0.5) * 0.5, 0), "time_dark", 0.001)
	box(g, "Coat", Vector3(0.11 + 0.006 * i, coat, 0.006), Vector3(0, shoulder - coat * 0.5, 0.002), "mara_crayon", 0.002).add_to_group("mara_yellow", true)
	var head := CylinderMesh.new()
	head.top_radius = 0.055 + 0.002 * i
	head.bottom_radius = head.top_radius
	head.height = 0.006
	mesh(g, "Head", head, "time_dark", Vector3(0, shoulder + head.top_radius + 0.012, 0), Vector3(90, 0, 0))
	for x in [-1.0, 1.0]:
		if not (grown and x > 0):
			box(g, "Arm", Vector3(0.014, h * 0.3, 0.004), Vector3(x * (0.085 + 0.004 * i), shoulder - h * 0.15, 0), "time_dark", 0.001, Vector3(0, 0, x * 16))
	if grown:       # holding a rabbit by one ear
		box(g, "Arm", Vector3(0.22, 0.016, 0.004), Vector3(0.17, shoulder - 0.03, 0), "time_dark", 0.001)
		box(g, "Ear", Vector3(0.022, 0.14, 0.006), Vector3(0.28, shoulder - 0.1, 0.002), "time_wood", 0.006)
		box(g, "OtherEar", Vector3(0.022, 0.11, 0.006), Vector3(0.33, shoulder - 0.13, 0.002), "time_wood", 0.006, Vector3(0, 0, -30))
		box(g, "Rabbit", Vector3(0.09, 0.14, 0.008), Vector3(0.28, shoulder - 0.23, 0.002), "time_wood", 0.035)

## Door 076: ten buttons on a table, and three posts to take them with.
func _room_076() -> void:
	var r := time_room(root, 76, ButtonRoom.new(), 6.0, 6.0, "bed_plates")
	core_stand(r, Vector3(-2.4, 0, -1.2))
	var then: Node3D = r.get_node("Past")
	var now: Node3D = r.get_node("Present")
	for half in [then, now]:
		var wood := "time_wood" if half == then else "time_wood_old"
		block(half, "Table", Vector3(2.3, 0.08, 0.6), Vector3(0, 0.66, -3.4), wood)
		for x in [-1.05, 1.05]:
			box(half, "Leg", Vector3(0.09, 0.62, 0.4), Vector3(x, 0.31, -3.4), wood, 0.012)
	var colours := ["time_red", "time_blue", "time_green", "time_rose", "time_white"]
	var disc := [Vector2(0.001, 0.0), Vector2(0.075, 0.0), Vector2(0.082, 0.02), Vector2(0.068, 0.04), Vector2(0.001, 0.028)]
	for i in 10:
		var b := group(then, "Button%d" % i, Vector3(-0.945 + 0.21 * i, 0.705, -3.4))
		lathe(b, "Disc", disc, colours[i % 5])
		for x in [-0.018, 0.018]:
			box(b, "Hole", Vector3(0.014, 0.002, 0.014), Vector3(x, 0.033, 0), "time_dark", 0.0005)
	lathe(now, "LeftOver", disc, "time_steel", Vector3(0.95, 0.705, -3.3))
	for n in [1, 2, 3]:
		_post(then, "Take%d" % n, "take%d" % n, "TAKE %d" % n, Vector3(-0.62 + 0.62 * (n - 1), 0, -2.45), "time_dark")
	_post(then, "Again", "again", "AGAIN", Vector3(1.6, 0, -2.6), "time_dark")
	label(then, "Take the last one and you lose.", Vector3(0, 1.85, -5.94), Vector3.ZERO, 0.16, Color(0.95, 0.96, 1.0))
	then.get_child(then.get_child_count() - 1).name = "Said"

## Door 077: a short passage with one door at the end, and the same word from behind it in both times.
func _room_077() -> void:
	var r := time_room(root, 77, CallingDoorRoom.new(), 6.0, 10.0, "bed_night")
	core_stand(r, Vector3(-2.4, 0, -1.2))
	var voice := AudioStreamPlayer3D.new()
	voice.unit_size = 6.0
	put(r, voice, "Call", Vector3(0, 1.4, -9.8))
	for half in [r.get_node("Past"), r.get_node("Present")]:
		var past: bool = half.name == "Past"
		var side: String = "Then" if past else "Now"
		var wood := "time_wood" if past else "time_wood_old"
		(half.get_node("Light") as OmniLight3D).light_energy = 1.0
		# the dark behind the door, and the little recorder left there
		box(half, "Dark", Vector3(1.22, 2.3, 0.04), Vector3(0, 1.15, -9.94), "time_dark", 0.001)
		box(half, "Recorder", Vector3(0.42, 0.24, 0.12), Vector3(0, 0.92, -9.91), "time_steel", 0.02)
		for x in [-0.1, 0.1]:
			rod(half, "Reel", Vector3(x, 0.94, -9.85), Vector3(x, 0.94, -9.83), 0.065, "time_dark", 14)
		box(half, "Label", Vector3(0.24, 0.05, 0.004), Vector3(0, 0.84, -9.846), "time_white", 0.001)
		box(half, "Shelf", Vector3(0.7, 0.04, 0.16), Vector3(0, 0.78, -9.9), wood, 0.006)
		for x in [-0.67, 0.67]:
			box(half, "Jamb", Vector3(0.12, 2.42, 0.14), Vector3(x, 1.21, -9.93), wood, 0.01)
		box(half, "Lintel", Vector3(1.46, 0.12, 0.14), Vector3(0, 2.36, -9.93), wood, 0.01)
		var swing := group(half, "Swing" + side, Vector3(-0.61, 0, -9.82))
		box(swing, "Leaf", Vector3(1.22, 2.3, 0.06), Vector3(0.61, 1.15, 0), wood, 0.008)
		box(swing, "Panel", Vector3(0.8, 0.8, 0.02), Vector3(0.61, 1.6, 0.035), "time_wood_old" if past else "time_wood", 0.006)
		box(swing, "Knob", Vector3(0.06, 0.06, 0.06), Vector3(1.08, 1.05, 0.06), "time_steel", 0.028)
		var tap: Node3D = interactive(half, RoomTap.new(), "Door" + side, {"what": "door_" + side.to_lower()}, Vector3(0, 1.15, -9.72))
		solid(tap, Vector3(1.22, 2.3, 0.08), Vector3.ZERO)

## Door 078: a shed floor with three crates, three marks, and posts to push with.
func _room_078() -> void:
	var r := time_room(root, 78, ShedRoom.new(), 6.0, 6.0, "bed_plates")
	core_stand(r, Vector3(-2.4, 0, -1.0))
	var then: Node3D = r.get_node("Past")
	var now: Node3D = r.get_node("Present")
	var c: float = ShedRoom.CELL
	for half in [then, now]:
		var past: bool = half == then
		var wood := "time_wood" if past else "time_wood_old"
		for x in [-2.5 * c, 2.5 * c]:     # the rail round the floor, low enough to see and tap over
			block(half, "Rail", Vector3(0.08, 0.16, 5 * c + 0.08), Vector3(x, 0.08, ShedRoom.spot(Vector2i(2, 2)).z), wood)
		for row in [-0.5, 4.5]:
			block(half, "Rail", Vector3(5 * c - 0.08, 0.16, 0.08), Vector3(0, 0.08, -5.0 + row * c), wood)
		for square: Vector2i in CratePush.BLOCKS:
			box(half, "Block", Vector3(0.5, 0.3, 0.5), ShedRoom.spot(square) + Vector3.UP * 0.15, "time_steel", 0.02)
		for square: Vector2i in CratePush.MARKS:
			box(half, "Mark", Vector3(0.48, 0.012, 0.48), ShedRoom.spot(square) + Vector3.UP * 0.006, "time_red", 0.002)
		# the back wall of the shed: whole then, broken open now
		for i in 9:
			if past or i < 3 or i > 5:
				box(half, "Plank", Vector3(0.32, 1.9 if past else 1.5 + 0.12 * (i % 3), 0.05), Vector3(-1.36 + 0.34 * i, 0.95 if past else 0.75 + 0.06 * (i % 3), -5.9), wood, 0.012)
			else:
				box(half, "Fallen", Vector3(0.32, 0.06, 0.7), Vector3(-1.36 + 0.34 * i, 0.04, -5.6), wood, 0.012, Vector3(0, -20 + 17 * (i - 3), 0))
	for i in 3:
		var crate: Node3D = interactive(then, RoomTap.new(), "Crate%d" % i, {"what": "crate%d" % i}, ShedRoom.spot(CratePush.START[i]))
		_crate(crate, "time_wood")
		var ring := box(crate, "Ring", Vector3(0.5, 0.05, 0.5), Vector3(0, 0.45, 0), "time_blue", 0.01)
		ring.visible = false
		solid(crate, Vector3(0.44, 0.46, 0.44), Vector3(0, 0.23, 0))
		_crate(group(now, "Old%d" % i, ShedRoom.spot(CratePush.START[i])), "time_wood_old")
	var x := -0.9
	for way in ["left", "away", "near", "right"]:
		_post(then, String(way).capitalize(), way, String(way).to_upper(), Vector3(x, 0, -1.9), "time_dark")
		x += 0.6
	_post(then, "Undo", "undo", "UNDO", Vector3(-2.0, 0, -2.6), "time_dark")
	_post(then, "Again", "again", "AGAIN", Vector3(2.0, 0, -2.6), "time_dark")

func _crate(at: Node, wood: String) -> void:
	box(at, "Box", Vector3(0.44, 0.42, 0.44), Vector3(0, 0.21, 0), wood, 0.02)
	for y in [0.08, 0.34]:
		box(at, "Band", Vector3(0.455, 0.05, 0.455), Vector3(0, y, 0), "time_dark", 0.006)

## Door 079: a chair and two hooks by the wall.
func _room_079() -> void:
	var r := time_room(root, 79, HookRoom.new(), 6.0, 6.0, "bed_night")
	core_stand(r, Vector3(-2.4, 0, -1.2))
	var then: Node3D = r.get_node("Past")
	var now: Node3D = r.get_node("Present")
	for half in [then, now]:
		var past: bool = half == then
		var wood := "time_wood" if past else "time_wood_old"
		(half.get_node("Light") as OmniLight3D).light_energy = 1.2
		box(half, "Board", Vector3(1.8, 0.14, 0.04), Vector3(0.3, 1.72, -5.96), wood, 0.01)
		for hook in [Vector3(-0.25, 0.95, -5.9), Vector3(0.75, 1.72, -5.9)]:
			box(half, "Peg", Vector3(0.05, 0.05, 0.12), hook, "time_steel", 0.012)
		box(half, "LowBoard", Vector3(0.4, 0.12, 0.04), Vector3(-0.25, 0.95, -5.96), wood, 0.01)
		# the chair
		box(half, "Seat", Vector3(0.5, 0.06, 0.48), Vector3(-1.6, 0.48, -4.4), wood, 0.012)
		box(half, "Back", Vector3(0.5, 0.55, 0.06), Vector3(-1.6, 0.78, -4.64), wood, 0.012)
		for x in [-1.81, -1.39]:
			for z in [-4.2, -4.6]:
				box(half, "Leg", Vector3(0.06, 0.46, 0.06), Vector3(x, 0.23, z), wood, 0.008)
	# then: the little coat on the chair, and his own, dark, on the high hook
	var coat: Node3D = interactive(then, RoomTap.new(), "Coat", {"what": "coat"}, Vector3(-1.6, 0.56, -4.4))
	box(coat, "Body", Vector3(0.36, 0.09, 0.34), Vector3.ZERO, "raincoat", 0.04).add_to_group("mara_yellow", true)
	box(coat, "Sleeve", Vector3(0.14, 0.06, 0.3), Vector3(0.22, -0.01, 0.06), "raincoat", 0.028, Vector3(0, 30, 0)).add_to_group("mara_yellow", true)
	solid(coat, Vector3(0.55, 0.24, 0.48), Vector3(0, 0.04, 0))
	_hung(group(then, "HisCoat", Vector3(0.75, 1.72, -5.86)), 1.15, "time_dark", false)
	var hook: Node3D = interactive(then, RoomTap.new(), "Hook", {"what": "hook"}, Vector3(-0.25, 0.95, -5.84))
	solid(hook, Vector3(0.4, 0.3, 0.12), Vector3.ZERO)
	_hung(group(then, "HungCoat", Vector3(-0.25, 0.95, -5.82)), 0.68, "raincoat", true)
	# now: a grown person's coat on the high hook, and the water under it
	var wet: Node3D = interactive(now, RoomTap.new(), "WetCoat", {"what": "wet"}, Vector3(0.75, 1.72, -5.82))
	_hung(wet, 1.1, "raincoat", true)
	solid(wet, Vector3(0.62, 1.0, 0.14), Vector3(0, -0.5, 0))
	for drop in [[0.0, 0.0, 0.3], [0.2, 0.16, 0.14], [-0.22, 0.1, 0.11]]:
		lathe(now, "Puddle", [Vector2(0.001, 0.0), Vector2(drop[2], 0.0), Vector2(drop[2] * 0.9, 0.006), Vector2(0.001, 0.007)], "time_blue", Vector3(0.75 + drop[0], 0.001, -5.6 + drop[1]))
	for i in 5:
		box(now, "Drop", Vector3(0.012, 0.04, 0.012), Vector3(0.56 + 0.1 * i, 0.5 - 0.09 * (i % 3), -5.78), "time_blue", 0.005)

## A coat hanging from a peg at the group's origin.
func _hung(g: Node3D, s: float, material: String, yellow: bool) -> void:
	var parts := [
		box(g, "Hood", Vector3(0.22, 0.2, 0.09) * s, Vector3(0, -0.08, 0) * s, material, 0.04 * s),
		box(g, "Body", Vector3(0.4, 0.62, 0.08) * s, Vector3(0, -0.47, 0) * s, material, 0.035 * s),
		box(g, "Hem", Vector3(0.48, 0.14, 0.085) * s, Vector3(0, -0.76, 0) * s, material, 0.03 * s)]
	for x in [-1.0, 1.0]:
		parts.append(box(g, "Sleeve", Vector3(0.12, 0.5, 0.07) * s, Vector3(x * 0.25, -0.44, 0) * s, material, 0.03 * s, Vector3(0, 0, x * 9)))
	if yellow:
		for p: Node in parts:
			p.add_to_group("mara_yellow", true)

## Door 080: the Timekeeper's room. A crossing, a sill garden, a clock to drive, and the middle of the great face.
func _room_080() -> void:
	var r := time_room(root, 80, KeeperRoom.new(), 9.0, 18.0, "bed_keeper")
	var then: Node3D = r.get_node("Past")
	var now: Node3D = r.get_node("Present")
	for half in [then, now]:
		(half.get_node("Light") as OmniLight3D).omni_range = 16.0
		(half.get_node("Light") as OmniLight3D).light_energy = 1.3
	var mid := OmniLight3D.new()
	mid.omni_range = 9.0
	mid.light_energy = 0.7
	mid.light_color = Color(0.85, 0.9, 1.0)
	put(r, mid, "FarLight", Vector3(0, 2.6, -13.0))
	# the great face, and its one long hand
	var her: Vector3 = KeeperRoom.HER
	for k in 12:
		var a := TAU * k / 12.0
		box(r, "Hour", Vector3(0.12, 0.006, 0.7 if k % 3 == 0 else 0.4), her + Vector3(sin(a) * 3.9, 0.02, -cos(a) * 3.9), "time_white", 0.002, Vector3(0, -30 * k, 0))
	var hand := group(r, "Hand", her + Vector3(0, 0.03, 0))
	box(hand, "Blade", Vector3(0.14, 0.012, 3.6), Vector3(0, 0, -1.6), "time_white", 0.004)
	box(hand, "Tail", Vector3(0.22, 0.012, 0.7), Vector3(0, 0, 0.4), "time_white", 0.004)
	lathe(r, "Boss", [Vector2(0.001, 0.0), Vector2(0.2, 0.01), Vector2(0.16, 0.04), Vector2(0.001, 0.05)], "time_steel", her)
	_keeper_floor(r, then, now)
	_keeper_vines(r, then, now)
	_keeper_gears(r, then, now)
	_keeper_reveal(r)
	# the way out, in the right wall
	var door := group(r, "ExitDoor", Vector3(4.44, 0, -15.5))
	box(door, "Leaf", Vector3(0.08, 2.3, 1.2), Vector3(0, 1.15, 0), "time_wood_old", 0.01)
	solid(door, Vector3(0.1, 2.3, 1.2), Vector3(0, 1.15, 0))
	box(r, "Beyond", Vector3(0.02, 2.3, 1.2), Vector3(4.49, 1.15, -15.5), "time_moon", 0.001)
	for z in [-14.84, -16.16]:
		box(r, "Jamb", Vector3(0.16, 2.42, 0.12), Vector3(4.44, 1.21, z), "time_steel", 0.01)
	box(r, "Lintel", Vector3(0.16, 0.12, 1.44), Vector3(4.44, 2.36, -15.5), "time_steel", 0.01)

## Stage one: five rows of four tiles between two low rails, a stand beyond each rail.
func _keeper_floor(r: Node3D, then: Node3D, now: Node3D) -> void:
	for x in [-2.04, 2.04]:
		block(r, "Rail", Vector3(0.08, 0.6, 5.0), Vector3(x, 0.3, -4.0), "time_steel")
		for z in [-1.46, -6.54]:
			block(r, "EndRail", Vector3(2.5, 0.6, 0.08), Vector3(signf(x) * 3.25, 0.3, z), "time_steel")
	for i in 2:
		var at := KeeperRoom.cell_centre(Timekeeper.STANDS[i])
		var side_x := signf(at.x)
		core_stand(r, Vector3(side_x * 2.45, 0, at.z), "CoreL" if i == 0 else "CoreR", "core%d" % i)
		_post(r, "AgainL" if i == 0 else "AgainR", "again1", "AGAIN", Vector3(side_x * 2.45, 0, at.z - 0.75), "time_dark")
	for half in [[now, false, "time_wood_old"], [then, true, "time_wood"]]:
		var g: Node3D = half[0]
		var gaps := group(g, "Gaps", Vector3.ZERO)
		for y in Timekeeper.ROWS.size():
			for x in Timekeeper.COLS:
				var cell := Vector2i(x, y)
				var at := KeeperRoom.cell_centre(cell)
				if Timekeeper.floor_at(cell, half[1]):
					box(g, "Tile", Vector3(0.94, 0.014, 0.94), at + Vector3(0, 0.006, 0), "time_moon" if cell in Timekeeper.STANDS else half[2], 0.004)
				else:
					box(gaps, "Hole", Vector3(1.0, 0.006, 1.0), at + Vector3(0, 0.003, 0), "time_dark", 0.001)
					solid(gaps, Vector3(1.0, 0.5, 1.0), at + Vector3(0, 0.25, 0))

## Stage two: three pots on crates, three kinds of seed, and the winding key on a high shelf.
func _keeper_vines(r: Node3D, then: Node3D, now: Node3D) -> void:
	core_stand(r, Vector3(3.6, 0, -7.2), "CoreB", "core")
	var shelf := Vector3(2.55, 5 * BeanPots.STEP, -8.9)
	box(r, "KeyShelf", Vector3(0.6, 0.06, 0.5), shelf, "time_steel", 0.01)
	box(r, "KeyBracket", Vector3(0.05, 0.3, 0.3), shelf + Vector3(0.28, -0.17, 0), "time_steel", 0.01)
	rod(r, "KeyPole", shelf + Vector3(0.28, -shelf.y, 0), shelf + Vector3(0.28, -0.2, 0), 0.04, "time_steel", 8)
	var key: Node3D = interactive(now, RoomTap.new(), "Key", {"what": "key"}, shelf + Vector3(0, 0.03, 0))
	rod(key, "Shank", Vector3(0, 0.04, 0), Vector3(0, 0.3, 0), 0.025, "time_white", 8)
	box(key, "Bow", Vector3(0.22, 0.1, 0.04), Vector3(0, 0.34, 0), "time_white", 0.02)
	box(key, "Bit", Vector3(0.09, 0.07, 0.04), Vector3(0.04, 0.07, 0), "time_white", 0.008)
	solid(key, Vector3(0.34, 0.44, 0.24), Vector3(0, 0.22, 0))
	var shape := [Vector2(0.001, 0.0), Vector2(0.17, 0.01), Vector2(0.23, BeanPots.POT), Vector2(0.19, BeanPots.POT), Vector2(0.001, BeanPots.POT - 0.04)]
	for i in 3:
		var x := -1.2 + 1.2 * i
		var rise: float = Timekeeper.BASES[i] * BeanPots.STEP
		for k in Timekeeper.BASES[i]:
			block(r, "Crate", Vector3(0.62, BeanPots.STEP - 0.01, 0.62), Vector3(x, BeanPots.STEP * (k + 0.5), -8.9), "time_wood_old")
		var pot: Node3D = interactive(then, RoomTap.new(), "Pot%d" % i, {"what": "pot%d" % i}, Vector3(x, rise, -8.9))
		lathe(pot, "Clay", shape, "time_rose")
		solid(pot, Vector3(0.5, BeanPots.POT + 0.2, 0.5), Vector3(0, BeanPots.POT * 0.5 + 0.1, 0))
		lathe(group(now, "OldPot%d" % i, Vector3(x, rise, -8.9)), "Clay", shape, "time_wood_old")
		var vine := group(now, "Vine%d" % i, Vector3(x, rise + BeanPots.POT, -8.9))
		for s in range(1, 4):
			_leaves(group(pot, "Sprout%d" % s, Vector3(0, BeanPots.POT, 0)), s, 0.06)
			var v := group(vine, "V%d" % s, Vector3.ZERO)
			var h: float = s * BeanPots.STEP
			rod(v, "Stem", Vector3(0, -0.04, 0), Vector3(0, h, 0), 0.035, "time_green", 8)
			lathe(group(v, "Top", Vector3(0, h - 0.05, 0)), "Leaf", [Vector2(0.001, 0.0), Vector2(0.34, 0.03), Vector2(0.001, 0.05)], "time_green")
			for k in s * 2:
				var side_x := 0.11 if k % 2 == 0 else -0.11
				box(v, "Leaf", Vector3(0.18, 0.02, 0.1), Vector3(side_x, 0.08 + k * 0.14, 0), "time_green", 0.008, Vector3(0, k * 40, side_x * 180))
	for s in range(1, 4):
		var dish: Node3D = interactive(then, RoomTap.new(), "Seed%d" % s, {"what": "seed%d" % s}, Vector3(-4.0 + 0.6 * s, 0, -7.2))
		rod(dish, "Leg", Vector3.ZERO, Vector3(0, 0.62, 0), 0.04, "time_wood", 8)
		lathe(group(dish, "Bowl", Vector3(0, 0.62, 0)), "Dish", [Vector2(0.001, 0.0), Vector2(0.2, 0.03), Vector2(0.22, 0.07), Vector2(0.001, 0.05)], "time_white")
		box(dish, "Bean", Vector3(0.11, 0.06, 0.07), Vector3(0, 0.71, 0.08), "time_wood", 0.028)
		box(dish, "Card", Vector3(0.34, 0.3, 0.02), Vector3(0, 0.95, -0.12), "time_white", 0.004)
		_leaves(group(dish, "Drawn", Vector3(0, 0.83, -0.105)), s, 0.055)
		solid(dish, Vector3(0.46, 1.1, 0.34), Vector3(0, 0.55, -0.03))
	_post(then, "Again2", "again2", "AGAIN", Vector3(-1.0, 0, -7.1), "time_dark")
	# the low fence before the clock, with its gate
	for x in [-2.75, 2.75]:
		block(r, "Fence", Vector3(3.5, 0.9, 0.08), Vector3(x, 0.45, -10.0), "time_steel")
	var gate := group(r, "Gate", Vector3(0, 0, -10.0))
	box(gate, "Bar", Vector3(2.0, 0.9, 0.08), Vector3(0, 0.45, 0), "time_blue", 0.01)
	solid(gate, Vector3(2.0, 0.9, 0.1), Vector3(0, 0.45, 0))

## Stage three: the great clock's works on the far wall, its gears on a table by the left wall.
func _keeper_gears(r: Node3D, then: Node3D, now: Node3D) -> void:
	core_stand(r, Vector3(3.2, 0, -11.2), "CoreC", "core")
	var board: Vector3 = KeeperRoom.BOARD
	box(r, "Board", Vector3(2.9, 1.7, 0.04), board + Vector3(-0.1, 0.1, -0.1), "time_dark", 0.01)
	_cog(group(r, "Drive", KeeperRoom.on_board(Timekeeper.DRIVE)), Timekeeper.DRIVE_R, "time_red")
	_cog(group(r, "HandWheel", KeeperRoom.on_board(Timekeeper.HANDS)), Timekeeper.HANDS_R, "time_blue")
	for p in Timekeeper.PEGS.size():
		var where: Vector3 = KeeperRoom.on_board(Timekeeper.PEGS[p])
		rod(r, "Pin", where + Vector3(0, 0, -0.08), where + Vector3(0, 0, 0.05), 0.024, "time_white", 10)
		var peg: Node3D = interactive(then, RoomTap.new(), "Peg%d" % p, {"what": "peg%d" % p}, where)
		solid(peg, Vector3(0.18, 0.18, 0.08), Vector3(0, 0, -0.03))
	var zs := [-11.9, -12.55, -13.4, -14.45]
	for half in [then, now]:
		var wood := "time_wood" if half == then else "time_wood_old"
		block(half, "GearTable", Vector3(0.85, 0.08, 3.6), Vector3(-3.95, 0.72, -13.3), wood)
		for z in [-11.65, -14.95]:
			box(half, "Leg", Vector3(0.7, 0.68, 0.08), Vector3(-3.95, 0.34, z), wood, 0.012)
	for g in 4:
		var radius: float = Timekeeper.RADII[g]
		var home := Vector3(-3.95, 0.8, zs[g])
		var gear: Node3D = interactive(then, RoomTap.new(), "Gear%d" % g, {"what": "gear%d" % g}, home)
		_cog(group(gear, "Turn", Vector3.ZERO), radius, "time_steel")
		solid(gear, Vector3(radius * 1.4, radius * 1.4, 0.1), Vector3.ZERO)
		var copy := group(now, "Copy%d" % g, home)
		_cog(group(copy, "Turn", Vector3.ZERO), radius, "time_steel")
	_post(then, "Again3", "again3", "AGAIN", Vector3(-2.6, 0, -11.0), "time_dark")

## The two of her, facing the door they will not yet let the player through.
func _keeper_reveal(r: Node3D) -> void:
	var reveal := group(r, "Reveal", KeeperRoom.HER)
	var glow := OmniLight3D.new()
	glow.omni_range = 5.0
	glow.light_energy = 1.6
	glow.light_color = Color(0.92, 0.95, 1.0)
	put(reveal, glow, "Glow", Vector3(0, 2.4, 1.2))
	_her(group(reveal, "Child", Vector3(-0.42, 0, 0)), 0.68)
	_her(group(reveal, "Woman", Vector3(0.36, 0, 0)), 1.0)

## A person in a yellow raincoat, hood up, holding a wooden rabbit by one ear. `s` is her size against a grown woman's.
func _her(g: Node3D, s: float) -> void:
	var yellow := []
	for x in [-0.09, 0.09]:
		box(g, "Leg", Vector3(0.11, 0.6, 0.12) * s, Vector3(x, 0.3, 0) * s, "time_dark", 0.03 * s)
	yellow.append(lathe(g, "Coat", [Vector2(0.001, 0.52 * s), Vector2(0.28 * s, 0.52 * s), Vector2(0.17 * s, 1.34 * s), Vector2(0.09 * s, 1.42 * s), Vector2(0.001, 1.42 * s)], "raincoat"))
	lathe(g, "Head", [Vector2(0.001, -0.13 * s), Vector2(0.09 * s, -0.09 * s), Vector2(0.115 * s, 0.01 * s), Vector2(0.085 * s, 0.1 * s), Vector2(0.001, 0.13 * s)], "time_rose", Vector3(0, 1.55, 0) * s)
	box(g, "Hair", Vector3(0.25, 0.2, 0.17) * s, Vector3(0, 1.6, -0.05) * s, "time_dark", 0.08 * s)
	var hood := group(g, "Hood", Vector3(0, 1.58, -0.02) * s)
	yellow.append(box(hood, "Back", Vector3(0.34, 0.36, 0.14) * s, Vector3(0, 0.02, -0.11) * s, "raincoat", 0.06 * s))
	yellow.append(box(hood, "Top", Vector3(0.34, 0.09, 0.3) * s, Vector3(0, 0.18, -0.02) * s, "raincoat", 0.04 * s))
	for x in [-0.15, 0.15]:
		yellow.append(box(hood, "Side", Vector3(0.06, 0.34, 0.24) * s, Vector3(x, 0.02, -0.03) * s, "raincoat", 0.025 * s))
	# the arm that knocks
	var knock := group(g, "Knock", Vector3(-0.2, 1.3, 0.02) * s)
	yellow.append(rod(knock, "Arm", Vector3.ZERO, Vector3(-0.09, -0.3, 0.14) * s, 0.055 * s, "raincoat", 10))
	box(knock, "Hand", Vector3(0.08, 0.08, 0.08) * s, Vector3(-0.1, -0.33, 0.16) * s, "time_rose", 0.03 * s)
	# and the one that holds the rabbit
	yellow.append(rod(g, "Holding", Vector3(0.2, 1.3, 0.02) * s, Vector3(0.36, 1.0, 0.2) * s, 0.055 * s, "raincoat", 10))
	box(g, "Ear", Vector3(0.035, 0.2, 0.025) * s, Vector3(0.36, 0.9, 0.22) * s, "time_wood", 0.01 * s)
	box(g, "OtherEar", Vector3(0.035, 0.17, 0.025) * s, Vector3(0.43, 0.86, 0.22) * s, "time_wood", 0.01 * s, Vector3(0, 0, -35))
	box(g, "RabbitHead", Vector3(0.12, 0.12, 0.1) * s, Vector3(0.37, 0.76, 0.22) * s, "time_wood", 0.05 * s)
	box(g, "RabbitBody", Vector3(0.15, 0.22, 0.12) * s, Vector3(0.38, 0.6, 0.22) * s, "time_wood", 0.06 * s)
	for m: Node in yellow:
		m.add_to_group("mara_yellow", true)
