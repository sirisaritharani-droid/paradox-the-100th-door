extends FinalKit
## Builds scenes/worlds/world_05_final/final.tscn.
## Run:  timeout 120 godot --headless res://tools/build_world_05.tscn
## It OVERWRITES that scene. Once you start moving things by hand in the editor, stop running it.
## It does not touch Worlds 1 to 4: it only writes its own materials, the time ones it shares, and final.tscn.

const BUILT := [81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 94, 95, 96, 97, 98, 99]          ## the doors that open: each has a room behind it
const FIRST := 81
const LAST := 99

func _ready() -> void:
	make_time_materials()
	make_final_materials()
	_world()
	get_tree().quit()

func _environment(at: Node) -> void:
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.008, 0.012, 0.015)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.66, 0.76, 0.76)
	e.ambient_light_energy = 1.2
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
	root.name = "Final"
	root.set_script(load("res://scripts/worlds/world_05.gd"))
	_environment(root)
	_hall(group(root, "Hall"))
	_room_081()
	_room_082()
	_room_083()
	_room_084()
	_room_085()
	_room_086()
	_room_087()
	_room_088()
	_room_089()
	_room_090()
	_room_091()
	_room_092()
	_room_093()
	_room_094()
	_room_095()
	_room_096()
	_room_097()
	_room_098()
	_room_099()
	_room_100()
	var arrival: Array = Worlds.info(5).arrival
	var spawn := Marker3D.new()
	put(root, spawn, "Spawn", Vector3(arrival[0], arrival[1], arrival[2]), Vector3(0, rad_to_deg(arrival[3]), 0))
	DirAccess.make_dir_recursive_absolute("res://scenes/worlds/world_05_final")
	finish("res://scenes/worlds/world_05_final/final.tscn")

## The lab corridor again. The further along, the more of the other worlds has come through its walls.
func _hall(h: Node3D) -> void:
	var length := NEAR - FAR
	var mid := (NEAR + FAR) * 0.5
	block(h, "Floor", Vector3(HALL * 2 + 0.6, 0.2, length), Vector3(0, -0.1, mid), "final_floor")
	box(h, "Line", Vector3(0.08, 0.012, length - 1.0), Vector3(0, 0.006, mid), "final_glow", 0.002)
	box(h, "Roof", Vector3(HALL * 2 + 0.6, 0.2, length), Vector3(0, HALL_H + 0.1, mid), "time_dark", 0.01)
	# the near end, with the front door in it; the far end opens into the room of Door 100
	for s in [-1.0, 1.0]:
		block(h, "EndWall", Vector3(HALL + 0.3 - 0.95, HALL_H, WALL), Vector3(s * (HALL + 1.25) * 0.5, HALL_H * 0.5, NEAR + 0.15), "final_wall")
	block(h, "EndWall", Vector3(1.9, HALL_H - 2.5, WALL), Vector3(0, 2.5 + (HALL_H - 2.5) * 0.5, NEAR + 0.15), "final_wall")
	for s in [-1.0, 1.0]:
		var x: float = s * (HALL + WALL * 0.5)
		var from := NEAR
		for n in range(FIRST, LAST + 1):
			if side(n) != s:
				continue
			var near := z5(n) + DOOR_W * 0.5
			_wall(h, x, from, near, _skin(n))
			box(h, "Above", Vector3(WALL, HALL_H - DOOR_H, DOOR_W), Vector3(x, DOOR_H + (HALL_H - DOOR_H) * 0.5, z5(n)), "final_wall", 0.004)
			solid(h, Vector3(WALL, HALL_H - DOOR_H, DOOR_W), Vector3(x, DOOR_H + (HALL_H - DOOR_H) * 0.5, z5(n)))
			from = z5(n) - DOOR_W * 0.5
		_wall(h, x, from, FAR, "time_wall_then")
	for n in range(FIRST, LAST + 1):
		var d := hall_door(h, n, n in BUILT)
		d.position.z = z5(n)
		_grown(h, n)
	var z := 2.0
	while z > FAR + 2.0:
		box(h, "Strip", Vector3(1.2, 0.03, 0.14), Vector3(0, HALL_H - 0.02, z), "time_moon", 0.01)
		z -= 6.0
	for k in 4:
		var light := OmniLight3D.new()
		light.light_color = Color(0.74, 0.88, 0.90)
		light.light_energy = 0.8
		light.omni_range = 16.0
		put(h, light, "Light", Vector3(0, 3.0, -12.0 - 30.0 * k))

func _wall(h: Node3D, x: float, from: float, to: float, material: String) -> void:
	if from - to > 0.05:
		block(h, "Wall", Vector3(WALL, HALL_H, from - to), Vector3(x, HALL_H * 0.5, (from + to) * 0.5), material)
		box(h, "Skirting", Vector3(WALL + 0.03, 0.14, from - to), Vector3(x, 0.07, (from + to) * 0.5), "prison_dark", 0.004)

## What the wall before door n is made of: the clean lab at first, then ruin stone, cell steel and the old house.
func _skin(n: int) -> String:
	if n < 85:
		return "final_wall"
	return ["final_wall", "ruin_slate", "prison_wall", "time_wall_then"][(n * 3) % 4]

## Small things that have come through: fallen ruin stone, a dark cell screen, a stopped clock.
func _grown(h: Node3D, n: int) -> void:
	var x := -side(n) * (HALL - 0.14)
	var z := z5(n)
	match n % 3:
		0:
			for i in 3:
				box(h, "Stone", Vector3(0.24, 0.18 + 0.1 * i, 0.34), Vector3(x, (0.18 + 0.1 * i) * 0.5, z - 0.4 + 0.4 * i), "ruin_slate", 0.05, Vector3(0, i * 25, 0))
		1:
			box(h, "Screen", Vector3(0.06, 0.7, 1.1), Vector3(x + side(n) * 0.1, 2.1, z), "prison_screen", 0.02)
		2:
			stopped_clock(h, Vector3(x + side(n) * 0.11, 2.1, z), 90.0 * side(n), (n * 5) % 12 + 0.3, (n * 17) % 60)

## Door 081: the near end of the corridor made into a child's room, with eight little doors to put to bed.
func _room_081() -> void:
	var r: Node3D = final_room(root, 81, GoodnightRoom.new(), 8.0, 6.0, "bed_goodnight", "time_wall_then", "final_floor")
	var names := ["study", "shed", "lift", "kitchen", "bath", "stairs", "attic", "yours"]
	var places := [[Vector3(-3.95, 0, -2.0), 90.0], [Vector3(-3.95, 0, -4.2), 90.0], [Vector3(-2.4, 0, -5.95), 0.0], [Vector3(-0.8, 0, -5.95), 0.0],
		[Vector3(0.8, 0, -5.95), 0.0], [Vector3(2.4, 0, -5.95), 0.0], [Vector3(3.95, 0, -4.2), -90.0], [Vector3(3.95, 0, -2.0), -90.0]]
	for i in GoodnightRoom.DOORS:
		var d: Node3D = interactive(r, RoomTap.new(), "Little%d" % i, {"what": "little%d" % i}, places[i][0], places[i][1])
		box(d, "Slab", Vector3(0.66, 1.25, 0.05), Vector3(0, 0.66, 0.03), "time_blue" if i % 2 == 0 else "time_green", 0.02)
		for k in [-0.37, 0.37]:
			box(d, "Post", Vector3(0.07, 1.33, 0.08), Vector3(k, 0.665, 0.04), "time_wood", 0.012)
		box(d, "Lintel", Vector3(0.81, 0.07, 0.08), Vector3(0, 1.33, 0.04), "time_wood", 0.012)
		box(d, "Knob", Vector3(0.06, 0.06, 0.05), Vector3(0.21, 0.66, 0.08), "time_steel", 0.028)
		box(d, "Glow", Vector3(0.62, 0.035, 0.03), Vector3(0, 0.03, 0.075), "final_glow", 0.008)
		label(d, names[i], Vector3(0, 1.5, 0.03), Vector3.ZERO, 0.13, Color(0.95, 0.97, 1.0), "caveat-latin-500-normal", false)
		solid(d, Vector3(0.7, 1.3, 0.12), Vector3(0, 0.66, 0.04))
	note_card(r, note(81), Vector3(0, 2.25, -5.94))

## The few words on a door's note, from its data file.
func note(n: int) -> String:
	return String(LevelManager.read_json("res://data/levels/door_%03d.json" % n).note)

## Door 082: a kitchen chair among ruin stones, and a frame of pins and threads on the far wall.
func _room_082() -> void:
	var r: Node3D = final_room(root, 82, ThreadRoom.new(), 7.0, 6.0, "bed_threads", "ruin_slate", "final_floor")
	r.number = 82
	r.far_reach = 3.0
	var c := ThreadRoom.CENTRE
	box(r, "Board", Vector3(2.2, 2.2, 0.03), Vector3(c.x, c.y, -5.96), "final_ink", 0.01)
	for k in [-1.0, 1.0]:
		box(r, "Rail", Vector3(2.34, 0.09, 0.08), c + Vector3(0, k * 1.13, -0.04), "time_wood", 0.012)
		box(r, "Rail", Vector3(0.09, 2.34, 0.08), c + Vector3(k * 1.13, 0, -0.04), "time_wood", 0.012)
	for i in 7:
		box(r, "Thread%d" % i, Vector3(1.0, 0.022, 0.012), c, "final_glow", 0.002)
	for i in 6:
		var pin: Node3D = interactive(r, RoomTap.new(), "Pin%d" % i, {"what": "pin%d" % i}, ThreadRoom.place(i, 6))
		rod(pin, "Head", Vector3(0, 0, -0.06), Vector3(0, 0, 0.02), 0.075, "final_paper", 16)
		var ring := TorusMesh.new()
		ring.inner_radius = 0.095
		ring.outer_radius = 0.125
		mesh(pin, "Ring", ring, "final_glow", Vector3(0, 0, 0.0), Vector3(90, 0, 0))
		solid(pin, Vector3(0.3, 0.3, 0.14), Vector3.ZERO)
	posts(r, -4.4)
	# the chair he sat in while she held the string
	box(r, "Seat", Vector3(0.5, 0.07, 0.5), Vector3(-2.6, 0.48, -4.6), "time_wood", 0.02)
	box(r, "Back", Vector3(0.5, 0.6, 0.06), Vector3(-2.6, 0.82, -4.84), "time_wood", 0.02)
	for x in [-2.82, -2.38]:
		for z in [-4.38, -4.82]:
			box(r, "Leg", Vector3(0.06, 0.46, 0.06), Vector3(x, 0.23, z), "time_wood", 0.012)
	note_card(r, note(82), Vector3(2.45, 1.6, -5.94))

## The two posts of a puzzle room.
func posts(r: Node3D, z: float) -> void:
	word_post(r, "Undo", "undo", "UNDO", Vector3(-1.6, 0, z))
	word_post(r, "Again", "again", "AGAIN", Vector3(1.6, 0, z))

## A flat triangle facing out of a wall, pointing up unless turned.
func _point(at: Node, node_name: String, pos: Vector3, size: Vector2, turn: float, material: String) -> void:
	var tri := PrismMesh.new()
	tri.size = Vector3(size.x, size.y, 0.015)
	mesh(at, node_name, tri, material, pos, Vector3(0, 0, turn))

