class_name BuildKit
extends Node
## Helpers for the world builders. Each call adds a node below `at` and returns it.

const MAT := "res://assets/materials/"
var root: Node3D
var _cache := {}

# --- materials ---------------------------------------------------------------
func make_materials() -> void:
	DirAccess.make_dir_recursive_absolute(MAT)
	# name: [texture, repeats per metre, metallic, tint]
	var surfaces := {
		"plaster": ["plaster", 0.4, 0.0, Color.WHITE], "paint": ["paint", 0.45, 0.0, Color.WHITE], "floor": ["floor", 0.5, 0.0, Color.WHITE],
		"ceiling": ["ceiling", 0.8, 0.0, Color(0.8, 0.8, 0.8)], "concrete": ["concrete", 0.5, 0.0, Color.WHITE],
		"steel": ["steel", 0.8, 0.5, Color.WHITE], "steel_dark": ["steel", 0.7, 0.55, Color(0.55, 0.58, 0.6)], "metal": ["metal", 1.2, 0.8, Color.WHITE],
		"fabric": ["fabric", 1.6, 0.0, Color.WHITE], "wood": ["wood", 0.9, 0.0, Color.WHITE], "locker": ["steel", 0.6, 0.35, Color(0.62, 0.86, 0.80)],
		"wet": ["concrete", 0.5, 0.0, Color(0.42, 0.5, 0.5)]}
	for id in surfaces:
		var s: Array = surfaces[id]
		for world in [false, true]:
			var m := StandardMaterial3D.new()
			m.albedo_texture = load("res://assets/textures/%s_albedo.png" % s[0])
			m.albedo_color = s[3]
			m.normal_enabled = true
			m.normal_texture = load("res://assets/textures/%s_normal.png" % s[0])
			m.normal_scale = 0.4 if id == "plaster" else 0.8
			m.roughness_texture = load("res://assets/textures/%s_rough.png" % s[0])
			m.metallic = s[2]
			m.uv1_triplanar = true
			m.uv1_world_triplanar = world
			m.uv1_scale = Vector3.ONE * s[1]
			ResourceSaver.save(m, MAT + id + ("_world" if world else "") + ".tres")
	var plain := {
		"black": [Color(0.02, 0.02, 0.022), 0.0, 0.55], "rubber": [Color(0.065, 0.065, 0.07), 0.0, 0.85], "leather": [Color(0.20, 0.095, 0.07), 0.0, 0.42], "chrome": [Color(0.62, 0.63, 0.64), 1.0, 0.22],
		"plastic": [Color(0.52, 0.49, 0.41), 0.0, 0.5], "white": [Color(0.78, 0.77, 0.72), 0.0, 0.6], "raincoat": [Color(0.78, 0.52, 0.06), 0.0, 0.35],
		"void": [Color(0.004, 0.004, 0.004), 0.0, 1.0], "brass": [Color(0.55, 0.42, 0.2), 1.0, 0.35], "orange": [Color(0.6, 0.2, 0.06), 0.0, 0.5],
		"water": [Color(0.07, 0.17, 0.19), 0.3, 0.05], "kelp": [Color(0.08, 0.16, 0.07), 0.0, 0.7]}
	for id in plain:
		var m := StandardMaterial3D.new()
		m.albedo_color = plain[id][0]
		m.metallic = plain[id][1]
		m.roughness = plain[id][2]
		ResourceSaver.save(m, MAT + id + ".tres")
	var glows := {"tube": [Color(0.80, 0.96, 0.93), 5.0], "emergency": [Color(1.0, 0.32, 0.08), 5.0], "screen_on": [Color(0.13, 0.26, 0.24), 1.0], "led": [Color(0.3, 1.0, 0.5), 4.0], "cell": [Color(0.35, 0.8, 1.0), 2.5], "white_void": [Color(1, 0.97, 0.9), 6.0], "lamp_warm": [Color(1.0, 0.82, 0.55), 5.0], "night": [Color(1.0, 0.95, 0.88), 3.0], "star": [Color(0.85, 0.90, 0.95), 1.3]}
	for id in glows:
		var m := StandardMaterial3D.new()
		m.albedo_color = glows[id][0] * 0.4
		m.emission_enabled = true
		m.emission = glows[id][0]
		m.emission_energy_multiplier = glows[id][1]
		ResourceSaver.save(m, MAT + id + ".tres")
	var off := StandardMaterial3D.new()
	off.albedo_color = Color(0.012, 0.016, 0.016)
	off.roughness = 0.12
	ResourceSaver.save(off, MAT + "screen_off.tres")
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.5, 0.62, 0.6, 0.12)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.roughness = 0.05
	glass.metallic = 0.4
	ResourceSaver.save(glass, MAT + "glass.tres")
	var server := ShaderMaterial.new()
	server.shader = load("res://shaders/server_front.gdshader")
	ResourceSaver.save(server, MAT + "server_front.tres")

