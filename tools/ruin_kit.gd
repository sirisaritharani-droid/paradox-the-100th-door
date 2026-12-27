class_name RuinKit
extends BuildKit
## Pieces for the ruins of World 2. It adds to BuildKit and does not change it, so World 1's builder cannot break.
## Palette: slate, moss, brick, pale marble and cold white-blue "moon fire". The one yellow is Mara's crayon ("mara_crayon"),
## and every mesh that wears it goes in the group mara_yellow (see crayon()).

const ROOM_DROP := 3.0     ## the rooms are this far below the courts

## Writes the ruin materials. It does not touch the World 1 materials.
func make_ruin_materials() -> void:
	DirAccess.make_dir_recursive_absolute(MAT)
	# name: [texture, repeats per metre, tint]
	var stone := {
		"ruin_slate": ["concrete", 0.45, Color(0.50, 0.58, 0.66)], "ruin_floor": ["floor", 0.4, Color(0.46, 0.53, 0.60)],
		"ruin_moss": ["concrete", 0.5, Color(0.34, 0.50, 0.36)], "ruin_brick": ["plaster", 0.5, Color(0.60, 0.34, 0.28)],
		"ruin_marble": ["plaster", 0.4, Color(0.86, 0.88, 0.94)],
		"ruin_garden": ["concrete", 0.5, Color(0.56, 0.72, 0.60)],
		"archive_paper": ["plaster", 0.6, Color(0.58, 0.60, 0.64)]}
	for id in stone:
		var s: Array = stone[id]
		var m := StandardMaterial3D.new()
		m.albedo_texture = load("res://assets/textures/%s_albedo.png" % s[0])
		m.albedo_color = s[2]
		m.normal_enabled = true
		m.normal_texture = load("res://assets/textures/%s_normal.png" % s[0])
		m.normal_scale = 0.8
		m.roughness_texture = load("res://assets/textures/%s_rough.png" % s[0])
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
		m.uv1_scale = Vector3.ONE * s[1]
		ResourceSaver.save(m, MAT + id + ".tres")
	var glows := {"moon_fire": [Color(0.70, 0.88, 1.0), 4.0], "moon": [Color(0.82, 0.90, 1.0), 2.4], "ruin_eye_on": [Color(0.80, 0.92, 1.0), 3.0]}
	for id in glows:
		var m := StandardMaterial3D.new()
		m.albedo_color = glows[id][0] * 0.4
		m.emission_enabled = true
		m.emission = glows[id][0]
		m.emission_energy_multiplier = glows[id][1]
		ResourceSaver.save(m, MAT + id + ".tres")
	var eye_off := StandardMaterial3D.new()
	eye_off.albedo_color = Color(0.05, 0.07, 0.09)
	eye_off.roughness = 0.9
	ResourceSaver.save(eye_off, MAT + "ruin_eye_off.tres")
	var crayon_mat := StandardMaterial3D.new()
	crayon_mat.albedo_color = Color(0.93, 0.70, 0.20)
	crayon_mat.emission_enabled = true
	crayon_mat.emission = Color(0.93, 0.70, 0.20)
	crayon_mat.emission_energy_multiplier = 0.5
	ResourceSaver.save(crayon_mat, MAT + "mara_crayon.tres")
	var looking := StandardMaterial3D.new()     # Door 040's mirrors: pale enough to read in the dark
	looking.albedo_color = Color(0.5, 0.64, 0.78)
	looking.metallic = 0.5
	looking.roughness = 0.12
	looking.emission_enabled = true
	looking.emission = Color(0.28, 0.42, 0.58)
	looking.emission_energy_multiplier = 0.45
	ResourceSaver.save(looking, MAT + "ruin_mirror.tres")
	var clay := StandardMaterial3D.new()
	clay.albedo_color = Color(0.56, 0.36, 0.27)
	clay.roughness = 0.95
	ResourceSaver.save(clay, MAT + "ruin_clay.tres")
	for wax in [["wax_pink", Color(0.8, 0.42, 0.55)], ["wax_blue", Color(0.18, 0.34, 0.66)], ["wax_green", Color(0.16, 0.42, 0.22)], ["wax_red", Color(0.68, 0.16, 0.2)]]:
		var m := StandardMaterial3D.new()
		m.albedo_color = wax[1]
		m.roughness = 0.7
		ResourceSaver.save(m, MAT + wax[0] + ".tres")
	var tape := StandardMaterial3D.new()
	tape.albedo_color = Color(0.68, 0.68, 0.66)
	tape.roughness = 0.35
	ResourceSaver.save(tape, MAT + "ruin_tape.tres")
	# Door 027's black gallery: a ceiling that shows nothing, pillar edges, the tall shape and the pale door
	var black := StandardMaterial3D.new()
	black.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	black.albedo_color = Color(0.0, 0.0, 0.0)
	ResourceSaver.save(black, MAT + "gallery_black.tres")
	for flat in [["gallery_edge", Color(0.07, 0.10, 0.14)], ["gallery_figure", Color(0.045, 0.06, 0.085)], ["gallery_door", Color(0.55, 0.64, 0.74)]]:
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = flat[1]
		ResourceSaver.save(m, MAT + flat[0] + ".tres")
	var coat := StandardMaterial3D.new()      # her coat (Door 029): yellow, like all that is hers
	coat.albedo_color = Color(0.93, 0.70, 0.20)
	coat.roughness = 0.8
	coat.emission_enabled = true
	coat.emission = Color(0.93, 0.70, 0.20)
	coat.emission_energy_multiplier = 0.25
	ResourceSaver.save(coat, MAT + "mara_coat.tres")
	var pale := StandardMaterial3D.new()      # terrace III: pale marble, for the courts that fold like paper
	pale.albedo_texture = load("res://assets/textures/plaster_albedo.png")
	pale.albedo_color = Color(0.66, 0.70, 0.78)
	pale.normal_enabled = true
	pale.normal_texture = load("res://assets/textures/plaster_normal.png")
	pale.normal_scale = 0.4
	pale.uv1_triplanar = true
	pale.uv1_world_triplanar = true
	pale.uv1_scale = Vector3.ONE * 0.35
	ResourceSaver.save(pale, MAT + "ruin_pale.tres")
	var select := StandardMaterial3D.new()
	select.albedo_color = Color(0.62, 0.74, 0.86)
	select.emission_enabled = true
	select.emission = Color(0.55, 0.75, 1.0)
	select.emission_energy_multiplier = 0.45
	ResourceSaver.save(select, MAT + "ruin_select.tres")
	var water := StandardMaterial3D.new()      # black, still, with a wax shine
	water.albedo_color = Color(0.02, 0.035, 0.06)
	water.roughness = 0.08
	water.metallic = 0.5
	ResourceSaver.save(water, MAT + "ruin_water.tres")
	var paper := StandardMaterial3D.new()
	paper.albedo_color = Color(0.82, 0.83, 0.80)
	paper.roughness = 0.9
	paper.emission_enabled = true
	paper.emission = Color(0.82, 0.86, 0.9)
	paper.emission_energy_multiplier = 0.12
	ResourceSaver.save(paper, MAT + "ruin_paper.tres")
	var drop := StandardMaterial3D.new()
	drop.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	drop.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	drop.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	drop.albedo_color = Color(0.7, 0.82, 0.95, 0.28)
	ResourceSaver.save(drop, MAT + "ruin_rain.tres")
	var star := StandardMaterial3D.new()
	star.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	star.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	star.albedo_color = Color(0.92, 0.96, 1.0)
	ResourceSaver.save(star, MAT + "ruin_star.tres")