## Door 083: the bedroom, complete, for as long as it is looked at.
func _room_083() -> void:
	var r: Node3D = final_room(root, 83, LosingRoom.new(), 7.0, 8.0, "bed_less", "time_wall_then", "time_floor_then")
	var rabbit := group(r, "Rabbit", Vector3(1.8, 0, -3.0))
	box(rabbit, "Body", Vector3(0.22, 0.22, 0.26), Vector3(0, 0.12, 0), "time_white", 0.09)
	box(rabbit, "Skull", Vector3(0.16, 0.15, 0.15), Vector3(0, 0.3, 0.07), "time_white", 0.065)
	for x in [-0.045, 0.045]:
		box(rabbit, "Ear", Vector3(0.042, 0.22, 0.03), Vector3(x, 0.46, 0.06), "time_white", 0.014, Vector3(0, 0, -x * 180))
	var lamp := group(r, "Lamp", Vector3(-2.6, 0, -4.2))
	rod(lamp, "Stem", Vector3(0, 0, 0), Vector3(0, 1.1, 0), 0.025, "time_steel", 8)
	lathe(lamp, "Shade", [Vector2(0.24, 0.0), Vector2(0.11, 0.26), Vector2(0.001, 0.27)], "time_rose", Vector3(0, 1.0, 0))
	box(lamp, "Bulb", Vector3(0.1, 0.1, 0.1), Vector3(0, 1.03, 0), "time_moon", 0.045)
	solid(lamp, Vector3(0.3, 1.3, 0.3), Vector3(0, 0.65, 0))
	var bedstead := group(r, "Bed", Vector3(2.4, 0, -6.4))
	box(bedstead, "Frame", Vector3(1.2, 0.3, 2.0), Vector3(0, 0.2, 0), "time_wood", 0.03)
	box(bedstead, "Cover", Vector3(1.16, 0.16, 1.5), Vector3(0, 0.43, 0.22), "time_blue", 0.07)
	box(bedstead, "Pillow", Vector3(0.7, 0.13, 0.36), Vector3(0, 0.42, -0.74), "time_white", 0.06)
	box(bedstead, "Head", Vector3(1.24, 0.9, 0.07), Vector3(0, 0.55, -1.01), "time_wood", 0.02)
	solid(bedstead, Vector3(1.25, 0.6, 2.05), Vector3(0, 0.3, 0))
	var window := group(r, "Window", Vector3(-1.4, 0, -7.93))
	box(window, "Glass", Vector3(1.4, 1.1, 0.02), Vector3(0, 1.9, 0), "time_moon", 0.004)
	for x in [-0.72, 0.0, 0.72]:
		box(window, "Frame", Vector3(0.07, 1.18, 0.05), Vector3(x, 1.9, 0.02), "time_wood", 0.006)
	for y in [1.33, 1.9, 2.47]:
		box(window, "Frame", Vector3(1.5, 0.06, 0.05), Vector3(0, y, 0.02), "time_wood", 0.006)
	# what is left where each one stood
	for m in [[Vector3(1.8, 0.004, -3.0), Vector2(0.34, 0.36)], [Vector3(-2.6, 0.004, -4.2), Vector2(0.3, 0.3)], [Vector3(2.4, 0.004, -6.4), Vector2(1.25, 2.05)]]:
		box(r, "Outline", Vector3(m[1].x, 0.006, m[1].y), m[0], "time_dark", 0.001)
	box(r, "Outline", Vector3(1.5, 1.2, 0.006), Vector3(-1.4, 1.9, -7.955), "time_dark", 0.001)
	var mark: Node3D = interactive(r, RoomTap.new(), "Mark", {"what": "mark"}, Vector3(1.8, 0.012, -3.0))
	box(mark, "Tag", Vector3(0.16, 0.006, 0.1), Vector3(0.05, 0, 0.05), "final_paper", 0.001, Vector3(0, 30, 0))
	solid(mark, Vector3(0.3, 0.04, 0.3), Vector3.ZERO)
	note_card(r, note(83), Vector3(1.3, 1.9, -7.94), 0.0, 2.2)

## Door 084: chalk squares on a cracked wall, under the pale sky of then.
func _room_084() -> void:
	var r: Node3D = final_room(root, 84, HopRoom.new(), 7.0, 6.0, "bed_court", "final_wall", "time_floor_then")
	r.number = 84
	r.far_reach = 3.0
	var data: Dictionary = LevelManager.read_json("res://data/world5_puzzles.json")["084"][0]
	box(r, "Court", Vector3(2.2, 2.2, 0.03), Vector3(0, 1.6, -5.96), "prison_dark", 0.01)
	for i in 16:
		var sq: Node3D = interactive(r, RoomTap.new(), "Square%d" % i, {"what": "square%d" % i}, HopRoom.spot(i))
		box(sq, "Chalk", Vector3(0.46, 0.46, 0.015), Vector3.ZERO, "time_wall_now", 0.006)
		var lit := group(sq, "Lit")
		for k in [-1.0, 1.0]:
			box(lit, "Edge", Vector3(0.46, 0.025, 0.012), Vector3(0, k * 0.22, 0.014), "final_glow", 0.002)
			box(lit, "Edge", Vector3(0.025, 0.46, 0.012), Vector3(k * 0.22, 0, 0.014), "final_glow", 0.002)
		if i == int(data.home):
			box(sq, "House", Vector3(0.17, 0.13, 0.012), Vector3(0.09, -0.13, 0.016), "final_rose", 0.002)
			box(sq, "Roof", Vector3(0.14, 0.14, 0.01), Vector3(0.09, -0.06, 0.014), "final_rose", 0.002, Vector3(0, 0, 45))
		for k in int(data.dots[i]):
			var x := -0.07 + 0.14 * k if int(data.dots[i]) == 2 else 0.0
			rod(sq, "Dot", Vector3(x, 0.08, 0.0), Vector3(x, 0.08, 0.02), 0.042, "final_paper", 14)
		solid(sq, Vector3(0.46, 0.46, 0.06), Vector3.ZERO)
	var marker := group(r, "Marker", HopRoom.spot(int(data.start)))
	rod(marker, "Pebble", Vector3(0, 0, -0.02), Vector3(0, 0, 0.03), 0.075, "final_teal", 14)
	posts(r, -4.4)
	note_card(r, note(84), Vector3(2.45, 1.6, -5.94))

## Door 085: a windowsill in a cell, with rain on the screen behind it.
func _room_085() -> void:
	var r: Node3D = final_room(root, 85, JarRoom.new(), 7.0, 6.0, "bed_jars", "prison_wall", "final_floor")
	r.number = 85
	r.far_reach = 3.0
	box(r, "Screen", Vector3(3.2, 1.6, 0.02), Vector3(0, 1.85, -5.96), "prison_screen", 0.01)
	for i in 40:
		var x := -1.55 + 0.079 * i
		box(r, "Rain", Vector3(0.006, 0.12, 0.004), Vector3(x, 1.15 + fmod(i * 0.37, 1.35), -5.944), "final_glow", 0.001, Vector3(0, 0, 8))
	box(r, "Sill", Vector3(3.0, 0.08, 0.4), Vector3(0, JarRoom.SILL - 0.04, -5.72), "time_steel", 0.012)
	for i in 6:
		var jar: Node3D = interactive(r, RoomTap.new(), "Jar%d" % i, {"what": "jar%d" % i}, JarRoom.jar_at(i))
		var glass := lathe(jar, "Glass", [Vector2(0.001, 0.004), Vector2(0.11, 0.006), Vector2(0.11, 0.6), Vector2(0.095, 0.63)], "glass")
		glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for y in [0.008, 0.62]:
			var rim := TorusMesh.new()
			rim.inner_radius = 0.096
			rim.outer_radius = 0.114
			mesh(jar, "Rim", rim, "time_steel", Vector3(0, y, 0))
		rod(jar, "Lid", Vector3(0, 0.63, 0), Vector3(0, 0.665, 0), 0.115, "final_glow", 20)
		solid(jar, Vector3(0.3, 0.72, 0.3), Vector3(0, 0.36, 0))
	for i in 16:
		var ball := SphereMesh.new()
		ball.radius = 0.07
		ball.height = 0.14
		var marble := mesh(r, "Marble%d" % i, ball, "final_teal", JarRoom.jar_at(i % 6) + Vector3(0, 0.08, 0))
		var a := TorusMesh.new()
		a.inner_radius = 0.064
		a.outer_radius = 0.079
		mesh(marble, "RingA", a, "final_ink")
		var b := TorusMesh.new()
		b.inner_radius = 0.064
		b.outer_radius = 0.079
		mesh(marble, "RingB", b, "final_ink", Vector3.ZERO, Vector3(90, 0, 0))
	posts(r, -4.4)
	note_card(r, note(85), Vector3(2.45, 1.6, -5.94))

## Door 086: a small dark room, a biscuit tin on a table, and one thing from each earlier world round it.
func _room_086() -> void:
	var r: Node3D = final_room(root, 86, TinRoom.new(), 6.0, 6.0, "bed_tin", "time_wall_now", "time_floor_then")
	(r.get_node("Light") as OmniLight3D).light_energy = 1.0
	var t := TinRoom.TIN
	block(r, "Table", Vector3(0.9, 0.07, 0.8), Vector3(t.x, t.y - 0.07, t.z), "time_wood")
	for x in [-0.38, 0.38]:
		for z in [-0.33, 0.33]:
			box(r, "Leg", Vector3(0.07, t.y - 0.1, 0.07), Vector3(x, (t.y - 0.1) * 0.5, t.z + z), "time_wood", 0.012)
	var tin: Node3D = interactive(r, RoomTap.new(), "Tin", {"what": "tin"}, t)
	box(tin, "Base", Vector3(0.56, 0.02, 0.42), Vector3(0, -0.02, 0), "final_slate", 0.006)
	for z in [-0.21, 0.21]:
		box(tin, "Side", Vector3(0.56, 0.14, 0.02), Vector3(0, 0.05, z), "final_slate", 0.006)
	for x in [-0.28, 0.28]:
		box(tin, "End", Vector3(0.02, 0.14, 0.42), Vector3(x, 0.05, 0), "final_slate", 0.006)
	solid(tin, Vector3(0.56, 0.1, 0.42), Vector3(0, 0.02, 0))
	var lid := group(r, "Lid", t)
	box(lid, "Top", Vector3(0.6, 0.03, 0.46), Vector3.ZERO, "final_slate", 0.008)
	box(lid, "Paint", Vector3(0.4, 0.004, 0.28), Vector3(0, 0.018, 0), "final_rose", 0.002)
	var under: Node3D = interactive(r, RoomTap.new(), "Inside", {"what": "inside"}, t + Vector3(0, 0.34, -0.22))
	for i in 3:
		box(under, "Scratch", Vector3(0.26 - 0.04 * i, 0.012, 0.004), Vector3(0, 0.06 - 0.05 * i, 0), "final_paper", 0.001)
	solid(under, Vector3(0.56, 0.36, 0.05), Vector3.ZERO)
	var stands := [Vector3(-1.7, 0, -2.4), Vector3(-1.4, 0, -4.4), Vector3(1.4, 0, -4.4), Vector3(1.7, 0, -2.4)]
	for i in 4:
		var at: Vector3 = stands[i] + Vector3(0, 0.83, 0)
		rod(r, "Stand", stands[i], stands[i] + Vector3(0, 0.78, 0), 0.05, "time_steel", 10)
		box(r, "Plate", Vector3(0.36, 0.04, 0.36), stands[i] + Vector3(0, 0.78, 0), "time_steel", 0.01)
		solid(r, Vector3(0.36, 0.8, 0.36), stands[i] + Vector3(0, 0.4, 0))
		var thing: Node3D = interactive(r, RoomTap.new(), "Thing%d" % i, {"what": "thing%d" % i}, at)
		match i:
			0:
				var ball := SphereMesh.new()
				ball.radius = 0.08
				ball.height = 0.16
				mesh(thing, "Marble", ball, "time_blue", Vector3(0, 0.05, 0))
			1:
				rod(thing, "Disc", Vector3(0, 0.0, 0), Vector3(0, 0.04, 0), 0.09, "time_rose", 16)
				for k in 8:
					var a := TAU * k / 8.0
					rod(thing, "Ray", Vector3(cos(a) * 0.1, 0.02, sin(a) * 0.1), Vector3(cos(a) * 0.16, 0.02, sin(a) * 0.16), 0.014, "time_rose", 6)
			2:
				rod(thing, "Badge", Vector3(0, 0.0, 0), Vector3(0, 0.012, 0), 0.13, "final_paper", 20)
				label(thing, "BOSS", Vector3(0, 0.016, 0), Vector3(-90, 0, 0), 0.08, Color(0.6, 0.1, 0.15))
			3:
				box(thing, "Body", Vector3(0.13, 0.13, 0.17), Vector3(0, 0.05, 0), "time_wood", 0.05)
				box(thing, "Skull", Vector3(0.1, 0.09, 0.09), Vector3(0, 0.16, 0.04), "time_wood", 0.04)
				for x in [-0.03, 0.03]:
					box(thing, "Ear", Vector3(0.028, 0.14, 0.02), Vector3(x, 0.27, 0.03), "time_wood", 0.008, Vector3(0, 0, -x * 250))
		solid(thing, Vector3(0.34, 0.3, 0.34), Vector3(0, 0.1, 0))
	note_card(r, note(86), Vector3(0, 2.1, -5.94))

