extends RuinKit
## Builds scenes/worlds/world_02_ruins/ruins.tscn.
## Run:  timeout 120 godot --headless res://tools/build_world_02.tscn
## It OVERWRITES that scene. Once you start moving things by hand in the editor, stop running it.
## It does not touch World 1: it only writes the ruin materials and ruins.tscn.

const COURT := 16.0        ## radius of terrace I
const WALL_H := 6.0
const SEGMENTS := 48       ## wall pieces round the court, 7.5 degrees each
## Degrees from north (-z, clockwise) of the five arches, and the gap the player comes in by.
const ARCHES := {21: 240.0, 22: 300.0, 23: 0.0, 24: 60.0, 25: 120.0}
const ENTRY := 180.0
## Terrace II lies past the fifth arch, up a long stair: its middle, and the arches round it.
const TERRACE_2 := Vector3(48.76, 4.0, 28.15)
const ARCHES_2 := {26: 0.0, 27: 60.0, 28: 120.0, 29: 180.0, 30: 240.0}
const ENTRY_2 := 300.0
## Terrace III is east of II and higher again: its middle, its arches, the way in, and the way out of II towards it.
const TERRACE_3 := Vector3(100.0, 8.0, 28.15)
const ARCHES_3 := {31: 330.0, 32: 30.0, 33: 90.0, 34: 150.0, 35: 210.0}
const ENTRY_3 := 270.0
const EXIT_3 := 180.0
const TERRACE_4 := Vector3(100.0, 12.0, 92.0)
const ARCHES_4 := {36: 60.0, 37: 120.0, 38: 180.0, 39: 240.0, 40: 300.0}
const ENTRY_4 := 0.0
const GALLERY_H := 3.6      ## Door 027's walls: low enough to stay under the court above it
const EXIT_2 := 90.0

func _ready() -> void:
	make_ruin_materials()
	_world()
	get_tree().quit()

func _environment(at: Node) -> void:
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.012, 0.02, 0.04)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.42, 0.52, 0.66)
	e.ambient_light_energy = 0.42
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	e.tonemap_exposure = 1.2
	e.ssao_enabled = true
	e.ssao_radius = 1.0
	e.glow_enabled = true
	e.glow_intensity = 0.5
	e.glow_hdr_threshold = 1.1
	e.volumetric_fog_enabled = true
	e.volumetric_fog_density = 0.01
	e.volumetric_fog_albedo = Color(0.55, 0.66, 0.8)
	e.volumetric_fog_length = 50.0
	e.adjustment_enabled = true
	e.adjustment_contrast = 1.05
	var w := WorldEnvironment.new()
	w.environment = e
	put(at, w, "WorldEnvironment")

func _world() -> void:
	root = Node3D.new()
	root.name = "Ruins"
	root.set_script(load("res://scripts/worlds/world_02.gd"))
	_environment(root)
	_sky(group(root, "Sky"))
	_landing(group(root, "Landing"))
	_court(group(root, "Terrace1_OuterCourt"))
	_room_022()
	_room_023()
	_room_024()
	_room_025()
	_court_2()
	_room_026()
	_room_027()
	_room_028()
	_room_029()
	_room_030()
	_room_031()
	_room_032()
	_room_033()
	_room_034()
	_room_035()
	_room_036()
	_room_037()
	_room_038()
	_room_039()
	_room_040()
	_court_3()
	_stair_3()
	_court_4()
	_stair_4()
	var arrival: Array = Worlds.info(2).arrival
	var spawn := Marker3D.new()
	put(root, spawn, "Spawn", Vector3(arrival[0], arrival[1], arrival[2]), Vector3(0, rad_to_deg(arrival[3]), 0))
	finish("res://scenes/worlds/world_02_ruins/ruins.tscn")

## Door 021, in the first arch: the gate with the hollow and the crayon sun, the clay sun on its stand, and the first evidence.
func _door_021(r: Node3D) -> void:
	var deg: float = ARCHES[21]
	var a := deg_to_rad(deg)
	var at := group(r, "Door021", Vector3(sin(a) * COURT, 0, -cos(a) * COURT), -deg)
	var gate: Node3D = interactive(at, SunGate.new(), "SunGate", {}, Vector3.ZERO)
	var stone := gate_stone(gate)
	lathe(stone, "Hollow", [Vector2(0.21, 0.0), Vector2(0.17, 0.03), Vector2(0.15, 0.004), Vector2(0.001, 0.004)], "ruin_eye_off", Vector3(0, 1.3, 0.155), Vector3(90, 0, 0))
	var set_sun := group(stone, "SetSun", Vector3(0, 1.3, 0.17))
	_clay_sun(set_sun)
	# the crayon sun with legs, drawn by someone small
	var c := Vector3(0.02, 2.2, 0.165)
	for i in 10:
		var t0 := TAU * i / 10.0
		var t1 := TAU * (i + 1) / 10.0
		var wob := 0.27 + 0.025 * sin(i * 2.3)
		var wob2 := 0.27 + 0.025 * sin((i + 1) * 2.3)
		crayon(stone, c + Vector3(cos(t0), sin(t0), 0) * wob, c + Vector3(cos(t1), sin(t1), 0) * wob2)
		if sin(t0) > -0.6:
			crayon(stone, c + Vector3(cos(t0), sin(t0), 0) * 0.34, c + Vector3(cos(t0 + 0.08), sin(t0 + 0.08), 0) * 0.5)
	for x in [-0.12, 0.11]:
		crayon(stone, c + Vector3(x, -0.27, 0), c + Vector3(x * 1.4, -0.66, 0))
		crayon(stone, c + Vector3(x * 1.4, -0.66, 0), c + Vector3(x * 2.3, -0.66, 0))
	# behind the gate: a shallow alcove with a little cold light and two small hands
	mesh(at, "Glow", SphereMesh.new(), "moon_fire", Vector3(0, 0.4, -0.7)).scale = Vector3.ONE * 0.3
	for x in [-0.35, 0.35]:
		box(at, "Palm", Vector3(0.14, 0.15, 0.02), Vector3(x, 1.0, -0.79), "ruin_marble", 0.01)
		for i in 4:
			box(at, "Finger", Vector3(0.025, 0.09, 0.02), Vector3(x - 0.055 + 0.036 * i, 1.11, -0.79), "ruin_marble", 0.005)
	var niche: Node3D = interactive(at, SunNiche.new(), "SunNiche", {}, Vector3(2.3, 0, 1.2))
	box(niche, "Stand", Vector3(0.55, 0.85, 0.45), Vector3(0, 0.425, 0), "ruin_slate", 0.04)
	box(niche, "Top", Vector3(0.65, 0.08, 0.55), Vector3(0, 0.89, 0), "ruin_marble", 0.02)
	solid(niche, Vector3(0.65, 1.15, 0.55), Vector3(0, 0.575, 0))
	var sun := group(niche, "Sun", Vector3(0, 1.08, 0))
	_clay_sun(sun)
	# very low on the left post: the evidence
	var mark: Node3D = interactive(at, Readable.new(), "FirstSun", {"clue": "evidence_first_sun", "prompt": "Look at the small scratch"}, Vector3(-1.3, 0.35, 0.47))
	for i in 8:
		var t := TAU * i / 8.0
		rod(mark, "Scratch", Vector3(cos(t), sin(t), 0) * 0.04, Vector3(cos(t), sin(t), 0) * 0.075, 0.005, "ruin_eye_off", 5)
	label(mark, "age 4", Vector3(0, -0.14, 0.004), Vector3.ZERO, 0.06, Color(0.2, 0.25, 0.3))
	solid(mark, Vector3(0.34, 0.34, 0.05), Vector3(0, -0.04, 0))

func _clay_sun(at: Node) -> void:
	lathe(at, "Disc", [Vector2(0.001, -0.01), Vector2(0.11, 0.0), Vector2(0.09, 0.03), Vector2(0.001, 0.035)], "ruin_clay", Vector3.ZERO, Vector3(90, 0, 0))
	for i in 9:
		var t := TAU * i / 9.0 + 0.2
		if sin(t) > -0.7:
			rod(at, "Ray", Vector3(cos(t), sin(t), 0) * 0.11, Vector3(cos(t), sin(t), 0) * 0.16, 0.013, "ruin_clay", 6)
	for x in [-0.04, 0.04]:
		rod(at, "Leg", Vector3(x, -0.09, 0), Vector3(x * 1.3, -0.17, 0), 0.015, "ruin_clay", 6)

## The room behind an arch of terrace I: the stair down and the walls, with a light on the stair and one over the room.
func _room(n: int, node_name: String, width: float, depth: float, material: String, ambience: String, wall_h := 5.0) -> Node3D:
	var terrace := Vector3.ZERO      # which court the arch is in
	var deg: float = ARCHES.get(n, 0.0)
	if ARCHES_2.has(n):
		terrace = TERRACE_2
		deg = ARCHES_2[n]
	elif ARCHES_3.has(n):
		terrace = TERRACE_3
		deg = ARCHES_3[n]
	elif ARCHES_4.has(n):
		terrace = TERRACE_4
		deg = ARCHES_4[n]
	var a := deg_to_rad(deg)
	var r := stair_room(root, node_name, terrace + Vector3(sin(a) * COURT, 0, -cos(a) * COURT), -deg, width, depth, wall_h, material)
	for spot in [["StairLight", Vector3(0, 0.6, -5.0), 0.9, 8.0], ["RoomLight", Vector3(3.75 + width * 0.5, 1.6, -7.5), 1.0, 12.0]]:
		var light := OmniLight3D.new()
		light.light_color = Color(0.7, 0.86, 1.0)
		light.light_energy = spot[2]
		light.omni_range = spot[3]
		put(r, light, spot[0], spot[1])
	# the room's own quiet bed (RoomAmbience checks a box in the world, so the turned room is boxed here)
	var turn := Transform3D(Basis(Vector3.UP, deg_to_rad(-deg)), r.position)
	var box_in_world := turn * AABB(Vector3(3.75, -ROOM_DROP - 0.5, -7.5 - depth * 0.5), Vector3(width, 5.0, depth))
	put(r, RoomAmbience.new(), "Ambience")
	r.get_node("Ambience").set("sound", ambience)
	r.get_node("Ambience").set("inside", box_in_world)
	r.get_node("Ambience").set("loudness", -16.0)
	return r

## Door 022: nine lamps in the floor, the toys they were lit for, and on the far wall the picture of all nine burning.
func _room_022() -> void:
	var r := _room(22, "Room022_Lamps", 12.0, 12.0, "ruin_slate", "bed_lamps")
	var low := -ROOM_DROP
	var room: Node3D = interactive(r, LampRoom.new(), "LampRoom", {}, Vector3.ZERO)
	for i in 9:
		var lamp: Node3D = interactive(room, FloorLamp.new(), "Lamp%d" % i, {"index": i}, LampRoom.lamp_pos(i) + Vector3(0, low, 0))
		lathe(lamp, "Bowl", [Vector2(0.28, 0.0), Vector2(0.24, 0.45), Vector2(0.5, 0.78), Vector2(0.5, 0.86), Vector2(0.4, 0.84), Vector2(0.001, 0.74)], "ruin_marble")
		lathe(lamp, "Coals", [Vector2(0.36, 0.79), Vector2(0.001, 0.82)], "ruin_eye_off")
		solid(lamp, Vector3(0.95, 0.9, 0.95), Vector3(0, 0.45, 0))
		var fire := group(lamp, "Fire", Vector3(0, 0.86, 0))
		for tongue in [[Vector3(0, 0.2, 0), 0.34, 0.5], [Vector3(0.13, 0.12, 0.08), 0.18, 0.26], [Vector3(-0.12, 0.13, -0.09), 0.16, 0.3]]:
			var m := mesh(fire, "Flame", SphereMesh.new(), "moon_fire", tongue[0])
			m.scale = Vector3(tongue[1], tongue[2], tongue[1])
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_toy(lamp, i, Vector3(-0.68, 0, 0))
	# the goal, as a carved panel: nine lamps, all burning
	var x1 := 3.75 + 12.0 - 0.17
	box(r, "Panel", Vector3(0.06, 2.0, 2.0), Vector3(x1, low + 2.6, -7.5), "ruin_marble", 0.03)
	for i in 9:
		var p := Vector3(x1 - 0.05, low + 2.6 + 0.55 * (1 - i / 3), -7.5 + 0.55 * (i % 3 - 1))
		box(r, "Cup", Vector3(0.03, 0.07, 0.24), p + Vector3(0, -0.11, 0), "ruin_slate", 0.01)
		mesh(r, "PanelFire", SphereMesh.new(), "moon_fire", p + Vector3(0, 0.05, 0)).scale = Vector3(0.05, 0.2, 0.14)

## A small stone toy at a lamp's foot. It only decorates.
func _toy(at: Node, i: int, pos: Vector3) -> void:
	var t := group(at, "Toy", pos)
	match i % 3:
		0:      # a doll: a round head on a cone of a dress
			lathe(t, "Dress", [Vector2(0.1, 0.0), Vector2(0.03, 0.18), Vector2(0.001, 0.19)], "ruin_brick")
			mesh(t, "Head", SphereMesh.new(), "ruin_brick", Vector3(0, 0.23, 0)).scale = Vector3.ONE * 0.1
		1:      # a bear: two ears and a belly
			mesh(t, "Body", SphereMesh.new(), "ruin_moss", Vector3(0, 0.09, 0)).scale = Vector3.ONE * 0.18
			mesh(t, "Head", SphereMesh.new(), "ruin_moss", Vector3(0, 0.22, 0)).scale = Vector3.ONE * 0.12
			for z in [-0.055, 0.055]:
				mesh(t, "Ear", SphereMesh.new(), "ruin_moss", Vector3(0, 0.29, z)).scale = Vector3.ONE * 0.05
		_:      # a little boat
			box(t, "Hull", Vector3(0.14, 0.07, 0.28), Vector3(0, 0.04, 0), "ruin_clay", 0.03)
			rod(t, "Mast", Vector3(0, 0.07, 0), Vector3(0, 0.27, 0), 0.01, "ruin_clay", 6)
			box(t, "Flag", Vector3(0.01, 0.07, 0.09), Vector3(0, 0.23, 0.05), "ruin_marble", 0.002)

## Door 023: a tray of great stones set into the far wall, with a gap in its bottom edge, and cushions of stone about the floor.
func _room_023() -> void:
	var r := _room(23, "Room023_Gate", 8.0, 8.0, "ruin_moss", "bed_gate")
	var low := -ROOM_DROP
	r.get_node("RoomLight").light_energy = 2.0      # moss walls drink the light
	r.get_node("RoomLight").position.x = 9.0
	var room: Node3D = interactive(r, SlideRoom.new(), "SlideRoom", {}, Vector3.ZERO)
	var face := SlideRoom.FACE_X
	var mid := SlideRoom.MIDDLE_Z
	var cell := SlideRoom.CELL
	var top := SlideRoom.BOTTOM + cell * 5.0
	# the frame: a back, two sides, a top, and a bottom edge with a gap two cells wide in the middle
	box(room, "Back", Vector3(0.1, cell * 5.0, cell * 4.0), Vector3(face + 0.27, (top + SlideRoom.BOTTOM) * 0.5, mid), "ruin_eye_off", 0.01)
	for z in [-1.0, 1.0]:
		block(room, "Side", Vector3(0.45, cell * 5.0 + 0.4, 0.2), Vector3(face + 0.2, (top + SlideRoom.BOTTOM) * 0.5, mid + z * (cell * 2.0 + 0.1)), "ruin_marble")
		box(room, "Sill", Vector3(0.45, 0.2, cell), Vector3(face + 0.2, SlideRoom.BOTTOM - 0.1, mid + z * cell * 1.5), "ruin_marble", 0.03)
	block(room, "Top", Vector3(0.45, 0.2, cell * 4.0 + 0.4), Vector3(face + 0.2, top + 0.1, mid), "ruin_marble")
	solid(room, Vector3(0.3, cell * 5.0, cell * 4.0), Vector3(face + 0.25, (top + SlideRoom.BOTTOM) * 0.5, mid))
	var start := StoneSlide.new()
	var looks := ["ruin_marble", "ruin_slate", "ruin_slate", "ruin_brick", "ruin_brick", "ruin_brick"]
	for i in start.blocks.size():
		var b: Dictionary = start.blocks[i]
		var stone := group(room, "Block%d" % i, SlideRoom.spot(b.x, b.y, b.w, b.h, face + 0.12))
		box(stone, "Stone", Vector3(0.18, cell * b.h - 0.03, cell * b.w - 0.03), Vector3.ZERO, looks[i], 0.035)
		if i == 0:      # the sun-stone: a sun with legs carved into it
			lathe(stone, "Sun", [Vector2(0.2, 0.0), Vector2(0.17, 0.03), Vector2(0.001, 0.035)], "ruin_clay", Vector3(-0.09, 0.08, 0), Vector3(0, 0, 90))
			for k in 9:
				var t := TAU * k / 9.0 + 0.3
				if sin(t) > -0.75:
					rod(stone, "Ray", Vector3(-0.1, 0.08 + sin(t) * 0.24, cos(t) * 0.24), Vector3(-0.1, 0.08 + sin(t) * 0.36, cos(t) * 0.36), 0.022, "ruin_clay", 6)
			for z in [-0.09, 0.09]:
				rod(stone, "Leg", Vector3(-0.1, -0.11, z), Vector3(-0.1, -0.38, z * 1.4), 0.022, "ruin_clay", 6)
		else:
			box(stone, "Groove", Vector3(0.01, 0.03, cell * b.w * 0.55), Vector3(-0.092, 0, 0), "ruin_eye_off", 0.002)
	for y in start.height:
		for x in start.width:
			var c: Node3D = interactive(room, SlideCell.new(), "Cell%d_%d" % [x, y], {"cell": Vector2i(x, y)}, SlideRoom.spot(x, y, 1, 1, face))
			solid(c, Vector3(0.04, cell - 0.02, cell - 0.02), Vector3.ZERO)
	label(room, "Moves 0", Vector3(face - 0.03, top + 0.42, mid), Vector3(0, -90, 0), 0.16, Color(0.82, 0.9, 1.0), "barlow-condensed-latin-600-normal", false).name = "Counter"
	# the fort: soft stone cushions piled along the side walls
	var rng := RandomNumberGenerator.new()
	rng.seed = 23
	for side in [-1.0, 1.0]:
		for i in 5:
			var s := Vector3(rng.randf_range(0.8, 1.2), rng.randf_range(0.28, 0.42), rng.randf_range(0.7, 0.95))
			var p := Vector3(5.4 + 1.2 * i, low + s.y * 0.5 + (0.34 if i % 2 else 0.0), mid + side * 3.35)
			box(r, "Cushion", s, p, "ruin_brick" if i % 2 else "ruin_marble", 0.13, Vector3(rng.randf_range(-7, 7), rng.randf_range(-20, 20), rng.randf_range(-7, 7)))
			solid(r, s, p)