func mat(id: String) -> Material:
	return load(MAT + id + ".tres")

# --- nodes -------------------------------------------------------------------
func put(at: Node, node: Node, node_name: String, pos := Vector3.ZERO, rot := Vector3.ZERO) -> Node:
	node.name = node_name
	if node is Node3D:
		node.position = pos
		node.rotation_degrees = rot
	at.add_child(node, true)
	return node

func group(at: Node, node_name: String, pos := Vector3.ZERO, yaw := 0.0) -> Node3D:
	return put(at, Node3D.new(), node_name, pos, Vector3(0, yaw, 0))

func mesh(at: Node, node_name: String, m: Mesh, material: String, pos := Vector3.ZERO, rot := Vector3.ZERO) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = m
	n.material_override = mat(material)
	return put(at, n, node_name, pos, rot)

func box(at: Node, node_name: String, size: Vector3, pos: Vector3, material: String, bevel := 0.008, rot := Vector3.ZERO) -> MeshInstance3D:
	var key := "%v %f" % [size, bevel]
	if not _cache.has(key):
		_cache[key] = Geo.rbox(size, bevel)
	return mesh(at, node_name, _cache[key], material, pos, rot)

func solid(at: Node, size: Vector3, pos: Vector3, rot := Vector3.ZERO) -> StaticBody3D:
	var body := StaticBody3D.new()
	put(at, body, "Body", pos, rot)
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = size
	put(body, shape, "Shape")
	return body

func rod(at: Node, node_name: String, a: Vector3, b: Vector3, radius: float, material: String, sides := 12) -> MeshInstance3D:
	var m := CylinderMesh.new()
	m.top_radius = radius
	m.bottom_radius = radius
	m.height = a.distance_to(b)
	m.radial_segments = sides
	m.rings = 1
	var n := mesh(at, node_name, m, material)
	var y := (b - a).normalized()
	var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
	n.transform = Transform3D(Basis(x, y, x.cross(y)), (a + b) * 0.5)
	return n

func pipe(at: Node, node_name: String, points: Array, radius: float, material: String) -> void:
	for i in points.size() - 1:
		rod(at, node_name, points[i], points[i + 1], radius, material)
		if i > 0:
			var s := SphereMesh.new()
			s.radius = radius * 1.18
			s.height = radius * 2.36
			s.radial_segments = 12
			s.rings = 6
			mesh(at, node_name + "Joint", s, material, points[i])

func lathe(at: Node, node_name: String, points: Array, material: String, pos := Vector3.ZERO, rot := Vector3.ZERO, sides := 24) -> MeshInstance3D:
	return mesh(at, node_name, Geo.lathe(PackedVector2Array(points), sides), material, pos, rot)

func label(at: Node, text: String, pos: Vector3, rot: Vector3, height: float, color: Color, font := "barlow-condensed-latin-600-normal", lit := true) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font = load("res://assets/fonts/%s.woff2" % font)
	l.font_size = 128
	l.pixel_size = height / 92.0
	l.modulate = color
	l.outline_size = 0
	l.shaded = lit
	l.double_sided = false
	l.alpha_cut = Label3D.ALPHA_CUT_DISABLED
	l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return put(at, l, "Label", pos, rot)

## A flat picture on paper.
func sheet(at: Node, node_name: String, texture: String, size: Vector2, pos: Vector3, rot: Vector3) -> MeshInstance3D:
	var q := QuadMesh.new()
	q.size = size
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://assets/textures/%s.png" % texture)
	m.roughness = 0.9
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var n := MeshInstance3D.new()
	n.mesh = q
	n.material_override = m
	return put(at, n, node_name, pos, rot)

func interactive(at: Node, node: Node3D, node_name: String, props: Dictionary, pos: Vector3, yaw := 0.0) -> Node3D:
	put(at, node, node_name, pos, Vector3(0, yaw, 0))
	for key in props:
		node.set(key, props[key])
	return node

# --- architecture ------------------------------------------------------------
const THICK := 0.2
const DADO := 1.15