## Door 087: a white room in a ruin, with snow standing still in the air.
func _room_087() -> void:
	var r: Node3D = final_room(root, 87, SnowRoom.new(), 7.0, 6.0, "bed_snow", "ruin_pale", "final_floor")
	r.number = 87
	r.far_reach = 3.0
	for i in 60:
		var flake := SphereMesh.new()
		flake.radius = 0.012
		flake.height = 0.024
		mesh(r, "Snow", flake, "final_paper", Vector3(-3.2 + fmod(i * 1.73, 1.6), 0.4 + fmod(i * 0.91, 2.9), -1.0 - fmod(i * 1.21, 4.4)))
	for pair in [["Hers", -0.95, "hers"], ["Yours", 0.95, "yours"]]:
		var flake := group(r, pair[0], Vector3(pair[1], 1.9, -5.9))
		box(flake, "Card", Vector3(1.2, 1.2, 0.02), Vector3(0, 0, -0.04), "final_ink", 0.01)
		var disc := CylinderMesh.new()
		disc.top_radius = 0.55
		disc.bottom_radius = 0.55
		disc.height = 0.012
		disc.radial_segments = 12
		mesh(flake, "Paper", disc, "final_paper", Vector3(0, 0, -0.02), Vector3(90, 0, 0))
		for i in SnowCuts.PLACES:
			var hole := group(flake, "Hole%d" % i)
			var edge := i / 3
			var radius: float = [0.17, 0.3, 0.43][i % 3]
			for k in 6:
				var a := deg_to_rad(60.0 * k + 30.0 * edge)
				var at := Vector3(sin(a) * radius, cos(a) * radius, -0.008)
				if edge == 0:
					box(hole, "Diamond", Vector3(0.075, 0.075, 0.01), at, "final_ink", 0.002, Vector3(0, 0, 45 - rad_to_deg(a)))
				else:
					rod(hole, "Round", at, at + Vector3(0, 0, 0.006), 0.048, "final_ink", 12)
		label(flake, pair[2], Vector3(0, -0.72, 0), Vector3.ZERO, 0.14, Color(0.95, 0.97, 1.0), "caveat-latin-500-normal", false)
	# the folded paper: a tall triangle, point down, with three places on each edge
	var mid := Vector3(0, 1.35, -5.9)
	var tri := PrismMesh.new()
	tri.size = Vector3(0.8, 1.15, 0.015)
	mesh(r, "Folded", tri, "final_cream", mid + Vector3(0, 0, -0.02), Vector3(0, 0, 180))
	for i in SnowCuts.PLACES:
		var edge := i / 3
		var up: float = [-0.3, 0.02, 0.34][i % 3]
		var wide := 0.4 * (up + 0.575) / 1.15
		var at := mid + Vector3((wide + 0.02) * (-1.0 if edge == 0 else 1.0), up, 0)
		var notch: Node3D = interactive(r, RoomTap.new(), "Notch%d" % i, {"what": "notch%d" % i}, at)
		var ring := TorusMesh.new()
		ring.inner_radius = 0.07
		ring.outer_radius = 0.085
		mesh(notch, "Ring", ring, "final_glow", Vector3.ZERO, Vector3(90, 0, 0))
		var cut := group(notch, "Cut")
		if edge == 0:
			box(cut, "Diamond", Vector3(0.095, 0.095, 0.012), Vector3(0, 0, 0.004), "final_ink", 0.002, Vector3(0, 0, 45))
		else:
			rod(cut, "Round", Vector3(0, 0, 0), Vector3(0, 0, 0.012), 0.063, "final_ink", 14)
		solid(notch, Vector3(0.2, 0.24, 0.08), Vector3.ZERO)
	posts(r, -4.4)
	note_card(r, note(87), Vector3(2.5, 1.2, -5.94))

## Door 088: a long narrow hallway, two photographs on each wall, and a mirror at the end.
func _room_088() -> void:
	var r: Node3D = final_room(root, 88, PhotoHall.new(), 4.0, 14.0, "bed_photos", "time_wall_now", "time_floor_then")
	(r.get_node("Light") as OmniLight3D).light_energy = 1.2
	var far := OmniLight3D.new()
	far.light_color = Color(0.72, 0.84, 0.95)
	far.light_energy = 0.8
	far.omni_range = 6.0
	put(r, far, "Light2", Vector3(0, 2.8, -12.0))
	for i in 4:
		var k := -1.0 if i % 2 == 0 else 1.0
		var p := group(r, "Photo%d" % i, Vector3(k * 1.94, 1.55, PhotoHall.AT[i]), -90.0 * k)     # +z comes out of the wall
		box(p, "Frame", Vector3(1.16, 1.36, 0.04), Vector3.ZERO, "time_wood", 0.012)
		box(p, "Paper", Vector3(1.0, 1.2, 0.02), Vector3(0, 0, 0.02), "time_wall_then", 0.002)
		var man := group(p, "Man", Vector3(-0.2, -0.1, 0.035))
		box(man, "Body", Vector3(0.28, 0.58, 0.012), Vector3(0, -0.02, 0), "time_dark", 0.004)
		rod(man, "Head", Vector3(0, 0.4, -0.006), Vector3(0, 0.4, 0.006), 0.11, "time_dark", 18)
		for x in [-0.07, 0.07]:
			box(man, "Leg", Vector3(0.1, 0.24, 0.012), Vector3(x, -0.43, 0), "time_dark", 0.004)
		var child := group(p, "Child", Vector3(0.24, -0.27, 0.035))
		box(child, "Body", Vector3(0.2, 0.32, 0.012), Vector3(0, -0.05, 0), "final_rose", 0.004)
		for x in [-0.05, 0.05]:
			box(child, "Leg", Vector3(0.05, 0.16, 0.012), Vector3(x, -0.29, 0), "final_rose", 0.004)
		var head := group(child, "Head", Vector3(0, 0.22, 0.02))
		var skull := SphereMesh.new()
		skull.radius = 0.09
		skull.height = 0.18
		mesh(head, "Skull", skull, "final_cream")
		for x in [-0.03, 0.03]:
			box(head, "Eye", Vector3(0.018, 0.022, 0.01), Vector3(x, 0.01, 0.088), "time_dark", 0.004)
		box(head, "Hair", Vector3(0.2, 0.09, 0.14), Vector3(0, 0.065, -0.02), "time_wood", 0.035)
	var back: Node3D = interactive(r, RoomTap.new(), "Back", {"what": "back"}, Vector3(1.93, 0.72, PhotoHall.AT[3]), -90.0)
	box(back, "Corner", Vector3(0.24, 0.12, 0.02), Vector3(0, 0, 0.005), "final_paper", 0.002, Vector3(0, 0, 12))
	solid(back, Vector3(0.34, 0.2, 0.08), Vector3.ZERO)
	var mirror := group(r, "Mirror", Vector3(0, 0, -13.94))
	box(mirror, "Frame", Vector3(1.4, 2.3, 0.05), Vector3(0, 1.25, -0.02), "time_steel", 0.012)
	box(mirror, "Glass", Vector3(1.24, 2.14, 0.02), Vector3(0, 1.25, 0.01), "prison_screen", 0.004)
	var me := group(mirror, "Self", Vector3(0, 0, 0.03))
	box(me, "Coat", Vector3(0.5, 0.9, 0.01), Vector3(0, 0.98, 0), "final_slate", 0.004)
	rod(me, "Head", Vector3(0, 1.62, -0.005), Vector3(0, 1.62, 0.005), 0.17, "final_cream", 20)
	for x in [-0.12, 0.12]:
		box(me, "Leg", Vector3(0.16, 0.4, 0.01), Vector3(x, 0.33, 0), "time_dark", 0.004)
	me.visible = false
	note_card(r, note(88), Vector3(0, 3.0, -13.94), 0.0, 2.4)

## Door 089: a flooded ruin court with bathroom tiles, and the pond drawn on the far wall.
func _room_089() -> void:
	var r: Node3D = final_room(root, 89, BridgeRoom.new(), 7.0, 6.0, "bed_bath", "time_wall_then", "ruin_water")
	r.number = 89
	r.far_reach = 3.0
	for x in range(-6, 7):
		for y in range(0, 3):
			box(r, "Tile", Vector3(0.48, 0.28, 0.01), Vector3(x * 0.52, 0.16 + y * 0.3, -5.955), "final_cream", 0.004)
	box(r, "Pond", Vector3(2.2, 2.2, 0.02), BridgeRoom.CENTRE + Vector3(0, 0, -0.06), "final_slate", 0.01)
	for i in 16:
		box(r, "Bar%d" % i, Vector3(1.0, 0.055, 0.02), BridgeRoom.CENTRE, "time_wood", 0.004)
	for i in 9:
		var isle: Node3D = interactive(r, RoomTap.new(), "Isle%d" % i, {"what": "isle%d" % i}, BridgeRoom.spot(i))
		rod(isle, "Land", Vector3(0, 0, -0.04), Vector3(0, 0, 0.02), 0.19, "time_green", 24)
		var calm := TorusMesh.new()
		calm.inner_radius = 0.185
		calm.outer_radius = 0.21
		mesh(isle, "Calm", calm, "final_glow", Vector3(0, 0, 0.02), Vector3(90, 0, 0))
		var ring := TorusMesh.new()
		ring.inner_radius = 0.23
		ring.outer_radius = 0.26
		mesh(isle, "Ring", ring, "final_paper", Vector3(0, 0, 0.02), Vector3(90, 0, 0))
		for k in 3:
			rod(isle, "Dot%d" % k, Vector3(0, 0, 0.02), Vector3(0, 0, 0.04), 0.045, "final_paper", 14)
		solid(isle, Vector3(0.44, 0.44, 0.08), Vector3.ZERO)
	posts(r, -4.4)
	note_card(r, note(89), Vector3(2.45, 1.6, -5.94))