## A pillar: square plinth, round shaft, capital. Broken ones are shorter and lean.
func pillar(at: Node, node_name: String, pos: Vector3, height := 4.6, material := "ruin_slate", lean := 0.0) -> Node3D:
	var p := group(at, node_name, pos)
	box(p, "Plinth", Vector3(0.9, 0.35, 0.9), Vector3(0, 0.175, 0), material, 0.03)
	var shaft := rod(p, "Shaft", Vector3(0, 0.35, 0), Vector3(sin(deg_to_rad(lean)) * height * 0.5, height - 0.3, 0), 0.34, material, 14)
	if height > 3.0:
		box(p, "Capital", Vector3(0.9, 0.3, 0.9), Vector3(0, height - 0.15, 0), material, 0.03)
	solid(p, Vector3(0.9, height, 0.9), Vector3(0, height * 0.5, 0))
	shaft.name = "Shaft"
	return p

## A doorway in a ring wall: two posts, a lintel, and the "eye" above it. The eye is lit when the door is open.
## `centre` is the middle of the opening on the floor, `yaw_deg` turns local +x along the wall.
func arch(at: Node, number: int, centre: Vector3, yaw_deg: float, lit: bool) -> Node3D:
	var a := group(at, "Arch%03d" % number, centre, yaw_deg)
	for x in [-1.3, 1.3]:
		box(a, "Post", Vector3(0.5, 3.4, 0.9), Vector3(x, 1.7, 0), "ruin_marble", 0.03)
		solid(a, Vector3(0.5, 3.4, 0.9), Vector3(x, 1.7, 0))
	box(a, "Lintel", Vector3(3.3, 0.5, 0.9), Vector3(0, 3.65, 0), "ruin_marble", 0.03)
	box(a, "Above", Vector3(3.3, 2.0, 0.8), Vector3(0, 4.9, 0), "ruin_slate", 0.02)
	var eye := box(a, "Eye", Vector3(0.46, 0.2, 0.06), Vector3(0, 3.65, 0.47), "ruin_eye_on" if lit else "ruin_eye_off", 0.02)
	eye.set_meta("number", number)
	label(a, "%03d" % number, Vector3(0, 4.9, 0.41), Vector3.ZERO, 0.5, Color(0.78, 0.86, 0.95, 0.95 if lit else 0.35))
	return a