## Door 024: a long hall, four tall figures down each side, and a pale arch at the far end.
func _room_024() -> void:
	var r := _room(24, "Room024_Watchers", 18.0, 6.0, "ruin_slate", "bed_watchers")
	var low := -ROOM_DROP
	r.get_node("RoomLight").omni_range = 14.0
	r.get_node("RoomLight").light_energy = 1.3
	r.get_node("RoomLight").position.y = 1.2
	var hall: Node3D = interactive(r, WatcherHall.new(), "WatcherHall", {}, Vector3.ZERO)
	for i in 8:
		var side := -1.0 if i % 2 == 0 else 1.0
		var figure := group(hall, "Figure%d" % i, Vector3(6.6 + 3.5 * (i / 2), low, -7.5 + side * 2.2))
		lathe(figure, "Robe", [Vector2(0.45, 0.0), Vector2(0.3, 0.5), Vector2(0.24, 1.5), Vector2(0.34, 1.9), Vector2(0.12, 2.1), Vector2(0.001, 2.12)], "ruin_moss" if i % 3 == 0 else "ruin_slate")
		solid(figure, Vector3(0.8, 2.6, 0.8), Vector3(0, 1.3, 0))
		# the head faces its local -z; at rest that is straight across the hall
		var head := group(figure, "Head", Vector3(0, 2.42, 0), 180.0 if side < 0 else 0.0)
		box(head, "Face", Vector3(0.66, 0.6, 0.4), Vector3.ZERO, "ruin_marble", 0.14)
		for x in [-0.15, 0.15]:
			mesh(head, "WatcherEye", SphereMesh.new(), "moon_fire", Vector3(x, 0.04, -0.2)).scale = Vector3(0.22, 0.13, 0.05)
			mesh(head, "Pupil", SphereMesh.new(), "ruin_eye_off", Vector3(x, 0.04, -0.228)).scale = Vector3(0.07, 0.09, 0.03)
		box(head, "Brow", Vector3(0.56, 0.06, 0.05), Vector3(0, 0.19, -0.21), "ruin_slate", 0.02)
	var far := Vector3(21.55, low, -7.5)
	for z in [-0.9, 0.9]:
		box(r, "FarPost", Vector3(0.14, 2.6, 0.3), far + Vector3(0, 1.3, z), "ruin_marble", 0.03)
	box(r, "FarLintel", Vector3(0.14, 0.3, 2.1), far + Vector3(0, 2.75, 0), "ruin_marble", 0.03)
	mesh(r, "FarGlow", QuadMesh.new(), "moon_fire", far + Vector3(0.02, 1.3, 0), Vector3(0, -90, 0)).scale = Vector3(1.5, 2.5, 1)

## Door 025: the arcade behind the fifth arch. Rain, a channel on a low stone bed, a basin at its end, and the stair up.
func _room_025() -> void:
	var deg: float = ARCHES[25]
	var a := deg_to_rad(deg)
	var r := group(root, "Room025_Boats", Vector3(sin(a) * COURT, 0, -cos(a) * COURT), -deg)
	block(r, "Floor", Vector3(5.4, 0.2, 16.0), Vector3(0, -0.1, -8.0), "ruin_floor")
	# the stair up to the next terrace
	var slope := atan2(4.0, 7.0)
	solid(r, Vector3(5.4, 0.2, Vector2(7.0, 4.0).length()), Vector3(0, 2.0 - 0.1 / cos(slope), -19.5), Vector3(rad_to_deg(slope), 0, 0))
	for i in 16:
		box(r, "Step", Vector3(5.4, 0.25, 7.0 / 16.0), Vector3(0, 0.25 * (i + 1) - 0.125, -16.0 - 7.0 / 16.0 * (i + 0.5)), "ruin_floor", 0.01)
	block(r, "Head", Vector3(5.4, 0.2, 1.6), Vector3(0, 3.9, -23.8), "ruin_floor")
	for side in [-1.0, 1.0]:
		block(r, "Parapet", Vector3(0.4, 1.3, 15.6), Vector3(side * 2.75, 0.65, -8.2), "ruin_slate")
		block(r, "StairSide", Vector3(0.4, 5.4, 8.6), Vector3(side * 2.75, 2.7, -20.3), "ruin_brick")
		block(r, "Gatepost", Vector3(1.4, 3.0, 0.8), Vector3(side * 3.35, 5.5, -24.5), "ruin_brick")
		for i in 4:      # the arcade
			var z := -1.6 - 4.6 * i
			box(r, "Column", Vector3(0.42, 2.4, 0.42), Vector3(side * 2.75, 2.5, z), "ruin_marble", 0.05)
		box(r, "Beam", Vector3(0.46, 0.3, 14.4), Vector3(side * 2.75, 3.85, -8.5), "ruin_slate", 0.03)
	for x in [-1.0, 1.0]:
		var light := OmniLight3D.new()
		light.light_color = Color(0.7, 0.86, 1.0)
		light.light_energy = 1.0
		light.omni_range = 10.0
		put(r, light, "Light%d" % (0 if x < 0 else 1), Vector3(-1.2, 3.4, -6.0 if x < 0 else -17.0))
	var run: Node3D = interactive(r, BoatRun.new(), "BoatRun", {}, Vector3.ZERO)
	# the channel: a low stone bed with black water, and the basin it spills into
	block(r, "Bed", Vector3(0.7, 0.34, 11.4), Vector3(1.2, 0.17, -8.8), "ruin_slate")
	box(r, "Water", Vector3(0.48, 0.02, 11.4), Vector3(1.2, 0.345, -8.8), "ruin_water", 0.001)
	for x in [0.91, 1.49]:
		box(r, "Rim", Vector3(0.12, 0.1, 11.4), Vector3(x, 0.39, -8.8), "ruin_marble", 0.02)
	box(r, "BasinWater", Vector3(0.66, 0.02, 1.3), Vector3(1.2, 0.07, -15.17), "ruin_water", 0.001)
	for x in [0.83, 1.57]:
		block(r, "BasinRim", Vector3(0.1, 0.13, 1.4), Vector3(x, 0.065, -15.17), "ruin_marble")
	block(r, "BasinEnd", Vector3(0.84, 0.13, 0.1), Vector3(1.2, 0.065, -15.88), "ruin_marble")
	var step: Node3D = interactive(run, BoatStep.new(), "Step", {}, Vector3(0.35, 0, -2.2))
	box(step, "Stone", Vector3(0.6, 0.4, 0.6), Vector3(0, 0.2, 0), "ruin_marble", 0.05)
	solid(step, Vector3(0.6, 0.62, 0.6), Vector3(0, 0.31, 0))
	_paper_boat(group(step, "Paper", Vector3(0, 0.45, 0)))
	var head: Node3D = interactive(run, BoatChannel.new(), "Channel", {}, Vector3(1.2, 0.4, -3.5))
	solid(head, Vector3(0.6, 0.12, 0.8), Vector3.ZERO)
	_paper_boat(group(run, "Boat", BoatRun.START))
	var side: Node3D = interactive(run, BoatSide.new(), "Side", {"clue": "evidence_boat", "prompt": "Look at the boat's side"}, BoatRun.BASIN + Vector3(0, 0.06, 0))
	solid(side, Vector3(0.3, 0.22, 0.5), Vector3.ZERO)
	var slab_node := group(run, "Slab", Vector3(0, 4.0, -23.9))
	box(slab_node, "Stone", Vector3(5.2, 3.2, 0.35), Vector3(0, 1.6, 0), "ruin_slate", 0.05)
	solid(slab_node, Vector3(5.2, 3.2, 0.35), Vector3(0, 1.6, 0))
	_rain(run, Vector3(0, 6.5, -12.0))
	put(r, RoomAmbience.new(), "Ambience")
	r.get_node("Ambience").set("sound", "rain_ruin")
	r.get_node("Ambience").set("inside", Transform3D(Basis(Vector3.UP, -a), r.position) * AABB(Vector3(-3, -0.5, -24), Vector3(6, 7, 23.5)))
	r.get_node("Ambience").set("loudness", -10.0)

## Door 026: a brick hall with a mural in six pieces, the pieces on a ledge under it, and old tape marks on the wall.
func _room_026() -> void:
	var r := _room(26, "Room026_Mural", 8.0, 7.0, "ruin_brick", "bed_mural")
	var low := -ROOM_DROP
	var wall := 3.75 + 8.0 - 0.15      # the face of the far wall
	r.get_node("RoomLight").position = Vector3(wall - 2.4, 0.2, -7.5)
	r.get_node("RoomLight").light_energy = 1.2
	var room: Node3D = interactive(r, MuralRoom.new(), "MuralRoom", {}, Vector3.ZERO)
	var middle := Vector3(wall, low + 1.92, -7.5)
	var cell := MuralRoom.CELL
	box(room, "Plate", Vector3(0.06, cell * 2.0 + 0.18, cell * 3.0 + 0.18), middle + Vector3(-0.03, 0, 0), "ruin_marble", 0.02)
	var rules := MuralPieces.new()
	for s in rules.cols * rules.rows:
		var u := cell * (s % rules.cols - 1)
		var v := cell * (0.5 - s / rules.cols)
		box(room, "Recess", Vector3(0.004, cell - 0.02, cell - 0.02), middle + Vector3(-0.062, v, u), "ruin_slate", 0.001)
		var slot: Node3D = interactive(room, MuralSlot.new(), "Slot%d" % s, {"index": s}, middle + Vector3(-0.085, v, u))
		solid(slot, Vector3(0.02, cell - 0.02, cell - 0.02), Vector3.ZERO)
	for i in rules.cols * rules.rows:
		var s := rules.slot_of(i)
		var piece: Node3D = interactive(room, MuralPiece.new(), "Piece%d" % i, {"index": i}, Vector3(wall - 0.55, low + 0.76, -7.5 + 0.5 * (i - 2.5)))
		piece.scale = Vector3.ONE * MuralRoom.TRAY_SCALE
		var glow := box(piece, "Glow", Vector3(0.02, cell + 0.08, cell + 0.08), Vector3(0.02, 0, 0), "ruin_select", 0.005)
		glow.visible = false
		box(piece, "Tile", Vector3(0.04, cell - 0.012, cell - 0.012), Vector3.ZERO, "ruin_paper", 0.008)
		solid(piece, Vector3(0.05, cell - 0.01, cell - 0.01), Vector3.ZERO)
		_mural_strokes(piece, Vector2(cell * (s % rules.cols - 1), cell * (0.5 - s / rules.cols)))
	# the ledge the loose pieces stand on
	block(r, "Ledge", Vector3(0.36, 0.1, 3.2), Vector3(wall - 0.52, low + 0.49, -7.5), "ruin_marble")
	for z in [-1.4, 1.4]:
		block(r, "LedgeFoot", Vector3(0.3, 0.44, 0.2), Vector3(wall - 0.5, low + 0.22, -7.5 + z), "ruin_slate")
	# old tape marks carved in the wall, where it was mended before
	for mark in [[-1.5, 0.55, 35.0], [1.45, 0.68, -28.0], [-1.42, -0.6, -40.0], [1.55, -0.45, 22.0], [0.2, 0.98, 6.0]]:
		box(r, "TapeMark", Vector3(0.008, 0.08, 0.34), middle + Vector3(-0.004, mark[1], mark[0]), "ruin_marble", 0.002, Vector3(mark[2], 0, 0))
	# once it is whole: a strip of tape over one crack, in his hand
	var tape: Node3D = interactive(room, MuralTape.new(), "Tape", {"clue": "evidence_tape", "prompt": "Look at the strip of tape"}, middle + Vector3(-0.132, 0.44, cell * 0.5))
	box(tape, "Strip", Vector3(0.004, 0.11, 0.36), Vector3.ZERO, "ruin_tape", 0.001, Vector3(-7, 0, 0))
	label(tape, "Mended. E.", Vector3(-0.005, 0, 0), Vector3(-7, -90, 0), 0.064, Color(0.1, 0.12, 0.2), "caveat-latin-500-normal", false)
	solid(tape, Vector3(0.012, 0.12, 0.36), Vector3.ZERO)

## The part of her picture that falls on one piece. `at` is the piece's middle in the picture (u to the right, v up).
## Her first sun with legs (Door 021), and round it things only one piece has: cloud, birds, house, flower.
func _mural_strokes(piece: Node3D, at: Vector2) -> void:
	var half := MuralRoom.CELL * 0.5 - 0.02
	var window := PackedVector2Array([at + Vector2(-half, -half), at + Vector2(half, -half), at + Vector2(half, half), at + Vector2(-half, half)])
	var lines := []      # [material, width, points]
	var sun := Vector2(0, 0.14)
	var ring := []
	for i in 15:
		var t := TAU * i / 14.0
		ring.append(sun + Vector2(cos(t), sin(t)) * (0.26 + 0.022 * sin((i % 14) * 2.3)))
	lines.append(["mara_crayon", 0.034, ring])
	for i in 10:
		var t := TAU * i / 10.0 + 0.1
		if sin(t) > -0.6:
			lines.append(["mara_crayon", 0.034, [sun + Vector2(cos(t), sin(t)) * 0.32, sun + Vector2(cos(t), sin(t)) * 0.48]])
	for x in [-1.0, 1.0]:
		lines.append(["mara_crayon", 0.034, [Vector2(x * 0.1, -0.11), Vector2(x * 0.15, -0.55), Vector2(x * 0.26, -0.55)]])
	lines.append(["wax_blue", 0.028, [Vector2(-0.94, 0.30), Vector2(-0.98, 0.35), Vector2(-0.96, 0.41), Vector2(-0.90, 0.43), Vector2(-0.86, 0.42), Vector2(-0.84, 0.49), Vector2(-0.78, 0.54), Vector2(-0.70, 0.54), Vector2(-0.65, 0.49), Vector2(-0.64, 0.45), Vector2(-0.58, 0.47), Vector2(-0.52, 0.44), Vector2(-0.50, 0.38), Vector2(-0.53, 0.32), Vector2(-0.58, 0.30), Vector2(-0.94, 0.30)]])
	for bird in [[Vector2(0.66, 0.46), 1.0], [Vector2(0.86, 0.22), 0.65]]:
		var c: Vector2 = bird[0]
		var k: float = bird[1]
		lines.append(["ruin_eye_off", 0.022, [c + Vector2(-0.16, 0) * k, c + Vector2(-0.08, 0.08) * k, c, c + Vector2(0.08, 0.08) * k, c + Vector2(0.16, 0) * k]])
	lines.append(["ruin_clay", 0.032, [Vector2(-0.92, -0.58), Vector2(-0.92, -0.26), Vector2(-0.54, -0.26), Vector2(-0.54, -0.58)]])
	lines.append(["wax_red", 0.032, [Vector2(-0.97, -0.26), Vector2(-0.73, -0.06), Vector2(-0.49, -0.26), Vector2(-0.97, -0.26)]])
	lines.append(["ruin_clay", 0.026, [Vector2(-0.78, -0.58), Vector2(-0.78, -0.42), Vector2(-0.68, -0.42), Vector2(-0.68, -0.58)]])
	var head := Vector2(0.74, -0.24)
	lines.append(["wax_green", 0.028, [Vector2(0.72, -0.6), head + Vector2(0, -0.1)]])
	lines.append(["wax_green", 0.028, [Vector2(0.73, -0.46), Vector2(0.86, -0.38), Vector2(0.74, -0.42)]])
	for i in 5:
		var t := TAU * i / 5.0 + 0.3
		lines.append(["wax_red", 0.03, [head, head + Vector2(cos(t - 0.35), sin(t - 0.35)) * 0.13, head + Vector2(cos(t + 0.35), sin(t + 0.35)) * 0.13, head]])
	var ground := []
	for i in 23:
		ground.append(Vector2(-1.04 + 2.08 * i / 22.0, -0.61 + 0.018 * sin(i * 1.9)))
	lines.append(["wax_green", 0.03, ground])
	for line in lines:
		for part in Geometry2D.intersect_polyline_with_polygon(PackedVector2Array(line[2]), window):
			for k in part.size() - 1:
				if part[k].distance_to(part[k + 1]) < 0.008:
					continue
				var a := Vector3(-0.022, part[k].y - at.y, part[k].x - at.x)
				var b := Vector3(-0.022, part[k + 1].y - at.y, part[k + 1].x - at.x)
				if line[0] == "mara_crayon":
					crayon(piece, a, b, line[1])
				else:
					rod(piece, "Wax", a, b, line[1] * 0.5, line[0], 6).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