## Door 090: the kitchen, half then and half now, with a line down the middle of it.
func _room_090() -> void:
	var r: Node3D = final_room(root, 90, TeaRoom.new(), 7.0, 6.0, "bed_tea", "final_wall", "time_floor_now")
	box(r, "Then", Vector3(3.5, 0.008, 6.0), Vector3(-1.75, 0.004, -3.0), "time_floor_then", 0.001)
	box(r, "ThenWall", Vector3(3.48, 3.6, 0.008), Vector3(-1.74, 1.8, -5.95), "time_wall_then", 0.001)
	box(r, "Line", Vector3(0.03, 0.006, 6.0), Vector3(0, 0.012, -3.0), "final_glow", 0.001)
	block(r, "Table", Vector3(1.8, 0.08, 1.1), Vector3(0, 0.71, -3.0), "time_wood")
	for x in [-0.8, 0.8]:
		for z in [-2.55, -3.45]:
			box(r, "Leg", Vector3(0.08, 0.67, 0.08), Vector3(x, 0.335, z), "time_wood", 0.012)
	# his chair, hers as a child, and the grown woman's, pulled out
	_chair(r, Vector3(-1.35, 0, -2.8), 90.0, 0.48, "time_wood")
	_chair(r, Vector3(-0.2, 0, -3.95), 0.0, 0.36, "time_rose")
	_chair(r, Vector3(1.6, 0, -2.55), -60.0, 0.48, "time_wood_old")
	rod(r, "Stool", Vector3(-2.7, 0, -1.9), Vector3(-2.7, 0.66, -1.9), 0.05, "time_wood", 10)
	box(r, "Tray", Vector3(0.9, 0.04, 0.34), Vector3(-2.7, 0.68, -1.9), "time_steel", 0.01)
	solid(r, Vector3(0.9, 0.7, 0.34), Vector3(-2.7, 0.35, -1.9))
	var cups := [[0.075, 0.12, "time_blue"], [0.058, 0.09, "time_rose"], [0.045, 0.065, "time_white"]]
	for i in 3:
		var cup: Node3D = interactive(r, RoomTap.new(), "Cup%d" % i, {"what": "cup%d" % i}, Vector3(-3.0 + 0.3 * i, 0.7, -1.9))
		var w: float = cups[i][0]
		var h: float = cups[i][1]
		lathe(cup, "Cup", [Vector2(0.001, 0.0), Vector2(w * 0.7, 0.0), Vector2(w, h), Vector2(w * 0.85, h), Vector2(0.001, 0.02)], cups[i][2])
		var handle := TorusMesh.new()
		handle.inner_radius = h * 0.2
		handle.outer_radius = h * 0.34
		mesh(cup, "Handle", handle, cups[i][2], Vector3(w, h * 0.55, 0), Vector3(90, 0, 0))
		solid(cup, Vector3(0.22, 0.2, 0.22), Vector3(0, 0.09, 0))
	var saucer: Node3D = interactive(r, RoomTap.new(), "Saucer", {"what": "saucer"}, Vector3(-0.55, 0.755, -2.75))
	lathe(saucer, "Dish", [Vector2(0.001, 0.0), Vector2(0.09, 0.0), Vector2(0.13, 0.012), Vector2(0.001, 0.008)], "time_white")
	solid(saucer, Vector3(0.28, 0.03, 0.28), Vector3(0, 0.0, 0))
	note_card(r, note(90), Vector3(-1.7, 2.0, -5.93))

func _chair(r: Node3D, pos: Vector3, yaw: float, high: float, material: String) -> void:
	var c := group(r, "Chair", pos, yaw)
	box(c, "Seat", Vector3(0.45, 0.06, 0.45), Vector3(0, high, 0), material, 0.015)
	box(c, "Back", Vector3(0.45, 0.55, 0.05), Vector3(0, high + 0.3, -0.21), material, 0.015)
	for x in [-0.19, 0.19]:
		for z in [-0.19, 0.19]:
			box(c, "Leg", Vector3(0.05, high, 0.05), Vector3(x, high * 0.5, z), material, 0.008)

## A lab coat sitting upright with nobody in it, facing +z.
func _coat(c: Node3D) -> void:
	box(c, "Body", Vector3(0.42, 0.56, 0.22), Vector3(0, 0.83, -0.05), "final_paper", 0.06)
	box(c, "Lap", Vector3(0.4, 0.09, 0.42), Vector3(0, 0.56, 0.1), "final_paper", 0.03)
	for x in [-0.25, 0.25]:
		box(c, "Arm", Vector3(0.11, 0.44, 0.13), Vector3(x, 0.84, -0.02), "final_paper", 0.04, Vector3(-18, 0, x * 24))
		box(c, "Cuff", Vector3(0.11, 0.09, 0.3), Vector3(x * 0.8, 0.63, 0.14), "final_paper", 0.03)
	box(c, "Neck", Vector3(0.15, 0.03, 0.13), Vector3(0, 1.115, -0.05), "final_ink", 0.01)
	for x in [-0.055, 0.055]:
		box(c, "Lapel", Vector3(0.035, 0.27, 0.012), Vector3(x, 0.96, 0.065), "final_slate", 0.002, Vector3(0, 0, -x * 340))
	box(c, "Front", Vector3(0.012, 0.3, 0.008), Vector3(0, 0.72, 0.065), "final_slate", 0.001)

## A round dot, flat against a domino.
func _blob(at: Node, pos: Vector3, radius: float, material: String) -> void:
	rod(at, "Blob", pos, pos + Vector3(0, 0, 0.006), radius, material, 16)

## A picture of an animal, told apart by shape as well as colour: cat, rabbit, fish, duck, mouse.
func _animal(a: Node3D, kind: int) -> void:
	match kind:
		0:     # cat: a round head with two pointed ears
			_blob(a, Vector3(0, -0.015, 0), 0.065, "final_ink")
			for x in [-0.045, 0.045]:
				_point(a, "Ear", Vector3(x, 0.055, 0.004), Vector2(0.05, 0.07), 0.0, "final_ink")
			for x in [-0.025, 0.025]:
				_blob(a, Vector3(x, -0.005, 0.006), 0.011, "final_glow")
		1:     # rabbit: two long ears
			_blob(a, Vector3(0, -0.04, 0), 0.052, "final_rose")
			for x in [-0.026, 0.026]:
				box(a, "Ear", Vector3(0.03, 0.11, 0.006), Vector3(x, 0.045, 0.003), "final_rose", 0.001, Vector3(0, 0, -x * 250))
		2:     # fish: a long body and a tail
			box(a, "Body", Vector3(0.12, 0.08, 0.006), Vector3(-0.018, 0, 0.003), "final_teal", 0.002)
			_point(a, "Nose", Vector3(-0.098, 0, 0.003), Vector2(0.08, 0.042), 90.0, "final_teal")
			_point(a, "Tail", Vector3(0.068, 0, 0.003), Vector2(0.1, 0.056), 90.0, "final_teal")
			_blob(a, Vector3(-0.05, 0.012, 0.006), 0.011, "final_ink")
		3:     # duck: a body, a head up on one side, a beak
			box(a, "Body", Vector3(0.14, 0.066, 0.006), Vector3(0.01, -0.035, 0.003), "time_green", 0.002)
			_blob(a, Vector3(-0.035, 0.035, 0), 0.045, "time_green")
			_point(a, "Beak", Vector3(-0.095, 0.03, 0.003), Vector2(0.038, 0.048), 90.0, "final_ink")
			_blob(a, Vector3(-0.042, 0.047, 0.006), 0.01, "final_ink")
		4:     # mouse: two big round ears
			for x in [-0.052, 0.052]:
				_blob(a, Vector3(x, 0.042, 0), 0.042, "time_wood")
			_point(a, "Face", Vector3(0, -0.03, 0.004), Vector2(0.12, 0.11), 180.0, "time_wood")
			_blob(a, Vector3(0, -0.075, 0.006), 0.013, "final_ink")

## A person in a child's strokes, standing on the node's own origin, `high` tall. A coat colour makes it Mara.
func _figure(at: Node, high: float, coat: Variant) -> void:
	var thick := high * 0.028
	var strokes := []
	for i in 8:     # the head, in eight strokes
		var a := TAU * i / 8.0
		var c := Vector3(cos(a), sin(a), 0) * high * 0.11 + Vector3(0, high * 0.87, 0)
		strokes.append([c, Vector2(high * 0.09, thick), rad_to_deg(a) + 90.0])
	for side in [-1.0, 1.0]:
		# sides of the coat: flared for her, straight for him
		strokes.append([Vector3(side * high * (0.11 if coat != null else 0.095), high * 0.53, 0), Vector2(high * 0.35, thick), 90.0 + (side * 14.0 if coat != null else 0.0)])
		strokes.append([Vector3(side * high * 0.19, high * 0.56, 0), Vector2(high * 0.28, thick), side * -55.0])           # arms
		strokes.append([Vector3(side * high * 0.07, high * 0.17, 0), Vector2(high * 0.34, thick), 90.0 + side * 6.0])      # legs
	strokes.append([Vector3(0, high * 0.72, 0), Vector2(high * 0.19, thick), 0.0])
	strokes.append([Vector3(0, high * 0.355, 0), Vector2(high * (0.31 if coat != null else 0.2), thick), 0.0])
	if coat != null:     # coloured in, and rubbed out first
		var fill := box(at, "Coat", Vector3(high * 0.2, high * 0.34, 0.004), Vector3(0, high * 0.535, -0.004), coat, 0.001)
		fill.add_to_group("mara_yellow", true)
	for s in strokes:
		box(at, "Stroke", Vector3(s[1].x, s[1].y, 0.006), s[0], "final_ink", 0.001, Vector3(0, 0, s[2]))

## The four things for the baskets, standing on a floor 0.18 below the node: ball, duck, block, wooden rabbit.
func _toy(t: Node3D, kind: int) -> void:
	var base := -0.285
	match kind:
		0:
			var ball := SphereMesh.new()
			ball.radius = 0.095
			ball.height = 0.19
			mesh(t, "Ball", ball, "final_rose", Vector3(0, base + 0.215, 0.04))
		1:
			box(t, "Body", Vector3(0.19, 0.11, 0.13), Vector3(0.01, base + 0.18, 0.04), "time_green", 0.05)
			box(t, "Head", Vector3(0.09, 0.09, 0.09), Vector3(-0.055, base + 0.27, 0.04), "time_green", 0.042)
			box(t, "Beak", Vector3(0.05, 0.025, 0.05), Vector3(-0.11, base + 0.265, 0.04), "final_cream", 0.008)
		2:
			box(t, "Block", Vector3(0.18, 0.18, 0.13), Vector3(0, base + 0.215, 0.04), "final_teal", 0.012)
		3:
			box(t, "Body", Vector3(0.16, 0.17, 0.11), Vector3(0, base + 0.21, 0.04), "time_white", 0.06)
			box(t, "Skull", Vector3(0.12, 0.11, 0.1), Vector3(0, base + 0.33, 0.05), "time_white", 0.048)
			for x in [-0.033, 0.033]:
				box(t, "Ear", Vector3(0.032, 0.14, 0.022), Vector3(x, base + 0.45, 0.04), "time_white", 0.01, Vector3(0, 0, -x * 180))

## A square button on a wall with a triangle on it, turned that many degrees from pointing up. RoomTap "Arrow<i>".
func _arrow_button(r: Node3D, i: int, pos: Vector3, turn: float) -> void:
	var arrow: Node3D = interactive(r, RoomTap.new(), "Arrow%d" % i, {"what": "arrow%d" % i}, pos)
	box(arrow, "Plate", Vector3(0.32, 0.32, 0.03), Vector3(0, 0, -0.02), "time_steel", 0.012)
	_point(arrow, "Point", Vector3.ZERO, Vector2(0.2, 0.18), turn, "final_paper")
	solid(arrow, Vector3(0.35, 0.35, 0.08), Vector3.ZERO)

