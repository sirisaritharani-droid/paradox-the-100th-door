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
	var arrival: Array = Worlds.info(2).arrival
	var spawn := Marker3D.new()
	put(root, spawn, "Spawn", Vector3(arrival[0], arrival[1], arrival[2]), Vector3(0, rad_to_deg(arrival[3]), 0))
	finish("res://scenes/worlds/world_02_ruins/ruins.tscn")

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
	slab(r, "Floor", -COURT - 1, COURT + 1, -COURT - 1, COURT + 1, 0, "ruin_floor")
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
		# Behind each arch is a sealed slab until that door's room is built: the stair down into the hill replaces it.
		var behind := Vector3(sin(a) * (COURT + 0.9), 1.7, -cos(a) * (COURT + 0.9))
		solid(r, Vector3(2.4, 3.4, 0.5), behind, Vector3(0, -deg, 0))
		box(r, "Sealed%03d" % n, Vector3(2.4, 3.4, 0.2), behind, "ruin_brick", 0.03, Vector3(0, -deg, 0))
	# the court's furniture: a ring of broken pillars, rubble, and lamps by the first arch
	for i in 8:
		var a := deg_to_rad(22.5 + 45.0 * i)
		var broken := i % 3 == 0
		pillar(r, "Pillar%d" % i, Vector3(sin(a) * 11.0, 0, -cos(a) * 11.0), 2.6 if broken else 5.0, "ruin_slate" if i % 2 else "ruin_moss", 3.0 if broken else 0.0)
	rubble(r, "RubbleA", Vector3(-6.0, 0, -4.0), 7, 5)
	rubble(r, "RubbleB", Vector3(6.5, 0, 3.0), 6, 9)
	moon_lamp(r, "FirstLamp", Vector3(-9.6, 0, 8.4))
	moon_lamp(r, "CourtLamp", Vector3(0, 0, -2.0), true)