## Door 027: a long black gallery of pillars with a chalk line on its floor and a pale door at the end.
func _room_027() -> void:
	var r := _room(27, "Room027_Gallery", 58.0, 12.0, "ruin_slate", "bed_gallery", GALLERY_H)
	var low := -ROOM_DROP
	r.get_node("RoomLight").free()
	box(r, "Ceiling", Vector3(58.3, 0.2, 12.3), Vector3(32.75, low + GALLERY_H + 0.05, -7.5), "gallery_black", 0.001)
	var hall: Node3D = interactive(r, GalleryHall.new(), "GalleryHall", {}, Vector3.ZERO)
	var line := ChalkLine.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 27
	# her line: short, unsteady strokes of chalk
	var strokes := group(hall, "Line")
	for i in line.points.size() - 1:
		var a: Vector2 = line.points[i]
		var b: Vector2 = line.points[i + 1]
		var n := int(ceil(a.distance_to(b) / 0.55))
		var last := a
		for k in range(1, n + 1):
			var at := a.lerp(b, float(k) / n)
			if k < n:
				at += (b - a).orthogonal().normalized() * rng.randf_range(-0.035, 0.035)
			crayon(strokes, Vector3(last.x, low + 0.004, last.y), Vector3(at.x, low + 0.004, at.y), rng.randf_range(0.04, 0.065))
			last = at
	# pillars either side, never nearer the line than a stride and a half
	var edges := group(hall, "Edges")
	var count := 0
	for x in range(8, 59, 5):
		for z in [-12.2, -9.4, -5.6, -2.8]:
			var p := Vector2(x + rng.randf_range(-1.2, 1.2), z + rng.randf_range(-0.5, 0.5))
			if line.distance(p) < 1.7:
				continue
			box(r, "Pillar", Vector3(0.7, GALLERY_H, 0.7), Vector3(p.x, low + GALLERY_H * 0.5, p.y), "ruin_slate", 0.05)
			solid(r, Vector3(0.7, GALLERY_H, 0.7), Vector3(p.x, low + GALLERY_H * 0.5, p.y))
			box(edges, "Edge%d" % count, Vector3(0.015, 3.2, 0.015), Vector3(p.x - 0.36, low + 1.8, p.y + (0.36 if p.y < -7.5 else -0.36)), "gallery_edge", 0.001)
			count += 1
	# the tall one, who only ever walks past
	var tall := group(hall, "Tall", Vector3(0, low, -7.5))
	lathe(tall, "Body", [Vector2(0.3, 0.0), Vector2(0.17, 1.2), Vector2(0.24, 2.0), Vector2(0.07, 2.25), Vector2(0.001, 2.3)], "gallery_figure")
	mesh(tall, "Head", SphereMesh.new(), "gallery_figure", Vector3(0, 2.5, 0)).scale = Vector3(0.26, 0.38, 0.26)
	tall.visible = false
	var door: Node3D = interactive(hall, GalleryDoor.new(), "PaleDoor", {}, Vector3(GalleryHall.DOOR_X, low, -7.5))
	box(door, "Leaf", Vector3(0.1, 2.75, 1.3), Vector3(0, 1.375, 0), "gallery_door", 0.02)
	for z in [-0.75, 0.75]:
		box(door, "Post", Vector3(0.2, 2.75, 0.2), Vector3(0, 1.375, z), "ruin_marble", 0.03)
	box(door, "Top", Vector3(0.2, 0.2, 1.7), Vector3(0, 2.85, 0), "ruin_marble", 0.03)
	solid(door, Vector3(0.3, 2.9, 1.7), Vector3(0, 1.45, 0))

## Door 028: a brick hall, and on a great stone table a black river, two banks, a boat and its faceless ferryman.
func _room_028() -> void:
	var r := _room(28, "Room028_Ferry", 9.0, 9.0, "ruin_brick", "bed_ferry")
	var low := -ROOM_DROP
	r.get_node("RoomLight").position = Vector3(FerryRoom.TABLE_X - 1.0, 0.0, -7.5)
	r.get_node("RoomLight").light_energy = 1.2
	var room: Node3D = interactive(r, FerryRoom.new(), "FerryRoom", {}, Vector3(FerryRoom.TABLE_X, low, -7.5))
	var top := FerryRoom.TOP
	block(room, "Table", Vector3(1.0, top - 0.16, 3.0), Vector3(0, (top - 0.16) * 0.5, 0), "ruin_slate")
	box(room, "River", Vector3(1.0, 0.04, 1.1), Vector3(0, top - 0.12, 0), "ruin_water", 0.002)
	for side in 2:
		var z := (side * 2 - 1) * 1.02
		var bank: Node3D = interactive(room, FerryBank.new(), "Bank%d" % side, {"side": side}, Vector3(0, top - 0.08, z))
		box(bank, "Stone", Vector3(1.06, 0.16, 0.94), Vector3.ZERO, "ruin_marble", 0.035)
		solid(bank, Vector3(1.06, 0.16, 0.94), Vector3.ZERO)
	var boat := group(room, "Boat")
	box(boat, "Hull", Vector3(0.66, 0.06, 0.36), Vector3(0, -0.01, 0), "ruin_slate", 0.025)
	for z in [-0.19, 0.19]:
		box(boat, "Side", Vector3(0.66, 0.1, 0.05), Vector3(0, 0.04, z), "ruin_slate", 0.015)
	for x in [-0.35, 0.35]:
		box(boat, "End", Vector3(0.06, 0.12, 0.42), Vector3(x, 0.05, 0), "ruin_slate", 0.02)
	var man := group(boat, "Ferryman", Vector3(0.2, 0.02, 0))
	lathe(man, "Robe", [Vector2(0.12, 0.0), Vector2(0.075, 0.2), Vector2(0.085, 0.32), Vector2(0.03, 0.38), Vector2(0.001, 0.385)], "ruin_moss")
	mesh(man, "Head", SphereMesh.new(), "ruin_marble", Vector3(0, 0.45, 0)).scale = Vector3.ONE * 0.13
	rod(man, "Oar", Vector3(-0.02, 0.52, -0.1), Vector3(0.08, -0.04, -0.3), 0.012, "ruin_clay", 8)
	box(man, "Blade", Vector3(0.07, 0.12, 0.015), Vector3(0.085, -0.07, -0.31), "ruin_clay", 0.006)
	for i in 3:
		var f: Node3D = interactive(room, FerryFigure.new(), "Figure%d" % i, {"index": i}, Vector3.ZERO)
		_ferry_figure(f, i)
		solid(f, Vector3(0.2, 0.28, 0.2), Vector3(0, 0.14, 0))

## The rabbit, the fox and the lettuce, as a child would make them. Each faces the player (-x).
func _ferry_figure(at: Node, i: int) -> void:
	var ball := func(node_name: String, material: String, pos: Vector3, size: Vector3) -> void:
		mesh(at, node_name, SphereMesh.new(), material, pos).scale = size
	match i:
		0:      # a pale rabbit: two long ears
			ball.call("Body", "ruin_marble", Vector3(0, 0.08, 0), Vector3(0.17, 0.16, 0.15))
			ball.call("Head", "ruin_marble", Vector3(-0.03, 0.2, 0), Vector3(0.12, 0.11, 0.11))
			for z in [-0.032, 0.032]:
				ball.call("Ear", "ruin_marble", Vector3(-0.03, 0.31, z), Vector3(0.035, 0.15, 0.045))
			ball.call("Tail", "ruin_paper", Vector3(0.09, 0.08, 0), Vector3.ONE * 0.06)
		1:      # a brick fox: pointed ears, a long snout and a thick tail
			ball.call("Body", "ruin_clay", Vector3(0, 0.09, 0), Vector3(0.18, 0.18, 0.14))
			ball.call("Head", "ruin_clay", Vector3(-0.04, 0.23, 0), Vector3(0.13, 0.11, 0.14))
			ball.call("Snout", "ruin_clay", Vector3(-0.11, 0.21, 0), Vector3(0.1, 0.045, 0.055))
			ball.call("Nose", "ruin_eye_off", Vector3(-0.162, 0.215, 0), Vector3.ONE * 0.025)
			for z in [-0.045, 0.045]:
				var ear := PrismMesh.new()
				ear.size = Vector3(0.02, 0.09, 0.055)
				mesh(at, "Ear", ear, "ruin_clay", Vector3(-0.04, 0.315, z))
			ball.call("Tail", "ruin_clay", Vector3(0.03, 0.07, 0.11), Vector3(0.09, 0.09, 0.19))
			ball.call("Tip", "ruin_marble", Vector3(0.03, 0.07, 0.2), Vector3(0.055, 0.055, 0.07))
		_:      # a round lettuce, its leaves opening
			ball.call("Heart", "wax_green", Vector3(0, 0.1, 0), Vector3(0.17, 0.18, 0.17))
			for k in 6:
				var t := TAU * k / 6.0
				var leaf := mesh(at, "Leaf", SphereMesh.new(), "ruin_moss", Vector3(cos(t) * 0.07, 0.08, sin(t) * 0.07), Vector3(0, -rad_to_deg(t), -28.0))
				leaf.scale = Vector3(0.05, 0.17, 0.13)

## Door 029: a market square full of stone people, as a child draws them, and one small one in a yellow coat.
func _room_029() -> void:
	var r := _room(29, "Room029_Square", 26.0, 12.0, "ruin_brick", "bed_fair")
	var low := -ROOM_DROP
	r.get_node("RoomLight").position = Vector3(FairSquare.CHILD.x - 3.0, 1.8, -7.5)
	r.get_node("RoomLight").omni_range = 20.0
	r.get_node("RoomLight").light_energy = 1.4
	var square: Node3D = interactive(r, FairSquare.new(), "FairSquare", {}, Vector3.ZERO)
	var rng := RandomNumberGenerator.new()
	rng.seed = 29
	# where they stand: a loose grid, leaving the way from the doorway and room round the small one
	var spots: Array[Vector2] = []
	var way := [Vector2(3.75, -7.5), Vector2(FairSquare.CHILD.x, -7.5), FairSquare.CHILD]
	for col in 23:
		for row in 11:
			var p := Vector2(4.9 + 1.08 * col + rng.randf_range(-0.07, 0.07), -12.9 + 1.08 * row + rng.randf_range(-0.07, 0.07))
			var clear := p.distance_to(FairSquare.CHILD) > 1.9
			for i in way.size() - 1:
				clear = clear and p.distance_to(Geometry2D.get_closest_point_to_segment(p, way[i], way[i + 1])) > 0.68
			if clear:
				spots.append(p)
	var crowd := group(square, "Crowd")
	var body := Geo.lathe([Vector2(0.19, 0.0), Vector2(0.07, 0.85), Vector2(0.09, 1.05), Vector2(0.001, 1.1)])
	var head := SphereMesh.new()
	head.radius = 0.5
	head.height = 1.0
	head.radial_segments = 12
	head.rings = 6
	var arm := CylinderMesh.new()
	arm.top_radius = 0.02
	arm.bottom_radius = 0.02
	arm.height = 0.46
	arm.radial_segments = 5
	arm.rings = 1
	var parts := {"Bodies": [body, "ruin_slate", []], "Heads": [head, "ruin_marble", []], "Arms": [arm, "ruin_slate", []]}
	var post := CylinderShape3D.new()
	post.radius = 0.15
	post.height = 1.7
	var bodies := StaticBody3D.new()
	put(crowd, bodies, "Posts")
	for p in spots:
		var tall := rng.randf_range(0.85, 1.25)
		var at := Transform3D(Basis(Vector3.UP, rng.randf_range(0, TAU)), Vector3(p.x, low, p.y))
		parts.Bodies[2].append(at * Transform3D(Basis.from_scale(Vector3(1, tall, 1)), Vector3.ZERO))
		parts.Heads[2].append(at * Transform3D(Basis.from_scale(Vector3.ONE * rng.randf_range(0.27, 0.36)), Vector3(0, 1.1 * tall + 0.13, 0)))
		for side in [-1.0, 1.0]:
			parts.Arms[2].append(at * Transform3D(Basis(Vector3.BACK, side * rng.randf_range(0.6, 2.3)), Vector3(side * 0.2, 0.86 * tall, 0)))
		var shape := CollisionShape3D.new()
		shape.shape = post
		put(bodies, shape, "Post", Vector3(p.x, low + 0.85, p.y))
	for id in parts:
		scatter(crowd, id, parts[id][0], parts[id][2]).material_override = mat(parts[id][1])
	# the small one, alone, facing the way the player comes
	var child: Node3D = interactive(square, FairChild.new(), "Child", {"clue": "evidence_mitten", "prompt": "Look at the yellow mitten"}, Vector3(FairSquare.CHILD.x, low, FairSquare.CHILD.y), -35.0)
	var coat := lathe(child, "Coat", [Vector2(0.17, 0.12), Vector2(0.07, 0.6), Vector2(0.075, 0.68), Vector2(0.001, 0.7)], "mara_coat")
	coat.add_to_group("mara_yellow", true)
	mesh(child, "Head", SphereMesh.new(), "ruin_marble", Vector3(0, 0.82, 0)).scale = Vector3.ONE * 0.24
	for z in [-0.06, 0.06]:
		rod(child, "Leg", Vector3(0, 0.0, z), Vector3(0, 0.16, z), 0.028, "ruin_slate", 6)
	for z in [-1.0, 1.0]:
		var sleeve := rod(child, "Sleeve", Vector3(0, 0.56, z * 0.08), Vector3(-0.03, 0.34, z * 0.2), 0.028, "mara_coat", 6)
		sleeve.add_to_group("mara_yellow", true)
	var mitten := mesh(child, "Mitten", SphereMesh.new(), "mara_coat", Vector3(-0.04, 0.3, 0.215))
	mitten.scale = Vector3(0.09, 0.11, 0.08)
	mitten.add_to_group("mara_yellow", true)
	solid(child, Vector3(0.4, 0.98, 0.5), Vector3(0, 0.49, 0))
	# the way up, lit once the player can see it
	var lamps := group(square, "StairLamps")
	lamps.visible = false
	for z in [-9.1, -5.9]:
		box(lamps, "Stem", Vector3(0.16, 2.9, 0.16), Vector3(4.05, low + 1.45, z), "ruin_marble", 0.02)
		var flame := mesh(lamps, "Fire", SphereMesh.new(), "moon_fire", Vector3(4.05, low + 3.15, z))
		flame.scale = Vector3(0.34, 0.5, 0.34)

## Door 030: the stone board on the far wall, the loose pieces in a rack beside it, and a knob to set the stone rolling.
func _room_030() -> void:
	var r := _room(30, "Room030_Rolling", 8.0, 8.0, "ruin_brick", "bed_rolling")
	var low := -ROOM_DROP
	r.get_node("RoomLight").position = Vector3(RollingBoard.WALL - 2.0, 0.2, -7.5)
	r.get_node("RoomLight").light_energy = 1.3
	var board: Node3D = interactive(r, RollingBoard.new(), "RollingBoard", {}, Vector3.ZERO)
	var p := RollingStone.new()
	var cell := RollingBoard.CELL
	var wall := RollingBoard.WALL
	var middle := Vector3(wall, low + RollingBoard.BOTTOM + cell * 2.5, -7.5)
	box(board, "Board", Vector3(0.06, cell * 5 + 0.12, cell * 6 + 0.12), middle + Vector3(-0.03, 0, 0), "ruin_slate", 0.02)
	for c in 6:
		for row in 5:
			var at := RollingBoard.spot(Vector2i(c, row))
			box(board, "Peg", Vector3(0.03, 0.03, 0.03), at + Vector3(0.05, -cell * 0.5, -cell * 0.5), "ruin_marble", 0.01)
			var slot: Node3D = interactive(board, RollingSlot.new(), "Slot%d_%d" % [c, row], {"cell": Vector2i(c, row)}, at + Vector3(0.05, 0, 0))
			solid(slot, Vector3(0.02, cell - 0.02, cell - 0.02), Vector3.ZERO)
	for c in p.fixed:
		_roll_piece(group(board, "Fixed%d_%d" % [c.x, c.y], RollingBoard.spot(c)), p.fixed[c], "ruin_marble", "ruin_eye_off")
	for i in p.tray.size():
		var piece: Node3D = interactive(board, RollingPiece.new(), "Piece%d" % i, {"index": i}, RollingBoard.rack_spot(i))
		_roll_piece(piece, p.tray[i], "ruin_clay", "ruin_marble")
		solid(piece, Vector3(0.12, 0.24, cell - 0.03), Vector3.ZERO)
		box(r, "RackShelf", Vector3(0.2, 0.03, cell), RollingBoard.rack_spot(i) + Vector3(0.05, -0.15, 0), "ruin_marble", 0.008)
	mesh(board, "Ball", SphereMesh.new(), "ruin_marble", RollingBoard.spot(Vector2i(0, 0)) + Vector3(0, cell * 0.55, 0)).scale = Vector3.ONE * 0.17
	var bowl := RollingBoard.spot(Vector2i(p.bowl, p.height))
	lathe(board, "Bowl", [Vector2(0.09, -0.11), Vector2(0.17, 0.02), Vector2(0.15, 0.02), Vector2(0.001, -0.07)], "ruin_marble", bowl)
	var knob: Node3D = interactive(board, RollingKnob.new(), "Knob", {}, Vector3(wall - 0.08, low + 1.35, -7.5 + cell * 3 + 0.3))
	lathe(knob, "Cap", [Vector2(0.11, 0.0), Vector2(0.09, 0.06), Vector2(0.001, 0.08)], "ruin_clay", Vector3.ZERO, Vector3(0, 0, 90))
	solid(knob, Vector3(0.14, 0.24, 0.24), Vector3.ZERO)
	label(knob, "Roll", Vector3(-0.02, -0.2, 0), Vector3(0, -90, 0), 0.09, Color(0.82, 0.9, 1.0))

## A ramp (R lowers to the player's right, L to the left) or a flat bridge, in the plane of the board.
func _roll_piece(at: Node, kind: String, material: String, edge: String) -> void:
	var tilt := 0.0 if kind == "B" else (32.0 if kind == "R" else -32.0)
	box(at, "Slab", Vector3(0.11, 0.055, RollingBoard.CELL - 0.02), Vector3.ZERO, material, 0.012, Vector3(tilt, 0, 0))
	if kind == "B":
		for z in [-0.14, 0.14]:
			box(at, "Post", Vector3(0.08, 0.1, 0.035), Vector3(0, -0.075, z), edge, 0.008)
	else:
		box(at, "Lip", Vector3(0.115, 0.012, RollingBoard.CELL - 0.06), Vector3.ZERO, edge, 0.002, Vector3(tilt, 0, 0))