## A circle (0) or a square (1) of half-width `half`, flat on a wall, `out` in front of the node.
func _shape(at: Node, kind: int, half: float, out: float, material: String) -> void:
	if kind == 0:
		rod(at, "Round", Vector3(0, 0, out - 0.004), Vector3(0, 0, out + 0.004), half, material, 24)
	else:
		box(at, "Square", Vector3(half * 1.8, half * 1.8, 0.008), Vector3(0, 0, out), material, 0.001)

## Door 091: a hill inside a concrete hall, and the sky drawn on the far wall.
func _room_091() -> void:
	var r: Node3D = final_room(root, 91, KiteRoom.new(), 7.0, 6.0, "bed_hill", "final_wall", "time_green")
	r.number = 91
	r.far_reach = 3.2
	for hill in [Vector3(-2.7, 0, -5.2), Vector3(2.9, 0, -5.0), Vector3(-3.0, 0, -1.4)]:
		lathe(r, "Hill", [Vector2(0.9, 0.0), Vector2(0.55, 0.3), Vector2(0.001, 0.45)], "time_green", hill)
	for i in 10:      # the wind, drawn in the air
		var k := -1.0 if i % 2 == 0 else 1.0
		box(r, "Gust", Vector3(0.008, 0.012, 0.5 + 0.1 * (i % 3)), Vector3(k * 3.44, 1.1 + 0.23 * i, -1.2 - 0.45 * i), "final_cream", 0.002)
	var data: Dictionary = LevelManager.read_json("res://data/world5_puzzles.json")["091"][0]
	box(r, "Sky", Vector3(2.34, 2.34, 0.02), KiteRoom.CENTRE + Vector3(0, 0, -0.05), "final_slate", 0.01)
	for c in 36:
		box(r, "Cell", Vector3(0.35, 0.35, 0.008), KiteRoom.spot(c) + Vector3(0, 0, -0.035), "prison_dark", 0.003)
	for c in data.trees:
		var tree := group(r, "Tree", KiteRoom.spot(int(c)))
		rod(tree, "Trunk", Vector3(0, -0.15, 0), Vector3(0, 0.02, 0), 0.028, "time_wood", 8)
		for p in [Vector3(-0.06, 0.03, 0), Vector3(0.06, 0.03, 0), Vector3(0, 0.1, 0)]:
			rod(tree, "Leaves", p + Vector3(0, 0, -0.02), p + Vector3(0, 0, 0.01), 0.075, "time_green", 14)
	var post := group(r, "Post", KiteRoom.spot(int(data.post)))
	rod(post, "Pole", Vector3(-0.07, -0.15, 0), Vector3(-0.07, 0.15, 0), 0.016, "final_paper", 8)
	_point(post, "Flag", Vector3(0.0, 0.09, 0), Vector2(0.14, 0.13), -90.0, "final_glow")
	for i in data.ribbons.size():
		var bow := group(r, "Ribbon%d" % i, KiteRoom.spot(int(data.ribbons[i])))
		_point(bow, "Left", Vector3(-0.065, 0, 0), Vector2(0.14, 0.13), -90.0, "final_teal")
		_point(bow, "Right", Vector3(0.065, 0, 0), Vector2(0.14, 0.13), 90.0, "final_teal")
		box(bow, "Knot", Vector3(0.04, 0.04, 0.02), Vector3.ZERO, "final_cream", 0.006)
	var kite := group(r, "Kite", KiteRoom.spot(int(data.start)))
	box(kite, "Cloth", Vector3(0.17, 0.17, 0.015), Vector3(0, 0.02, 0), "final_rose", 0.004, Vector3(0, 0, 45))
	box(kite, "Spar", Vector3(0.012, 0.23, 0.008), Vector3(0, 0.02, 0.012), "final_paper", 0.001)
	box(kite, "Spar", Vector3(0.23, 0.012, 0.008), Vector3(0, 0.02, 0.012), "final_paper", 0.001)
	box(kite, "Tail", Vector3(0.012, 0.09, 0.008), Vector3(0.02, -0.14, 0), "final_paper", 0.001, Vector3(0, 0, 25))
	var places := [Vector3(0, 3.18, -5.9), Vector3(1.45, 1.75, -5.9), Vector3(0, 0.34, -5.9), Vector3(-1.45, 1.75, -5.9)]
	for i in 4:
		var arrow: Node3D = interactive(r, RoomTap.new(), "Arrow%d" % i, {"what": "arrow%d" % i}, places[i])
		box(arrow, "Plate", Vector3(0.4, 0.4, 0.03), Vector3(0, 0, -0.02), "time_steel", 0.015)
		_point(arrow, "Point", Vector3.ZERO, Vector2(0.26, 0.24), -90.0 * i, "final_paper")
		solid(arrow, Vector3(0.44, 0.44, 0.08), Vector3.ZERO)
	# the winds to come: this move's, then the next two
	label(r, "WIND", Vector3(2.55, 2.92, -5.94), Vector3.ZERO, 0.14, Color(0.95, 0.97, 1.0))
	for i in 3:
		var size := 0.42 if i == 0 else 0.24
		var at := Vector3(2.55, [2.45, 1.9, 1.45][i], -5.93)
		box(r, "Plate", Vector3(size + 0.1, size + 0.1, 0.02), at + Vector3(0, 0, -0.03), "time_dark" if i > 0 else "time_steel", 0.015)
		var wind := group(r, "Wind%d" % i, at)
		box(wind, "Shaft", Vector3(size * 0.2, size * 0.5, 0.012), Vector3(0, -size * 0.2, 0), "final_glow", 0.002)
		_point(wind, "Head", Vector3(0, size * 0.22, 0), Vector2(size * 0.65, size * 0.42), 0.0, "final_glow")
	posts(r, -4.4)
	note_card(r, note(91), Vector3(-2.55, 1.9, -5.94))

## Door 092: a white corridor, eleven chairs in a row, a coat sitting on each. The twelfth is empty.
func _room_092() -> void:
	var r: Node3D = final_room(root, 92, ChairRow.new(), 4.0, 16.0, "bed_chairs", "time_white", "final_floor")
	(r.get_node("Light") as OmniLight3D).light_energy = 1.1
	var far := OmniLight3D.new()
	far.light_color = Color(0.84, 0.92, 0.95)
	far.light_energy = 0.7
	far.omni_range = 6.0
	put(r, far, "Light2", Vector3(0, 2.8, -13.5))
	for i in 11:
		var seat := group(r, "Seat%d" % i, Vector3(-1.45, 0, ChairRow.chair_z(i)), 90.0)     # +z faces the walkway
		_chair(seat, Vector3.ZERO, 0.0, 0.48, "time_dark")
		solid(seat, Vector3(0.5, 1.3, 0.6), Vector3(0, 0.65, 0.05))
		_coat(group(seat, "Coat"))
	var empty := group(r, "Empty", Vector3(-0.95, 0, ChairRow.EMPTY), 62.0)
	_chair(empty, Vector3.ZERO, 0.0, 0.48, "time_dark")
	solid(empty, Vector3(0.5, 1.1, 0.5), Vector3(0, 0.55, 0))
	var card: Node3D = interactive(r, RoomTap.new(), "Card", {"what": "card"}, Vector3(-1.12, 0.065, ChairRow.chair_z(10) + 0.24), 90.0)
	box(card, "Paper", Vector3(0.2, 0.13, 0.008), Vector3.ZERO, "final_paper", 0.001, Vector3(-18, 0, 0))
	for k in 3:
		box(card, "Line", Vector3(0.14, 0.008, 0.002), Vector3(0, 0.03 - 0.03 * k, 0.007), "final_ink", 0.001, Vector3(-18, 0, 0))
	solid(card, Vector3(0.28, 0.2, 0.1), Vector3.ZERO)
	note_card(r, note(92), Vector3(0, 2.4, -15.94), 0.0, 2.6)

## Door 093: a ruin floor under cell lights, and the rug of dominoes hung on the far wall.
func _room_093() -> void:
	var r: Node3D = final_room(root, 93, DominoRoom.new(), 8.0, 6.0, "bed_rug", "prison_wall", "ruin_slate")
	r.number = 93
	r.far_reach = 3.6
	box(r, "Fringe", Vector3(3.1, 2.75, 0.01), DominoRoom.CENTRE + Vector3(0, 0, -0.07), "final_teal", 0.004)
	box(r, "Rug", Vector3(2.9, 2.55, 0.012), DominoRoom.CENTRE + Vector3(0, 0, -0.06), "final_slate", 0.004)
	for i in 8:
		var slot: Node3D = interactive(r, RoomTap.new(), "Slot%d" % i, {"what": "slot%d" % i}, DominoRoom.spot(i) + Vector3(0, 0, -0.04))
		box(slot, "Mark", Vector3(0.56, 0.3, 0.006), Vector3.ZERO, "prison_dark", 0.002, Vector3(0, 0, -45.0 * i))
		solid(slot, Vector3(0.4, 0.4, 0.03), Vector3.ZERO)
		var link := group(r, "Match%d" % i, DominoRoom.spot(i + 0.5, DominoRoom.RADIUS - 0.22))
		rod(link, "Dot", Vector3(0, 0, -0.02), Vector3(0, 0, 0.01), 0.04, "final_glow", 12)
	var tiles: Array = LevelManager.read_json("res://data/world5_puzzles.json")["093"][0].tiles
	for i in 8:
		var tile: Node3D = interactive(r, RoomTap.new(), "Domino%d" % i, {"what": "domino%d" % i}, DominoRoom.tray(i))
		box(tile, "Picked", Vector3(0.62, 0.36, 0.01), Vector3(0, 0, -0.022), "final_glow", 0.004)
		box(tile, "Wood", Vector3(0.56, 0.3, 0.03), Vector3.ZERO, "final_paper", 0.012)
		box(tile, "Middle", Vector3(0.012, 0.24, 0.004), Vector3(0, 0, 0.016), "final_ink", 0.001)
		_animal(group(tile, "A", Vector3(-0.14, 0, 0.022)), int(tiles[i][0]))
		_animal(group(tile, "B", Vector3(0.14, 0, 0.022)), int(tiles[i][1]))
		solid(tile, Vector3(0.56, 0.3, 0.06), Vector3.ZERO)
	posts(r, -4.4)
	note_card(r, note(93), Vector3(0, 3.36, -5.94))

