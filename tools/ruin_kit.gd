class_name RuinKit
extends BuildKit
## Pieces for the ruins of World 2. It adds to BuildKit and does not change it, so World 1's builder cannot break.
## Palette: slate, moss, brick, pale marble and cold white-blue "moon fire". Nothing here is yellow: yellow is Mara's.

## Writes the ruin materials. It does not touch the World 1 materials.
func make_ruin_materials() -> void:
	DirAccess.make_dir_recursive_absolute(MAT)
	# name: [texture, repeats per metre, tint]
	var stone := {
		"ruin_slate": ["concrete", 0.45, Color(0.50, 0.58, 0.66)], "ruin_floor": ["floor", 0.4, Color(0.46, 0.53, 0.60)],
		"ruin_moss": ["concrete", 0.5, Color(0.34, 0.50, 0.36)], "ruin_brick": ["plaster", 0.5, Color(0.60, 0.34, 0.28)],
		"ruin_marble": ["plaster", 0.4, Color(0.86, 0.88, 0.94)]}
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