## Door 031: a long white hall whose walls and ceiling come in as it is walked, and a lit door at the end of it.
func _room_031() -> void:
	var r := _room(31, "Room031_Narrowing", 28.0, 9.0, "ruin_pale", "bed_narrow")
	var low := -ROOM_DROP
	var hall: Node3D = interactive(r, NarrowingHall.new(), "NarrowingHall", {}, Vector3.ZERO)
	for side in ["WallL", "WallR"]:
		var wall := StaticBody3D.new()
		put(hall, wall, side, Vector3(17.8, low + 2.5, -7.5))
		box(wall, "Marble", Vector3(27.6, 5.0, NarrowingHall.THICK), Vector3.ZERO, "ruin_pale", 0.02)
		for i in 9:      # joints, so the sliding can be seen
			for face in [-1.0, 1.0]:
				box(wall, "Joint", Vector3(0.06, 4.9, 0.02), Vector3(-12.0 + 3.0 * i, 0, face * NarrowingHall.THICK * 0.5), "ruin_slate", 0.004)
		var shape := CollisionShape3D.new()
		shape.shape = BoxShape3D.new()
		shape.shape.size = Vector3(27.6, 5.0, NarrowingHall.THICK)
		put(wall, shape, "Shape")
	box(hall, "Ceiling", Vector3(27.6, NarrowingHall.THICK, 9.0), Vector3(17.8, low + NarrowingHall.HIGH, -7.5), "ruin_pale", 0.02)
	# the lit door at the far end
	var end := Vector3(31.5, low, -7.5)
	for z in [-0.42, 0.42]:
		box(r, "DoorPost", Vector3(0.14, 1.95, 0.1), end + Vector3(0, 0.975, z), "ruin_marble", 0.02)
	box(r, "DoorLintel", Vector3(0.14, 0.12, 0.94), end + Vector3(0, 2.0, 0), "ruin_marble", 0.02)
	mesh(r, "DoorGlow", QuadMesh.new(), "moon_fire", end + Vector3(0.05, 0.97, 0), Vector3(0, -90, 0)).scale = Vector3(0.74, 1.92, 1)
	r.get_node("RoomLight").position = Vector3(12.0, low + 1.8, -7.5)
	r.get_node("RoomLight").omni_range = 14.0
	var far := OmniLight3D.new()
	far.light_color = Color(0.82, 0.9, 1.0)
	far.light_energy = 1.2
	far.omni_range = 9.0
	put(r, far, "DoorLight", end + Vector3(-1.2, 1.5, 0))

## Door 032: a stone seesaw with two pans, nine pebbles on a shelf, and a bell to name the heavy one at.
func _room_032() -> void:
	var r := _room(32, "Room032_Seesaw", 8.0, 8.0, "ruin_pale", "bed_seesaw")
	var low := -ROOM_DROP
	r.get_node("RoomLight").position = Vector3(6.8, low + 2.8, -7.5)
	r.get_node("RoomLight").light_energy = 1.2
	var room: Node3D = interactive(r, SeesawRoom.new(), "SeesawRoom", {}, Vector3.ZERO)
	# the seesaw
	lathe(room, "Fulcrum", [Vector2(0.4, 0.0), Vector2(0.2, 0.5), Vector2(0.06, 0.98), Vector2(0.001, 0.99)], "ruin_slate", Vector3(8.3, low, -7.5))
	box(room, "Beam", Vector3(0.22, 0.09, 1.7), Vector3(8.3, low + 1.02, -7.5), "ruin_marble", 0.02)
	for side in [SeesawRoom.LEFT, SeesawRoom.RIGHT]:
		var pan: Node3D = interactive(room, SeesawSpot.new(), "PanL" if side == SeesawRoom.LEFT else "PanR", {"side": side}, SeesawRoom.pan_spot(side))
		lathe(pan, "Dish", [Vector2(0.14, -0.06), Vector2(0.34, 0.03), Vector2(0.31, 0.04), Vector2(0.001, 0.0)], "ruin_marble")
		solid(pan, Vector3(0.62, 0.08, 0.62), Vector3.ZERO)
	# the shelf and the nine pebbles
	var shelf := SeesawRoom.shelf_spot(4)
	box(room, "Shelf", Vector3(0.22, 0.05, 1.86), shelf + Vector3(0, -0.09, 0), "ruin_marble", 0.012)
	for z in [-0.82, 0.82]:
		box(room, "ShelfLeg", Vector3(0.14, 0.66, 0.1), Vector3(shelf.x, low + 0.33, -7.5 + z), "ruin_slate", 0.02)
	for i in SeesawPuzzle.COUNT:
		var pebble: Node3D = interactive(room, SeesawPebble.new(), "Pebble%d" % i, {"index": i}, SeesawRoom.shelf_spot(i))
		mesh(pebble, "Stone", SphereMesh.new(), "ruin_slate").scale = Vector3(0.13, 0.11, 0.13)
		solid(pebble, Vector3(0.12, 0.12, 0.14), Vector3.ZERO)
	# the knob that weighs, and the bell
	var knob: Node3D = interactive(room, SeesawKnob.new(), "Knob", {}, Vector3(7.7, low + 0.95, -7.5 - 1.25))
	box(knob, "Post", Vector3(0.1, 0.92, 0.1), Vector3(0, -0.49, 0), "ruin_slate", 0.02)
	lathe(knob, "Cap", [Vector2(0.11, -0.03), Vector2(0.1, 0.04), Vector2(0.001, 0.07)], "ruin_clay")
	solid(knob, Vector3(0.24, 0.16, 0.24), Vector3.ZERO)
	label(knob, "Weigh", Vector3(-0.08, -0.16, 0), Vector3(0, -90, 0), 0.08, Color(0.9, 0.95, 1.0))
	var bell: Node3D = interactive(room, SeesawSpot.new(), "Bell", {"side": SeesawRoom.BELL}, SeesawRoom.bell_spot())
	box(bell, "Post", Vector3(0.1, 0.9, 0.1), Vector3(0, -0.5, 0), "ruin_slate", 0.02)
	lathe(bell, "Cup", [Vector2(0.14, -0.04), Vector2(0.11, 0.02), Vector2(0.09, 0.12), Vector2(0.001, 0.16)], "ruin_marble")
	solid(bell, Vector3(0.28, 0.24, 0.28), Vector3(0, 0.05, 0))
	label(bell, "Name it", Vector3(-0.08, -0.16, 0), Vector3(0, -90, 0), 0.08, Color(0.9, 0.95, 1.0))
	label(room, "Weighings left: 3", Vector3(r.get_node("RoomLight").position.x + 4.7, low + 1.9, -7.5), Vector3(0, -90, 0), 0.2, Color(0.08, 0.12, 0.18)).name = "Count"

## Door 033: a walled garden of stone flowers under the moon, a vase with one stalk cut, and the flower lying in the grass.
func _room_033() -> void:
	var r := _room(33, "Room033_Garden", 10.0, 10.0, "ruin_garden", "bed_garden")
	var low := -ROOM_DROP
	r.get_node("RoomLight").position = Vector3(8.6, low + 3.4, -7.5)
	r.get_node("RoomLight").light_energy = 1.6
	var garden: Node3D = interactive(r, GardenRoom.new(), "GardenRoom", {}, Vector3.ZERO)
	var vase_at := Vector3(9.4, low + 0.62, -7.5)
	block(r, "Plinth", Vector3(0.7, 0.62, 0.7), Vector3(vase_at.x, low + 0.31, vase_at.z), "ruin_pale")
	# the beds: flat crayon flowers on stalks, all round the walls, leaving the middle and the way in
	var rng := RandomNumberGenerator.new()
	rng.seed = 33
	var stalks: Array[Transform3D] = []
	var centres: Array[Transform3D] = []
	var petals := {"ruin_tape": [], "wax_blue": [], "wax_pink": []}
	var blades: Array[Transform3D] = []
	for n in 420:
		var at := Vector3(rng.randf_range(4.1, 13.4), low, rng.randf_range(-12.15, -2.85))
		if at.x < 6.0 and absf(at.z + 7.5) < 1.8 or Vector2(at.x - vase_at.x, at.z - vase_at.z).length() < 1.5:
			continue
		for b in 2:
			var tip := at + Vector3(rng.randf_range(-0.12, 0.12), 0.06, rng.randf_range(-0.12, 0.12))
			blades.append(Transform3D(Basis.from_euler(Vector3(rng.randf_range(-0.4, 0.4), rng.randf() * TAU, rng.randf_range(-0.4, 0.4))), tip))
		var edge := at.x > 12.2 or absf(at.z + 7.5) > 3.6
		if not edge or n % 3 == 0:
			continue
		var tall := rng.randf_range(0.28, 0.6)
		stalks.append(Transform3D(Basis.from_scale(Vector3(1, tall, 1)), at + Vector3(0, tall * 0.5, 0)))
		var head := at + Vector3(0, tall, 0)
		var face := Basis(Vector3.UP, atan2(vase_at.x - at.x, vase_at.z - at.z))     # flat, like a drawing, turned to the middle
		var kind: String = petals.keys()[rng.randi() % 3]
		for k in 5:
			var turn := TAU * k / 5.0
			petals[kind].append(Transform3D(face.scaled_local(Vector3(0.075, 0.075, 0.02)), head + face * Vector3(cos(turn) * 0.05, sin(turn) * 0.05, 0)))
		centres.append(Transform3D(face.scaled_local(Vector3(0.05, 0.05, 0.035)), head))
	var stick := CylinderMesh.new()
	stick.top_radius = 0.008
	stick.bottom_radius = 0.012
	stick.height = 1.0
	stick.radial_segments = 6
	scatter(garden, "Stalks", stick, stalks).material_override = mat("wax_green")
	var blade := BoxMesh.new()
	blade.size = Vector3(0.012, 0.13, 0.004)
	scatter(garden, "Grass", blade, blades).material_override = mat("ruin_moss")
	var ball := SphereMesh.new()
	ball.radial_segments = 8
	ball.rings = 4
	for kind in petals:
		scatter(garden, "Petals_" + kind, ball, petals[kind]).material_override = mat(kind)
	scatter(garden, "Centres", ball, centres).material_override = mat("ruin_slate")
	# the vase, with three flowers and the cut stalk
	var vase: Node3D = interactive(garden, GardenVase.new(), "Vase", {}, vase_at)
	lathe(vase, "Pot", [Vector2(0.09, 0.0), Vector2(0.19, 0.16), Vector2(0.08, 0.34), Vector2(0.13, 0.42), Vector2(0.001, 0.4)], "ruin_marble")
	for f in [[-0.16, 0.8, "wax_blue"], [0.0, 0.9, "ruin_tape"], [0.17, 0.76, "wax_pink"]]:
		var head := Vector3(-0.02, f[1], f[0])
		rod(vase, "Stalk", Vector3(0, 0.38, f[0] * 0.3), head, 0.012, "wax_green", 6)
		_flower(vase, head, f[2])
	rod(vase, "CutStalk", Vector3(-0.04, 0.38, 0), Vector3(-0.13, 0.62, 0.08), 0.012, "wax_green", 6)
	var put_back := group(vase, "Set")
	rod(put_back, "Stalk", Vector3(-0.13, 0.62, 0.08), Vector3(-0.15, 0.7, 0.1), 0.012, "wax_green", 6)
	_flower(put_back, Vector3(-0.15, 0.7, 0.1), "wax_pink")
	solid(vase, Vector3(0.42, 0.62, 0.5), Vector3(0, 0.31, 0))
	# the loose one, low in the grass at the far corner
	var loose: Node3D = interactive(garden, GardenFlower.new(), "Loose", {}, Vector3(11.3, low + 0.07, -10.4), 30.0)
	rod(loose, "Stalk", Vector3(0, 0, 0), Vector3(0.3, -0.01, 0), 0.012, "wax_green", 6)
	var lying := group(loose, "Head")
	lying.rotation_degrees = Vector3(0, 0, 90)
	_flower(lying, Vector3.ZERO, "wax_pink")
	solid(loose, Vector3(0.5, 0.14, 0.34), Vector3(0.12, 0.0, 0))
	# four garden lamps, each looking somewhere else until the vase is whole
	var spots := [Vector3(6.4, low, -10.9), Vector3(12.4, low, -10.9), Vector3(12.4, low, -4.1), Vector3(6.4, low, -4.1)]
	for i in 4:
		var lamp := group(garden, "Lamp%d" % i, spots[i], [35.0, 160.0, 250.0, 300.0][i])
		box(lamp, "Post", Vector3(0.08, 1.3, 0.08), Vector3(0, 0.65, 0), "ruin_slate", 0.015)
		box(lamp, "Hood", Vector3(0.3, 0.24, 0.24), Vector3(0, 1.4, 0), "ruin_slate", 0.05)
		mesh(lamp, "Face", SphereMesh.new(), "moon_fire", Vector3(0, 1.4, -0.12)).scale = Vector3(0.18, 0.15, 0.06)
	# the pressed flower and its card, against the foot of the plinth
	var card: Node3D = interactive(garden, Readable.new(), "PressedFlower", {"clue": "evidence_flower", "prompt": "Look at the pressed flower"}, Vector3(vase_at.x - 0.37, low + 0.2, vase_at.z + 0.14))
	box(card, "Card", Vector3(0.008, 0.2, 0.28), Vector3.ZERO, "ruin_paper", 0.002, Vector3(0, 0, -8))
	label(card, "for Daddy", Vector3(-0.018, -0.042, 0), Vector3(0, -90, 0), 0.05, Color(0.1, 0.12, 0.2), "caveat-latin-500-normal", false)
	for k in 5:
		var turn := TAU * k / 5.0
		mesh(card, "Petal", SphereMesh.new(), "wax_pink", Vector3(-0.008, 0.04 + sin(turn) * 0.028, cos(turn) * 0.028)).scale = Vector3(0.006, 0.042, 0.042)
	solid(card, Vector3(0.04, 0.22, 0.3), Vector3.ZERO)

## One flat five-petal flower facing -x.
func _flower(at: Node, head: Vector3, colour: String) -> void:
	for k in 5:
		var turn := TAU * k / 5.0
		mesh(at, "Petal", SphereMesh.new(), colour, head + Vector3(0, sin(turn) * 0.05, cos(turn) * 0.05)).scale = Vector3(0.02, 0.075, 0.075)
	mesh(at, "Middle", SphereMesh.new(), "ruin_slate", head + Vector3(-0.008, 0, 0)).scale = Vector3(0.035, 0.05, 0.05)

## Door 034: a marble hall with a house laid into its floor, to be drawn in one line.
func _room_034() -> void:
	var r := _room(34, "Room034_OneLine", 9.0, 7.5, "ruin_pale", "bed_oneline", 3.0)
	var low := -ROOM_DROP
	r.get_node("RoomLight").position = Vector3(8.4, low + 3.6, -7.5)
	r.get_node("RoomLight").light_energy = 1.2
	var drawing: Node3D = interactive(r, StrokeFloor.new(), "StrokeFloor", {}, Vector3.ZERO)
	var p := OneStroke.new()
	for i in p.lines.size():
		var a := StrokeFloor.spot(p.points[p.lines[i][0]])
		var b := StrokeFloor.spot(p.points[p.lines[i][1]])
		var mid := (a + b) * 0.5
		var turn := Vector3(0, rad_to_deg(atan2(b.x - a.x, b.z - a.z)), 0)
		box(r, "Stone%d" % i, Vector3(0.07, 0.008, a.distance_to(b)), mid + Vector3(0, 0.004 + i * 0.0002, 0), "ruin_marble", 0.002, turn)
		box(drawing, "Line%d" % i, Vector3(0.11, 0.008, a.distance_to(b)), mid + Vector3(0, 0.012 + i * 0.0002, 0), "moon_fire", 0.002, turn)
	for i in p.points.size():
		var point: Node3D = interactive(drawing, StrokePoint.new(), "Point%d" % i, {"index": i}, StrokeFloor.spot(p.points[i]))
		lathe(point, "Disc", [Vector2(0.21, 0.0), Vector2(0.19, 0.022), Vector2(0.001, 0.028)], "ruin_marble")
		if i == p.here():      # where she always began
			lathe(point, "Start", [Vector2(0.13, 0.028), Vector2(0.11, 0.034), Vector2(0.001, 0.036)], "mara_crayon").add_to_group("mara_yellow", true)
		solid(point, Vector3(0.5, 0.04, 0.5), Vector3.ZERO)
	# a ring round the point the line has reached
	var ring := TorusMesh.new()
	ring.inner_radius = 0.23
	ring.outer_radius = 0.28
	mesh(drawing, "Here", ring, "moon_fire", StrokeFloor.spot(p.points[p.here()]))