## Door 094: her drawing across the far wall, and two paper figures standing in front of it.
func _room_094() -> void:
	var r: Node3D = final_room(root, 94, RubRoom.new(), 7.0, 6.0, "bed_drawing", "time_wall_then", "time_floor_then")
	r.far_reach = 3.4
	var d := group(r, "Drawing", Vector3(0, 0, -5.95))
	box(d, "Sheet", Vector3(4.6, 2.5, 0.01), Vector3(0, 1.55, 0), "final_paper", 0.002)
	box(d, "Day", Vector3(1.55, 2.3, 0.008), Vector3(1.45, 1.55, 0.006), "time_moon", 0.002)
	rod(d, "Sun", Vector3(1.85, 2.3, 0.008), Vector3(1.85, 2.3, 0.016), 0.2, "time_white", 24)
	box(d, "Grass", Vector3(1.55, 0.12, 0.006), Vector3(1.45, 0.46, 0.012), "time_green", 0.002)
	box(d, "Doorway", Vector3(0.76, 1.72, 0.006), Vector3(0.25, 1.25, 0.01), "final_ink", 0.002)
	for x in [-0.42, 0.42]:
		box(d, "Post", Vector3(0.09, 1.75, 0.008), Vector3(0.25 + x, 1.27, 0.014), "time_steel", 0.002)
	box(d, "Lintel", Vector3(0.93, 0.09, 0.008), Vector3(0.25, 2.15, 0.014), "time_steel", 0.002)
	# the small ones she drew herself: the tall man, and the girl in her yellow coat
	var man := group(d, "Man", Vector3(-1.75, 1.75, 0.012))
	_figure(man, 0.55, null)
	var girl := group(d, "Girl", Vector3(-1.25, 1.75, 0.012))
	_figure(girl, 0.38, "mara_crayon")
	for who in [["His", "his", 1.25, null], ["Hers", "hers", 0.9, "mara_crayon"]]:
		var f: Node3D = interactive(r, RoomTap.new(), who[0], {"what": who[1]}, RubRoom.HOME[who[0]])
		var high: float = who[2]
		box(f, "Paper", Vector3(high * 0.5, high * 1.04, 0.008), Vector3(0, high * 0.5 + 0.02, -0.012), "time_white", 0.003)
		_figure(group(f, "Lines"), high, who[3])
		solid(f, Vector3(high * 0.55, high * 1.05, 0.08), Vector3(0, high * 0.52, 0))
	var door_tap: Node3D = interactive(r, RoomTap.new(), "Doorway", {"what": "doorway"}, Vector3(0.25, 1.75, -5.93))
	solid(door_tap, Vector3(0.7, 0.7, 0.02), Vector3.ZERO)
	var corner: Node3D = interactive(r, RoomTap.new(), "Corner", {"what": "corner"}, Vector3(2.0, 0.62, -5.93))
	box(corner, "Slip", Vector3(0.36, 0.16, 0.006), Vector3.ZERO, "time_white", 0.002, Vector3(0, 0, -7))
	for k in 2:
		box(corner, "Line", Vector3(0.26, 0.014, 0.002), Vector3(0, 0.025 - 0.05 * k, 0.006), "final_ink", 0.001, Vector3(0, 0, -7))
	solid(corner, Vector3(0.42, 0.24, 0.04), Vector3.ZERO)
	note_card(r, note(94), Vector3(0, 3.18, -5.93))

## Door 095: the corridor once more, in red-grey emergency light, with Door 100 drawn on the far wall.
func _room_095() -> void:
	var r: Node3D = final_room(root, 95, LastTime.new(), 4.0, 16.0, "bed_last", "final_wall", "final_floor")
	var light := r.get_node("Light") as OmniLight3D
	light.light_color = Color(0.95, 0.60, 0.62)
	light.light_energy = 1.3
	var far := OmniLight3D.new()
	far.light_color = Color(0.90, 0.64, 0.68)
	far.light_energy = 0.9
	far.omni_range = 7.0
	put(r, far, "Light2", Vector3(0, 2.8, -13.0))
	for z in [-1.5, -4.5, -7.5, -10.5, -13.5]:
		box(r, "Alarm", Vector3(0.9, 0.04, 0.12), Vector3(0, 3.57, z), "final_warn", 0.01)
	for i in 5:
		var k := -1.0 if i % 2 == 0 else 1.0
		var speaker := group(r, "Speaker%d" % i, Vector3(k * 1.94, 1.9, LastTime.SPEAKERS[i]), -90.0 * k)     # +z comes out of the wall
		box(speaker, "Case", Vector3(0.34, 0.46, 0.08), Vector3.ZERO, "prison_dark", 0.02)
		for n in 5:
			box(speaker, "Slot", Vector3(0.24, 0.018, 0.01), Vector3(0, 0.1 - 0.055 * n, 0.043), "time_steel", 0.002)
		if i == 4:
			continue
		var screen := group(r, "Screen%d" % i, Vector3(k * 1.94, 1.45, LastTime.SPEAKERS[i] - 0.85), -90.0 * k)
		box(screen, "Case", Vector3(0.92, 0.74, 0.05), Vector3.ZERO, "prison_dark", 0.015)
		box(screen, "Glass", Vector3(0.82, 0.64, 0.012), Vector3(0, 0, 0.028), "prison_screen", 0.002)
		var back := group(screen, "Back")
		box(back, "Coat", Vector3(0.24, 0.32, 0.006), Vector3(0, -0.04, 0.04), "final_paper", 0.002)
		rod(back, "Head", Vector3(0, 0.19, 0.037), Vector3(0, 0.19, 0.043), 0.065, "final_ink", 18)
		for x in [-0.06, 0.06]:
			box(back, "Leg", Vector3(0.07, 0.13, 0.006), Vector3(x, -0.25, 0.04), "final_ink", 0.002)
		box(back, "Seam", Vector3(0.01, 0.26, 0.002), Vector3(0, -0.06, 0.045), "final_slate", 0.001)
	var waiting := group(r, "Waiting", Vector3(-1.87, 2.22, LastTime.SPEAKERS[4]))
	box(waiting, "Lamp", Vector3(0.06, 0.07, 0.07), Vector3.ZERO, "final_warn", 0.025)
	var label_tap: Node3D = interactive(r, RoomTap.new(), "Label", {"what": "label"}, Vector3(-1.93, 1.3, LastTime.SPEAKERS[4]), 90.0)
	box(label_tap, "Slip", Vector3(0.34, 0.14, 0.008), Vector3.ZERO, "final_paper", 0.002)
	for n in 2:
		box(label_tap, "Line", Vector3(0.26, 0.012, 0.002), Vector3(0, 0.025 - 0.05 * n, 0.006), "final_ink", 0.001)
	solid(label_tap, Vector3(0.4, 0.22, 0.08), Vector3.ZERO)
	# Door 100 as a drawing: its frame and its number, chalked on the wall
	var drawn := group(r, "Drawn", Vector3(0, 0, -15.94))
	for x in [-0.72, 0.72]:
		box(drawn, "Post", Vector3(0.05, 2.2, 0.01), Vector3(x, 1.1, 0), "final_paper", 0.002)
	box(drawn, "Top", Vector3(1.49, 0.05, 0.01), Vector3(0, 2.2, 0), "final_paper", 0.002)
	box(drawn, "Handle", Vector3(0.14, 0.05, 0.01), Vector3(0.5, 1.1, 0), "final_paper", 0.002)
	label(drawn, "100", Vector3(0, 1.62, 0.012), Vector3.ZERO, 0.42, Color(0.90, 0.92, 0.95))
	note_card(r, note(95), Vector3(0, 2.85, -15.94), 0.0, 2.4)

## Door 096: a two-floor ruin drawn on the far wall: a ledge for each floor, a pulley and two baskets.
func _room_096() -> void:
	var r: Node3D = final_room(root, 96, BasketRoom.new(), 7.0, 6.0, "bed_treehouse", "ruin_slate", "time_wood")
	r.number = 96
	r.far_reach = 3.8
	for y in [BasketRoom.TOP, BasketRoom.BOTTOM]:
		for k in [-1.0, 1.0]:
			box(r, "Ledge", Vector3(1.55, 0.06, 0.3), Vector3(k * 2.25, y - 0.2, -5.85), "time_wood", 0.012)
	for k in [-1.0, 1.0]:
		var x: float = k * BasketRoom.BASKET_X
		rod(r, "Wheel", Vector3(x, BasketRoom.WHEEL, -5.95), Vector3(x, BasketRoom.WHEEL, -5.8), 0.14, "time_steel", 20)
	box(r, "Beam", Vector3(1.9, 0.09, 0.09), Vector3(0, BasketRoom.WHEEL + 0.17, -5.9), "time_wood", 0.012)
	for side in 2:
		var basket := group(r, "Basket" + "AB"[side])
		box(basket, "Floor", Vector3(1.08, 0.05, 0.24), Vector3(0, -0.2, 0.02), "time_wood", 0.01)
		box(basket, "Back", Vector3(1.08, 0.3, 0.02), Vector3(0, -0.04, -0.09), "time_dark", 0.006)
		for x in [-0.55, 0.55]:
			box(basket, "End", Vector3(0.04, 0.3, 0.24), Vector3(x, -0.05, 0.02), "time_wood", 0.008)
			rod(basket, "Handle", Vector3(x, 0.08, -0.06), Vector3(0, 0.55, -0.06), 0.012, "final_cream", 6)
		box(group(r, "Rope" + "AB"[side]), "Line", Vector3(0.022, 1.0, 0.022), Vector3.ZERO, "final_cream", 0.002)
	for i in 4:
		var t: Node3D = interactive(r, RoomTap.new(), BasketRoom.THINGS[i], {"what": "thing%d" % i}, Vector3(BasketRoom.SHELF[i], BasketRoom.TOP, BasketRoom.Z))
		_toy(t, i)
		box(t, "Tag", Vector3(0.25, 0.14, 0.012), Vector3(0, -0.255, 0.15), "final_ink", 0.004)
		var weight: int = TwoBaskets.WEIGHTS[i]
		for n in weight:     # its weight, as that many big dots, four to a row
			var in_row := mini(4, weight - 4 * (n / 4))
			var at := Vector3((n % 4 - (in_row - 1) * 0.5) * 0.062, -0.255 + (0.0 if weight <= 4 else 0.03 - 0.06 * (n / 4)), 0.156)
			rod(t, "Dot", at, at + Vector3(0, 0, 0.008), 0.021, "final_paper", 10)
		solid(t, Vector3(0.25, 0.58, 0.14), Vector3(0, -0.01, 0.1))
	var lever: Node3D = interactive(r, RoomTap.new(), "Lever", {"what": "lever"}, Vector3(0, 1.45, -5.9))
	box(lever, "Plate", Vector3(0.3, 0.5, 0.04), Vector3.ZERO, "time_steel", 0.015)
	var handle := group(lever, "Handle", Vector3(0, -0.12, 0.04))
	rod(handle, "Stick", Vector3.ZERO, Vector3(0, 0.26, 0.08), 0.028, "final_cream", 8)
	box(handle, "Knob", Vector3(0.1, 0.1, 0.1), Vector3(0, 0.28, 0.09), "final_rose", 0.045)
	solid(lever, Vector3(0.36, 0.56, 0.16), Vector3(0, 0, 0.04))
	var count := label(r, "PULLS  0", Vector3(2.35, 3.2, -5.94), Vector3.ZERO, 0.17, Color(0.95, 0.97, 1.0))
	count.name = "Count"
	posts(r, -4.4)
	note_card(r, note(96), Vector3(-2.35, 3.15, -5.94))