## A wall along x (axis 0) or z (axis 2). openings: [[centre, width, height], ...]
func wall(at: Node, axis: int, fixed: float, from: float, to: float, height: float, openings := []) -> void:
	var g := group(at, "Wall")
	var cuts: Array = openings.duplicate()
	cuts.sort_custom(func(a, b): return a[0] < b[0])
	var start := from
	for o in cuts:
		_span(g, axis, fixed, start, o[0] - o[1] * 0.5, 0.0, height)
		_span(g, axis, fixed, o[0] - o[1] * 0.5, o[0] + o[1] * 0.5, o[2], height)
		start = o[0] + o[1] * 0.5
	_span(g, axis, fixed, start, to, 0.0, height)

func _span(at: Node, axis: int, fixed: float, a: float, b: float, y0: float, y1: float) -> void:
	if b - a < 0.01:
		return
	var along := func(y_from: float, y_to: float, thick: float) -> Array:
		var size := Vector3(thick, y_to - y_from, thick)
		size[axis] = b - a
		var pos := Vector3(fixed, (y_from + y_to) * 0.5, fixed)
		pos[axis] = (a + b) * 0.5
		return [size, pos]
	var full: Array = along.call(y0, y1, THICK)
	solid(at, full[0], full[1])
	if y0 < DADO:
		var low: Array = along.call(y0, DADO, THICK)
		box(at, "Dado", low[0], low[1], "paint_world", 0.001)
		var rail: Array = along.call(DADO - 0.03, DADO + 0.03, THICK + 0.035)
		box(at, "Rail", rail[0], rail[1], "steel_dark_world", 0.008)
		var skirt: Array = along.call(0.0, 0.12, THICK + 0.03)
		box(at, "Skirting", skirt[0], skirt[1], "rubber", 0.008)
	var high: Array = along.call(maxf(y0, DADO), y1, THICK)
	box(at, "Plaster", high[0], high[1], "plaster_world", 0.001)

func slab(at: Node, node_name: String, x0: float, x1: float, z0: float, z1: float, y: float, material: String, up := true) -> void:
	var size := Vector3(x1 - x0, 0.2, z1 - z0)
	var pos := Vector3((x0 + x1) * 0.5, y + (-0.1 if up else 0.1), (z0 + z1) * 0.5)
	box(at, node_name, size, pos, material, 0.001)
	solid(at, size, pos)

## Steel frame, leaf, number and lamp. Local -z is the side the leaf swings towards.
func door(at: Node, number: int, pos: Vector3, yaw: float, props: Dictionary) -> Node3D:
	var d: Node3D = interactive(at, Door.new(), "Door%03d" % number, props, pos, yaw)
	d.number = number
	door_frame(d)
	var pivot := group(d, "Pivot", Vector3(-0.56, 0, 0))
	var leaf := AnimatableBody3D.new()
	leaf.sync_to_physics = false
	put(pivot, leaf, "Leaf", Vector3(0.56, 1.06, 0))
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(1.12, 2.12, 0.07)
	put(leaf, shape, "Shape")
	door_leaf(leaf, "%03d" % number)
	var lamp := box(d, "Lamp", Vector3(0.22, 0.05, 0.30), Vector3(0, 2.36, 0), "black", 0.015)
	var light := OmniLight3D.new()
	light.omni_range = 2.2
	light.light_energy = 0.5
	put(lamp, light, "Light", Vector3(0, 0, 0))
	return d

func door_frame(d: Node) -> void:
	for x in [-0.63, 0.63]:
		box(d, "Frame", Vector3(0.12, 2.28, 0.30), Vector3(x, 1.14, 0), "steel_dark", 0.012)
	box(d, "Frame", Vector3(1.38, 0.12, 0.30), Vector3(0, 2.22, 0), "steel_dark", 0.012)

func door_leaf(leaf: Node, text: String) -> void:
	box(leaf, "Panel", Vector3(1.12, 2.12, 0.06), Vector3.ZERO, "steel", 0.01)
	for s in [-1.0, 1.0]:
		var rot := Vector3(0, 0 if s > 0 else 180, 0)
		for y in [-0.62, 0.62]:
			box(leaf, "Plate", Vector3(0.90, 0.74, 0.022), Vector3(0, y, s * 0.034), "steel", 0.010)
			for rx in [-0.40, 0.40]:
				for ry in [-0.32, 0.32]:
					lathe(leaf, "Rivet", [Vector2(0.013, 0), Vector2(0.010, 0.006), Vector2(0.001, 0.008)], "metal", Vector3(rx, y + ry, s * 0.045), Vector3(90 * s, 0, 0), 8)
		box(leaf, "LockPlate", Vector3(0.13, 0.30, 0.018), Vector3(0.45, 0.0, s * 0.038), "metal", 0.006)
		rod(leaf, "Spindle", Vector3(0.45, 0.02, s * 0.03), Vector3(0.45, 0.02, s * 0.09), 0.013, "chrome")
		rod(leaf, "Handle", Vector3(0.46, 0.02, s * 0.085), Vector3(0.31, 0.02, s * 0.085), 0.011, "chrome")
		if text != "":
			label(leaf, text, Vector3(0, 0.64, s * 0.047), rot, 0.34, Color(0.80, 0.78, 0.68, 0.92))