## Door 035: a tall room, a stone table, three poles and four rings.
func _room_035() -> void:
	var r := _room(35, "Room035_Rings", 8.0, 8.0, "ruin_pale", "bed_rings")
	var low := -ROOM_DROP
	r.get_node("RoomLight").position = Vector3(6.8, low + 2.9, -7.5)
	r.get_node("RoomLight").light_energy = 1.2
	var room: Node3D = interactive(r, RingRoom.new(), "RingRoom", {}, Vector3.ZERO)
	var top := RingRoom.TOP
	block(room, "Table", Vector3(0.7, 0.1, 2.1), Vector3(RingRoom.TABLE_X, top - 0.05, -7.5), "ruin_slate")
	for z in [-0.85, 0.85]:
		block(room, "Leg", Vector3(0.45, top - 0.1 - low, 0.2), Vector3(RingRoom.TABLE_X, (top - 0.1 + low) * 0.5, -7.5 + z), "ruin_slate")
	for i in 3:
		var pole: Node3D = interactive(room, RingPole.new(), "Pole%d" % i, {"index": i}, RingRoom.pole_spot(i))
		rod(pole, "Rod", Vector3.ZERO, Vector3(0, 0.5, 0), 0.028, "ruin_marble", 12)
		mesh(pole, "Knob", SphereMesh.new(), "ruin_marble", Vector3(0, 0.5, 0)).scale = Vector3.ONE * 0.075
		solid(pole, Vector3(0.6, 0.62, 0.6), Vector3(0, 0.31, 0))
	for size in range(1, RingTower.RINGS + 1):
		var outer := 0.07 + 0.055 * size
		var torus := TorusMesh.new()
		torus.inner_radius = 0.04
		torus.outer_radius = outer
		torus.rings = 32
		torus.ring_segments = 12
		var ring := mesh(room, "Ring%d" % size, torus, ["wax_blue", "ruin_tape", "wax_green", "wax_red"][size - 1], RingRoom.pole_spot(0) + Vector3(0, RingRoom.THICK * (4.5 - size), 0))
		ring.scale = Vector3(1, RingRoom.THICK / (outer - 0.04), 1)
	label(room, "Moves: 0", Vector3(11.55, low + 2.0, -7.5), Vector3(0, -90, 0), 0.18, Color(0.08, 0.12, 0.18)).name = "Count"

## Door 036: a great stone box of huge crayons, one very small yellow stub, and drawings waiting on the walls.
func _room_036() -> void:
	var r := _room(36, "Room036_Crayons", 8.0, 8.0, "archive_paper", "bed_crayons")
	var low := -ROOM_DROP
	r.get_node("RoomLight").position = Vector3(6.6, low + 3.2, -7.5)
	r.get_node("RoomLight").light_energy = 1.2
	var room: Node3D = interactive(r, CrayonRoom.new(), "CrayonRoom", {}, Vector3.ZERO)
	var mid := Vector3(8.6, low, -7.5)
	block(room, "BoxBase", Vector3(1.1, 0.66, 1.7), mid + Vector3(0, 0.33, 0), "ruin_slate")
	for x in [-0.51, 0.51]:
		box(room, "Rim", Vector3(0.08, 0.14, 1.7), mid + Vector3(x, 0.72, 0), "ruin_slate", 0.015)
	for z in [-0.81, 0.81]:
		box(room, "Rim", Vector3(0.94, 0.14, 0.08), mid + Vector3(0, 0.72, z), "ruin_slate", 0.015)
	box(room, "Lid", Vector3(0.08, 0.95, 1.7), mid + Vector3(0.79, 1.2, 0), "ruin_slate", 0.02, Vector3(0, 0, -20))
	# the crayons, standing, each as tall as a knee; the front right corner is left for the small one
	var colours := ["ruin_tape", "wax_blue", "wax_pink", "wax_green", "wax_red", "ruin_slate"]
	var n := 0
	for x in [-0.2, 0.03, 0.26]:
		for k in 8:
			var z := -0.66 + 0.19 * k
			if x < 0.0 and z > 0.2:
				continue
			var at := mid + Vector3(x, 0.66, z)
			var colour: String = colours[(n * 5 + n / 6) % colours.size()]
			n += 1
			rod(room, "Crayon", at, at + Vector3(0, 0.42, 0), 0.075, colour, 10)
			lathe(room, "Tip", [Vector2(0.072, 0.0), Vector2(0.025, 0.09), Vector2(0.001, 0.1)], colour, at + Vector3(0, 0.42, 0))
	var stub: Node3D = interactive(room, CrayonStub.new(), "Stub", {}, mid + Vector3(-0.3, 0.69, 0.55), 35.0)
	rod(stub, "Body", Vector3(-0.05, 0, 0), Vector3(0.03, 0, 0), 0.028, "mara_crayon", 10).add_to_group("mara_yellow", true)
	rod(stub, "Point", Vector3(0.03, 0, 0), Vector3(0.065, 0, 0), 0.012, "mara_crayon", 8).add_to_group("mara_yellow", true)
	solid(stub, Vector3(0.22, 0.1, 0.22), Vector3.ZERO)
	_drawings(group(room, "Drawings"))

## A flower, a boat and a house, in strokes, on three walls. Each list is [across, up] pairs, joined in order.
func _drawings(at: Node) -> void:
	var low := -ROOM_DROP
	var flower := [[[0.0, 0.0], [0.05, 0.5], [0.0, 1.0]], [[0.02, 0.45], [0.35, 0.65], [0.05, 0.7]],
		[[0.0, 1.0], [-0.3, 1.1], [-0.25, 1.4], [0.0, 1.25], [0.05, 1.55], [0.3, 1.4], [0.15, 1.2], [0.4, 0.95], [0.0, 1.0]]]
	var boat := [[[-0.9, 0.5], [-0.55, 0.05], [0.55, 0.05], [0.9, 0.5], [-0.9, 0.5]], [[0.0, 0.5], [0.0, 1.5]], [[0.0, 1.5], [0.65, 0.75], [0.0, 0.75]],
		[[-1.1, -0.1], [-0.7, -0.22], [-0.3, -0.08], [0.1, -0.22], [0.5, -0.08], [0.9, -0.22], [1.2, -0.1]]]
	var house := [[[-0.6, 0.0], [0.6, 0.0], [0.6, 0.9], [-0.6, 0.9], [-0.6, 0.0]], [[-0.75, 0.9], [0.0, 1.55], [0.75, 0.9]],
		[[-0.15, 0.0], [-0.15, 0.45], [0.15, 0.45], [0.15, 0.0]], [[0.25, 0.5], [0.45, 0.5], [0.45, 0.7], [0.25, 0.7], [0.25, 0.5]]]
	# [strokes, where (the drawing's foot), along the wall, colour]
	for d in [[flower, Vector3(8.2, low + 0.8, -11.33), Vector3(1, 0, 0), "wax_pink"], [boat, Vector3(11.58, low + 1.5, -8.6), Vector3(0, 0, 1), "wax_blue"],
			[house, Vector3(8.6, low + 0.8, -3.67), Vector3(-1, 0, 0), "wax_red"]]:
		for line in d[0]:
			for i in line.size() - 1:
				var from: Vector3 = d[1] + d[2] * line[i][0] + Vector3(0, line[i][1], 0)
				var to: Vector3 = d[1] + d[2] * line[i + 1][0] + Vector3(0, line[i + 1][1], 0)
				rod(at, "Stroke", from, to, 0.028, d[3], 6)

## Door 037: two chambers with three arches each, then a long railed bridge over a drop to a lit door.
func _room_037() -> void:
	var r := _room(37, "Room037_Calling", 42.0, 12.0, "archive_paper", "bed_calling")
	var low := -ROOM_DROP
	r.get_node("Floor").free()      # the far chamber is a drop with a bridge over it
	block(r, "ChamberFloor", Vector3(21.4, 0.2, 12.3), Vector3(14.3, low - 0.1, -7.5), "ruin_floor")     # x 3.6 to 25
	block(r, "FarFloor", Vector3(4.9, 0.2, 12.3), Vector3(43.45, low - 0.1, -7.5), "ruin_floor")         # x 41 to 45.9
	block(r, "Bridge", Vector3(16.0, 0.2, 1.7), Vector3(33.0, low - 0.1, -7.5), "ruin_floor")
	for z in [-0.9, 0.9]:
		block(r, "Rail", Vector3(16.0, 1.0, 0.1), Vector3(33.0, low + 0.5, -7.5 + z), "ruin_slate")
	for x in [24.95, 41.05]:       # and along the lips of the drop
		for z in [-10.95, -4.05]:
			block(r, "LipRail", Vector3(0.1, 1.0, 5.1), Vector3(x, low + 0.5, z), "ruin_slate")
	# the dark below
	box(r, "PitBottom", Vector3(16.2, 0.1, 12.3), Vector3(33.0, low - 6.0, -7.5), "gallery_black", 0.001)
	for z in [-13.5, -1.5]:
		box(r, "PitSide", Vector3(16.2, 6.0, 0.1), Vector3(33.0, low - 3.0, z), "gallery_black", 0.001)
	for x in [24.9, 41.1]:
		box(r, "PitEnd", Vector3(0.1, 5.8, 12.0), Vector3(x, low - 3.1, -7.5), "gallery_black", 0.001)
	var hall: Node3D = interactive(r, CallingHall.new(), "CallingHall", {}, Vector3.ZERO)
	for w in 2:
		var x: float = CallingHall.WALLS[w]
		for span in [[-13.5, -11.6], [-10.0, -8.3], [-6.7, -5.0], [-3.4, -1.5]]:
			block(r, "Divide", Vector3(0.3, 5.0, span[1] - span[0]), Vector3(x, low + 2.5, (span[0] + span[1]) * 0.5), "archive_paper")
		for i in 3:
			var z: float = CallingHall.ARCH_Z[i]
			block(r, "Over", Vector3(0.3, 2.6, 1.6), Vector3(x, low + 3.7, z), "archive_paper")
			for side in [-0.86, 0.86]:
				box(r, "Jamb", Vector3(0.4, 2.45, 0.12), Vector3(x, low + 1.22, z + side), "ruin_marble", 0.02)
			var gate := group(hall, "Gate%d_%d" % [w, i], Vector3(x, 0, z))
			box(gate, "Slab", Vector3(0.2, 2.4, 1.6), Vector3(0, low + 1.2, 0), "ruin_slate", 0.03)
			solid(gate, Vector3(0.2, 2.4, 1.6), Vector3(0, low + 1.2, 0))
	# one small wet footprint in each chamber, pointing on
	for foot in [Vector3(10.8, low, -10.3), Vector3(19.8, low, -4.6), Vector3(23.6, low, -7.2)]:
		var print_at := group(r, "Footprint", foot + Vector3(0, 0.006, 0))
		mesh(print_at, "Sole", SphereMesh.new(), "ruin_water").scale = Vector3(0.17, 0.008, 0.09)
		mesh(print_at, "Heel", SphereMesh.new(), "ruin_water", Vector3(-0.11, 0, 0)).scale = Vector3(0.07, 0.008, 0.07)
		for i in 4:
			mesh(print_at, "Toe", SphereMesh.new(), "ruin_water", Vector3(0.105 - 0.006 * i, 0, -0.04 + 0.028 * i)).scale = Vector3(0.028, 0.008, 0.022)
	# the small one in the yellow coat, facing away
	var figure := group(hall, "Figure", Vector3(42.4, low, -7.5))
	for z in [-0.07, 0.07]:
		rod(figure, "Leg", Vector3(0, 0, z), Vector3(0, 0.3, z), 0.04, "ruin_slate", 8)
	lathe(figure, "Coat", [Vector2(0.26, 0.24), Vector2(0.17, 0.62), Vector2(0.13, 0.78), Vector2(0.001, 0.8)], "mara_coat").add_to_group("mara_yellow", true)
	var hood := mesh(figure, "Hood", SphereMesh.new(), "mara_coat", Vector3(0, 0.93, 0))
	hood.scale = Vector3(0.28, 0.3, 0.28)
	hood.add_to_group("mara_yellow", true)
	var call := AudioStreamPlayer3D.new()
	call.bus = "Voice"
	call.unit_size = 9.0
	put(hall, call, "Call")
	# the lit door
	var end := Vector3(45.5, low, -7.5)
	for z in [-0.6, 0.6]:
		box(r, "DoorPost", Vector3(0.16, 2.3, 0.14), end + Vector3(0, 1.15, z), "ruin_marble", 0.02)
	box(r, "DoorLintel", Vector3(0.16, 0.16, 1.34), end + Vector3(0, 2.36, 0), "ruin_marble", 0.02)
	mesh(r, "DoorGlow", QuadMesh.new(), "gallery_door", end + Vector3(0.04, 1.14, 0), Vector3(0, -90, 0)).scale = Vector3(1.06, 2.28, 1)
	r.get_node("RoomLight").position = Vector3(8.0, low + 3.2, -7.5)
	r.get_node("RoomLight").omni_range = 14.0

## Door 038: her drawing of the city pinned on one wall, and across the hall its copy carved in stone.
func _room_038() -> void:
	var r := _room(38, "Room038_TwoWalls", 9.5, 9.0, "archive_paper", "bed_walls")
	var low := -ROOM_DROP
	r.get_node("RoomLight").position = Vector3(8.5, low + 3.6, -7.5)
	r.get_node("RoomLight").light_energy = 1.3
	r.get_node("RoomLight").omni_range = 14.0
	var room: Node3D = interactive(r, WallsRoom.new(), "WallsRoom", {}, Vector3.ZERO)
	var puzzle := TwoWalls.new()
	for copy in [false, true]:
		var wall := group(room, "Copy" if copy else "Drawing")
		var face: float = WallsRoom.COPY_Z if copy else WallsRoom.DRAWING_Z
		var back := 1.0 if copy else -1.0         # which way is into the wall
		var middle := Vector3(WallsRoom.CENTRE_X, WallsRoom.FOOT + 1.15, face + back * 0.025)
		box(wall, "Sheet", Vector3(4.9, 2.7, 0.05), middle, "ruin_slate" if copy else "ruin_paper", 0.01)
		if not copy:
			for x in [-2.3, 2.3]:
				mesh(wall, "Pin", SphereMesh.new(), "wax_red", middle + Vector3(x, 1.22, 0.04)).scale = Vector3.ONE * 0.08
		var shapes: Array = puzzle.common.duplicate()
		for d in puzzle.differences:
			shapes.append_array(d.stone if copy else d.drawing)
		for shape in shapes:
			for i in shape.points.size() - 1:
				var a := WallsRoom.spot(copy, Vector2(shape.points[i][0], shape.points[i][1])) - Vector3(0, 0, back * 0.008)
				var b := WallsRoom.spot(copy, Vector2(shape.points[i + 1][0], shape.points[i + 1][1])) - Vector3(0, 0, back * 0.008)
				rod(wall, "Stroke", a, b, 0.026 if copy else 0.018, "ruin_marble" if copy else shape.colour, 8)
		for i in puzzle.differences.size():
			var ring := TorusMesh.new()
			var radius := float(puzzle.differences[i].radius)
			ring.inner_radius = radius - 0.02
			ring.outer_radius = radius + 0.02
			mesh(wall, "Ring%d" % i, ring, "moon_fire", WallsRoom.spot(copy, puzzle.at(i)) - Vector3(0, 0, back * 0.04), Vector3(90, 0, 0))
		var tap: Node3D = interactive(wall, WallTap.new(), "Tap", {"copy": copy}, Vector3.ZERO)
		solid(tap, Vector3(4.9, 2.7, 0.05), middle)
	# her words, on a slip in the drawing's corner
	var note: Node3D = interactive(room, Readable.new(), "Note", {"clue": "evidence_two_walls", "prompt": "Read the corner"}, WallsRoom.spot(false, Vector2(-2.05, -0.08)) + Vector3(0, 0, 0.04))
	box(note, "Slip", Vector3(0.62, 0.2, 0.012), Vector3.ZERO, "ruin_tape", 0.003)
	label(note, "my city. mine.", Vector3(0, 0, 0.012), Vector3.ZERO, 0.085, Color(0.1, 0.12, 0.2), "caveat-latin-500-normal", false)
	solid(note, Vector3(0.64, 0.22, 0.05), Vector3.ZERO)
	# behind the copy, once it has gone down: the light it was standing in front of
	mesh(room, "Behind", QuadMesh.new(), "gallery_door", Vector3(WallsRoom.CENTRE_X, low + 1.2, -3.155), Vector3(0, 180, 0)).scale = Vector3(1.4, 2.4, 1)

## Door 039: every drawing he kept, pinned up. One pin at the end is empty.
const PINNED_MOTIFS := [
	[[-0.6, -0.6, -0.6, 0.2], [-0.6, 0.2, 0.0, 0.7], [0.0, 0.7, 0.6, 0.2], [0.6, 0.2, 0.6, -0.6], [-0.6, -0.6, 0.6, -0.6]],   # a house
	[[0.0, -0.7, 0.0, 0.0], [0.0, 0.0, -0.5, 0.2], [-0.5, 0.2, 0.0, 0.8], [0.0, 0.8, 0.5, 0.2], [0.5, 0.2, 0.0, 0.0]],       # a tree
	[[-0.7, -0.2, -0.4, -0.6], [-0.4, -0.6, 0.4, -0.6], [0.4, -0.6, 0.7, -0.2], [-0.7, -0.2, 0.7, -0.2], [0.0, -0.2, 0.0, 0.7], [0.0, 0.7, 0.5, 0.2], [0.5, 0.2, 0.0, 0.2]],  # a boat
	[[-0.3, -0.7, -0.3, 0.4], [0.3, -0.7, 0.3, 0.4], [-0.45, 0.4, 0.45, 0.4], [-0.45, 0.4, 0.0, 0.8], [0.0, 0.8, 0.45, 0.4]], # the tower
	[[-0.7, -0.4, -0.35, 0.2], [-0.35, 0.2, 0.0, 0.35], [0.0, 0.35, 0.35, 0.2], [0.35, 0.2, 0.7, -0.4], [-0.8, -0.55, -0.3, -0.65], [-0.3, -0.65, 0.2, -0.5], [0.2, -0.5, 0.8, -0.65]],  # a bridge over water
	[[0.0, -0.7, 0.0, 0.1], [0.0, 0.1, -0.35, 0.4], [-0.35, 0.4, 0.0, 0.7], [0.0, 0.7, 0.35, 0.4], [0.35, 0.4, 0.0, 0.1], [0.0, -0.3, 0.35, -0.1]],  # a flower
	[[0.2, 0.7, -0.3, 0.35], [-0.3, 0.35, -0.3, -0.25], [-0.3, -0.25, 0.2, -0.6], [0.2, -0.6, 0.0, -0.2], [0.0, -0.2, 0.0, 0.3], [0.0, 0.3, 0.2, 0.7]],  # the moon
]
const PINNED_COLOURS := ["wax_red", "wax_blue", "wax_green", "wax_pink"]