## Door 097: a night seen through a car window: a wall of nine windows, and the picture of home beside it.
func _room_097() -> void:
	var r: Node3D = final_room(root, 97, WindowRoom.new(), 7.0, 6.0, "bed_car", "prison_dark", "time_dark")
	r.number = 97
	r.far_reach = 3.6
	var data: Array = LevelManager.read_json("res://data/world5_puzzles.json")["097"]
	box(r, "Block", Vector3(1.72, 1.72, 0.03), WindowRoom.CENTRE + Vector3(0, 0, -0.06), "final_slate", 0.02)
	for i in 9:
		var win := group(r, "Win%d" % i, WindowRoom.spot(i))
		box(win, "Dark", Vector3(0.42, 0.42, 0.012), Vector3(0, 0, -0.035), "final_ink", 0.004)
		var lit := group(win, "Lit")
		box(lit, "Light", Vector3(0.4, 0.4, 0.012), Vector3(0, 0, -0.022), "time_moon", 0.004)
		for k in [Vector2(0.016, 0.4), Vector2(0.4, 0.016)]:
			box(win, "Bar", Vector3(k.x, k.y, 0.008), Vector3(0, 0, -0.012), "time_dark", 0.001)
	for m in 12:
		var cells := WindowSlide.line_of(m)
		# the arrow sits at the end of the line that the lights slide toward
		var end: int = cells[0] if m / 3 == 0 or m / 3 == 2 else cells[2]
		var out: Vector3 = [Vector3(-1, 0, 0), Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, -1, 0)][m / 3]
		_arrow_button(r, m, WindowRoom.spot(end) + out * 0.55, [90.0, -90.0, 0.0, 180.0][m / 3])
	label(r, "HOME", Vector3(-2.35, 2.55, -5.94), Vector3.ZERO, 0.17, Color(0.95, 0.97, 1.0))
	box(r, "Frame", Vector3(0.82, 0.82, 0.02), Vector3(-2.35, 1.95, -5.95), "final_cream", 0.01)
	for i in 9:
		var small := group(r, "Home%d" % i, Vector3(-2.35 + (i % 3 - 1) * 0.24, 1.95 + (1 - i / 3) * 0.24, -5.93))
		box(small, "Dark", Vector3(0.2, 0.2, 0.006), Vector3.ZERO, "final_ink", 0.002)
		box(group(small, "Lit"), "Light", Vector3(0.18, 0.18, 0.006), Vector3(0, 0, 0.006), "time_moon", 0.002)
	var count := label(r, "PICTURE 1 OF 2", Vector3(2.35, 2.2, -5.94), Vector3.ZERO, 0.15, Color(0.95, 0.97, 1.0))
	count.name = "Count"
	var last: Node3D = interactive(r, RoomTap.new(), "Last", {"what": "last"}, WindowRoom.spot(8))
	solid(last, Vector3(0.4, 0.4, 0.04), Vector3.ZERO)
	posts(r, -4.4)
	note_card(r, note(97), Vector3(0, 3.28, -5.94))

## Door 098: the floor of blocks, drawn on the far wall, between old stone and dead screens.
func _room_098() -> void:
	var r: Node3D = final_room(root, 98, PedalRoom.new(), 7.0, 6.0, "bed_blocks", "ruin_slate", "prison_wall")
	r.number = 98
	r.far_reach = 3.2
	for x in [-3.0, -2.2, 2.2, 3.0]:
		box(r, "Screen", Vector3(0.66, 0.44, 0.03), Vector3(x, 0.75, -5.93), "prison_screen", 0.012)
	var data: Dictionary = LevelManager.read_json("res://data/world5_puzzles.json")["098"][0]
	box(r, "Floor98", Vector3(2.34, 2.34, 0.02), PedalRoom.CENTRE + Vector3(0, 0, -0.06), "final_slate", 0.01)
	for c in 36:
		box(r, "Cell", Vector3(0.355, 0.355, 0.008), PedalRoom.spot(c) + Vector3(0, 0, -0.045), "prison_dark", 0.003)
	for shape in 2:
		var colour := "final_rose" if shape == 0 else "final_teal"
		for c in data.blocks[shape]:
			var block := group(r, "Block%d" % int(c), PedalRoom.spot(int(c)))
			var up := group(block, "Up")
			box(up, "Body", Vector3(0.34, 0.34, 0.07), Vector3.ZERO, colour, 0.025)
			_shape(up, shape, 0.085, 0.045, "final_paper")
			var down := group(block, "Down")
			_shape(down, shape, 0.13, -0.036, colour)
			_shape(down, shape, 0.1, -0.032, "prison_dark")
		for c in data.pedals[shape]:
			var pedal := group(r, "Pedal", PedalRoom.spot(int(c)))
			_shape(pedal, shape, 0.12, -0.02, "time_steel")
			_shape(pedal, shape, 0.075, -0.008, colour)
			_shape(pedal, shape, 0.028, 0.004, "final_paper")
	var basket := group(r, "Basket", PedalRoom.spot(int(data.goal)))
	box(basket, "Tub", Vector3(0.24, 0.13, 0.05), Vector3(0, -0.05, 0), "time_wood", 0.02)
	for x in [-0.09, 0.09]:
		box(basket, "Side", Vector3(0.022, 0.13, 0.02), Vector3(x, 0.06, 0), "time_wood", 0.006)
	box(basket, "Handle", Vector3(0.2, 0.022, 0.02), Vector3(0, 0.125, 0), "time_wood", 0.006)
	var rabbit := group(r, "Rabbit", PedalRoom.spot(int(data.start)))
	box(rabbit, "Body", Vector3(0.17, 0.13, 0.04), Vector3(0, -0.06, 0), "time_white", 0.018)
	box(rabbit, "Head", Vector3(0.12, 0.1, 0.045), Vector3(0, 0.04, 0.003), "time_white", 0.02)
	for x in [-0.033, 0.033]:
		box(rabbit, "Ear", Vector3(0.028, 0.11, 0.02), Vector3(x, 0.13, 0), "time_white", 0.008, Vector3(0, 0, -x * 250))
		box(rabbit, "Eye", Vector3(0.016, 0.018, 0.006), Vector3(x * 0.8, 0.05, 0.028), "final_ink", 0.002)
	var places := [Vector3(0, 3.14, -5.9), Vector3(1.42, 1.75, -5.9), Vector3(0, 0.36, -5.9), Vector3(-1.42, 1.75, -5.9)]
	for i in 4:
		_arrow_button(r, i, places[i], -90.0 * i)
	posts(r, -4.4)
	note_card(r, note(98), Vector3(-2.55, 1.9, -5.94))

## Door 099: the floor grid with its gates and plates, drawn on the far wall, under the teal light of the Chrono Core.
func _room_099() -> void:
	var r: Node3D = final_room(root, 99, EchoRoom.new(), 7.0, 6.0, "bed_core", "prison_wall", "final_floor")
	r.number = 99
	r.far_reach = 3.4
	var core := SphereMesh.new()
	core.radius = 0.16
	core.height = 0.32
	mesh(r, "Core", core, "final_glow", Vector3(2.45, 3.05, -5.6))
	for i in 35:
		var tile := group(r, "Tile%d" % i)
		box(tile, "Floor", Vector3(0.34, 0.34, 0.012), Vector3(0, 0, -0.04), "prison_dark", 0.004)
		for k in 2:
			var colour := "final_rose" if k == 0 else "final_teal"
			var plate := group(tile, "Plate" + "AB"[k])
			_shape(plate, k, 0.13, -0.028, colour)
			_shape(plate, k, 0.085, -0.022, "prison_dark")
			var gate := group(tile, "Gate" + "AB"[k])
			for x in [-0.16, 0.16]:
				box(gate, "Post", Vector3(0.028, 0.34, 0.03), Vector3(x, 0, 0), colour, 0.004)
			var bars := group(gate, "Bars")
			for x in [-0.08, 0.0, 0.08]:
				box(bars, "Bar", Vector3(0.028, 0.32, 0.025), Vector3(x, 0, 0), colour, 0.004)
			_shape(bars, k, 0.06, 0.03, colour)
		var out := group(tile, "Exit")
		box(out, "Door", Vector3(0.22, 0.3, 0.012), Vector3(0, 0, -0.028), "final_paper", 0.003)
		box(out, "Handle", Vector3(0.04, 0.02, 0.01), Vector3(0.06, -0.01, -0.018), "final_ink", 0.001)
	for who in [["Ghost", "final_glow"], ["Me", "final_cream"]]:
		var f := group(r, who[0])
		box(f, "Body", Vector3(0.13, 0.14, 0.02), Vector3(0, -0.045, 0), who[1], 0.008)
		rod(f, "Head", Vector3(0, 0.085, -0.008), Vector3(0, 0.085, 0.008), 0.055, who[1], 18)
		for x in [-0.02, 0.02]:
			box(f, "Eye", Vector3(0.014, 0.018, 0.004), Vector3(x, 0.092, 0.012), "final_ink", 0.001)
	var places := [Vector3(0, 2.95, -5.9), Vector3(1.55, 1.75, -5.9), Vector3(0, 0.55, -5.9), Vector3(-1.55, 1.75, -5.9)]
	for i in 4:
		_arrow_button(r, i, places[i], -90.0 * i)
	var again: Node3D = interactive(r, RoomTap.new(), "Remember", {"what": "remember"}, Vector3(2.4, 1.35, -5.9))
	box(again, "Plate", Vector3(0.9, 0.34, 0.03), Vector3(0, 0, -0.02), "time_steel", 0.012)
	label(again, "REMEMBER", Vector3(0, 0, 0.0), Vector3.ZERO, 0.14, Color(0.95, 0.97, 1.0))
	solid(again, Vector3(0.94, 0.4, 0.08), Vector3.ZERO)
	var count := label(r, "ROOM 1 OF 3", Vector3(2.4, 2.25, -5.94), Vector3.ZERO, 0.15, Color(0.95, 0.97, 1.0))
	count.name = "Count"
	posts(r, -4.4)
	note_card(r, note(99), Vector3(-2.65, 1.9, -5.94))