func fixture(at: Node, node_name: String, pos: Vector3, yaw: float, mood := "steady", energy := 1.6, shadow := true, reach := 7.0, delay := 0.0) -> void:
	var f: Node3D = interactive(at, LightFixture.new(), node_name, {"mood": mood, "energy": energy, "delay": delay}, pos, yaw)
	box(f, "Housing", Vector3(1.30, 0.06, 0.24), Vector3(0, -0.03, 0), "white", 0.012)
	for s in [-1.0, 1.0]:
		box(f, "Reflector", Vector3(1.26, 0.012, 0.10), Vector3(0, -0.075, s * 0.075), "white", 0.003, Vector3(s * 28, 0, 0))
	var tube := rod(f, "Tube", Vector3(-0.58, -0.085, 0), Vector3(0.58, -0.085, 0), 0.018, "tube")
	tube.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var light := OmniLight3D.new()
	light.light_color = Color(0.80, 0.95, 0.90)
	light.omni_range = reach
	light.omni_attenuation = 1.1
	light.light_size = 0.18
	light.shadow_enabled = shadow
	light.shadow_bias = 0.04
	light.shadow_normal_bias = 1.0
	light.distance_fade_enabled = true
	light.distance_fade_begin = 26.0
	light.distance_fade_shadow = 14.0
	put(f, light, "Light", Vector3(0, -0.26, 0))

func emergency(at: Node, pos: Vector3, yaw: float, energy := 0.9, shadow := true) -> void:
	var f: Node3D = interactive(at, LightFixture.new(), "Emergency", {"circuit": "emergency", "energy": energy}, pos, yaw)
	box(f, "Housing", Vector3(0.24, 0.12, 0.08), Vector3(0, 0, 0.04), "black", 0.012)
	box(f, "Tube", Vector3(0.18, 0.06, 0.03), Vector3(0, 0, 0.085), "emergency", 0.012)
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.36, 0.12)
	light.omni_range = 7.5
	light.omni_attenuation = 1.0
	light.shadow_enabled = shadow
	put(f, light, "Light", Vector3(0, -0.05, 0.28))

func clock(at: Node, pos: Vector3, yaw: float, hour: int, minute := 0) -> void:
	var c := group(at, "Clock", pos, yaw)
	lathe(c, "Rim", [Vector2(0.17, 0), Vector2(0.17, 0.035), Vector2(0.155, 0.045), Vector2(0.15, 0.03)], "black", Vector3.ZERO, Vector3(90, 0, 0), 40)
	lathe(c, "Face", [Vector2(0.155, 0.026), Vector2(0.0005, 0.027)], "white", Vector3.ZERO, Vector3(90, 0, 0), 40)
	for h in range(1, 13):
		var a := TAU * h / 12.0
		label(c, str(h), Vector3(sin(a) * 0.122, cos(a) * 0.122, 0.030), Vector3.ZERO, 0.032, Color(0.05, 0.05, 0.05))
	var turn := TAU * (hour % 12 + minute / 60.0) / 12.0
	rod(c, "Hour", Vector3(0, 0, 0.033), Vector3(sin(turn) * 0.078, cos(turn) * 0.078, 0.033), 0.0055, "black", 6)
	turn = TAU * minute / 60.0
	rod(c, "Minute", Vector3(0, 0, 0.037), Vector3(sin(turn) * 0.118, cos(turn) * 0.118, 0.037), 0.0035, "black", 6)

func finish(path: String) -> void:
	_own(root)
	var scene := PackedScene.new()
	var err := scene.pack(root)
	assert(err == OK)
	print(path, "  ", error_string(ResourceSaver.save(scene, path)), "  nodes: ", root.find_children("*", "", true, false).size())

func _own(n: Node) -> void:
	for c in n.get_children():
		c.owner = root
		_own(c)