func _room_039() -> void:
	var r := _room(39, "Room039_Pinned", 13.0, 6.0, "archive_paper", "bed_pinned", 4.4)
	var low := -ROOM_DROP
	var far := 16.6          # the face of the end wall
	r.get_node("RoomLight").position = Vector3(12.5, low + 3.4, -7.5)
	r.get_node("RoomLight").light_energy = 1.1
	r.get_node("RoomLight").omni_range = 14.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 39
	# where each sheet hangs: its middle, and which way it faces
	var hung: Array[Transform3D] = []
	for wall in [[Vector3(4.9, 0, -10.32), 0.0], [Vector3(far - 0.5, 0, -4.68), PI]]:
		var face := Basis(Vector3.UP, wall[1])
		for c in 23:
			for row in 6:
				var at: Vector3 = wall[0] + face.x * c * 0.5 + Vector3(0, low + 0.75 + row * 0.44 + rng.randf_range(-0.03, 0.03), 0)
				hung.append(Transform3D(face * Basis(Vector3.BACK, rng.randf_range(-0.07, 0.07)), at))
	var end := Basis(Vector3.UP, -PI / 2.0)
	for c in 11:
		for row in 6:
			if c in [4, 5, 6] and row < 3:
				continue          # the gap: the ledge and the empty pin
			var at := Vector3(far - 0.03, low + 0.75 + row * 0.44, -10.0 + c * 0.5)
			hung.append(Transform3D(end * Basis(Vector3.BACK, rng.randf_range(-0.07, 0.07)), at))
	var sheet := QuadMesh.new()
	sheet.size = Vector2(0.42, 0.34)
	sheet.material = mat("ruin_paper")
	scatter(r, "Sheets", sheet, hung)
	var strokes := {}
	for colour in PINNED_COLOURS:
		strokes[colour] = []
	var pins: Array = []
	for t in hung:
		var motif: Array = PINNED_MOTIFS[rng.randi() % PINNED_MOTIFS.size()]
		var colour: String = PINNED_COLOURS[rng.randi() % PINNED_COLOURS.size()]
		for l in motif:
			var a := Vector3(l[0] * 0.15, l[1] * 0.13, 0.006)
			var b := Vector3(l[2] * 0.15, l[3] * 0.13, 0.006)
			var turn := Basis(Vector3.BACK, atan2(b.y - a.y, b.x - a.x))
			strokes[colour].append(t * Transform3D(turn * Basis.from_scale(Vector3(a.distance_to(b) + 0.008, 1, 1)), (a + b) / 2.0))
		pins.append(t * Transform3D(Basis.IDENTITY, Vector3(0, 0.145, 0.012)))
	for colour in PINNED_COLOURS:
		var line := BoxMesh.new()
		line.size = Vector3(1.0, 0.011, 0.004)
		line.material = mat(colour)
		scatter(r, "Crayon_" + colour, line, strokes[colour])
	var pin := BoxMesh.new()
	pin.size = Vector3(0.025, 0.025, 0.02)
	pin.material = mat("ruin_tape")
	scatter(r, "Pins", pin, pins)
	# the ledge, the empty pin, and the sheet
	var room := PinnedRoom.new()
	var flat := Transform3D(Basis(Vector3.UP, -PI / 2.0) * Basis(Vector3.RIGHT, -PI / 2.0), Vector3(far - 0.35, low + 0.975, -7.5))
	var up := Transform3D(Basis(Vector3.UP, -PI / 2.0), Vector3(far - 0.04, low + 1.55, -7.5))
	interactive(r, room, "PinnedRoom", {"on_ledge": flat, "on_wall": up}, Vector3.ZERO)
	block(room, "LedgeBlock", Vector3(0.62, 0.95, 1.2), Vector3(far - 0.31, low + 0.475, -7.5), "ruin_slate")
	var ledge: Node3D = interactive(room, PinnedSpot.new(), "Ledge", {}, Vector3.ZERO)
	solid(ledge, Vector3(0.6, 0.08, 0.8), Vector3(far - 0.35, low + 0.99, -7.5))
	var empty: Node3D = interactive(room, PinnedSpot.new(), "Pin", {}, Vector3.ZERO)
	solid(empty, Vector3(0.08, 0.5, 0.64), Vector3(far - 0.06, low + 1.55, -7.5))
	mesh(room, "EmptyPin", SphereMesh.new(), "wax_red", Vector3(far - 0.03, low + 1.76, -7.5)).scale = Vector3.ONE * 0.05
	var paper := group(room, "Sheet")
	paper.transform = flat
	box(paper, "Paper", Vector3(0.56, 0.44, 0.008), Vector3.ZERO, "ruin_paper", 0.002)
	var drawing := group(paper, "Drawing")
	# a door, and someone small beside it: nothing else
	for l in [[0.02, -0.12, 0.02, 0.12], [0.02, 0.12, 0.17, 0.12], [0.17, 0.12, 0.17, -0.12], [0.135, 0.0, 0.14, 0.0],
			[-0.1, -0.02, -0.1, -0.075], [-0.1, -0.075, -0.13, -0.12], [-0.1, -0.075, -0.07, -0.12], [-0.135, -0.05, -0.065, -0.05],
			[-0.12, 0.0, -0.1, 0.02], [-0.1, 0.02, -0.08, 0.0], [-0.08, 0.0, -0.1, -0.02], [-0.1, -0.02, -0.12, 0.0]]:
		rod(drawing, "Line", Vector3(l[0], l[1], 0.008), Vector3(l[2], l[3], 0.008), 0.005, "mara_crayon", 6)
	label(drawing, "FOR DADDY SO YOU WONT FORGET", Vector3(0, -0.175, 0.008), Vector3.ZERO, 0.029, Color(0.55, 0.4, 0.0), "caveat-latin-500-normal", false)
	for n in drawing.get_children():
		n.add_to_group("mara_yellow", true)

## Door 040: the Guardian's hall, taller than any room so far. It runs straight out from the court, to the player's left as
## they come in: x 3.75 to 16.75, from z -3 to the round door at z -35.5.
const HALL_X := 10.25          ## the middle of the hall
const HALL_H := 9.0
const HALL_END := -35.5

func _room_040() -> void:
	var a := deg_to_rad(ARCHES_4[40])
	var r := stair_room(root, "Room040_Guardian", TERRACE_4 + Vector3(sin(a) * COURT, 0, -cos(a) * COURT), -ARCHES_4[40], 13.0, 6.0, HALL_H, "ruin_slate", false)
	var low := -ROOM_DROP
	var wy := low + HALL_H * 0.5
	var mid_z := (-3.0 + HALL_END) * 0.5
	var long := -3.0 - HALL_END
	block(r, "HallFloor", Vector3(13.3, 0.2, long + 0.3), Vector3(HALL_X, low - 0.1, mid_z), "ruin_floor")
	block(r, "HallWall", Vector3(0.3, HALL_H, long + 0.3), Vector3(16.75, wy, mid_z), "ruin_slate")
	block(r, "HallWall", Vector3(13.3, HALL_H, 0.3), Vector3(HALL_X, wy, -3.0), "ruin_slate")
	for span in [[-3.0, -6.3], [-8.7, HALL_END]]:
		var d: float = span[0] - span[1]
		block(r, "HallWall", Vector3(0.3, HALL_H, d), Vector3(3.75, wy, span[0] - d * 0.5), "ruin_slate")
	block(r, "Lintel", Vector3(0.3, HALL_H - 2.8, 2.4), Vector3(3.75, low + 2.8 + (HALL_H - 2.8) * 0.5, -7.5), "ruin_slate")
	# the end wall, with the way through in its middle
	for x in [[3.75, 8.75], [11.75, 16.75]]:
		block(r, "EndOfHall", Vector3(x[1] - x[0], HALL_H, 0.3), Vector3((x[0] + x[1]) * 0.5, wy, HALL_END), "ruin_slate")
	block(r, "EndOfHall", Vector3(3.0, HALL_H - 3.2, 0.3), Vector3(HALL_X, low + 3.2 + (HALL_H - 3.2) * 0.5, HALL_END), "ruin_slate")
	# tall pillars down both sides
	for z in [-6.0, -12.0, -18.0, -24.0, -30.0]:
		for x in [4.25, 16.25]:
			if x < 5.0 and z > -10.0:
				continue
			lathe(r, "Column", [Vector2(0.5, 0.0), Vector2(0.34, 0.3), Vector2(0.3, HALL_H - 0.6), Vector2(0.48, HALL_H)], "ruin_marble", Vector3(x, low, z))
			solid(r, Vector3(0.7, 3.0, 0.7), Vector3(x, low + 1.5, z))
	for spot in [["StairLight", Vector3(0, 0.6, -5.0), 0.9, 8.0], ["RoomLight", Vector3(HALL_X, low + 6.0, -18.0), 1.2, 22.0]]:
		var light := OmniLight3D.new()
		light.light_color = Color(0.7, 0.86, 1.0)
		light.light_energy = spot[2]
		light.omni_range = spot[3]
		put(r, light, spot[0], spot[1])
	var turn := Transform3D(Basis(Vector3.UP, deg_to_rad(-ARCHES_4[40])), r.position)
	put(r, RoomAmbience.new(), "Ambience")
	r.get_node("Ambience").set("sound", "bed_guardian")
	r.get_node("Ambience").set("inside", turn * AABB(Vector3(3.75, low - 0.5, HALL_END), Vector3(13.0, 6.0, long)))
	r.get_node("Ambience").set("loudness", -14.0)
	var room: Node3D = interactive(r, GuardianRoom.new(), "GuardianRoom", {}, Vector3.ZERO)
	_guardian(room, Vector3(HALL_X, low, -32.0))
	_mirror_floor(room)
	_archive(r, room)

## The round door, and behind it the Archive: a hall that looks carved until it is walked into. Every carved thing has a
## drawn twin in the same place, hidden until the reveal.
func _archive(r: Node3D, room: Node3D) -> void:
	var low := -ROOM_DROP
	var end := HALL_END - 0.15          # the Archive's side of the wall between
	var far := -49.5                    # the face of the far wall
	var long := end - far
	var mid_z := (end + far) * 0.5
	block(r, "ArchiveFloor", Vector3(12.6, 0.2, long + 0.2), Vector3(HALL_X, low - 0.1, mid_z - 0.1), "ruin_floor")
	for x in [4.1, 16.4]:
		block(r, "ArchiveWall", Vector3(0.3, 6.0, long + 0.3), Vector3(x, low + 3.0, mid_z), "ruin_slate")
	block(r, "ArchiveWall", Vector3(12.6, 6.0, 0.3), Vector3(HALL_X, low + 3.0, far - 0.15), "ruin_slate")
	# the round door
	var door := group(room, "RoundDoor", Vector3(HALL_X, low, HALL_END + 0.27))
	var wheel := group(door, "Wheel", Vector3(0, 1.6, 0))
	var disc := CylinderMesh.new()
	disc.top_radius = 2.25
	disc.bottom_radius = 2.25
	disc.height = 0.22
	disc.radial_segments = 40
	mesh(wheel, "Disc", disc, "ruin_marble", Vector3.ZERO, Vector3(90, 0, 0))
	for radius in [1.85, 1.0]:
		var ring := TorusMesh.new()
		ring.inner_radius = radius - 0.06
		ring.outer_radius = radius + 0.06
		mesh(wheel, "Ring", ring, "ruin_slate", Vector3(0, 0, 0.12), Vector3(90, 0, 0))
	for i in 6:
		var a := TAU * i / 6.0
		rod(wheel, "Spoke", Vector3(cos(a), sin(a), 0) * 1.0 + Vector3(0, 0, 0.13), Vector3(cos(a), sin(a), 0) * 1.85 + Vector3(0, 0, 0.13), 0.05, "ruin_slate", 8)
	solid(door, Vector3(3.2, 3.4, 0.4), Vector3(0, 1.7, -0.1))

	var archive := group(room, "Archive")
	# the paper that the walls and floor turn into
	var sheet := StandardMaterial3D.new()
	sheet.albedo_texture = load("res://assets/textures/paper.png")
	sheet.albedo_color = Color(0.86, 0.88, 0.88, 1.0)
	sheet.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sheet.emission_enabled = true
	sheet.emission = Color(0.5, 0.55, 0.6)
	sheet.emission_energy_multiplier = 0.2
	sheet.roughness = 0.95
	var paper := group(archive, "Paper")
	var faces := [[Vector3(4.26, low + 3.0, mid_z), Vector2(long, 6.0), Vector3(0, 90, 0)],
		[Vector3(16.24, low + 3.0, mid_z), Vector2(long, 6.0), Vector3(0, -90, 0)],
		[Vector3(HALL_X, low + 3.0, far + 0.012), Vector2(12.0, 6.0), Vector3.ZERO],
		[Vector3(6.5, low + 3.0, end - 0.012), Vector2(4.5, 6.0), Vector3(0, 180, 0)],
		[Vector3(14.0, low + 3.0, end - 0.012), Vector2(4.5, 6.0), Vector3(0, 180, 0)],
		[Vector3(HALL_X, low + 4.6, end - 0.012), Vector2(3.0, 2.8), Vector3(0, 180, 0)],
		[Vector3(HALL_X, low + 0.008, mid_z), Vector2(12.0, long), Vector3(-90, 0, 0)]]
	for f in faces:
		var quad := QuadMesh.new()
		quad.size = f[1]
		var m := MeshInstance3D.new()
		m.mesh = quad
		m.material_override = sheet
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		put(paper, m, "Face", f[0], f[2])
	# the symbols: the places first, then carved and drawn versions of the same strokes
	var rng := RandomNumberGenerator.new()
	rng.seed = 40
	var bands: Array = []
	for k in GuardianRoom.BANDS:
		bands.append([])
	for row in 4:
		var y := low + 1.0 + row * 1.15
		for c in 12:
			var z := end - 0.8 - c * 1.1
			for side in [[4.29, PI / 2.0], [16.21, -PI / 2.0]]:
				var t := Transform3D(Basis(Vector3.UP, side[1]), Vector3(side[0], y, z))
				bands[mini(int((end - z) / long * GuardianRoom.BANDS), GuardianRoom.BANDS - 1)].append(t)
		for c in 11:
			var x := 4.9 + c * 1.07
			if absf(x - HALL_X) < 1.5 and row < 3:
				continue          # the far door
			if x > 12.0 and row == 0:
				continue          # the signature
			bands[GuardianRoom.BANDS - 1].append(Transform3D(Basis.IDENTITY, Vector3(x, y, far + 0.04)))
	for k in GuardianRoom.BANDS:
		var strokes := {}
		for colour in PINNED_COLOURS:
			strokes[colour] = []
		var carved: Array = []
		for t in bands[k]:
			var motif: Array = PINNED_MOTIFS[rng.randi() % PINNED_MOTIFS.size()]
			var colour: String = PINNED_COLOURS[rng.randi() % PINNED_COLOURS.size()]
			for l in motif:
				var a := Vector3(l[0] * 0.45, l[1] * 0.45, 0)
				var b := Vector3(l[2] * 0.45, l[3] * 0.45, 0)
				var turn := Basis(Vector3.BACK, atan2(b.y - a.y, b.x - a.x))
				var stroke: Transform3D = t * Transform3D(turn * Basis.from_scale(Vector3(a.distance_to(b) + 0.03, 1, 1)), (a + b) / 2.0)
				carved.append(stroke)
				strokes[colour].append(stroke)
		var cut := BoxMesh.new()
		cut.size = Vector3(1.0, 0.04, 0.03)
		cut.material = mat("ruin_marble")
		scatter(archive, "Carved%d" % k, cut, carved)
		var drawn := group(archive, "Drawn%d" % k)
		for colour in PINNED_COLOURS:
			var line := BoxMesh.new()
			line.size = Vector3(1.0, 0.045, 0.012)
			line.material = mat(colour)
			scatter(drawn, "Crayon_" + colour, line, strokes[colour])
		drawn.visible = false
	# the pillars: stone, and then rolled sheets
	var pillars := group(archive, "Pillars")
	for at in [Vector3(5.1, low, -39.5), Vector3(15.4, low, -39.5), Vector3(5.1, low, -45.8), Vector3(15.4, low, -45.8)]:
		var pillar := group(pillars, "Pillar%d" % pillars.get_child_count(), at)
		lathe(pillar, "Stone", [Vector2(0.45, 0.0), Vector2(0.32, 0.4), Vector2(0.32, 5.6), Vector2(0.48, 6.0)], "ruin_slate")
		var roll := group(pillar, "Roll")
		lathe(roll, "Sheet", [Vector2(0.38, 0.0), Vector2(0.36, 6.0), Vector2(0.001, 5.9)], "ruin_paper")
		for turn in 3:
			var ring := TorusMesh.new()
			ring.inner_radius = 0.08 + 0.09 * turn
			ring.outer_radius = 0.1 + 0.09 * turn
			mesh(roll, "Coil", ring, "ruin_slate", Vector3(0, 6.0, 0))
		rod(roll, "Edge", Vector3(0, 0, 0.375), Vector3(0, 6.0, 0.36), 0.018, "ruin_tape", 6)
		roll.visible = false
		solid(pillar, Vector3(0.7, 3.0, 0.7), Vector3(0, 1.5, 0))
	# edges that curl over, along the tops of the walls
	var curls := group(archive, "Curls")
	for run in [[Vector3(4.4, low + 6.0, end), Vector3(4.4, low + 6.0, far)], [Vector3(16.1, low + 6.0, end), Vector3(16.1, low + 6.0, far)],
			[Vector3(4.4, low + 6.0, far + 0.15), Vector3(16.1, low + 6.0, far + 0.15)]]:
		rod(curls, "Curl", run[0], run[1], 0.22, "ruin_paper", 14)
	curls.visible = false
	# MARA, low in a corner, the letters leaning every which way
	var name_group := group(archive, "Signature")
	var corner := Vector3(12.7, low + 0.35, far + 0.05)
	var letters := [[[0, 0, 0.05, 0.75], [0.05, 0.75, 0.25, 0.35], [0.25, 0.35, 0.47, 0.78], [0.47, 0.78, 0.52, 0.04]],
		[[0.02, 0, 0.22, 0.7], [0.22, 0.7, 0.45, 0.02], [0.09, 0.27, 0.37, 0.3]],
		[[0.04, 0, 0.0, 0.72], [0.0, 0.72, 0.38, 0.62], [0.38, 0.62, 0.34, 0.44], [0.34, 0.44, 0.03, 0.36], [0.1, 0.37, 0.44, -0.02]],
		[[0.0, 0.02, 0.26, 0.74], [0.26, 0.74, 0.44, 0.0], [0.08, 0.26, 0.39, 0.24]]]
	var x := 0.0
	for i in 4:
		var rise: float = [0.0, 0.09, -0.03, 0.05][i]
		for l in letters[i]:
			crayon(name_group, corner + Vector3(x + l[0], l[1] + rise, 0), corner + Vector3(x + l[2], l[3] + rise, 0), 0.07)
		x += 0.72
	name_group.visible = false
	# the far door, and the sheet of paper that hangs over it until the great sheet has been seen
	mesh(archive, "FarGlow", QuadMesh.new(), "gallery_door", Vector3(HALL_X, low + 1.5, far + 0.03)).scale = Vector3(1.8, 3.0, 1)
	for dx in [-0.98, 0.98]:
		box(archive, "FarPost", Vector3(0.16, 3.1, 0.12), Vector3(HALL_X + dx, low + 1.55, far + 0.07), "ruin_marble", 0.03)
	box(archive, "FarLintel", Vector3(2.2, 0.18, 0.12), Vector3(HALL_X, low + 3.14, far + 0.07), "ruin_marble", 0.03)
	var cover := group(room, "FarCover", Vector3(HALL_X, low + 1.5, far + 0.2))
	box(cover, "Sheet", Vector3(2.05, 3.05, 0.03), Vector3.ZERO, "ruin_paper", 0.008)
	solid(cover, Vector3(2.3, 3.0, 0.3), Vector3.ZERO)
	_great_sheet(room, GuardianRoom.SHEET_AT)

