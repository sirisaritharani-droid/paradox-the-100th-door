extends PrisonKit
## Builds scenes/worlds/world_03_prison/prison.tscn.
## Run:  timeout 120 godot --headless res://tools/build_world_03.tscn
## It OVERWRITES that scene. Once you start moving things by hand in the editor, stop running it.
## It does not touch Worlds 1 and 2: it only writes the prison materials and prison.tscn.

const FIRST_DOOR_AT := 288.0    ## degrees clockwise from north. Five cells, 72 apart, leaving the south clear to arrive in.
const RINGS := ["Ring1_Saved", "Ring2_Deleted", "Ring3_Copies", "Ring4_Locked"]
const TOWER_H := 30.0

func _ready() -> void:
	make_prison_materials()
	_world()
	get_tree().quit()

func _environment(at: Node) -> void:
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.008, 0.012, 0.028)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.46, 0.60, 0.78)
	e.ambient_light_energy = 1.8
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	e.tonemap_exposure = 1.2
	e.ssao_enabled = true
	e.ssao_radius = 1.0
	e.glow_enabled = true
	e.glow_intensity = 0.5
	e.glow_hdr_threshold = 1.1
	e.volumetric_fog_enabled = true
	e.volumetric_fog_density = 0.008
	e.volumetric_fog_albedo = Color(0.45, 0.62, 0.8)
	e.volumetric_fog_length = 50.0
	e.adjustment_enabled = true
	e.adjustment_contrast = 1.05
	var w := WorldEnvironment.new()
	w.environment = e
	put(at, w, "WorldEnvironment")

func _world() -> void:
	root = Node3D.new()
	root.name = "Prison"
	root.set_script(load("res://scripts/worlds/world_03.gd"))
	_environment(root)
	_tower(group(root, "Tower"))
	for i in RINGS.size():
		_ring(group(root, RINGS[i], Vector3(0, RING_H * i, 0)), i)
	var arrival: Array = Worlds.info(3).arrival
	_landing(group(root, "Landing", Vector3(arrival[0], 0, arrival[2])))
	var spawn := Marker3D.new()
	put(root, spawn, "Spawn", Vector3(arrival[0], arrival[1], arrival[2]), Vector3(0, rad_to_deg(arrival[3]), 0))
	DirAccess.make_dir_recursive_absolute("res://scenes/worlds/world_03_prison")
	finish("res://scenes/worlds/world_03_prison/prison.tscn")

## One ring: its five cell doors and the wall between them. Ring 1 has the floor the player walks on.
## The rings above are only looked at, so they have no bodies.
func _ring(r: Node3D, i: int) -> void:
	var ground := i == 0
	if ground:
		floor_disc(r, RADIUS + 0.3, "prison_floor")
		for radius in [6.0, 11.0]:
			arc(r, "FloorLine", 0.0, 360.0, 48, radius, 0.006, 0.012, 0.06, "prison_teal")
	else:
		var mid := RADIUS - WALK * 0.5
		for k in 40:
			if i == 1 and k % 7 == 3:      # pieces of the Deleted ring are gone, and grey blocks stand where things were
				box(r, "Gone", Vector3(1.0, 0.8, 1.0), around(k * 9.0 + 4.5, mid + 0.8, 0.4), "prison_ghost", 0.02, Vector3(0, -k * 9.0, 0))
				continue
			arc(r, "Walk", k * 9.0, (k + 1) * 9.0, 1, mid, -0.15, 0.3, WALK, "prison_floor")
		arc(r, "Rail", 0.0, 360.0, 40, RADIUS - WALK, 1.0, 0.08, 0.08, "prison_steel")
		arc(r, "Edge", 0.0, 360.0, 40, RADIUS - WALK - 0.02, -0.15, 0.07, 0.05, "prison_teal")
		for k in 20:
			box(r, "Post", Vector3(0.08, 1.0, 0.08), around(k * 18.0, RADIUS - WALK, 0.5), "prison_steel", 0.01)
	for n in 5:
		var deg := FIRST_DOOR_AT + 72.0 * n
		cell(r, 41 + i * 5 + n, deg, ground)
		var half := rad_to_deg(atan(DOOR_HALF / RADIUS))
		arc(r, "Wall", deg + half, deg + 72.0 - half, 6, RADIUS + 0.1, RING_H * 0.5 - 0.1, RING_H, 0.3, "prison_wall", ground)
		arc(r, "Above", deg - half, deg + half, 1, RADIUS + 0.1, (RING_H + 3.9) * 0.5, RING_H - 3.9, 0.3, "prison_wall")
		if ground:
			arc(r, "Band", deg + half, deg + 72.0 - half, 6, RADIUS - 0.08, 4.7, 0.05, 0.04, "prison_teal")
		match i:
			2:      # Copies: the same chair again and again
				for k in 3:
					_chair(r, deg + 20.0 + k * 16.0)
			3:      # Locked: bars of white light
				for k in 4:
					box(r, "LightBar", Vector3(0.1, 4.0, 0.1), around(deg + 18.0 + k * 12.0, RADIUS - 0.4, 2.0), "prison_white", 0.01)
	if ground:
		for deg in [324.0, 108.0]:
			var light := OmniLight3D.new()
			light.light_color = Color(0.62, 0.86, 0.95)
			light.light_energy = 1.6
			light.omni_range = 16.0
			put(r, light, "Light", around(deg, 9.0, 4.0))