## Rubble: a few broken blocks, always the same for the same seed.
func rubble(at: Node, node_name: String, centre: Vector3, count: int, seed_value: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var g := group(at, node_name, centre)
	for i in count:
		var s := Vector3(rng.randf_range(0.3, 0.9), rng.randf_range(0.2, 0.6), rng.randf_range(0.3, 0.9))
		var p := Vector3(rng.randf_range(-1.6, 1.6), s.y * 0.5, rng.randf_range(-1.6, 1.6))
		box(g, "Block", s, p, "ruin_slate" if i % 3 else "ruin_moss", 0.03, Vector3(0, rng.randf_range(0, 180), rng.randf_range(-6, 6)))
		solid(g, s, p, Vector3(0, 0, 0))

## A bowl of cold moon fire. One real light only where a room needs it.
func moon_lamp(at: Node, node_name: String, pos: Vector3, real_light := false) -> Node3D:
	var l := group(at, node_name, pos)
	box(l, "Stem", Vector3(0.28, 0.9, 0.28), Vector3(0, 0.45, 0), "ruin_slate", 0.02)
	box(l, "Bowl", Vector3(0.7, 0.18, 0.7), Vector3(0, 0.96, 0), "ruin_marble", 0.03)
	var flame := mesh(l, "Fire", SphereMesh.new(), "moon_fire", Vector3(0, 1.2, 0))
	flame.scale = Vector3(0.24, 0.34, 0.24)
	flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	solid(l, Vector3(0.7, 1.05, 0.7), Vector3(0, 0.52, 0))
	if real_light:
		var light := OmniLight3D.new()
		light.light_color = Color(0.7, 0.86, 1.0)
		light.light_energy = 1.1
		light.omni_range = 9.0
		put(l, light, "Light", Vector3(0, 1.5, 0))
	return l

## A round floor, `radius` wide, its top at y = 0.
func disc(at: Node, node_name: String, radius: float, material: String) -> void:
	var m := CylinderMesh.new()
	m.top_radius = radius
	m.bottom_radius = radius
	m.height = 0.2
	m.radial_segments = 96
	m.rings = 1
	mesh(at, node_name, m, material, Vector3(0, -0.1, 0))
	var body := StaticBody3D.new()
	put(at, body, "Body", Vector3(0, -0.1, 0))
	var shape := CollisionShape3D.new()
	shape.shape = CylinderShape3D.new()
	shape.shape.radius = radius
	shape.shape.height = 0.2
	put(body, shape, "Shape")

## Many copies of one mesh, placed when the scene is loaded (see scatter.gd).
func scatter(at: Node, node_name: String, shape: Mesh, places: Array) -> Scatter:
	var many := Scatter.new()
	many.multimesh = MultiMesh.new()
	many.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	many.multimesh.mesh = shape
	many.places.assign(places)
	many.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	put(at, many, node_name)
	return many

## A block that stops the player and is seen.
func block(at: Node, node_name: String, size: Vector3, pos: Vector3, material: String) -> void:
	box(at, node_name, size, pos, material, 0.02)
	solid(at, size, pos)

## A crayon stroke from a to b on a flat face. Yellow is only ever Mara's, so it is marked.
func crayon(at: Node, a: Vector3, b: Vector3, width := 0.035) -> void:
	var stroke := rod(at, "Crayon", a, b, width * 0.5, "mara_crayon", 6)
	stroke.add_to_group("mara_yellow", true)
	stroke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

## The stone that fills an arch, as a child of `gate` named Stone, with its body.
func gate_stone(gate: Node) -> Node3D:
	var s := group(gate, "Stone")
	box(s, "Slab", Vector3(2.1, 3.4, 0.3), Vector3(0, 1.7, 0), "ruin_slate", 0.04)
	solid(s, Vector3(2.1, 3.4, 0.3), Vector3(0, 1.7, 0))
	return s

## The way from an arch down to its room, and the room's walls and floor. All in the arch's own frame:
## x along the court wall, -z outward. A stair goes down, turns right at the bottom, and the room is through a doorway,
## so it is never seen before it is entered. The room spans x 3.75 to 3.75 + width and is centred on z = -7.5.
func stair_room(at: Node, node_name: String, centre: Vector3, yaw_deg: float, width: float, depth: float, wall_h := 5.0, material := "ruin_slate", shell := true) -> Node3D:
	var r := group(at, node_name, centre, yaw_deg)
	var low := -ROOM_DROP
	block(r, "TopStep", Vector3(2.4, 0.2, 0.9), Vector3(0, -0.1, -0.45), "ruin_floor")
	var run := 5.4
	var slope := atan2(ROOM_DROP, run)
	var length := Vector2(run, ROOM_DROP).length()
	var mid := Vector3(0, -ROOM_DROP * 0.5 - 0.1 / cos(slope), -0.9 - run * 0.5)
	solid(r, Vector3(2.4, 0.2, length), mid, Vector3(-rad_to_deg(slope), 0, 0))
	for i in 12:
		var step_h := ROOM_DROP / 12.0
		box(r, "Step", Vector3(2.4, step_h, run / 12.0), Vector3(0, -step_h * (i + 0.5), -0.9 - run / 12.0 * (i + 0.5)), "ruin_floor", 0.01)
	block(r, "Landing", Vector3(2.4, 0.2, 2.4), Vector3(0, low - 0.1, -7.5), "ruin_floor")
	block(r, "Passage", Vector3(2.55, 0.2, 2.4), Vector3(2.475, low - 0.1, -7.5), "ruin_floor")
	var h := ROOM_DROP + 3.4
	var cy := low + h * 0.5
	for x in [-1.35, 1.35]:
		block(r, "StairWall", Vector3(0.3, h, 5.85), Vector3(x, cy, -3.375), "ruin_brick")
	block(r, "LandingWall", Vector3(0.3, h, 2.7), Vector3(-1.35, cy, -7.65), "ruin_brick")
	block(r, "EndWall", Vector3(5.4, h, 0.3), Vector3(1.2, cy, -8.85), "ruin_brick")
	block(r, "TurnWall", Vector3(2.4, h, 0.3), Vector3(2.7, cy, -6.15), "ruin_brick")
	if not shell:      # Door 040 builds its own hall
		return r
	# the room
	var x0 := 3.75
	var x1 := x0 + width
	var z0 := -7.5 - depth * 0.5
	var z1 := -7.5 + depth * 0.5
	block(r, "Floor", Vector3(width + 0.3, 0.2, depth + 0.3), Vector3((x0 + x1) * 0.5, low - 0.1, -7.5), "ruin_floor")
	var wy := low + wall_h * 0.5
	for z in [z0, z1]:
		block(r, "RoomWall", Vector3(width + 0.3, wall_h, 0.3), Vector3((x0 + x1) * 0.5, wy, z), material)
	block(r, "RoomWall", Vector3(0.3, wall_h, depth), Vector3(x1, wy, -7.5), material)
	for span in [[z0, -8.7], [-6.3, z1]]:
		var d: float = span[1] - span[0]
		block(r, "RoomWall", Vector3(0.3, wall_h, d), Vector3(x0, wy, span[0] + d * 0.5), material)
	block(r, "Lintel", Vector3(0.3, wall_h - 2.8, 2.4), Vector3(x0, low + 2.8 + (wall_h - 2.8) * 0.5, -7.5), material)
	return r