## The great sheet on its stand: the whole city, as she drew it. Points are (across, up the sheet) in metres.
func _great_sheet(room: Node3D, at: Vector3) -> void:
	var stand: Node3D = interactive(room, GreatSheet.new(), "GreatSheet", {}, at)
	box(stand, "Stand", Vector3(2.0, 0.66, 1.1), Vector3(0, 0.33, 0), "ruin_slate", 0.04)
	solid(stand, Vector3(2.9, 1.0, 1.9), Vector3(0, 0.5, 0))
	var sheet := group(stand, "Sheet", Vector3(0, 0.9, 0))
	sheet.rotation_degrees.x = 22.0
	box(sheet, "Paper", Vector3(2.8, 0.025, 1.9), Vector3.ZERO, "ruin_paper", 0.004)
	var line := func(a: Vector2, b: Vector2, colour: String):
		rod(sheet, "Line", Vector3(a.x, 0.018, -a.y), Vector3(b.x, 0.018, -b.y), 0.008, colour, 6)
	var shape := func(points: Array, colour: String):
		for i in points.size() - 1:
			line.call(Vector2(points[i][0], points[i][1]), Vector2(points[i + 1][0], points[i + 1][1]), colour)
	var ring := func(c: Vector2, radius: float, colour: String):
		for i in 16:
			var a := TAU * i / 16.0
			var b := TAU * (i + 1) / 16.0
			line.call(c + Vector2(cos(a), sin(a) * 0.6) * radius, c + Vector2(cos(b), sin(b) * 0.6) * radius, colour)
	# the landing, and the four courts one above the other, with their arches and the stairs between
	shape.call([[-1.05, -0.8], [-0.65, -0.8], [-0.65, -0.62], [-1.05, -0.62], [-1.05, -0.8]], "wax_blue")
	var courts := [Vector2(-0.8, -0.28), Vector2(-0.18, -0.05), Vector2(0.42, 0.17), Vector2(0.55, 0.62)]
	var from := Vector2(-0.85, -0.62)
	for c in courts:
		ring.call(c, 0.27, "wax_green")
		for i in 5:
			var a := TAU * i / 5.0 + 0.4
			var foot: Vector2 = c + Vector2(cos(a), sin(a) * 0.6) * 0.19
			shape.call([[foot.x - 0.035, foot.y - 0.04], [foot.x - 0.035, foot.y + 0.03], [foot.x, foot.y + 0.06], [foot.x + 0.035, foot.y + 0.03], [foot.x + 0.035, foot.y - 0.04]], "wax_red")
		line.call(from, c + Vector2(-0.22, -0.09), "wax_blue")
		from = c + Vector2(0.24, 0.08)
	# the tall man with a lamp, by the door he keeps
	shape.call([[0.05, 0.38], [0.11, 0.68], [0.17, 0.38], [0.05, 0.38]], "wax_blue")
	shape.call([[0.06, 0.68], [0.16, 0.68], [0.16, 0.79], [0.06, 0.79], [0.06, 0.68]], "wax_red")
	for a in 5:
		var d := Vector2(cos(a * PI / 4.0), sin(a * PI / 4.0))
		line.call(Vector2(0.11, 0.735) + d * 0.085, Vector2(0.11, 0.735) + d * 0.14, "wax_red")
	# boats on the water, and the moon
	shape.call([[-1.3, 0.12], [-1.05, 0.08], [-0.8, 0.14], [-0.55, 0.09]], "wax_blue")
	shape.call([[-1.12, 0.2], [-1.03, 0.13], [-0.88, 0.13], [-0.8, 0.2], [-1.12, 0.2]], "wax_red")
	shape.call([[-0.97, 0.2], [-0.97, 0.4], [-0.84, 0.25], [-0.97, 0.25]], "wax_pink")
	shape.call([[-0.55, 0.82], [-0.68, 0.74], [-0.68, 0.6], [-0.55, 0.52], [-0.61, 0.62], [-0.61, 0.72], [-0.55, 0.82]], "wax_pink")
	# low in the corner, very small: Door 001 from outside, and someone knocking
	shape.call([[1.06, -0.82], [1.06, -0.55], [1.22, -0.55], [1.22, -0.82], [0.88, -0.82]], "wax_blue")
	shape.call([[0.95, -0.82], [0.98, -0.75], [1.01, -0.82]], "wax_red")
	shape.call([[0.98, -0.75], [0.98, -0.66], [1.05, -0.64]], "wax_red")
	for i in 8:
		var a := TAU * i / 8.0
		var b := TAU * (i + 1) / 8.0
		line.call(Vector2(0.98, -0.635) + Vector2(cos(a), sin(a)) * 0.026, Vector2(0.98, -0.635) + Vector2(cos(b), sin(b)) * 0.026, "wax_red")
	label(sheet, "001", Vector3(1.14, 0.03, 0.61), Vector3(-90, 0, 0), 0.07, Color(0.1, 0.2, 0.45), "caveat-latin-500-normal", false)

## The floor of seven by seven, and what stands on it. The room sets them out; here they are only made.
func _mirror_floor(room: Node3D) -> void:
	var low := -ROOM_DROP
	for c in 8:      # the joints of the great slabs
		var x := HALL_X + (c - 3.5) * GuardianRoom.CELL
		box(room, "Joint", Vector3(0.05, 0.012, 9.8), Vector3(x, low + 0.004, GuardianRoom.FIRST_ROW_Z - 4.2), "ruin_slate", 0.001)
		var z := GuardianRoom.FIRST_ROW_Z + (0.5 - c) * GuardianRoom.CELL
		box(room, "Joint", Vector3(9.8, 0.012, 0.05), Vector3(HALL_X, low + 0.004, z), "ruin_slate", 0.001)
	var rails := group(room, "Rails")
	for i in 4:      # a strip a metre long and wide, stretched along the rail
		var rail := group(rails, "Rail%d" % i)
		box(rail, "Strip", Vector3(1, 0.012, 1), Vector3.ZERO, "ruin_clay", 0.001)
	var mirrors := group(room, "Mirrors")
	for i in 4:
		var m: Node3D = interactive(mirrors, MirrorStone.new(), "Mirror%d" % i, {"index": i}, Vector3.ZERO)
		var turn := group(m, "Turn")
		box(turn, "Foot", Vector3(1.05, 0.14, 0.3), Vector3(0, 0.07, 0), "ruin_slate", 0.03)
		box(turn, "Face", Vector3(1.0, 1.0, 0.07), Vector3(0, 0.66, 0), "ruin_mirror", 0.01)
		for x in [-0.53, 0.53]:
			box(turn, "Side", Vector3(0.09, 1.12, 0.14), Vector3(x, 0.66, 0), "ruin_marble", 0.02)
		box(turn, "Top", Vector3(1.15, 0.09, 0.14), Vector3(0, 1.23, 0), "ruin_marble", 0.02)
		mesh(m, "Chosen", SphereMesh.new(), "moon_fire", Vector3(0, 1.48, 0)).scale = Vector3.ONE * 0.14
		solid(m, Vector3(0.8, 1.3, 0.8), Vector3(0, 0.65, 0))
	var stops := group(room, "Stops")
	for n in 5:
		var plate: Node3D = interactive(stops, MirrorStop.new(), "Stop%d" % n, {"number": n}, Vector3.ZERO)
		box(plate, "Plate", Vector3(0.95, 0.03, 0.95), Vector3(0, 0.015, 0), "ruin_select", 0.005)
		solid(plate, Vector3(0.95, 0.04, 0.95), Vector3(0, 0.005, 0))
	var crystals := group(room, "Crystals")
	for i in 3:
		var c := group(crystals, "Crystal%d" % i)
		box(c, "Post", Vector3(0.14, 0.6, 0.14), Vector3(0, 0.3, 0), "ruin_marble", 0.03)
		lathe(c, "Shine", [Vector2(0.001, 0.0), Vector2(0.24, 0.36), Vector2(0.001, 0.72)], "ruin_tape", Vector3(0, 0.6, 0), Vector3.ZERO, 6)
		solid(c, Vector3(0.45, 1.3, 0.45), Vector3(0, 0.65, 0))
	var pillar := group(room, "Pillar")
	lathe(pillar, "Stone", [Vector2(0.52, 0.0), Vector2(0.4, 0.2), Vector2(0.4, 1.9), Vector2(0.52, 2.2), Vector2(0.001, 2.2)], "ruin_brick")
	solid(pillar, Vector3(0.9, 2.2, 0.9), Vector3(0, 1.1, 0))
	var beam := group(room, "Beam")
	for k in 16:
		var strip := box(beam, "Strip%d" % k, Vector3(1, 0.014, 0.11), Vector3.ZERO, "moon_fire", 0.001)
		strip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# the count, cut in a slab at the near left corner of the floor, facing the way the player comes
	var slab := Vector3(5.6, low + 1.3, -16.4)
	box(room, "Slab", Vector3(1.6, 1.3, 0.16), slab, "ruin_marble", 0.03)
	box(room, "SlabFoot", Vector3(0.5, 0.7, 0.14), slab + Vector3(0, -0.95, 0), "ruin_slate", 0.03)
	solid(room, Vector3(1.6, 2.6, 0.2), slab + Vector3(0, -0.6, 0))
	label(room, "", slab + Vector3(0, 0, 0.09), Vector3.ZERO, 0.24, Color(0.1, 0.15, 0.22), "barlow-condensed-latin-600-normal", false)
	room.get_child(room.get_child_count() - 1).name = "Counter"

## The tall man in a long coat with a lamp for a head, on his dais. He faces +z, down the hall.
func _guardian(room: Node3D, at: Vector3) -> void:
	block(room, "Dais", Vector3(4.4, 0.4, 3.0), at + Vector3(0, 0.2, 0), "ruin_marble")
	block(room, "DaisTop", Vector3(3.6, 0.4, 2.4), at + Vector3(0, 0.6, -0.1), "ruin_marble")
	box(room, "Chair", Vector3(2.4, 1.2, 0.9), at + Vector3(0, 1.4, -0.7), "ruin_slate", 0.08)
	var g := group(room, "Guardian", at + Vector3(0, 0.8, 0))
	solid(g, Vector3(2.4, 3.4, 1.6), Vector3(0, 1.7, 0))
	# the skirt of the coat is a metre tall here, and stretched to his height as he rises
	var skirt := group(g, "Skirt")
	lathe(skirt, "Coat", [Vector2(1.25, 0.0), Vector2(1.0, 0.35), Vector2(0.75, 1.0)], "ruin_slate")
	for x in [-0.45, 0.45]:
		box(g, "Boot", Vector3(0.55, 0.3, 0.9), Vector3(x, 0.15, 1.05), "ruin_marble", 0.1)
	var torso := group(g, "Torso", Vector3(0, 0.7, 0))
	lathe(torso, "Body", [Vector2(0.75, 0.0), Vector2(0.68, 0.8), Vector2(0.95, 1.8), Vector2(0.55, 2.15), Vector2(0.22, 2.3)], "ruin_slate")
	for x in [-1.0, 1.0]:
		rod(torso, "Arm", Vector3(x * 0.85, 1.8, 0), Vector3(x * 1.05, 0.85, 0.25), 0.2, "ruin_slate")
		rod(torso, "Forearm", Vector3(x * 1.05, 0.85, 0.25), Vector3(x * 0.55, 0.3, 0.85), 0.16, "ruin_slate")
		mesh(torso, "Hand", SphereMesh.new(), "ruin_marble", Vector3(x * 0.55, 0.3, 0.85)).scale = Vector3(0.36, 0.3, 0.44)
		box(torso, "Lapel", Vector3(0.16, 1.3, 0.06), Vector3(x * 0.26, 1.35, 0.8), "ruin_marble", 0.02, Vector3(8, 0, -x * 14))
	for i in 3:
		mesh(torso, "Button", SphereMesh.new(), "ruin_marble", Vector3(0, 0.45 + 0.35 * i, 0.74 + 0.04 * i)).scale = Vector3.ONE * 0.13
	# the lamp that is his head
	var head := group(torso, "Head", Vector3(0, 2.75, 0))
	box(head, "LampBase", Vector3(1.0, 0.16, 1.0), Vector3(0, -0.42, 0), "ruin_marble", 0.05)
	box(head, "LampCap", Vector3(1.15, 0.18, 1.15), Vector3(0, 0.48, 0), "ruin_marble", 0.06)
	lathe(head, "Chimney", [Vector2(0.45, 0.0), Vector2(0.14, 0.3), Vector2(0.2, 0.42), Vector2(0.001, 0.55)], "ruin_slate", Vector3(0, 0.55, 0))
	for x in [-0.42, 0.42]:
		for z in [-0.42, 0.42]:
			box(head, "LampPost", Vector3(0.09, 0.8, 0.09), Vector3(x, 0.03, z), "ruin_slate", 0.015)
	mesh(head, "Glow", SphereMesh.new(), "ruin_eye_off", Vector3(0, 0.02, 0)).scale = Vector3(0.55, 0.65, 0.55)
	var light := OmniLight3D.new()
	light.light_color = Color(0.75, 0.88, 1.0)
	light.light_energy = 0.0
	light.omni_range = 14.0
	put(head, light, "LampLight", Vector3(0, 0.05, 0.7))

## Terrace III: pale folded marble, five arches, and the way in from the stair.
func _court_3() -> void:
	var r := group(root, "Terrace3_MovingHalls", TERRACE_3)
	disc(r, "Floor", COURT + 0.3, "ruin_floor")
	var arch_at := {}
	for n in ARCHES_3:
		arch_at[int(round(ARCHES_3[n] / 7.5)) % SEGMENTS] = n
	var length := TAU * COURT / SEGMENTS + 0.12
	for k in SEGMENTS:
		var deg := 360.0 / SEGMENTS * k
		if absf(deg - ENTRY_3) < 10.0 or absf(deg - EXIT_3) < 10.0 or arch_at.has(k):
			continue
		var a := deg_to_rad(deg)
		var high := WALL_H + (0.6 if k % 2 else 0.0)      # folded, like paper: every other slab stands taller and turns a little
		var pos := Vector3(sin(a) * COURT, high * 0.5, -cos(a) * COURT)
		box(r, "Wall", Vector3(length, high, 0.6), pos, "ruin_pale" if k % 3 else "ruin_marble", 0.01, Vector3(0, -deg + (7.0 if k % 2 else -7.0), 0))
		solid(r, Vector3(length, high, 0.9), pos, Vector3(0, -deg, 0))
	for n in ARCHES_3:
		var deg: float = ARCHES_3[n]
		var a := deg_to_rad(deg)
		var centre := Vector3(sin(a) * COURT, 0, -cos(a) * COURT)
		arch(r, n, centre, -deg, false)
		var gate: Node3D = interactive(r, RuinGate.new(), "Gate%03d" % n, {"number": n}, centre, -deg)
		gate_stone(gate)
	for i in 6:      # wide standing slabs in place of pillars
		var a := deg_to_rad(60.0 * i)
		var at := Vector3(sin(a) * 10.0, 0, -cos(a) * 10.0)
		if i == 3 or i == 4:
			continue      # the ways out and in stay clear
		block(r, "Slab%d" % i, Vector3(2.6, 3.0 if i % 2 else 4.4, 0.35), at + Vector3(0, 1.5 if i % 2 else 2.2, 0), "ruin_pale")
	moon_lamp(r, "LampWest", Vector3(-11.0, 0, -4.0), true)
	moon_lamp(r, "LampEast", Vector3(8.0, 0, 5.0), true)