func _chair(at: Node, deg: float) -> void:
	var c := group(at, "Chair", around(deg, RADIUS - 1.6), -deg)
	box(c, "Seat", Vector3(0.6, 0.08, 0.6), Vector3(0, 0.55, 0), "prison_ghost", 0.02)
	box(c, "Back", Vector3(0.6, 0.7, 0.08), Vector3(0, 0.9, -0.26), "prison_ghost", 0.02)
	for x in [-0.24, 0.24]:
		box(c, "Leg", Vector3(0.08, 0.55, 0.5), Vector3(x, 0.275, 0), "prison_ghost", 0.01)

## The tall tower in the middle, with the one lens at the top. The world script turns the lens to the player.
func _tower(t: Node3D) -> void:
	lathe(t, "Shaft", [Vector2(2.4, 0.0), Vector2(2.0, 0.5), Vector2(1.6, TOWER_H - 1.0), Vector2(2.2, TOWER_H)], "prison_wall", Vector3.ZERO, Vector3.ZERO, 32)
	var body := StaticBody3D.new()
	put(t, body, "Body", Vector3(0, 2.0, 0))
	var shape := CollisionShape3D.new()
	shape.shape = CylinderShape3D.new()
	shape.shape.radius = 2.4
	shape.shape.height = 4.0
	put(body, shape, "Shape")
	for k in 4:
		box(t, "Seam", Vector3(0.05, TOWER_H - 2.0, 0.05), around(45.0 + k * 90.0, 2.05, TOWER_H * 0.5), "prison_teal", 0.005)
	var lens := group(t, "Lens", Vector3(0, TOWER_H + 1.4, 0))
	var ball := SphereMesh.new()
	ball.radius = 1.7
	ball.height = 3.4
	mesh(lens, "Case", ball, "prison_dark")
	lathe(lens, "Red", [Vector2(1.15, 0.0), Vector2(0.85, 0.3), Vector2(0.001, 0.42)], "prison_lens", Vector3(0, 0, 1.45), Vector3(90, 0, 0))

## Where the player arrives, at the foot of the tower: a lit square on the floor.
func _landing(l: Node3D) -> void:
	for x in [-1.2, 1.2]:
		box(l, "Edge", Vector3(0.08, 0.015, 2.48), Vector3(x, 0.008, 0), "prison_white", 0.003)
	for z in [-1.2, 1.2]:
		box(l, "Edge", Vector3(2.32, 0.015, 0.08), Vector3(0, 0.008, z), "prison_white", 0.003)