## Door 100: a bare room at the end of the corridor, the dark behind the door, and what the endings need, all hidden until
## then: Door 001 from its other side, the front door with the morning behind it, the tape, and Mara.
func _room_100() -> void:
	var r: Node3D = put(root, ThresholdRoom.new(), "Room100", Vector3(0, 0, FAR))
	r.far_reach = 3.0
	var far := -ThresholdRoom.DEPTH
	block(r, "Floor", Vector3(7.4, 0.2, 8.0), Vector3(0, -0.1, far * 0.5), "final_floor")
	box(r, "Roof", Vector3(7.4, 0.2, 8.3), Vector3(0, HALL_H + 0.1, far * 0.5), "time_dark", 0.01)
	for s in [-1.0, 1.0]:
		block(r, "Side", Vector3(0.3, HALL_H, 8.3), Vector3(s * 3.65, HALL_H * 0.5, far * 0.5), "final_wall")
		block(r, "Front", Vector3(1.6, HALL_H, 0.3), Vector3(s * 2.8, HALL_H * 0.5, -0.15), "final_wall")
		block(r, "Back", Vector3(2.7, HALL_H, 0.3), Vector3(s * 2.15, HALL_H * 0.5, far - 0.15), "final_wall")
	block(r, "BackOver", Vector3(1.6, HALL_H - 2.6, 0.3), Vector3(0, 2.6 + (HALL_H - 2.6) * 0.5, far - 0.15), "final_wall")
	var light := OmniLight3D.new()
	light.light_color = Color(0.78, 0.90, 0.92)
	light.light_energy = 1.3
	light.omni_range = 8.0
	put(r, light, "Light", Vector3(0, 3.0, -3.6))
	var bed: RoomAmbience = put(r, RoomAmbience.new(), "Ambience")
	bed.sound = "bed_threshold"
	bed.inside = AABB(Vector3(-3.5, -0.5, FAR - 8.0), Vector3(7.0, 4.0, 9.0))
	bed.loudness = -12.0
	# the door
	var frame := group(r, "Door100", Vector3(0, 0, far))
	for k in [-1.0, 1.0]:
		box(frame, "Post", Vector3(0.14, 2.7, 0.2), Vector3(k * 0.87, 1.35, 0.04), "time_steel", 0.02)
	box(frame, "Lintel", Vector3(1.88, 0.14, 0.2), Vector3(0, 2.67, 0.04), "time_steel", 0.02)
	var pivot: Node3D = put(r, RoomPart.new(), "Pivot", Vector3(-0.8, 0, far + 0.02))
	box(pivot, "Slab", Vector3(1.59, 2.59, 0.07), Vector3(0.8, 1.3, 0), "prison_dark", 0.02)
	for y in [0.62, 2.0]:
		box(pivot, "Panel", Vector3(1.2, 0.95, 0.02), Vector3(0.75, y, 0.04), "prison_dark", 0.02)
	label(pivot, "100", Vector3(0.75, 2.0, 0.056), Vector3.ZERO, 0.42, Color(0.86, 0.92, 0.95, 0.85), "barlow-condensed-latin-600-normal", false)
	var face: Node3D = interactive(pivot, RoomTap.new(), "Face", {"what": "face"}, Vector3(0.8, 1.3, 0))
	solid(face, Vector3(1.59, 2.59, 0.08), Vector3.ZERO)
	_handle(pivot, "Handle", "handle", Vector3(1.4, 1.15, 0.05))
	var second := _handle(r, "Second", "second", Vector3(1.2, 1.15, far + 0.02))
	box(second, "Lit", Vector3(0.24, 0.5, 0.008), Vector3(0, 0, 0.0), "final_glow", 0.003)
	# the light that runs round the frame: up the right side, along the top, down the left
	for i in ThresholdRoom.RING:
		var at := Vector3(0.99, 0.25 + 0.5 * i, 0) if i < 5 else (Vector3(0.75 - 0.5 * (i - 5), 2.79, 0) if i < 9 else Vector3(-0.99, 2.25 - 0.5 * (i - 9), 0))
		box(r, "Ring%d" % i, Vector3(0.46, 0.035, 0.03) if i >= 5 and i < 9 else Vector3(0.035, 0.46, 0.03), at + Vector3(0, 0, far + 0.08), "final_glow", 0.006)
	# one lamp for each world
	for w in range(1, 6):
		var lamp: Node3D = interactive(r, RoomTap.new(), "Lamp%d" % w, {"what": "lamp%d" % w}, Vector3(-1.75, 2.35 - 0.3 * (w - 1), far + 0.03))
		box(lamp, "Case", Vector3(0.52, 0.24, 0.05), Vector3.ZERO, "time_steel", 0.012)
		rod(lamp, "Lens", Vector3(-0.13, 0, 0.02), Vector3(-0.13, 0, 0.05), 0.07, "time_lamp_off", 20)
		label(lamp, str(w), Vector3(0.12, 0, 0.03), Vector3.ZERO, 0.13, Color(0.95, 0.97, 1.0))
		solid(lamp, Vector3(0.54, 0.27, 0.1), Vector3.ZERO)
	# her drawing on the floor: the door, one figure gone from it, one out in the daylight
	var drawing: Node3D = interactive(r, RoomTap.new(), "Drawing", {"what": "drawing"}, Vector3(1.9, 0.012, -5.9), -12.0)
	var paper := group(drawing, "Paper")
	paper.rotation_degrees.x = -90
	box(paper, "Sheet", Vector3(1.0, 0.7, 0.006), Vector3.ZERO, "final_paper", 0.002)
	box(paper, "Day", Vector3(0.36, 0.64, 0.004), Vector3(0.28, 0, 0.004), "time_moon", 0.001)
	box(paper, "Doorway", Vector3(0.24, 0.5, 0.004), Vector3(-0.12, -0.03, 0.006), "time_white", 0.001)
	for x in [-0.25, 0.01]:
		box(paper, "Post", Vector3(0.025, 0.53, 0.004), Vector3(x, -0.02, 0.008), "final_ink", 0.001)
	box(paper, "Lintel", Vector3(0.285, 0.025, 0.004), Vector3(-0.12, 0.24, 0.008), "final_ink", 0.001)
	for i in 5:      # where the lines were
		box(paper, "Rubbed", Vector3(0.14 - 0.02 * (i % 3), 0.012, 0.003), Vector3(-0.12 + 0.012 * (i % 2), 0.12 - 0.07 * i, 0.0095), "time_steel", 0.001, Vector3(0, 0, 14 - 9 * i))
	_figure(group(paper, "Girl", Vector3(0.28, -0.24, 0.01)), 0.4, "mara_crayon")
	solid(drawing, Vector3(1.0, 0.06, 0.7), Vector3(0, 0.02, 0))
	# her light behind the door
	var veil := box(r, "Veil", Vector3(1.6, 2.6, 0.02), Vector3(0, 1.3, far - 0.2), "mara_light", 0.002)
	veil.add_to_group("mara_yellow", true)
	var gold := OmniLight3D.new()
	gold.light_color = Color(1.0, 0.82, 0.36)
	gold.light_energy = 2.4
	gold.omni_range = 5.0
	gold.shadow_enabled = true
	put(r, gold, "Gold", Vector3(-0.35, 2.1, far - 0.7))
	var spill := OmniLight3D.new()      # what comes round the edge of the door, on the floor and the wall
	spill.light_color = gold.light_color
	spill.omni_range = 2.2
	put(r, spill, "Spill", Vector3(1.15, 0.7, far + 0.45))
	_her(group(r, "Mara", Vector3(0, 0, -9.8)), 1.0)
	var hood: Node3D = r.get_node("Mara/Hood")
	hood.position = Vector3(0, 1.36, -0.16)
	hood.rotation_degrees.x = -28.6
	# the dark, and Door 001 standing in it, from the side he never saw
	solid(r, Vector3(4.4, 0.2, 12.0), Vector3(0, -0.1, far - 6.0))
	var dark := group(r, "Dark")
	box(dark, "Floor", Vector3(4.4, 0.04, 12.0), Vector3(0, -0.02, far - 6.3), "final_ink", 0.002)
	box(dark, "Roof", Vector3(4.4, 0.1, 12.0), Vector3(0, HALL_H + 0.05, far - 6.3), "time_dark", 0.002)
	for k in [-1.0, 1.0]:
		box(dark, "Side", Vector3(0.1, HALL_H, 12.0), Vector3(k * 2.2, HALL_H * 0.5, far - 6.3), "time_dark", 0.002)
	box(dark, "End", Vector3(4.4, HALL_H, 0.1), Vector3(0, HALL_H * 0.5, far - 12.3), "time_dark", 0.002)
	var one := group(r, "Door001", Vector3(0, 0, -16.0))
	door_frame(one)
	door_leaf(group(one, "Leaf", Vector3(0, 1.06, 0)), "001")
	var knock: Node3D = interactive(r, RoomTap.new(), "Knock", {"what": "knock"}, Vector3(0, 1.1, -16.0))
	solid(knock, Vector3(1.4, 2.2, 0.2), Vector3.ZERO)
	var glim := OmniLight3D.new()
	glim.light_color = Color(0.70, 0.82, 0.95)
	glim.omni_range = 4.5
	put(r, glim, "Far", Vector3(0.5, 2.7, -14.2))
	# the tape for the first room
	var tape := group(r, "Tape12", Vector3(0, 0, -20))
	box(tape, "Case", Vector3(0.30, 0.09, 0.20), Vector3(0, 0.045, 0), "prison_dark", 0.012)
	for x in [-0.075, 0.075]:
		rod(tape, "Reel", Vector3(x, 0.09, -0.03), Vector3(x, 0.097, -0.03), 0.055, "time_steel", 20)
		rod(tape, "Hub", Vector3(x, 0.097, -0.03), Vector3(x, 0.102, -0.03), 0.016, "final_ink", 12)
	box(tape, "Slip", Vector3(0.24, 0.004, 0.06), Vector3(0, 0.092, 0.062), "final_paper", 0.001)
	label(tape, "TAPE 12", Vector3(0, 0.0955, 0.062), Vector3(-90, 0, 0), 0.05, Color(0.05, 0.07, 0.12), "caveat-latin-500-normal", false)
	tape.rotation_degrees.y = 90
	_front_door(r)

func _handle(at: Node, node_name: String, what: String, pos: Vector3) -> Node3D:
	var h: Node3D = interactive(at, RoomTap.new(), node_name, {"what": what}, pos)
	box(h, "Plate", Vector3(0.16, 0.42, 0.03), Vector3(0, 0, 0.01), "time_steel", 0.012)
	rod(h, "Spindle", Vector3(0, 0, 0.02), Vector3(0, 0, 0.1), 0.02, "chrome")
	rod(h, "Lever", Vector3(0.02, 0, 0.1), Vector3(-0.2, 0, 0.1), 0.018, "chrome")
	solid(h, Vector3(0.36, 0.5, 0.18), Vector3(-0.04, 0, 0.06))
	return h

## The front door of the facility, behind where World 5 begins, and the morning on the other side of it.
func _front_door(r: Node3D) -> void:
	var d: Node3D = put(r, RoomPart.new(), "FrontDoor", Vector3(0, 0, NEAR - FAR))
	for k in [-1.0, 1.0]:
		box(d, "Post", Vector3(0.1, 2.5, 0.36), Vector3(k * 0.98, 1.25, 0.14), "time_steel", 0.015)
		var leaf := group(d, "LeafL" if k < 0 else "LeafR", Vector3(k * 0.93, 0, 0.12))
		box(leaf, "Slab", Vector3(0.925, 2.42, 0.06), Vector3(-k * 0.465, 1.24, 0), "time_steel", 0.012)
		box(leaf, "Bar", Vector3(0.7, 0.06, 0.05), Vector3(-k * 0.465, 1.05, -0.06), "chrome", 0.02)
	box(d, "Lintel", Vector3(2.06, 0.1, 0.36), Vector3(0, 2.5, 0.14), "time_steel", 0.015)
	box(d, "Strip", Vector3(1.84, 0.03, 0.1), Vector3(0, 0.015, 0.06), "final_morning", 0.004)
	var exit: Node3D = interactive(d, RoomTap.new(), "Exit", {"what": "exit"}, Vector3(0, 1.25, 0.1))
	solid(exit, Vector3(1.9, 2.5, 0.16), Vector3.ZERO)
	var o := group(r, "Outside", Vector3(0, 0, NEAR - FAR + 0.3))
	solid(o, Vector3(30, 0.2, 40), Vector3(0, -0.1, 20))
	box(o, "Grass", Vector3(90, 0.1, 80), Vector3(0, -0.06, 40), "time_green", 0.004)
	box(o, "Path", Vector3(2.4, 0.04, 60), Vector3(0, -0.01, 30), "ruin_pale", 0.004)
	box(o, "Wall", Vector3(30, 6.0, 0.1), Vector3(0, 5.6, 0.0), "final_wall", 0.004)
	for k in [-1.0, 1.0]:
		box(o, "Wall", Vector3(14.0, 2.6, 0.1), Vector3(k * 8.0, 1.3, 0.0), "final_wall", 0.004)
	for i in 14:
		var side_x := -1.0 if i % 2 == 0 else 1.0
		var tree := group(o, "Tree", Vector3(side_x * (5.0 + (i * 7) % 9), 0, 9.0 + i * 3.1))
		rod(tree, "Trunk", Vector3.ZERO, Vector3(0, 1.6, 0), 0.14, "time_wood_old", 8)
		for n in 3:
			lathe(tree, "Leaves", [Vector2(1.5 - 0.35 * n, 0), Vector2(0.01, 1.9)], "time_green", Vector3(0, 1.2 + 1.0 * n, 0), Vector3.ZERO, 12)
	for i in 3:
		var hill := SphereMesh.new()
		hill.radius = 26.0
		hill.height = 14.0 + 4.0 * i
		mesh(o, "Hill", hill, "time_green", Vector3(-34.0 + 33.0 * i, -1.0, 78.0 + 5.0 * (i % 2)))