## The stair from terrace II up to III, eastward, with its slab.
func _stair_3() -> void:
	var r := group(root, "Stair_II_III", Vector3(TERRACE_2.x + COURT, TERRACE_2.y, TERRACE_2.z))
	var run := 7.0
	var rise := TERRACE_3.y - TERRACE_2.y
	var far: float = TERRACE_3.x - TERRACE_2.x - COURT * 2.0      # from II's wall to III's
	var slope := atan2(rise, run)
	solid(r, Vector3(Vector2(run, rise).length(), 0.2, 4.0), Vector3(run * 0.5, rise * 0.5 - 0.1 / cos(slope), 0), Vector3(0, 0, rad_to_deg(slope)))
	for i in 16:
		box(r, "Step", Vector3(run / 16.0, 0.25, 4.0), Vector3(run / 16.0 * (i + 0.5), rise / 16.0 * (i + 1) - 0.125, 0), "ruin_floor", 0.01)
	block(r, "Bridge", Vector3(far - run, 0.2, 4.0), Vector3((run + far) * 0.5, rise - 0.1, 0), "ruin_floor")
	for z in [-2.2, 2.2]:
		block(r, "Rail", Vector3(far - run, 1.2, 0.4), Vector3((run + far) * 0.5, rise + 0.6, z), "ruin_pale")
		# the outer part starts a metre up: lower down it would hang into Door 027's gallery, which lies under the stair
		var cut := 2.0
		block(r, "StairSide", Vector3(cut, rise + 1.2, 0.4), Vector3(cut * 0.5, (rise + 1.2) * 0.5, z), "ruin_pale")
		block(r, "StairSide", Vector3(run - cut, rise + 0.2, 0.4), Vector3((cut + run) * 0.5, 1.0 + (rise + 0.2) * 0.5, z), "ruin_pale")
		block(r, "Gatepost", Vector3(0.9, WALL_H, 1.2), Vector3(0, WALL_H * 0.5, z * 1.2), "ruin_brick")
	var slab: Node3D = interactive(r, StairSlab.new(), "Slab031", {"flag": "door_031_open"}, Vector3(0.35, 0, 0))
	var stone := group(slab, "Stone")
	box(stone, "Slab", Vector3(0.35, 3.4, 4.2), Vector3(0, 1.7, 0), "ruin_slate", 0.05)
	solid(stone, Vector3(0.35, 3.4, 4.2), Vector3(0, 1.7, 0))

## The long stair and bridge from terrace III south to IV, with its slab.
func _stair_4() -> void:
	var r := group(root, "Stair_III_IV", TERRACE_3 + Vector3(0, 0, COURT))
	var run := 7.0
	var rise := TERRACE_4.y - TERRACE_3.y
	var far: float = TERRACE_4.z - TERRACE_3.z - COURT * 2.0      # from III's wall to IV's
	var slope := atan2(rise, run)
	solid(r, Vector3(4.0, 0.2, Vector2(run, rise).length()), Vector3(0, rise * 0.5 - 0.1 / cos(slope), run * 0.5), Vector3(-rad_to_deg(slope), 0, 0))
	for i in 16:
		box(r, "Step", Vector3(4.0, 0.25, run / 16.0), Vector3(0, rise / 16.0 * (i + 1) - 0.125, run / 16.0 * (i + 0.5)), "ruin_floor", 0.01)
	block(r, "Bridge", Vector3(4.0, 0.2, far - run), Vector3(0, rise - 0.1, (run + far) * 0.5), "ruin_floor")
	for x in [-2.2, 2.2]:
		block(r, "Rail", Vector3(0.4, 1.2, far - run), Vector3(x, rise + 0.6, (run + far) * 0.5), "archive_paper")
		block(r, "StairSide", Vector3(0.4, rise + 1.2, run), Vector3(x, (rise + 1.2) * 0.5, run * 0.5), "archive_paper")
		block(r, "Gatepost", Vector3(1.2, WALL_H, 0.9), Vector3(x * 1.2, WALL_H * 0.5, 0), "ruin_brick")
	var slab: Node3D = interactive(r, StairSlab.new(), "Slab036", {"flag": "door_036_open"}, Vector3(0, 0, 0.35))
	var stone := group(slab, "Stone")
	box(stone, "Slab", Vector3(4.2, 3.4, 0.35), Vector3(0, 1.7, 0), "ruin_slate", 0.05)
	solid(stone, Vector3(4.2, 3.4, 0.35), Vector3(0, 1.7, 0))

## Terrace IV, the Archive: paper walls, rolled sheets for pillars and on the shelves, tall lamps.
func _court_4() -> void:
	var r := group(root, "Terrace4_Archive", TERRACE_4)
	disc(r, "Floor", COURT + 0.3, "ruin_floor")
	var arch_at := {}
	for n in ARCHES_4:
		arch_at[int(round(ARCHES_4[n] / 7.5)) % SEGMENTS] = n
	var length := TAU * COURT / SEGMENTS + 0.12
	var roll := CylinderMesh.new()
	roll.top_radius = 0.11
	roll.bottom_radius = 0.11
	roll.height = 1.0
	roll.radial_segments = 10
	roll.rings = 1
	var rolls: Array[Transform3D] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 36
	for k in SEGMENTS:
		var deg := 360.0 / SEGMENTS * k
		if absf(deg - ENTRY_4) < 10.0 or absf(deg - 360.0) < 10.0 or arch_at.has(k):
			continue
		var a := deg_to_rad(deg)
		var out := Vector3(sin(a), 0, -cos(a))
		var along := Vector3(cos(a), 0, sin(a))
		box(r, "Wall", Vector3(length, WALL_H, 0.6), out * COURT + Vector3(0, WALL_H * 0.5, 0), "archive_paper", 0.01, Vector3(0, -deg, 0))
		solid(r, Vector3(length, WALL_H, 0.9), out * COURT + Vector3(0, WALL_H * 0.5, 0), Vector3(0, -deg, 0))
		for shelf in 3:
			var y := 0.7 + 0.9 * shelf
			box(r, "Shelf", Vector3(length - 0.3, 0.06, 0.4), out * (COURT - 0.45) + Vector3(0, y, 0), "ruin_slate", 0.008, Vector3(0, -deg, 0))
			for i in 7:
				if rng.randf() < 0.2:
					continue
				var thick := rng.randf_range(0.7, 1.1)
				var at := out * (COURT - 0.45) + along * (-0.75 + 0.25 * i) + Vector3(0, y + 0.03 + 0.11 * thick, 0)
				# each roll lies on the shelf with its end toward the court
				var lie := Basis(along, out, along.cross(out))
				rolls.append(Transform3D(lie.scaled_local(Vector3(thick, rng.randf_range(0.3, 0.42), thick)), at))
	scatter(r, "Rolls", roll, rolls).material_override = mat("ruin_paper")
	for n in ARCHES_4:
		var deg: float = ARCHES_4[n]
		var a := deg_to_rad(deg)
		var centre := Vector3(sin(a) * COURT, 0, -cos(a) * COURT)
		arch(r, n, centre, -deg, false)
		var gate: Node3D = interactive(r, RuinGate.new(), "Gate%03d" % n, {"number": n}, centre, -deg)
		gate_stone(gate)
	for i in 6:      # pillars of rolled paper
		var a := deg_to_rad(60.0 * i + 30.0)
		var at := Vector3(sin(a) * 10.0, 0, -cos(a) * 10.0)
		rod(r, "Pillar%d" % i, at, at + Vector3(0, 4.6, 0), 0.45, "ruin_paper", 20)
		for turn in [0.16, 0.3]:
			var ring := TorusMesh.new()
			ring.inner_radius = turn - 0.012
			ring.outer_radius = turn + 0.012
			mesh(r, "Curl", ring, "ruin_slate", at + Vector3(0, 4.6, 0))
		solid(r, Vector3(0.8, 4.6, 0.8), at + Vector3(0, 2.3, 0))
	moon_lamp(r, "LampWest", Vector3(-6.0, 0, 3.0), true)
	moon_lamp(r, "LampEast", Vector3(6.0, 0, -5.0), true)

## A folded paper boat, long in z, with MARA on the side that faces the walkway (-x), in her crayon.
func _paper_boat(at: Node) -> void:
	box(at, "Hull", Vector3(0.18, 0.1, 0.34), Vector3.ZERO, "ruin_paper", 0.004)
	for z in [-1.0, 1.0]:
		box(at, "Prow", Vector3(0.1, 0.08, 0.14), Vector3(0, 0.012, z * 0.21), "ruin_paper", 0.03, Vector3(z * -20, 0, 0))
	var sail := PrismMesh.new()
	sail.size = Vector3(0.22, 0.15, 0.02)
	mesh(at, "Sail", sail, "ruin_paper", Vector3(0, 0.12, 0), Vector3(0, 90, 0))
	# letters as [x, y] strokes; x runs left to right as read from the walkway, which is +z
	var letters := [[[0, 0, 0, 1], [0, 1, 0.5, 0.4], [0.5, 0.4, 1, 1], [1, 1, 1, 0]], [[0, 0, 0.5, 1], [0.5, 1, 1, 0], [0.22, 0.42, 0.78, 0.42]],
		[[0, 0, 0, 1], [0, 1, 1, 0.82], [1, 0.82, 1, 0.62], [1, 0.62, 0, 0.5], [0.3, 0.5, 1, 0]], [[0, 0, 0.5, 1], [0.5, 1, 1, 0], [0.22, 0.42, 0.78, 0.42]]]
	for i in 4:
		for s in letters[i]:
			var z0 := -0.135 + 0.07 * i
			crayon(at, Vector3(-0.092, -0.035 + 0.06 * s[1], z0 + 0.05 * s[0]), Vector3(-0.092, -0.035 + 0.06 * s[3], z0 + 0.05 * s[2]), 0.008)

func _rain(at: Node, pos: Vector3) -> void:
	var p := GPUParticles3D.new()
	p.amount = 450
	p.lifetime = 0.7
	p.emitting = false
	p.local_coords = true
	var m := ParticleProcessMaterial.new()
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	m.emission_box_extents = Vector3(2.6, 0.1, 11.5)
	m.direction = Vector3.DOWN
	m.spread = 2.0
	m.initial_velocity_min = 8.0
	m.initial_velocity_max = 10.0
	m.gravity = Vector3.ZERO
	p.process_material = m
	var q := QuadMesh.new()
	q.size = Vector2(0.008, 0.32)
	q.material = mat("ruin_rain")
	p.draw_pass_1 = q
	p.visibility_aabb = AABB(Vector3(-4, -8, -13), Vector3(8, 9, 26))
	put(at, p, "Rain", pos)

## Terrace II: a brick court round black water, four metres up, with its five arches and the way in from the stair.
func _court_2() -> void:
	var r := group(root, "Terrace2_RiverTerrace", TERRACE_2)
	disc(r, "Floor", COURT + 0.3, "ruin_floor")
	var arch_at := {}
	for n in ARCHES_2:
		arch_at[int(round(ARCHES_2[n] / 7.5)) % SEGMENTS] = n
	var length := TAU * COURT / SEGMENTS + 0.12
	for k in SEGMENTS:
		var deg := 360.0 / SEGMENTS * k
		if absf(deg - ENTRY_2) < 10.0 or absf(deg - EXIT_2) < 10.0 or arch_at.has(k):
			continue
		var a := deg_to_rad(deg)
		var pos := Vector3(sin(a) * COURT, WALL_H * 0.5, -cos(a) * COURT)
		box(r, "Wall", Vector3(length, WALL_H, 0.9), pos, "ruin_brick" if k % 5 else "ruin_slate", 0.03, Vector3(0, -deg, 0))
		solid(r, Vector3(length, WALL_H, 0.9), pos, Vector3(0, -deg, 0))
	for n in ARCHES_2:
		var deg: float = ARCHES_2[n]
		var a := deg_to_rad(deg)
		var centre := Vector3(sin(a) * COURT, 0, -cos(a) * COURT)
		arch(r, n, centre, -deg, false)
		if n in [26, 27, 28, 29, 30]:
			var gate: Node3D = interactive(r, RuinGate.new(), "Gate%03d" % n, {"number": n}, centre, -deg)
			gate_stone(gate)
			continue
		var behind := Vector3(sin(a) * (COURT + 0.9), 1.7, -cos(a) * (COURT + 0.9))
		solid(r, Vector3(2.4, 3.4, 0.5), behind, Vector3(0, -deg, 0))
		box(r, "Sealed%03d" % n, Vector3(2.4, 3.4, 0.2), behind, "ruin_slate", 0.03, Vector3(0, -deg, 0))
	# two channels of still black water, flush with the floor
	for x in [-6.0, 6.0]:
		box(r, "River", Vector3(2.0, 0.02, 20.0), Vector3(x, 0.005, 0), "ruin_water", 0.001)
		for edge in [-1.1, 1.1]:
			box(r, "Bank", Vector3(0.2, 0.03, 20.0), Vector3(x + edge, 0.015, 0), "ruin_brick", 0.005)
	for i in 6:
		var a := deg_to_rad(30.0 + 60.0 * i)
		pillar(r, "Pillar%d" % i, Vector3(sin(a) * 11.0, 0, -cos(a) * 11.0), 5.0 if i % 2 else 2.6, "ruin_brick")
	moon_lamp(r, "LampNorth", Vector3(-2.6, 0, -12.5), true)
	moon_lamp(r, "LampMiddle", Vector3(2.6, 0, 3.0), true)

## A pale moon, crayon-dot stars, and one cold light from the moon with no shadows (cheap on Fast).
func _sky(s: Node3D) -> void:
	var moon := mesh(s, "Moon", SphereMesh.new(), "moon", Vector3(38, 46, -92))
	moon.scale = Vector3.ONE * 18.0
	moon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sun := DirectionalLight3D.new()
	sun.light_color = Color(0.62, 0.78, 1.0)
	sun.light_energy = 0.55
	sun.shadow_enabled = false
	put(s, sun, "MoonLight", Vector3.ZERO, Vector3(-48, 22, 0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var quad := QuadMesh.new()
	quad.size = Vector2(0.9, 0.9)
	var places := []
	for i in 320:
		var dir := Vector3(rng.randf_range(-1, 1), rng.randf_range(0.12, 1.0), rng.randf_range(-1, 1)).normalized()
		places.append(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * rng.randf_range(0.5, 1.6)), dir * 130.0))
	scatter(s, "Stars", quad, places).material_override = mat("ruin_star")

## The stone landing south of the court, where the player arrives. Low walls keep the way narrow.
func _landing(r: Node3D) -> void:
	slab(r, "Floor", -5, 5, 14, 27, 0, "ruin_floor")
	for x in [-5.1, 5.1]:
		box(r, "SideWall", Vector3(0.5, 1.8, 13), Vector3(x, 0.9, 20.5), "ruin_slate", 0.03)
		solid(r, Vector3(0.5, 1.8, 13), Vector3(x, 0.9, 20.5))
	box(r, "EndWall", Vector3(10.7, 1.8, 0.5), Vector3(0, 0.9, 27.1), "ruin_slate", 0.03)
	solid(r, Vector3(10.7, 1.8, 0.5), Vector3(0, 0.9, 27.1))
	moon_lamp(r, "LandingLamp", Vector3(-3.4, 0, 24.5), true)
	moon_lamp(r, "LandingLampB", Vector3(3.4, 0, 18.5))
	pillar(r, "BrokenPillarW", Vector3(-3.6, 0, 16.2), 2.4, "ruin_moss", 4.0)
	pillar(r, "BrokenPillarE", Vector3(3.7, 0, 16.0), 3.2, "ruin_slate", -3.0)

## Terrace I: a round court inside a wall, five arches (the doors come one by one) and an opening to the south.
func _court(r: Node3D) -> void:
	disc(r, "Floor", COURT + 0.3, "ruin_floor")     # no further, so the stairs behind the arches can go down
	var arch_at := {}
	for n in ARCHES:
		arch_at[int(round(ARCHES[n] / 7.5)) % SEGMENTS] = n
	var length := TAU * COURT / SEGMENTS + 0.12
	for k in SEGMENTS:
		var deg := 360.0 / SEGMENTS * k
		if absf(deg - ENTRY) < 13.0 or arch_at.has(k):
			continue
		var a := deg_to_rad(deg)
		var pos := Vector3(sin(a) * COURT, WALL_H * 0.5, -cos(a) * COURT)
		var mat_id := "ruin_slate" if k % 5 else "ruin_moss"
		box(r, "Wall", Vector3(length, WALL_H, 0.9), pos, mat_id, 0.03, Vector3(0, -deg, 0))
		solid(r, Vector3(length, WALL_H, 0.9), pos, Vector3(0, -deg, 0))
	for n in ARCHES:
		var deg: float = ARCHES[n]
		var a := deg_to_rad(deg)
		var centre := Vector3(sin(a) * COURT, 0, -cos(a) * COURT)
		arch(r, n, centre, -deg, n == 21)
		if n in [22, 23, 24, 25]:      # these have their rooms: a stone in the arch, and the stair behind it
			var gate: Node3D = interactive(r, RuinGate.new(), "Gate%03d" % n, {"number": n}, centre, -deg)
			gate_stone(gate)
			continue
		# Behind each other arch is a sealed slab until that door's room is built.
		var behind := Vector3(sin(a) * (COURT + 0.9), 1.7, -cos(a) * (COURT + 0.9))
		solid(r, Vector3(2.4, 3.4, 0.5), behind, Vector3(0, -deg, 0))
		box(r, "Sealed%03d" % n, Vector3(2.4, 3.4, 0.2), behind, "ruin_brick", 0.03, Vector3(0, -deg, 0))
	_door_021(r)
	# the court's furniture: a ring of broken pillars, rubble, and lamps by the first arch
	for i in 8:
		var a := deg_to_rad(22.5 + 45.0 * i)
		var broken := i % 3 == 0
		pillar(r, "Pillar%d" % i, Vector3(sin(a) * 11.0, 0, -cos(a) * 11.0), 2.6 if broken else 5.0, "ruin_slate" if i % 2 else "ruin_moss", 3.0 if broken else 0.0)
	rubble(r, "RubbleA", Vector3(-6.0, 0, -4.0), 7, 5)
	rubble(r, "RubbleB", Vector3(6.5, 0, 3.0), 6, 9)
	moon_lamp(r, "FirstLamp", Vector3(-11.2, 0, 9.0), true)
	moon_lamp(r, "CourtLamp", Vector3(0, 0, -2.0), true)
