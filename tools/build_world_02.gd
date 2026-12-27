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
func _room(n: int, node_name: String, width: float, depth: float, material: String, ambience: String) -> Node3D:
	var deg: float = ARCHES[n]
	var a := deg_to_rad(deg)
	var r := stair_room(root, node_name, Vector3(sin(a) * COURT, 0, -cos(a) * COURT), -deg, width, depth, 5.0, material)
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
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var quad := QuadMesh.new()
	quad.size = Vector2(0.9, 0.9)
	mm.mesh = quad
	mm.instance_count = 320
	for i in mm.instance_count:
		var dir := Vector3(rng.randf_range(-1, 1), rng.randf_range(0.12, 1.0), rng.randf_range(-1, 1)).normalized()
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * rng.randf_range(0.5, 1.6)), dir * 130.0))
	var stars := MultiMeshInstance3D.new()
	stars.multimesh = mm
	stars.material_override = mat("ruin_star")
	stars.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	put(s, stars, "Stars")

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
		if n in [22, 23, 24]:      # these have their rooms: a stone in the arch, and the stair behind it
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
