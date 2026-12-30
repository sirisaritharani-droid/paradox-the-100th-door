extends TimeKit
## Builds scenes/worlds/world_04_timeline/timeline.tscn.
## Run:  timeout 120 godot --headless res://tools/build_world_04.tscn
## It OVERWRITES that scene. Once you start moving things by hand in the editor, stop running it.
## It does not touch Worlds 1 to 3: it only writes the time materials, the prison ones it shares, and timeline.tscn.

const BUILT := []          ## the doors that open: each has a room behind it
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
