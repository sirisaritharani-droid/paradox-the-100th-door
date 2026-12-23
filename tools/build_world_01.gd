extends BuildKit
## Builds scenes/worlds/world_01_laboratory/laboratory.tscn, the menu set and the materials.
## Run:  godot --headless res://tools/build_world_01.tscn
## It OVERWRITES those scenes. Once you start moving things by hand in the editor, stop running it.

func _ready() -> void:
	make_materials()
	_world()
	_menu_set()
	get_tree().quit()

func _environment(at: Node) -> void:
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color.BLACK
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.40, 0.50, 0.52)
	e.ambient_light_energy = 0.22
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	e.tonemap_exposure = 1.25
	e.ssao_enabled = true
	e.ssao_radius = 0.9
	e.ssao_intensity = 2.6
	e.ssr_enabled = true
	e.ssr_max_steps = 48
	e.glow_enabled = true
	e.glow_intensity = 0.55
	e.glow_bloom = 0.04
	e.glow_hdr_threshold = 1.1
	e.volumetric_fog_enabled = true
	e.volumetric_fog_density = 0.02
	e.volumetric_fog_albedo = Color(0.75, 0.82, 0.80)
	e.volumetric_fog_length = 40.0
	e.volumetric_fog_ambient_inject = 0.1
	e.adjustment_enabled = true
	e.adjustment_contrast = 1.06
	e.adjustment_saturation = 0.95
	var w := WorldEnvironment.new()
	w.environment = e
	put(at, w, "WorldEnvironment")

func _probe(at: Node, pos: Vector3, size: Vector3) -> void:
	var p := ReflectionProbe.new()
	p.size = size
	p.box_projection = true
	p.interior = true
	p.ambient_mode = ReflectionProbe.AMBIENT_DISABLED
	p.intensity = 0.8
	p.max_distance = 30.0
	put(at, p, "Probe", pos)

func _world() -> void:
	root = Node3D.new()
	root.name = "Laboratory"
	root.set_script(load("res://scripts/worlds/world_01.gd"))
	_environment(root)
	_room_lab(group(root, "Room001_WakeLab"))
	_corridor(group(root, "Corridor"))
	_room_relay(group(root, "Room002_Relay"))
	_room_archive(group(root, "Room003_Archive"))
	_room_night_light(group(root, "Room004_NightLight"))
	_room_tide(group(root, "Room005_LowTide"))
	_room_shadow(group(root, "Room006_ShadowRabbit"))
	_room_light(group(root, "Room006_Beyond"), -24.6, false)
	_room_study(group(root, "Room007_Study"))
	_room_house(group(root, "Room008_House"))
	_room_light(group(root, "Room008_Beyond"), -30.8, false)
	_room_party(group(root, "Room009_Party"))
	_room_dollhouse(group(root, "Room010_Dollhouse"))
	_room_reception(group(root, "Room011_Visitor"))
	_room_canteen(group(root, "Room012_Pairs"))
	_room_light(group(root, "Room012_Beyond"), -45.0, false)
	_room_office(group(root, "Room013_Coat"))
	_room_workshop(group(root, "Room014_Marble"))
	_room_light(group(root, "Room014_Beyond"), -51.2, false)
	_room_orrery(group(root, "Room015_Orrery"))
	_alcove_west(group(root, "Room015_Beyond"), -7.5, -57.4, false)
	_room_wing(group(root, "Room016_Concrete"))
	_room_light(group(root, "Room016_Beyond"), -57.4, false)
	_room_ward(group(root, "Room017_Ward"))
	_alcove_west(group(root, "Room017_Beyond"), -7.5, -62.6, false)
	_room_listening(group(root, "Room018_Listening"))
	_room_light(group(root, "Room018_Beyond"), -65.2, false)
	_room_evening(group(root, "Room019_Evening"))
	_alcove_west(group(root, "Room019_Beyond"), -7.5, -71.3, false)
	_room_security(group(root, "Room020_Security"))
	_stranger(root)
	var spawn := Marker3D.new()
	put(root, spawn, "Spawn", Vector3(-2.0, 0.02, 5.3), Vector3(0, -20, 0))
	finish("res://scenes/worlds/world_01_laboratory/laboratory.tscn")

# --- Door 001: the room the player wakes up in ---------------------------------
func _room_lab(r: Node3D) -> void:
	slab(r, "Floor", -4, 4, 0, 7, 0, "floor_world")
	slab(r, "Ceiling", -4, 4, 0, 7, 3.0, "ceiling_world", false)
	wall(r, 0, -0.1, -4.2, 4.2, 3.0, [[0.0, 1.38, 2.28]])
	wall(r, 0, 7.1, -4.2, 4.2, 3.0)
	wall(r, 2, -4.1, 0, 7, 3.0)
	wall(r, 2, 4.1, 0, 7, 3.0)
	door(r, 1, Vector3(0, 0, -0.1), 0, {"needs": "flag:door_001_unlocked", "opens_flag": "door_001_open", "denied_text": "Locked from somewhere else. The terminal, maybe."})
	fixture(r, "LightA", Vector3(-1.3, 2.98, 2.3), 0, "steady", 1.7)
	fixture(r, "LightB", Vector3(1.6, 2.98, 4.9), 0, "flicker", 1.5, true, 7.0, 0.5)
	emergency(r, Vector3(0, 2.66, 0.0), 0, 1.0)
	emergency(r, Vector3(-3.99, 2.35, 4.6), 90, 0.5, false)
	_probe(r, Vector3(0, 1.5, 3.5), Vector3(8.2, 3.1, 7.2))
	_bed(r, Vector3(-3.35, 0, 5.75))
	# bedside table and flashlight
	var t := group(r, "BedsideTable", Vector3(-3.6, 0, 4.25))
	box(t, "Top", Vector3(0.5, 0.03, 0.45), Vector3(0, 0.62, 0), "steel", 0.008)
	box(t, "Shelf", Vector3(0.46, 0.02, 0.41), Vector3(0, 0.25, 0), "steel", 0.006)
	for x in [-0.22, 0.22]:
		for z in [-0.19, 0.19]:
			rod(t, "Leg", Vector3(x, 0, z), Vector3(x, 0.61, z), 0.013, "chrome")
	solid(t, Vector3(0.5, 0.64, 0.45), Vector3(0, 0.32, 0))
	lathe(t, "Cup", [Vector2(0.026, 0), Vector2(0.034, 0.09), Vector2(0.031, 0.09), Vector2(0.024, 0.006)], "white", Vector3(-0.13, 0.635, -0.1))
	var fl: Node3D = interactive(r, Pickup.new(), "Flashlight", {"prompt": "Take flashlight", "item": "flashlight", "thought": "Still warm. F turns it on."}, Vector3(-3.52, 0.665, 4.32), 35)
	lathe(fl, "Barrel", [Vector2(0.001, -0.11), Vector2(0.018, -0.11), Vector2(0.018, 0.04), Vector2(0.030, 0.07), Vector2(0.030, 0.10), Vector2(0.026, 0.10), Vector2(0.004, 0.08)], "black", Vector3.ZERO, Vector3(90, 0, 0), 20)
	box(fl, "Led", Vector3(0.010, 0.006, 0.014), Vector3(0, 0.020, 0), "led", 0.002)
	solid(fl, Vector3(0.16, 0.12, 0.30), Vector3(0, 0.02, 0))
	# the drawing above the bed
	var dr: Node3D = interactive(r, Readable.new(), "FamilyDrawing", {"prompt": "Look at drawing", "clue": "drawing_family"}, Vector3(-3.985, 1.62, 5.8), 90)
	sheet(dr, "Paper", "draw_family", Vector2(0.48, 0.36), Vector3.ZERO, Vector3(0, 0, -3))
	for x in [-0.2, 0.2]:
		box(dr, "Tape", Vector3(0.07, 0.025, 0.002), Vector3(x, 0.17, 0.003), "plastic", 0.0005, Vector3(0, 0, x * 60))
	solid(dr, Vector3(0.5, 0.4, 0.04), Vector3.ZERO)
	# height marks on the frame
	var m: Node3D = interactive(r, Readable.new(), "FrameMarks", {"prompt": "Look at marks", "clue": "frame_marks"}, Vector3(0.63, 0, 0.055), 0)
	for i in 4:
		var y: float = [1.00, 1.07, 1.135, 1.20][i]
		box(m, "Mark", Vector3(0.05, 0.003, 0.001), Vector3(-0.028, y, 0), "white", 0.0003)
		label(m, str(i + 4), Vector3(0.028, y, 0.001), Vector3(0, 0, -4 + i * 3), 0.032, Color(0.88, 0.86, 0.78), "caveat-latin-500-normal")
	solid(m, Vector3(0.14, 0.36, 0.05), Vector3(0, 1.10, 0))
	_lockers(r)
	_lab_desk(r)
	_generator(r)
	# wristband under the bed
	var wb: Node3D = interactive(r, Readable.new(), "Wristband", {"prompt": "Read wristband", "clue": "evidence_wristband"}, Vector3(-2.75, 0.02, 5.2), 25)
	mesh(wb, "Band", _torus(0.030, 0.037), "white", Vector3(0, 0.008, 0), Vector3(0, 0, 8))
	box(wb, "Tag", Vector3(0.05, 0.018, 0.002), Vector3(0, 0.012, 0.037), "white", 0.0006)
	solid(wb, Vector3(0.24, 0.12, 0.24), Vector3(0, 0.04, 0))
	# drip stand, stool, trolley, pipes
	var iv := group(r, "DripStand", Vector3(-2.25, 0, 6.5))
	rod(iv, "Pole", Vector3(0, 0.08, 0), Vector3(0, 1.95, 0), 0.011, "chrome")
	for a in 5:
		var e := Vector3(cos(TAU * a / 5.0) * 0.27, 0.05, sin(TAU * a / 5.0) * 0.27)
		rod(iv, "Foot", Vector3(0, 0.1, 0), e, 0.011, "chrome")
		mesh(iv, "Castor", _ball(0.028), "rubber", e - Vector3(0, 0.022, 0))
	rod(iv, "Hook", Vector3(-0.13, 1.94, 0), Vector3(0.13, 1.94, 0), 0.006, "chrome")
	box(iv, "Bag", Vector3(0.12, 0.21, 0.03), Vector3(0.11, 1.81, 0), "glass", 0.014)
	pipe(iv, "Line", [Vector3(0.11, 1.70, 0), Vector3(0.09, 1.2, -0.05), Vector3(-0.1, 0.78, -0.2), Vector3(-0.5, 0.64, -0.35)], 0.003, "white")
	solid(iv, Vector3(0.3, 1.9, 0.3), Vector3(0, 0.95, 0))
	_stool(r, Vector3(2.35, 0, 2.35))
	pipe(r, "Pipe", [Vector3(-3.93, 2.82, 0.0), Vector3(-3.93, 2.82, 7.0)], 0.05, "steel")
	pipe(r, "Pipe", [Vector3(-3.8, 2.88, 0.0), Vector3(-3.8, 2.88, 7.0)], 0.028, "brass")
	pipe(r, "Pipe", [Vector3(3.9, 2.85, 7.0), Vector3(3.9, 2.85, 0.35), Vector3(3.9, 0.0, 0.35)], 0.045, "steel")
	_vent(r, Vector3(1.6, 2.985, 1.6))
	clock(r, Vector3(1.75, 2.05, 0.0), 0, 5, 17)
	var ck: Node3D = interactive(r, Inspect.new(), "StoppedClock", {"prompt": "Look at clock", "text": "Stopped at 5:17."}, Vector3(1.75, 2.05, 0.05))
	solid(ck, Vector3(0.36, 0.36, 0.06), Vector3.ZERO)
	_papers(r, [Vector3(0.9, 0.004, 2.8), Vector3(1.5, 0.005, 3.5), Vector3(-0.6, 0.004, 4.1), Vector3(2.5, 0.004, 3.7), Vector3(-1.0, 0.005, 1.2)])
	label(r, "LAB 01", Vector3(-2.4, 2.05, 0.004), Vector3.ZERO, 0.22, Color(0.16, 0.24, 0.22, 0.85))

func _bed(r: Node, pos: Vector3) -> void:
	var b := group(r, "Bed", pos)
	for z in [-0.98, 0.98]:
		for x in [-0.42, 0.42]:
			rod(b, "Post", Vector3(x, 0.0, z), Vector3(x, 0.98 if z > 0 else 0.78, z), 0.018, "chrome")
		var top := 0.96 if z > 0 else 0.76
		for y in [top, top - 0.2]:
			rod(b, "Rail", Vector3(-0.42, y, z), Vector3(0.42, y, z), 0.014, "chrome")
	for x in [-0.42, 0.42]:
		box(b, "Side", Vector3(0.03, 0.06, 1.94), Vector3(x, 0.42, 0), "steel", 0.006)
	box(b, "Mattress", Vector3(0.82, 0.15, 1.90), Vector3(0, 0.52, 0), "fabric", 0.05)
	box(b, "Pillow", Vector3(0.52, 0.11, 0.34), Vector3(0.02, 0.63, 0.72), "fabric", 0.05, Vector3(-9, 5, 0))
	box(b, "Blanket", Vector3(0.88, 0.05, 0.85), Vector3(0.02, 0.61, -0.45), "fabric", 0.022, Vector3(0, 4, 0))
	box(b, "BlanketFold", Vector3(0.80, 0.07, 0.20), Vector3(0.04, 0.63, 0.03), "fabric", 0.033, Vector3(0, 9, 3))
	box(b, "BlanketDrop", Vector3(0.03, 0.34, 0.74), Vector3(0.455, 0.46, -0.46), "fabric", 0.012, Vector3(0, 3, 4))
	for z in [-0.35, 0.25]:
		box(b, "Strap", Vector3(0.05, 0.012, 0.05), Vector3(0.45, 0.50, z + 0.5), "brass", 0.004)
	solid(b, Vector3(0.9, 0.30, 2.0), Vector3(0, 0.50, 0))

func _lockers(r: Node) -> void:
	for i in 3:
		var z := 0.75 + i * 0.47
		var l: Node3D
		if i == 1:
			l = interactive(r, Openable.new(), "LockerOpenable", {"prompt": "Open locker", "flag": "locker_open", "angle": 108.0}, Vector3(-3.75, 0, z), 90)
		else:
			l = group(r, "Locker", Vector3(-3.75, 0, z), 90)
		var w := 0.45
		# shell: back, sides, top, bottom, shelf. Local +z faces the room.
		box(l, "Back", Vector3(w, 1.9, 0.02), Vector3(0, 0.95, -0.23), "locker", 0.003)
		for x in [-w * 0.5 + 0.01, w * 0.5 - 0.01]:
			box(l, "Side", Vector3(0.02, 1.9, 0.48), Vector3(x, 0.95, 0), "locker", 0.004)
		for y in [0.05, 1.0, 1.89]:
			box(l, "Shelf", Vector3(w, 0.02, 0.47), Vector3(0, y, 0), "locker", 0.004)
		var pivot := group(l, "Pivot", Vector3(w * 0.5 - 0.01, 0, 0.245))
		var leaf := group(pivot, "Leaf", Vector3(-w * 0.5 + 0.01, 0.97, 0))
		box(leaf, "Door", Vector3(w - 0.02, 1.82, 0.02), Vector3.ZERO, "locker", 0.005)
		for k in 5:
			box(leaf, "Louvre", Vector3(0.24, 0.012, 0.014), Vector3(0, 0.62 + k * 0.035, 0.010), "black", 0.004, Vector3(25, 0, 0))
		box(leaf, "Catch", Vector3(0.03, 0.12, 0.02), Vector3(-0.15, 0.0, 0.016), "chrome", 0.006)
		label(leaf, "0%d" % (i + 1), Vector3(0, 0.40, 0.0115), Vector3.ZERO, 0.06, Color(0.85, 0.83, 0.75))
		if i == 1:
			pivot.rotation_degrees.y = 7.0   # not quite shut
			solid(l, Vector3(w, 1.9, 0.02), Vector3(0, 0.95, 0.25))
			_coat(l)
		else:
			solid(l, Vector3(w, 1.9, 0.48), Vector3(0, 0.95, 0))
	var c: Node3D = interactive(r, Pickup.new(), "PowerCell", {"prompt": "Take power cell", "item": "power_cell", "thought": "Seventeen percent. The generator might take it."}, Vector3(-3.72, 1.012, 1.22), 90)
	_cell(c)
	solid(c, Vector3(0.22, 0.30, 0.22), Vector3(0, 0.14, 0))

func _coat(l: Node) -> void:
	rod(l, "Peg", Vector3(0, 0.90, -0.2), Vector3(0, 0.90, -0.1), 0.008, "chrome")
	var c := group(l, "ChildCoat", Vector3(0, 0, -0.09))
	c.scale = Vector3(1.0, 1.0, 0.55)
	lathe(c, "Body", [Vector2(0.135, 0.36), Vector2(0.118, 0.55), Vector2(0.105, 0.72), Vector2(0.07, 0.79), Vector2(0.045, 0.81)], "raincoat", Vector3.ZERO, Vector3.ZERO, 16)
	for x in [-1.0, 1.0]:
		lathe(c, "Sleeve", [Vector2(0.036, -0.26), Vector2(0.034, -0.1), Vector2(0.042, 0.0), Vector2(0.01, 0.03)], "raincoat", Vector3(x * 0.112, 0.73, 0), Vector3(0, 0, x * 8), 12)
	mesh(c, "Hood", _ball(0.068), "raincoat", Vector3(0, 0.845, 0))
	mesh(c, "HoodOpening", _ball(0.052), "void", Vector3(0, 0.84, 0.032))
	for i in 4:
		mesh(c, "Button", _ball(0.009), "black", Vector3(0, 0.72 - i * 0.08, 0.108 + i * 0.009))

func _cell(at: Node) -> void:
	lathe(at, "Body", [Vector2(0.001, 0), Vector2(0.05, 0), Vector2(0.05, 0.05), Vector2(0.044, 0.055), Vector2(0.044, 0.19), Vector2(0.05, 0.195), Vector2(0.05, 0.24), Vector2(0.02, 0.245), Vector2(0.02, 0.265), Vector2(0.001, 0.265)], "metal")
	lathe(at, "Charge", [Vector2(0.0455, 0.07), Vector2(0.0455, 0.10)], "cell")

func _lab_desk(r: Node) -> void:
	var d := group(r, "Desk", Vector3(3.5, 0, 2.4), -90)   # local +z faces the room
	box(d, "Top", Vector3(1.7, 0.035, 0.75), Vector3(0, 0.75, 0), "wood", 0.008)
	for x in [-0.8, 0.8]:
		box(d, "Leg", Vector3(0.04, 0.73, 0.68), Vector3(x, 0.365, 0), "steel_dark", 0.008)
	box(d, "Modesty", Vector3(1.56, 0.4, 0.02), Vector3(0, 0.5, -0.3), "steel_dark", 0.004)
	for y in [0.25, 0.46, 0.66]:
		box(d, "Drawer", Vector3(0.40, 0.18, 0.03), Vector3(0.56, y - 0.02, 0.32), "steel", 0.008)
		box(d, "Pull", Vector3(0.14, 0.015, 0.02), Vector3(0.56, y, 0.345), "chrome", 0.005)
	box(d, "Drawers", Vector3(0.42, 0.64, 0.62), Vector3(0.56, 0.41, 0), "steel_dark", 0.006)
	solid(d, Vector3(1.7, 0.77, 0.75), Vector3(0, 0.385, 0))
	var t := _computer(d, "lab", "Use terminal", Vector3(-0.15, 0.768, -0.08), "SUBJECT_001\nPASSWORD: _")
	var n: Node3D = interactive(d, Readable.new(), "PasswordNote", {"prompt": "Read note", "clue": "note_password"}, Vector3(0.05, 1.20, 0.124), 0)
	sheet(n, "Paper", "paper", Vector2(0.12, 0.12), Vector3.ZERO, Vector3(-6, 0, 4))
	label(n, "her name\n+ last mark", Vector3(0, 0, 0.004), Vector3(-6, 0, 4), 0.016, Color(0.1, 0.12, 0.3), "caveat-latin-500-normal")
	solid(n, Vector3(0.14, 0.14, 0.03), Vector3(0, 0, 0.15))   # stands in front of the terminal's own shape
	t.needs = "flag:power_on"
	lathe(d, "Mug", [Vector2(0.034, 0), Vector2(0.040, 0.095), Vector2(0.036, 0.095), Vector2(0.032, 0.01), Vector2(0.001, 0.01)], "white", Vector3(0.42, 0.77, 0.18))
	_lamp(d, Vector3(0.66, 0.77, -0.18))
	for i in 4:
		box(d, "Folder", Vector3(0.24, 0.012, 0.32), Vector3(-0.66, 0.776 + i * 0.013, 0.05), "plastic" if i % 2 else "orange", 0.003, Vector3(0, i * 7 - 9, 0))

func _computer(at: Node, id: String, prompt: String, pos: Vector3, text: String) -> Node3D:
	var t: Node3D = interactive(at, Terminal.new(), "Terminal", {"id": id, "prompt": prompt, "denied_text": "Dead. There is no power.", "screen_text": text}, pos)
	box(t, "Base", Vector3(0.44, 0.09, 0.40), Vector3(0, 0.045, 0), "plastic", 0.012)
	box(t, "Slot", Vector3(0.15, 0.010, 0.004), Vector3(0.10, 0.055, 0.201), "black", 0.001)
	box(t, "Monitor", Vector3(0.46, 0.39, 0.14), Vector3(0, 0.305, 0.12), "plastic", 0.022)
	box(t, "Tube", Vector3(0.36, 0.31, 0.30), Vector3(0, 0.30, -0.08), "plastic", 0.05)
	box(t, "Bezel", Vector3(0.38, 0.30, 0.012), Vector3(0, 0.32, 0.190), "black", 0.01)
	var s := box(t, "Screen", Vector3(0.345, 0.265, 0.012), Vector3(0, 0.32, 0.194), "screen_off", 0.006)
	var glow := OmniLight3D.new()
	glow.light_color = Color(0.55, 0.9, 0.82)
	glow.light_energy = 0.5
	glow.omni_range = 1.8
	put(s, glow, "Glow", Vector3(0, 0, 0.25))
	var l := label(s, text, Vector3(-0.155, 0.11, 0.0075), Vector3.ZERO, 0.014, Color(0.72, 1.0, 0.92), "ibm-plex-mono-latin-400-normal", false)
	l.name = "Text"
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	box(t, "Keyboard", Vector3(0.44, 0.022, 0.16), Vector3(0, 0.014, 0.33), "plastic", 0.008, Vector3(4, 0, 0))
	for row in 4:
		for k in 13:
			box(t, "Key", Vector3(0.026, 0.010, 0.026), Vector3(-0.186 + k * 0.031, 0.031 - row * 0.0022, 0.283 + row * 0.031), "white" if k in [0, 12] else "rubber", 0.004, Vector3(4, 0, 0))
	solid(t, Vector3(0.46, 0.5, 0.46), Vector3(0, 0.25, 0.1))
	return t

func _lamp(at: Node, pos: Vector3) -> void:
	var l := group(at, "DeskLamp", pos)
	lathe(l, "Foot", [Vector2(0.075, 0), Vector2(0.075, 0.015), Vector2(0.02, 0.03), Vector2(0.001, 0.03)], "metal")
	pipe(l, "Arm", [Vector3(0, 0.02, 0), Vector3(-0.04, 0.26, -0.04), Vector3(-0.1, 0.42, 0.12)], 0.007, "chrome")
	lathe(l, "Shade", [Vector2(0.075, -0.05), Vector2(0.045, 0.03), Vector2(0.02, 0.06), Vector2(0.001, 0.06)], "metal", Vector3(-0.1, 0.40, 0.14), Vector3(-25, 0, 0))

func _generator(r: Node) -> void:
	var g: Node3D = interactive(r, Generator.new(), "Generator", {"needs": "item:power_cell", "denied_text": "The cell socket is empty. It needs a power cell."}, Vector3(3.5, 0, 5.8), -90)
	box(g, "Body", Vector3(1.0, 1.35, 0.62), Vector3(0, 0.75, -0.1), "steel", 0.02)
	box(g, "Plinth", Vector3(1.08, 0.10, 0.70), Vector3(0, 0.05, -0.1), "concrete", 0.01)
	box(g, "Recess", Vector3(0.24, 0.40, 0.02), Vector3(-0.28, 0.98, 0.21), "black", 0.008)
	for y in [0.80, 1.14]:
		box(g, "Clamp", Vector3(0.16, 0.03, 0.10), Vector3(-0.28, y, 0.25), "brass", 0.006)
	box(g, "Panel", Vector3(0.50, 0.46, 0.02), Vector3(0.18, 1.0, 0.212), "metal", 0.008)
	for i in 3:
		var x := 0.03 + i * 0.15
		lathe(g, "Gauge", [Vector2(0.058, 0), Vector2(0.058, 0.02), Vector2(0.05, 0.026), Vector2(0.048, 0.014), Vector2(0.0005, 0.014)], "chrome", Vector3(x, 1.12, 0.222), Vector3(90, 0, 0), 24)
		lathe(g, "Dial", [Vector2(0.047, 0.0155), Vector2(0.0005, 0.016)], "white", Vector3(x, 1.12, 0.222), Vector3(90, 0, 0), 24)
		rod(g, "Needle", Vector3(x, 1.115, 0.240), Vector3(x - 0.026, 1.135, 0.240), 0.0018, "black", 5)
		box(g, "Toggle", Vector3(0.02, 0.06, 0.04), Vector3(x, 0.92, 0.235), "black", 0.006, Vector3(25, 0, 0))
	for i in 7:
		box(g, "Louvre", Vector3(0.84, 0.02, 0.03), Vector3(0, 0.22 + i * 0.06, 0.212), "steel_dark", 0.006, Vector3(30, 0, 0))
	label(g, "EMERGENCY SUPPLY", Vector3(0, 1.335, 0.212), Vector3.ZERO, 0.05, Color(0.85, 0.82, 0.7))
	var cell := group(g, "Cell", Vector3(-0.28, 0.835, 0.27))
	_cell(cell)
	pipe(g, "Conduit", [Vector3(0.35, 1.4, -0.2), Vector3(0.35, 2.7, -0.2), Vector3(0.35, 2.7, 0.4)], 0.035, "metal")
	pipe(g, "Conduit", [Vector3(0.24, 1.4, -0.25), Vector3(0.24, 3.0, -0.25)], 0.022, "rubber")
	solid(g, Vector3(1.08, 1.45, 0.72), Vector3(0, 0.72, -0.08))

func _stool(r: Node, pos: Vector3) -> void:
	var s := group(r, "Stool", pos, 20)
	lathe(s, "Seat", [Vector2(0.001, 0.50), Vector2(0.17, 0.50), Vector2(0.185, 0.525), Vector2(0.175, 0.56), Vector2(0.001, 0.57)], "rubber")
	rod(s, "Column", Vector3(0, 0.08, 0), Vector3(0, 0.50, 0), 0.02, "chrome")
	for a in 5:
		var e := Vector3(cos(TAU * a / 5.0) * 0.24, 0.05, sin(TAU * a / 5.0) * 0.24)
		rod(s, "Foot", Vector3(0, 0.10, 0), e, 0.013, "chrome")
		mesh(s, "Castor", _ball(0.026), "rubber", e - Vector3(0, 0.024, 0))
	solid(s, Vector3(0.34, 0.56, 0.34), Vector3(0, 0.28, 0))

func _vent(r: Node, pos: Vector3) -> void:
	var v := group(r, "Vent", pos)
	box(v, "Frame", Vector3(0.62, 0.02, 0.62), Vector3.ZERO, "steel", 0.006)
	for i in 8:
		box(v, "Slat", Vector3(0.52, 0.012, 0.045), Vector3(0, -0.016, -0.23 + i * 0.065), "black", 0.003, Vector3(35, 0, 0))

func _papers(r: Node, spots: Array) -> void:
	for i in spots.size():
		sheet(r, "Paper", "paper", Vector2(0.21, 0.29), spots[i], Vector3(-90, i * 67 % 180, 0))

func _ball(radius: float) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = radius
	s.height = radius * 2
	s.radial_segments = 16
	s.rings = 8
	return s

func _torus(inner: float, outer: float) -> TorusMesh:
	var t := TorusMesh.new()
	t.inner_radius = inner
	t.outer_radius = outer
	t.rings = 24
	t.ring_segments = 8
	return t

# --- The corridor of a hundred doors ---------------------------------------------
func _corridor(r: Node3D) -> void:
	slab(r, "Floor", -1.6, 1.6, -80, 0, 0, "floor_world")
	slab(r, "Ceiling", -1.6, 1.6, -80, -0.12, 2.8, "concrete_world", false)
	wall(r, 2, -1.7, -80, -0.2, 2.8, [[-6.0, 1.38, 2.28], [-18.0, 1.38, 2.28], [-24.6, 1.38, 2.28], [-30.8, 1.38, 2.28], [-37.0, 1.38, 2.28], [-45.0, 1.38, 2.28], [-51.2, 1.38, 2.28], [-57.4, 1.38, 2.28], [-63.6, 1.38, 2.28], [-69.8, 1.38, 2.28]])
	wall(r, 2, 1.7, -80, -0.2, 2.8, [[-12.0, 1.38, 2.28], [-24.6, 1.38, 2.28], [-30.8, 1.38, 2.28], [-37.0, 1.38, 2.28], [-45.0, 1.38, 2.28], [-51.2, 1.38, 2.28], [-57.4, 1.38, 2.28], [-63.6, 1.38, 2.28], [-69.8, 1.38, 2.28]])
	wall(r, 0, -80.1, -1.8, 1.8, 2.8)
	door(r, 2, Vector3(-1.7, 0, -6), 90, {"opens_flag": "door_002_open"})
	door(r, 3, Vector3(1.7, 0, -12), -90, {"needs": "item:archive_card", "opens_flag": "door_003_open", "denied_text": "There is a card slot under the handle."})
	door(r, 4, Vector3(-1.7, 0, -18), 90, {"needs": "flag:clocks_solved,flag:stranger_seen", "opens_flag": "door_004_open", "denied_text": "No handle turns on this one. Not yet."})
	door(r, 5, Vector3(-1.7, 0, -24.6), 90, {"needs": "flag:breakers_solved", "opens_flag": "door_005_open", "denied_text": "The lamp is red. Nothing behind it has power."})
	door(r, 6, Vector3(1.7, 0, -24.6), -90, {"needs": "item:tide_key", "opens_flag": "door_006_open", "denied_text": "A key slot under the handle. Something small and green would fit."})
	door(r, 7, Vector3(-1.7, 0, -30.8), 90, {"needs": "flag:door_007_open", "opens_flag": "door_007_entered", "denied_text": "The lamp is red. Something in another room has to give way first."})
	door(r, 8, Vector3(1.7, 0, -30.8), -90, {"needs": "flag:door_008_open", "opens_flag": "door_008_entered", "denied_text": "The lamp is red. The way to this one is opened from the next door along."})
	door(r, 9, Vector3(-1.7, 0, -37.0), 90, {"needs": "flag:door_009_open", "opens_flag": "door_009_entered", "denied_text": "The lamp is red. Something in the house has to be found first."})
	door(r, 10, Vector3(1.7, 0, -37.0), -90, {"needs": "flag:door_010_open", "opens_flag": "door_010_entered", "denied_text": "The lamp is red. The way to this one is opened from the card in the next room along."})
	door(r, 11, Vector3(-1.7, 0, -45.0), 90, {"needs": "flag:door_011_open", "opens_flag": "door_011_entered", "denied_text": "The lamp is red. The little house has to be put right first."})
	door(r, 12, Vector3(1.7, 0, -45.0), -90, {"needs": "flag:door_012_open", "opens_flag": "door_012_entered", "denied_text": "The lamp is red. The way to this one is opened from the turnstile across the corridor."})
	door(r, 13, Vector3(-1.7, 0, -51.2), 90, {"needs": "flag:door_013_open", "opens_flag": "door_013_entered", "denied_text": "The lamp is red. Someone has to win a game first."})
	door(r, 14, Vector3(1.7, 0, -51.2), -90, {"needs": "flag:door_014_open", "opens_flag": "door_014_entered", "denied_text": "The lamp is red. Something in the office has to be looked at first."})
	door(r, 17, Vector3(-1.7, 0, -63.6), 90, {"needs": "flag:door_017_open", "opens_flag": "door_017_entered", "denied_text": "The lamp is red. Something has to be put right in the wing first."})
	door(r, 19, Vector3(-1.7, 0, -69.8), 90, {"needs": "flag:door_019_open", "opens_flag": "door_019_entered", "denied_text": "The lamp is red. Something on the radio has to be heard first."})
	door(r, 20, Vector3(1.7, 0, -69.8), -90, {"needs": "flag:door_020_open", "opens_flag": "door_020_entered", "denied_text": "The lamp is red. The way to this one is opened from the canteen across the corridor."})
	door(r, 18, Vector3(1.7, 0, -63.6), -90, {"needs": "flag:door_018_open", "opens_flag": "door_018_entered", "denied_text": "The lamp is red. The way to this one is opened from the ward across the corridor."})
	door(r, 16, Vector3(1.7, 0, -57.4), -90, {"needs": "flag:door_016_open", "opens_flag": "door_016_entered", "denied_text": "The lamp is red. The director's desk has something to give up first."})
	door(r, 15, Vector3(-1.7, 0, -57.4), 90, {"needs": "flag:door_015_open", "opens_flag": "door_015_entered", "denied_text": "The lamp is red. Something in the workshop has to go home first."})
	# the door nobody is meant to read
	var blank: Node3D = interactive(r, Inspect.new(), "DoorWithoutNumber", {"prompt": "Open door", "text": "It has no number. You can see where one used to be."}, Vector3(1.58, 0, -6), -90)
	_shut_door(blank, "")
	solid(blank, Vector3(1.4, 2.3, 0.2), Vector3(0, 1.15, 0))
	# the doors not built yet. Built doors stand in rows 6.2 m apart from z -45.0, so the shut ones start after the last row.
	for row in [[-69.8, 19], [-76.0, 21]]:
		if row[0] == -69.8:
			continue
		for side in [-1.0, 1.0]:
			var n: int = row[1] + (0 if side < 0 else 1)
			_shut_door(group(r, "Shut%03d" % n, Vector3(side * 1.58, 0, row[0]), -side * 90), "%03d" % n)
	var moods := ["steady", "steady", "flicker", "steady", "steady", "dying", "steady", "flicker", "steady", "dying", "steady", "steady", "flicker", "steady", "steady"]
	for i in moods.size():
		fixture(r, "Light%d" % i, Vector3(0, 2.79, -2.6 - i * 5.4), 90, moods[i], 1.15, i < 5, 6.0, 0.4 + i * 0.35)
	for side in [-1.0, 1.0]:
		pipe(r, "Pipe", [Vector3(side * 1.42, 2.66, -0.3), Vector3(side * 1.42, 2.66, -79.9)], 0.055 if side > 0 else 0.04, "steel")
	pipe(r, "Pipe", [Vector3(1.28, 2.70, -0.3), Vector3(1.28, 2.70, -79.9)], 0.025, "brass")
	box(r, "CableTray", Vector3(0.28, 0.05, 79.0), Vector3(-1.2, 2.70, -40), "metal_world", 0.006)
	for i in 14:
		box(r, "Hanger", Vector3(3.2, 0.04, 0.05), Vector3(0, 2.775, -5.3 - i * 5.4), "steel_dark", 0.006)
	_gate(r, -21.2)
	for k in [2, 8, 14]:
		_probe(r, Vector3(0, 1.4, -3.5 - k * 1.0), Vector3(3.5, 2.9, 7.2))
	# Door 100, at the far end, always lit
	var d := group(r, "Door100", Vector3(0, 0, -79.96))
	for x in [-1.0, 1.0]:
		box(d, "Frame", Vector3(0.22, 2.62, 0.3), Vector3(x, 1.31, 0), "black", 0.02)
	box(d, "Frame", Vector3(2.22, 0.22, 0.3), Vector3(0, 2.55, 0), "black", 0.02)
	box(d, "Leaf", Vector3(1.78, 2.44, 0.08), Vector3(0, 1.22, 0), "steel_dark", 0.02)
	label(d, "100", Vector3(0, 1.62, 0.05), Vector3.ZERO, 0.52, Color(1.0, 0.80, 0.55), "barlow-condensed-latin-600-normal", false)
	for x in [-0.895, 0.895]:
		box(d, "Seam", Vector3(0.014, 2.44, 0.02), Vector3(x, 1.22, 0.04), "lamp_warm", 0.004)
	box(d, "Seam", Vector3(1.78, 0.02, 0.02), Vector3(0, 0.01, 0.06), "lamp_warm", 0.004)
	var glow := OmniLight3D.new()
	glow.light_color = Color(1.0, 0.75, 0.45)
	glow.light_energy = 2.2
	glow.omni_range = 7.0
	put(d, glow, "Glow", Vector3(0, 0.6, 0.9))

func _shut_door(at: Node, text: String) -> void:
	door_frame(at)
	var leaf := group(at, "Leaf", Vector3(0, 1.06, 0.06))
	door_leaf(leaf, text)
	if text == "":
		box(leaf, "Scrape", Vector3(0.52, 0.30, 0.002), Vector3(0.01, 0.64, 0.0465), "concrete", 0.0005, Vector3(0, 0, 2))

func _gate(r: Node, z: float) -> void:
	var g := group(r, "Gate", Vector3(0, 0, z))
	g.set_script(load("res://scripts/worlds/power_gate.gd"))
	for x in [-1.53, 1.53]:
		box(g, "Post", Vector3(0.14, 2.8, 0.16), Vector3(x, 1.4, 0), "steel_dark", 0.012)
	for y in [0.08, 1.15, 2.2, 2.72]:
		box(g, "Bar", Vector3(2.94, 0.06, 0.06), Vector3(0, y, 0), "steel_dark", 0.01)
	for i in 17:
		rod(g, "Rod", Vector3(-1.36 + i * 0.17, 0.0, 0), Vector3(-1.36 + i * 0.17, 2.78, 0), 0.013, "steel_dark", 10)
	box(g, "Lock", Vector3(0.26, 0.34, 0.12), Vector3(0, 1.15, 0.02), "metal", 0.012)
	label(g, "SECTOR B", Vector3(0, 2.46, 0.04), Vector3.ZERO, 0.16, Color(0.82, 0.78, 0.66))
	solid(g, Vector3(3.2, 2.8, 0.14), Vector3(0, 1.4, 0))
	var look: Node3D = interactive(g, Inspect.new(), "GateLock", {"prompt": "Try gate", "text": "A motor housing on the post. The cable runs into the wall, and nothing is feeding it."}, Vector3(0, 1.15, 0.1))
	solid(look, Vector3(1.2, 0.7, 0.08), Vector3(0, 0, 0.05))

# --- Door 002: relay room -----------------------------------------------------------
func _room_relay(r: Node3D) -> void:
	slab(r, "Floor", -9.4, -1.8, -9.6, -2.4, 0, "concrete_world")
	slab(r, "Ceiling", -9.4, -1.8, -9.6, -2.4, 3.0, "concrete_world", false)
	wall(r, 0, -2.3, -9.6, -1.8, 3.0)
	wall(r, 0, -9.7, -9.6, -1.8, 3.0)
	wall(r, 2, -9.5, -9.6, -2.4, 3.0)
	# the corridor wall is lower than this ceiling, so close the strip above it
	box(r, "Strip", Vector3(0.2, 0.2, 7.2), Vector3(-1.7, 2.9, -6), "plaster_world", 0.001)
	fixture(r, "LightA", Vector3(-4.0, 2.98, -6.0), 0, "steady", 1.15)
	fixture(r, "LightB", Vector3(-7.6, 2.98, -6.0), 90, "flicker", 1.15, true, 6.5)
	_probe(r, Vector3(-5.6, 1.5, -6), Vector3(7.8, 3.1, 7.4))
	for i in 7:
		_rack(r, Vector3(-3.0 - i * 0.82, 0, -2.85), 180, i)
		if i < 6:
			_rack(r, Vector3(-3.0 - i * 0.82, 0, -9.15), 0, i + 10)
	# console
	var d := group(r, "Console", Vector3(-8.95, 0, -6.0), 90)
	box(d, "Body", Vector3(2.0, 0.74, 0.6), Vector3(0, 0.37, -0.1), "steel_dark", 0.015)
	box(d, "Top", Vector3(2.08, 0.04, 0.78), Vector3(0, 0.76, 0), "metal", 0.01)
	solid(d, Vector3(2.08, 0.78, 0.8), Vector3(0, 0.39, 0))
	_computer(d, "relay", "Use relay console", Vector3(0, 0.78, -0.12), "ARCHIVE LINK\nBROKEN_")
	for i in 5:
		for j in 3:
			box(d, "Switch", Vector3(0.03, 0.03, 0.03), Vector3(-0.85 + i * 0.07, 0.79, 0.0 + j * 0.09), "orange" if (i + j) % 4 == 0 else "black", 0.006)
	box(r, "Board", Vector3(0.04, 0.9, 2.2), Vector3(-9.38, 2.0, -6.0), "metal", 0.01)
	label(r, "RELAY 02", Vector3(-9.355, 2.26, -6.0), Vector3(0, 90, 0), 0.22, Color(0.82, 0.78, 0.66))
	label(r, "IF THE LINE GOES QUIET, DO NOT SPEAK FIRST", Vector3(-9.355, 1.86, -6.0), Vector3(0, 90, 0), 0.07, Color(0.82, 0.78, 0.66))
	# cabinet with the archive card
	var c: Node3D = interactive(r, Openable.new(), "CardCabinet", {"prompt": "Open cabinet", "flag": "cabinet_open", "needs": "flag:relay_solved", "denied_text": "The relay holds it shut.", "angle": 110.0}, Vector3(-9.22, 1.25, -4.05), 90)
	box(c, "Back", Vector3(0.5, 0.6, 0.02), Vector3(0, 0, -0.15), "steel", 0.004)
	for x in [-0.24, 0.24]:
		box(c, "Side", Vector3(0.02, 0.6, 0.30), Vector3(x, 0, 0), "steel", 0.004)
	for y in [-0.29, 0.29]:
		box(c, "Shelf", Vector3(0.5, 0.02, 0.30), Vector3(0, y, 0), "steel", 0.004)
	var p := group(c, "Pivot", Vector3(0.24, 0, 0.16))
	box(p, "Door", Vector3(0.48, 0.6, 0.02), Vector3(-0.24, 0, 0), "steel", 0.006)
	label(p, "ARCHIVE", Vector3(-0.24, 0.15, 0.012), Vector3.ZERO, 0.06, Color(0.85, 0.82, 0.7))
	box(p, "Catch", Vector3(0.03, 0.1, 0.03), Vector3(-0.43, 0, 0.02), "chrome", 0.006)
	solid(c, Vector3(0.5, 0.6, 0.02), Vector3(0, 0, 0.17))
	var card: Node3D = interactive(r, Pickup.new(), "ArchiveCard", {"prompt": "Take archive card", "item": "archive_card"}, Vector3(-9.22, 0.985, -4.05), 90)
	box(card, "Card", Vector3(0.11, 0.004, 0.07), Vector3(0, 0.006, 0), "white", 0.001, Vector3(0, 20, 0))
	box(card, "Stripe", Vector3(0.11, 0.0045, 0.014), Vector3(0.006, 0.0065, -0.018), "orange", 0.0005, Vector3(0, 20, 0))
	solid(card, Vector3(0.3, 0.24, 0.24), Vector3(0, 0.12, 0))
	# tape machine on a trolley
	var t := group(r, "Trolley", Vector3(-8.9, 0, -8.6), 60)
	for y in [0.30, 0.80]:
		box(t, "Shelf", Vector3(0.8, 0.025, 0.5), Vector3(0, y, 0), "steel", 0.008)
	for x in [-0.37, 0.37]:
		for z in [-0.22, 0.22]:
			rod(t, "Leg", Vector3(x, 0.06, z), Vector3(x, 0.92, z), 0.013, "chrome")
			mesh(t, "Castor", _ball(0.035), "rubber", Vector3(x, 0.035, z))
	solid(t, Vector3(0.8, 0.82, 0.5), Vector3(0, 0.41, 0))
	var tape: Node3D = interactive(t, Recorder.new(), "TapeRecorder", {"prompt": "Play tape 11", "line": "voss_tape", "clue": "tape_voss"}, Vector3(0, 0.815, 0))
	box(tape, "Case", Vector3(0.46, 0.15, 0.34), Vector3(0, 0.075, 0), "metal", 0.014)
	box(tape, "Deck", Vector3(0.43, 0.008, 0.22), Vector3(0, 0.154, -0.05), "plastic", 0.003)
	for s in [-1.0, 1.0]:
		var reel := group(tape, "ReelA" if s < 0 else "ReelB", Vector3(s * 0.105, 0.170, -0.05))
		lathe(reel, "Disc", [Vector2(0.001, 0), Vector2(0.085, 0), Vector2(0.085, 0.004), Vector2(0.001, 0.004)], "chrome")
		lathe(reel, "Tape", [Vector2(0.06, 0.004), Vector2(0.06, 0.010), Vector2(0.001, 0.010)], "black")
		for a in 3:
			box(reel, "Spoke", Vector3(0.075, 0.003, 0.012), Vector3(cos(TAU * a / 3.0) * 0.042, 0.0125, sin(TAU * a / 3.0) * 0.042), "chrome", 0.001, Vector3(0, -120 * a, 0))
	for i in 5:
		box(tape, "Button", Vector3(0.045, 0.02, 0.03), Vector3(-0.12 + i * 0.06, 0.156, 0.12), "orange" if i == 4 else "black", 0.005)
	solid(tape, Vector3(0.46, 0.22, 0.36), Vector3(0, 0.11, 0))
	var log_sheet: Node3D = interactive(t, Readable.new(), "RunLog", {"prompt": "Read printout", "clue": "evidence_runlog"}, Vector3(0.02, 0.318, 0.02), -14)
	sheet(log_sheet, "Paper", "paper", Vector2(0.30, 0.40), Vector3.ZERO, Vector3(-90, 0, 0))
	solid(log_sheet, Vector3(0.7, 0.3, 0.48), Vector3(0, 0.15, 0.02))
	for i in 6:
		rod(r, "Cable", Vector3(-9.3, 0.02, -7.2 - i * 0.05), Vector3(-3.0 - i * 0.4, 0.02, -8.55 + i * 0.06), 0.012, "rubber", 8)
	box(r, "CableTray", Vector3(7.2, 0.05, 0.4), Vector3(-5.5, 2.72, -4.2), "metal_world", 0.006)
	box(r, "CableTray", Vector3(7.2, 0.05, 0.4), Vector3(-5.5, 2.72, -7.8), "metal_world", 0.006)

func _rack(r: Node, pos: Vector3, yaw: float, i: int) -> void:
	var k := group(r, "Rack", pos, yaw)
	box(k, "Body", Vector3(0.74, 2.1, 0.80), Vector3(0, 1.05, 0), "metal", 0.012)
	var q := QuadMesh.new()
	q.size = Vector2(0.64, 1.94)
	var face := mesh(k, "Front", q, "server_front", Vector3(0, 1.05, 0.405))
	var m: ShaderMaterial = mat("server_front").duplicate()
	m.set_shader_parameter("seed", float(i) * 1.7)
	face.material_override = m
	solid(k, Vector3(0.74, 2.1, 0.82), Vector3(0, 1.05, 0))

# --- Door 003: the archive ------------------------------------------------------------
func _room_archive(r: Node3D) -> void:
	slab(r, "Floor", 1.8, 9.4, -15.6, -8.4, 0, "floor_world")
	slab(r, "Ceiling", 1.8, 9.4, -15.6, -8.4, 3.0, "ceiling_world", false)
	wall(r, 0, -8.3, 1.8, 9.6, 3.0)
	wall(r, 0, -15.7, 1.8, 9.6, 3.0)
	wall(r, 2, 9.5, -15.6, -8.4, 3.0)
	box(r, "Strip", Vector3(0.2, 0.2, 7.2), Vector3(1.7, 2.9, -12), "plaster_world", 0.001)
	fixture(r, "LightA", Vector3(4.2, 2.98, -12.0), 90, "dying", 1.2, true, 6.5)
	fixture(r, "LightB", Vector3(7.9, 2.98, -12.0), 90, "steady", 1.35, true, 6.5)
	_probe(r, Vector3(5.6, 1.5, -12), Vector3(7.8, 3.1, 7.4))
	# four pictures, each with a stopped clock, hung out of order
	var hung := [["draw_sea", 4, "The sea. A girl in a yellow coat. The clock says four."], ["draw_door", 3, "A door, taller than the page. The clock says three."], ["draw_bed", 7, "A girl waking up. The clock says seven."], ["draw_school", 9, "A school. The flag is up. The clock says nine."]]
	for i in 4:
		var z := -14.4 + i * 1.6
		var p: Node3D = interactive(r, Inspect.new(), "Picture%d" % i, {"prompt": "Look at picture", "text": hung[i][2]}, Vector3(9.39, 1.62, z), -90)
		box(p, "Frame", Vector3(0.92, 0.72, 0.03), Vector3(0, 0, 0.012), "wood", 0.010)
		sheet(p, "Drawing", hung[i][0], Vector2(0.80, 0.60), Vector3(0, 0, 0.0285), Vector3.ZERO)
		solid(p, Vector3(0.92, 1.2, 0.06), Vector3(0, 0.2, 0.02))
		clock(r, Vector3(9.39, 2.28, z), -90, hung[i][1])
		var spot := SpotLight3D.new()
		spot.light_color = Color(1.0, 0.86, 0.66)
		spot.light_energy = 1.6
		spot.spot_range = 3.0
		spot.spot_angle = 34.0
		put(r, spot, "PictureLight", Vector3(8.35, 2.88, z), Vector3(-42, -90, 0))
	_chair(r, Vector3(5.6, 0, -12))
	# code panel on a post beside the chair
	var post := group(r, "CodePost", Vector3(6.7, 0, -10.9), -72)
	box(post, "Foot", Vector3(0.34, 0.03, 0.30), Vector3(0, 0.015, 0), "metal", 0.008)
	rod(post, "Stem", Vector3(0, 0.02, 0), Vector3(0, 1.02, 0), 0.03, "steel_dark", 16)
	var k: Node3D = interactive(post, Keypad.new(), "Keypad", {"prompt": "Enter code", "code": "7943", "flag": "clocks_solved"}, Vector3(0, 1.08, 0.02))
	k.rotation_degrees.x = -38
	box(k, "Case", Vector3(0.24, 0.32, 0.05), Vector3.ZERO, "metal", 0.012)
	box(k, "Display", Vector3(0.18, 0.05, 0.006), Vector3(0, 0.11, 0.026), "screen_on", 0.003)
	for i in 12:
		box(k, "Key", Vector3(0.046, 0.038, 0.014), Vector3(-0.058 + (i % 3) * 0.058, 0.05 - (i / 3) * 0.05, 0.030), "plastic", 0.005)
	solid(k, Vector3(0.28, 0.36, 0.12), Vector3.ZERO)
	solid(post, Vector3(0.16, 0.95, 0.16), Vector3(0, 0.48, 0))
	for i in 5:
		_cabinet(r, Vector3(2.9 + i * 0.52, 0, -15.28), 0, i)
	# table with two photographs
	var t := group(r, "PhotoTable", Vector3(4.6, 0, -8.85), 180)
	box(t, "Top", Vector3(1.5, 0.035, 0.65), Vector3(0, 0.75, 0), "wood", 0.008)
	for x in [-0.7, 0.7]:
		for z in [-0.27, 0.27]:
			box(t, "Leg", Vector3(0.04, 0.73, 0.04), Vector3(x, 0.365, z), "steel_dark", 0.006)
	solid(t, Vector3(1.5, 0.77, 0.65), Vector3(0, 0.385, 0))
	_lamp(t, Vector3(0.6, 0.768, -0.1))
	var a: Node3D = interactive(t, Readable.new(), "PhotoChild", {"prompt": "Look at photograph", "clue": "photo_child"}, Vector3(-0.30, 0.772, 0.08), 8)
	sheet(a, "Photo", "photo_child", Vector2(0.16, 0.20), Vector3.ZERO, Vector3(-90, 0, 0))
	solid(a, Vector3(0.22, 0.05, 0.26), Vector3.ZERO)
	var b: Node3D = interactive(t, Readable.new(), "PhotoAdult", {"prompt": "Look at second photograph", "clue": "evidence_photo"}, Vector3(0.10, 0.772, 0.04), -14)
	sheet(b, "Photo", "photo_adult", Vector2(0.16, 0.20), Vector3.ZERO, Vector3(-90, 0, 0))
	solid(b, Vector3(0.22, 0.05, 0.26), Vector3.ZERO)
	var warm := OmniLight3D.new()
	warm.light_color = Color(1.0, 0.8, 0.5)
	warm.light_energy = 0.5
	warm.omni_range = 2.2
	put(t, warm, "LampLight", Vector3(0.4, 1.15, 0.1))
	_papers(r, [Vector3(3.4, 0.004, -13.9), Vector3(4.2, 0.005, -14.3), Vector3(6.9, 0.004, -13.6), Vector3(3.1, 0.004, -10.2)])
	_vent(r, Vector3(5.9, 2.985, -9.6))

func _cabinet(r: Node, pos: Vector3, yaw: float, i: int) -> void:
	var c := group(r, "FilingCabinet", pos, yaw)
	var open := 0.26 if i == 3 else 0.0
	box(c, "Body", Vector3(0.48, 1.34, 0.60), Vector3(0, 0.67, 0), "steel", 0.010)
	for k in 4:
		var z := 0.31 + (open if k == 2 else 0.0)
		box(c, "Drawer", Vector3(0.44, 0.30, 0.03), Vector3(0, 0.18 + k * 0.325, z), "steel", 0.008)
		box(c, "Pull", Vector3(0.12, 0.02, 0.03), Vector3(0, 0.14 + k * 0.325, z + 0.025), "chrome", 0.006)
		box(c, "Tag", Vector3(0.10, 0.045, 0.004), Vector3(0, 0.235 + k * 0.325, z + 0.017), "white", 0.001)
	if open > 0.0:
		box(c, "Tray", Vector3(0.40, 0.22, open), Vector3(0, 0.80, 0.30 + open * 0.5), "steel_dark", 0.004)
		for k in 5:
			box(c, "File", Vector3(0.36, 0.24, 0.008), Vector3(0, 0.84, 0.34 + k * 0.04), "plastic", 0.002, Vector3(-8 + k * 3, 0, 0))
	solid(c, Vector3(0.48, 1.34, 0.64), Vector3(0, 0.67, 0))

func _chair(r: Node, pos: Vector3) -> void:
	var c := group(r, "MemoryChair", pos, 90)   # faces the pictures
	lathe(c, "Pedestal", [Vector2(0.36, 0), Vector2(0.36, 0.04), Vector2(0.14, 0.09), Vector2(0.11, 0.40), Vector2(0.001, 0.40)], "steel_dark", Vector3.ZERO, Vector3.ZERO, 32)
	box(c, "Seat", Vector3(0.56, 0.13, 0.58), Vector3(0, 0.49, 0.04), "leather", 0.045)
	box(c, "Back", Vector3(0.52, 0.82, 0.13), Vector3(0, 0.92, -0.36), "leather", 0.045, Vector3(-18, 0, 0))
	box(c, "Headrest", Vector3(0.30, 0.20, 0.11), Vector3(0, 1.40, -0.53), "leather", 0.04, Vector3(-18, 0, 0))
	box(c, "LegRest", Vector3(0.44, 0.10, 0.52), Vector3(0, 0.36, 0.52), "leather", 0.04, Vector3(28, 0, 0))
	for x in [-0.34, 0.34]:
		box(c, "Arm", Vector3(0.09, 0.05, 0.46), Vector3(x, 0.70, -0.02), "leather", 0.02)
		rod(c, "ArmPost", Vector3(x, 0.46, -0.1), Vector3(x, 0.69, -0.1), 0.018, "chrome")
		box(c, "Cuff", Vector3(0.13, 0.045, 0.06), Vector3(x, 0.735, 0.10), "brass", 0.015)
	# ring of electrodes over the head
	pipe(c, "Boom", [Vector3(0.0, 0.3, -0.5), Vector3(0.0, 1.5, -0.86), Vector3(0.0, 1.98, -0.80), Vector3(0.0, 1.90, -0.50)], 0.022, "steel_dark")
	mesh(c, "Halo", _torus(0.155, 0.185), "chrome", Vector3(0, 1.72, -0.48), Vector3(-18, 0, 0))
	for a in 10:
		var d := Vector3(cos(TAU * a / 10.0), 0, sin(TAU * a / 10.0))
		rod(c, "Pin", Vector3(0, 1.72, -0.48) + d * 0.17, Vector3(0, 1.69, -0.48) + d * 0.11, 0.004, "brass", 6)
		if a % 2 == 0:
			pipe(c, "Wire", [Vector3(0, 1.73, -0.48) + d * 0.17, Vector3(0, 1.88, -0.52) + d * 0.07, Vector3(0, 1.90, -0.52)], 0.003, "rubber")
	solid(c, Vector3(0.72, 1.3, 1.1), Vector3(0, 0.65, 0.05))
	var look: Node3D = interactive(c, Inspect.new(), "ChairLook", {"prompt": "Look at chair", "text": "The armrests are worn down. Your hands fit the marks."}, Vector3(0, 0.75, 0.1))
	solid(look, Vector3(0.84, 0.6, 0.7), Vector3.ZERO)

# --- Door 004: the night light ---------------------------------------------------------
## A child's bedroom, west of the corridor. Floor x -7.2 to -1.8, z -20.4 to -15.6. The door is on the east side.
func _room_night_light(r: Node3D) -> void:
	slab(r, "Floor", -7.2, -1.8, -20.4, -15.6, 0, "floor_world")
	slab(r, "Ceiling", -7.2, -1.8, -20.4, -15.6, 2.8, "concrete_world", false)
	wall(r, 0, -20.5, -7.4, -1.8, 2.8)
	wall(r, 0, -15.5, -7.4, -1.8, 2.8)
	wall(r, 2, -7.3, -20.5, -15.5, 2.8)
	box(r, "Rug", Vector3(2.3, 0.012, 1.7), Vector3(-4.7, 0.006, -18.1), "fabric", 0.004)
	_child_bed(r, Vector3(-5.9, 0, -20.0))
	# bedside table, the night light and the note
	var t := group(r, "BedsideTable", Vector3(-4.9, 0, -20.15))
	box(t, "Top", Vector3(0.52, 0.04, 0.42), Vector3(0, 0.5, 0), "wood", 0.008)
	box(t, "Body", Vector3(0.46, 0.48, 0.36), Vector3(0, 0.24, 0), "wood", 0.006)
	solid(t, Vector3(0.52, 0.52, 0.42), Vector3(0, 0.26, 0))
	var nl := group(r, "NightLight", Vector3(-5.03, 0.52, -20.15))
	nl.set_script(load("res://scripts/worlds/night_light.gd"))
	lathe(nl, "Base", [Vector2(0.001, 0), Vector2(0.06, 0), Vector2(0.06, 0.02), Vector2(0.02, 0.03)], "white")
	mesh(nl, "Glow", _ball(0.07), "night", Vector3(0, 0.10, 0))
	var glow := OmniLight3D.new()
	glow.light_color = Color(1.0, 0.93, 0.80)
	glow.omni_range = 5.5
	glow.light_energy = 0.9
	glow.shadow_enabled = true
	put(nl, glow, "Light", Vector3(0, 0.12, 0))
	var nll: Node3D = interactive(r, Readable.new(), "NightLightLabel", {"prompt": "Read label", "clue": "label_night_light"}, Vector3(-5.03, 0.52, -20.15))
	solid(nll, Vector3(0.18, 0.2, 0.18), Vector3(0, 0.10, 0))
	var note: Node3D = interactive(r, Readable.new(), "BedNote", {"prompt": "Look at note", "clue": "note_nightlight"}, Vector3(-4.74, 0.521, -20.04), 14)
	sheet(note, "Paper", "note_nightlight", Vector2(0.15, 0.11), Vector3.ZERO, Vector3(-90, 0, 0))
	solid(note, Vector3(0.18, 0.04, 0.14), Vector3(0, 0.01, 0))
	# the card on the pillow
	var card: Node3D = interactive(r, Pickup.new(), "FuseCard", {"prompt": "Take card", "item": "fuse_card", "thought": "A notch cut in one corner. It will fit something."}, Vector3(-6.4, 0.545, -20.0), 15)
	box(card, "Card", Vector3(0.085, 0.004, 0.055), Vector3(0, 0, 0), "white", 0.001)
	box(card, "Stripe", Vector3(0.085, 0.0045, 0.012), Vector3(0, 0.0002, -0.016), "locker", 0.0005)
	solid(card, Vector3(0.16, 0.08, 0.12), Vector3(0, 0.02, 0))
	# the drawing on the floor at the foot of the bed
	var dr: Node3D = interactive(r, Readable.new(), "TorchDrawing", {"prompt": "Look at drawing", "clue": "evidence_torch"}, Vector3(-6.3, 0.008, -19.3), 30)
	sheet(dr, "Paper", "draw_torch", Vector2(0.28, 0.21), Vector3.ZERO, Vector3(-90, 0, 0))
	solid(dr, Vector3(0.3, 0.05, 0.24), Vector3(0, 0.02, 0))
	_fuse_cupboard(r, Vector3(-6.98, 0, -18.0))
	# the appliances, each with its draw printed on it
	var heater: Node3D = interactive(r, Readable.new(), "Heater", {"prompt": "Read label", "clue": "label_heater"}, Vector3(-3.1, 0, -15.74), 180)
	box(heater, "Body", Vector3(0.55, 0.5, 0.14), Vector3(0, 0.3, 0), "steel_dark", 0.01)
	for i in 4:
		box(heater, "Element", Vector3(0.44, 0.025, 0.03), Vector3(0, 0.15 + i * 0.1, 0.08), "orange", 0.004)
	box(heater, "Foot", Vector3(0.5, 0.04, 0.2), Vector3(0, 0.02, 0), "black", 0.006)
	label(heater, "8 A", Vector3(0.20, 0.53, 0.075), Vector3.ZERO, 0.04, Color(0.85, 0.83, 0.75))
	solid(heater, Vector3(0.58, 0.56, 0.2), Vector3(0, 0.28, 0))
	var dresser := group(r, "Dresser", Vector3(-5.3, 0, -15.85), 180)
	box(dresser, "Top", Vector3(1.2, 0.04, 0.5), Vector3(0, 0.78, 0), "wood", 0.008)
	box(dresser, "Body", Vector3(1.16, 0.76, 0.46), Vector3(0, 0.38, 0), "wood", 0.006)
	for y in [0.25, 0.52]:
		box(dresser, "Drawer", Vector3(1.0, 0.012, 0.02), Vector3(0, y, 0.235), "black", 0.002)
	solid(dresser, Vector3(1.2, 0.8, 0.5), Vector3(0, 0.4, 0))
	var radio: Node3D = interactive(r, Readable.new(), "Radio", {"prompt": "Read label", "clue": "label_radio"}, Vector3(-5.65, 0.80, -15.85), 175)
	box(radio, "Body", Vector3(0.30, 0.17, 0.12), Vector3(0, 0.085, 0), "black", 0.012)
	lathe(radio, "Dial", [Vector2(0.001, 0), Vector2(0.032, 0), Vector2(0.032, 0.008), Vector2(0.001, 0.008)], "white", Vector3(-0.07, 0.085, 0.06), Vector3(90, 0, 0), 16)
	rod(radio, "Aerial", Vector3(0.12, 0.17, -0.03), Vector3(0.20, 0.42, -0.06), 0.004, "chrome", 6)
	label(radio, "2 A", Vector3(0.08, 0.04, 0.061), Vector3.ZERO, 0.03, Color(0.85, 0.83, 0.75))
	solid(radio, Vector3(0.32, 0.2, 0.14), Vector3(0, 0.10, 0))
	var kettle: Node3D = interactive(r, Readable.new(), "Kettle", {"prompt": "Read label", "clue": "label_kettle"}, Vector3(-4.95, 0.80, -15.85), 160)
	box(kettle, "Tray", Vector3(0.36, 0.015, 0.28), Vector3(0, 0.008, 0), "steel", 0.004)
	lathe(kettle, "Body", [Vector2(0.001, 0.016), Vector2(0.075, 0.016), Vector2(0.09, 0.07), Vector2(0.07, 0.17), Vector2(0.04, 0.2), Vector2(0.001, 0.205)], "chrome", Vector3.ZERO, Vector3.ZERO, 20)
	rod(kettle, "Spout", Vector3(0.07, 0.15, 0), Vector3(0.14, 0.19, 0), 0.012, "chrome", 8)
	pipe(kettle, "Handle", [Vector3(-0.08, 0.17, 0), Vector3(-0.14, 0.15, 0), Vector3(-0.14, 0.07, 0), Vector3(-0.08, 0.05, 0)], 0.008, "black")
	label(kettle, "6 A", Vector3(0, 0.08, 0.092), Vector3.ZERO, 0.035, Color(0.9, 0.88, 0.8))
	solid(kettle, Vector3(0.36, 0.22, 0.28), Vector3(0, 0.11, 0))
	var fridge: Node3D = interactive(r, Readable.new(), "Fridge", {"prompt": "Read label", "clue": "label_fridge"}, Vector3(-6.55, 0, -15.86), 180)
	box(fridge, "Body", Vector3(0.5, 0.8, 0.46), Vector3(0, 0.4, 0), "white", 0.02)
	box(fridge, "Seam", Vector3(0.48, 0.008, 0.01), Vector3(0, 0.56, 0.233), "black", 0.002)
	rod(fridge, "Handle", Vector3(0.19, 0.60, 0.26), Vector3(0.19, 0.72, 0.26), 0.008, "chrome", 8)
	label(fridge, "3 A", Vector3(-0.12, 0.70, 0.233), Vector3.ZERO, 0.05, Color(0.2, 0.2, 0.2))
	solid(fridge, Vector3(0.52, 0.82, 0.48), Vector3(0, 0.41, 0))
	var hall: Node3D = interactive(r, Readable.new(), "HallLamp", {"prompt": "Read label", "clue": "label_hall_lamp"}, Vector3(-2.4, 0, -19.9), 0)
	lathe(hall, "Base", [Vector2(0.001, 0), Vector2(0.11, 0), Vector2(0.11, 0.02), Vector2(0.015, 0.035)], "black")
	rod(hall, "Pole", Vector3(0, 0.03, 0), Vector3(0, 1.45, 0), 0.012, "chrome", 8)
	lathe(hall, "Shade", [Vector2(0.06, 1.42), Vector2(0.16, 1.22), Vector2(0.15, 1.20), Vector2(0.05, 1.40)], "white", Vector3.ZERO, Vector3.ZERO, 20)
	label(hall, "1 A", Vector3(0, 0.07, 0.112), Vector3(-20, 0, 0), 0.03, Color(0.85, 0.83, 0.75))
	solid(hall, Vector3(0.34, 1.5, 0.34), Vector3(0, 0.75, 0))
	# the window that shows rain, and stars on the ceiling
	box(r, "WindowDark", Vector3(0.9, 1.0, 0.02), Vector3(-3.2, 1.5, -20.39), "void", 0.002)
	box(r, "WindowGlass", Vector3(0.84, 0.94, 0.01), Vector3(-3.2, 1.5, -20.365), "glass", 0.002)
	for x in [-3.66, -2.74]:
		box(r, "WindowFrame", Vector3(0.05, 1.04, 0.04), Vector3(x, 1.5, -20.37), "black", 0.004)
	for y in [0.98, 2.02]:
		box(r, "WindowFrame", Vector3(0.96, 0.05, 0.04), Vector3(-3.2, y, -20.37), "black", 0.004)
	box(r, "WindowFrame", Vector3(0.025, 0.96, 0.04), Vector3(-3.2, 1.5, -20.37), "black", 0.004)
	for i in 9:
		box(r, "Rain", Vector3(0.006, 0.28 + (i % 3) * 0.08, 0.004), Vector3(-3.6 + i * 0.09, 1.55 + ((i * 5) % 7) * 0.05 - 0.15, -20.355), "steel", 0.001)
	for i in 18:
		lathe(r, "Star", [Vector2(0.001, 0), Vector2(0.022 + (i % 3) * 0.008, 0), Vector2(0.022 + (i % 3) * 0.008, 0.003), Vector2(0.001, 0.003)], "star", Vector3(-6.9 + fposmod(i * 1.37, 4.6), 2.797, -20.2 + fposmod(i * 0.91, 4.4)), Vector3(180, 0, 0), 10)
	for i in 3:
		box(r, "Block", Vector3(0.09, 0.09, 0.09), Vector3(-4.2 + i * 0.16, 0.057, -17.4 - i * 0.07), ["locker", "white", "orange"][i], 0.006, Vector3(0, 12 + i * 31, 0))
	var fill := OmniLight3D.new()
	fill.light_color = Color(0.72, 0.82, 0.88)
	fill.omni_range = 6.5
	fill.light_energy = 0.45
	put(r, fill, "Fill", Vector3(-4.7, 2.45, -18.0))

func _child_bed(r: Node, pos: Vector3) -> void:
	var b := group(r, "ChildBed", pos)
	box(b, "Frame", Vector3(1.5, 0.16, 0.74), Vector3(0, 0.22, 0), "wood", 0.01)
	for x in [-0.70, 0.70]:
		for z in [-0.33, 0.33]:
			box(b, "Leg", Vector3(0.05, 0.14, 0.05), Vector3(x, 0.07, z), "wood", 0.006)
	box(b, "Mattress", Vector3(1.44, 0.14, 0.68), Vector3(0, 0.37, 0), "fabric", 0.04)
	box(b, "Pillow", Vector3(0.30, 0.09, 0.42), Vector3(-0.50, 0.485, 0), "fabric", 0.035, Vector3(0, 6, 0))
	box(b, "Blanket", Vector3(0.95, 0.05, 0.72), Vector3(0.25, 0.46, 0), "fabric", 0.02)
	box(b, "Headboard", Vector3(0.05, 0.64, 0.74), Vector3(-0.77, 0.5, 0), "wood", 0.01)
	box(b, "Footboard", Vector3(0.05, 0.46, 0.74), Vector3(0.77, 0.4, 0), "wood", 0.01)
	solid(b, Vector3(1.5, 0.5, 0.74), Vector3(0, 0.25, 0))

## A wardrobe with a card slot. Behind its door is the breaker panel. Local +z faces the room.
func _fuse_cupboard(r: Node, pos: Vector3) -> void:
	var g := group(r, "FuseCupboard", pos, 90)
	var w := 1.0
	box(g, "Back", Vector3(w, 2.0, 0.02), Vector3(0, 1.0, -0.19), "wood", 0.003)
	for x in [-w * 0.5 + 0.01, w * 0.5 - 0.01]:
		box(g, "Side", Vector3(0.02, 2.0, 0.40), Vector3(x, 1.0, 0), "wood", 0.004)
	for y in [0.01, 1.99]:
		box(g, "Shelf", Vector3(w, 0.02, 0.40), Vector3(0, y, 0), "wood", 0.004)
	box(g, "PanelPlate", Vector3(0.74, 0.96, 0.03), Vector3(0, 1.18, -0.165), "steel_dark", 0.006)
	for i in 3:
		var x := -0.22 + i * 0.22
		box(g, "Breaker", Vector3(0.10, 0.26, 0.04), Vector3(x, 1.18, -0.14), "black", 0.006)
		box(g, "Switch", Vector3(0.05, 0.09, 0.03), Vector3(x, 1.22, -0.115), "chrome", 0.004)
		label(g, "ABC"[i], Vector3(x, 1.50, -0.147), Vector3.ZERO, 0.07, Color(0.82, 0.80, 0.70))
		label(g, "%d A" % LoadPuzzle.LIMITS[i], Vector3(x, 0.98, -0.147), Vector3.ZERO, 0.05, Color(0.82, 0.80, 0.70))
	label(g, "NIGHT", Vector3(0.22, 0.88, -0.147), Vector3.ZERO, 0.035, Color(0.82, 0.80, 0.70))
	var d: Node3D = interactive(g, Openable.new(), "Door", {"prompt": "Open cupboard", "flag": "fuse_cupboard_open", "angle": 110.0, "needs": "item:fuse_card", "denied_text": "A card slot by the handle. It will not open."}, Vector3.ZERO)
	var pivot := group(d, "Pivot", Vector3(w * 0.5 - 0.01, 0, 0.205))
	var leaf := group(pivot, "Leaf", Vector3(-w * 0.5 + 0.01, 1.0, 0))
	box(leaf, "Door", Vector3(w - 0.02, 1.94, 0.025), Vector3.ZERO, "wood", 0.006)
	box(leaf, "Slot", Vector3(0.09, 0.02, 0.01), Vector3(-0.32, 0.0, 0.017), "black", 0.002)
	rod(leaf, "Handle", Vector3(-0.40, 0.06, 0.02), Vector3(-0.40, -0.12, 0.02), 0.011, "chrome", 8)
	label(leaf, "FUSES", Vector3(0, 0.55, 0.0135), Vector3.ZERO, 0.06, Color(0.82, 0.80, 0.70))
	solid(d, Vector3(w, 2.0, 0.03), Vector3(0, 1.0, 0.215))
	var bp: Node3D = interactive(g, BreakerPanel.new(), "BreakerPanel", {"prompt": "Open breaker panel"}, Vector3(0, 1.18, -0.12))
	solid(bp, Vector3(0.74, 0.96, 0.12), Vector3.ZERO)

# --- Door 005: Low Tide ---------------------------------------------------------------------------------------------------
## A service tunnel with the sea in it. West of the corridor, behind Door 005. The player comes in facing west.
func _room_tide(r: Node3D) -> void:
	slab(r, "Floor", -7.2, -1.8, -27.0, -22.2, 0, "wet_world")
	slab(r, "Ceiling", -7.2, -1.8, -27.0, -22.2, 2.8, "wet_world", false)
	for w in [[-22.1, 0], [-27.1, 0]]:
		box(r, "Wall", Vector3(5.6, 2.8, 0.2), Vector3(-4.6, 1.4, w[0]), "wet_world", 0.001)
		solid(r, Vector3(5.6, 2.8, 0.2), Vector3(-4.6, 1.4, w[0]))
	box(r, "Wall", Vector3(0.2, 2.8, 5.0), Vector3(-7.3, 1.4, -24.6), "wet_world", 0.001)
	solid(r, Vector3(0.2, 2.8, 5.0), Vector3(-7.3, 1.4, -24.6))
	# water on the floor, and the kelp that came in with it
	box(r, "Puddle", Vector3(3.2, 0.008, 2.4), Vector3(-4.3, 0.004, -24.5), "water", 0.002)
	box(r, "Puddle", Vector3(1.0, 0.008, 1.4), Vector3(-2.6, 0.004, -23.0), "water", 0.002)
	for i in 14:
		var x := -7.1 + fposmod(i * 0.83, 1.1)
		box(r, "Kelp", Vector3(0.05, 0.5 + (i % 4) * 0.22, 0.012), Vector3(x, 1.9 - (i % 4) * 0.1, -22.62 - (i % 7) * 0.62), "kelp", 0.004, Vector3(0, 90, (i % 5) * 4 - 8))
	for i in 9:
		box(r, "Kelp", Vector3(0.05, 0.4 + (i % 3) * 0.25, 0.012), Vector3(-5.0 + i * 0.28, 2.30 - (i % 3) * 0.1, -26.95), "kelp", 0.004, Vector3(0, 0, (i % 4) * 5 - 8))
	# the intake pipe overhead: this is where the sea comes from
	pipe(r, "Intake", [Vector3(-1.9, 2.55, -26.5), Vector3(-6.9, 2.55, -26.5), Vector3(-6.9, 2.55, -22.6)], 0.11, "steel_dark")
	label(r, "TIDAL INTAKE", Vector3(-4.4, 2.43, -26.38), Vector3(0, 0, 0), 0.07, Color(0.82, 0.80, 0.70))
	var sea := group(r, "SeaPipe", Vector3(-4.4, 2.5, -26.4))
	sea.set_script(load("res://scripts/worlds/sea_pipe.gd"))
	# the crab pool, in the west end
	var pool: Node3D = interactive(r, CrabPool.new(), "CrabPool", {"prompt": "Pour for the crab"}, Vector3(-5.9, 0, -24.6))
	for e in [[Vector3(1.5, 0.45, 0.12), Vector3(0, 0.225, -0.69)], [Vector3(1.5, 0.45, 0.12), Vector3(0, 0.225, 0.69)], [Vector3(0.12, 0.45, 1.26), Vector3(-0.69, 0.225, 0)], [Vector3(0.12, 0.45, 1.26), Vector3(0.69, 0.225, 0)]]:
		box(pool, "Rim", e[0], e[1], "wet", 0.012)
		solid(pool, e[0], e[1])
	box(pool, "Bed", Vector3(1.26, 0.06, 1.26), Vector3(0, 0.0, 0), "wet", 0.004)
	box(pool, "Water", Vector3(1.26, 0.02, 1.26), Vector3(0, 0.30, 0), "water", 0.002)
	solid(pool, Vector3(1.26, 0.2, 1.26), Vector3(0, 0.35, 0)).name = "Lid"      # keeps the crosshair on the pool until it drains
	for i in 5:
		mesh(pool, "Stone", _ball(0.05 + (i % 3) * 0.02), "wet", Vector3(-0.45 + i * 0.22, 0.05, 0.40 - (i % 2) * 0.8))
	# the key lies on the bed of the pool, under the water until it drains
	var key: Node3D = interactive(r, PoolKey.new(), "TideKey", {"prompt": "Take key", "item": "tide_key", "thought": "Green with salt. A tag on it says 6."}, Vector3(-5.9, 0.07, -24.4), 20)
	box(key, "Shaft", Vector3(0.09, 0.012, 0.014), Vector3(0.0, 0, 0), "brass", 0.002)
	lathe(key, "Bow", [Vector2(0.018, 0), Vector2(0.032, 0), Vector2(0.032, 0.012), Vector2(0.018, 0.012)], "brass", Vector3(-0.055, -0.006, 0), Vector3.ZERO, 14)
	box(key, "Teeth", Vector3(0.016, 0.012, 0.03), Vector3(0.04, 0, 0.012), "brass", 0.002)
	solid(key, Vector3(0.22, 0.1, 0.16), Vector3(0, 0.03, 0))
	# the tide marker standing in the pool, in a child's hand
	var marker: Node3D = interactive(r, Readable.new(), "TideMarker", {"prompt": "Look at marker", "clue": "tide_marker"}, Vector3(-6.25, 0.74, -25.0), 90)
	rod(marker, "Stick", Vector3(0, -0.71, 0), Vector3(0, 0.0, 0), 0.015, "wood", 8)
	box(marker, "Board", Vector3(0.40, 0.31, 0.012), Vector3(0, 0.0, 0), "wood", 0.004)
	sheet(marker, "Face", "tide_marker", Vector2(0.36, 0.27), Vector3(0, 0, 0.008), Vector3.ZERO)
	solid(marker, Vector3(0.42, 0.33, 0.06), Vector3.ZERO)
	# the tap, the drain and the two buckets on the north side
	pipe(r, "TapPipe", [Vector3(-3.6, 2.55, -26.9), Vector3(-3.6, 1.0, -26.9), Vector3(-3.6, 0.9, -26.7), Vector3(-3.6, 0.9, -26.45)], 0.03, "chrome")
	var tap: Node3D = interactive(r, Inspect.new(), "Tap", {"prompt": "Turn tap", "text": "It runs cold, and smells of the sea. It stops the moment you let go."}, Vector3(-3.6, 0.95, -26.8))
	box(tap, "Handle", Vector3(0.12, 0.03, 0.03), Vector3(0, 0.06, 0), "black", 0.005)
	solid(tap, Vector3(0.25, 0.3, 0.45), Vector3(0, -0.05, 0.1))
	box(r, "Drain", Vector3(0.5, 0.012, 0.5), Vector3(-3.6, 0.006, -26.2), "black", 0.003)
	for i in 5:
		box(r, "Grate", Vector3(0.5, 0.014, 0.02), Vector3(-3.6, 0.007, -26.4 + i * 0.1), "steel_dark", 0.002)
	_bucket(r, "BigBucket", Vector3(-4.6, 0, -26.2), 0.17, 0.34, "orange", "7", "label_bucket_7")
	_bucket(r, "SmallBucket", Vector3(-2.7, 0, -26.25), 0.12, 0.25, "locker", "4", "label_bucket_4")
	# the tide table, bolted to the south wall
	var table: Node3D = interactive(r, Readable.new(), "TideTable", {"prompt": "Read tide table", "clue": "tide_table"}, Vector3(-4.0, 1.5, -22.215), 180)
	box(table, "Board", Vector3(0.62, 0.8, 0.03), Vector3.ZERO, "steel_dark", 0.006)
	label(table, "TIDE TABLE", Vector3(0, 0.30, 0.018), Vector3.ZERO, 0.07, Color(0.82, 0.80, 0.70))
	for i in 6:
		box(table, "Row", Vector3(0.46, 0.008, 0.004), Vector3(0, 0.16 - i * 0.075, 0.017), "steel", 0.001)
	for x in [-0.27, 0.27]:
		for y in [-0.35, 0.35]:
			rod(table, "Bolt", Vector3(x, y, 0.015), Vector3(x, y, 0.03), 0.01, "chrome", 6)
	solid(table, Vector3(0.64, 0.82, 0.08), Vector3(0, 0, -0.02))
	# a crate in the north-west corner, and on it the end of a tape
	var crate := group(r, "Crate", Vector3(-6.5, 0, -26.4))
	box(crate, "Box", Vector3(0.55, 0.42, 0.45), Vector3(0, 0.21, 0), "wood", 0.01, Vector3(0, 8, 0))
	solid(crate, Vector3(0.56, 0.42, 0.46), Vector3(0, 0.21, 0), Vector3(0, 8, 0))
	var tape: Node3D = interactive(r, Readable.new(), "TapeFragment", {"prompt": "Read tape slip", "clue": "tape_voss_10"}, Vector3(-6.5, 0.434, -26.4), 8)
	box(tape, "Cassette", Vector3(0.10, 0.016, 0.065), Vector3.ZERO, "black", 0.003)
	box(tape, "Slip", Vector3(0.05, 0.002, 0.03), Vector3(0.0, 0.009, 0.0), "white", 0.0005)
	solid(tape, Vector3(0.14, 0.05, 0.1), Vector3(0, 0.01, 0))
	# light: one tube, one cold fill, no shadows
	fixture(r, "Light", Vector3(-4.3, 2.79, -24.6), 90, "steady", 1.0, false, 5.5)
	var fill := OmniLight3D.new()
	fill.light_color = Color(0.55, 0.82, 0.84)
	fill.omni_range = 5.0
	fill.light_energy = 0.4
	put(r, fill, "Fill", Vector3(-5.8, 1.9, -24.6))

## A tin bucket with its size painted on it. Local +z faces the room.
func _bucket(r: Node, id: String, pos: Vector3, radius: float, height: float, material: String, digit: String, clue: String) -> void:
	var b: Node3D = interactive(r, Readable.new(), id, {"prompt": "Read bucket", "clue": clue}, pos)
	lathe(b, "Pail", [Vector2(0.001, 0), Vector2(radius * 0.8, 0), Vector2(radius, height), Vector2(radius * 0.96, height), Vector2(radius * 0.76, 0.012), Vector2(0.001, 0.012)], material, Vector3.ZERO, Vector3.ZERO, 20)
	pipe(b, "Handle", [Vector3(-radius, height, 0), Vector3(-radius * 0.9, height + radius * 0.9, 0), Vector3(radius * 0.9, height + radius * 0.9, 0), Vector3(radius, height, 0)], 0.006, "steel")
	label(b, digit, Vector3(0, height * 0.5, radius * 0.9 + 0.004), Vector3.ZERO, height * 0.45, Color(0.92, 0.92, 0.88))
	solid(b, Vector3(radius * 2.0, height, radius * 2.0), Vector3(0, height * 0.5, 0))

# --- Door 006: Shadow Rabbit ---------------------------------------------------------------------------------------------
## A child's bedroom east of the corridor. The lamp, the cut-outs and the pale wall are one ShadowRoom node, standing at the middle of the wall.
func _room_shadow(r: Node3D) -> void:
	var wall_x := 7.4
	var mid_z := -24.6
	slab(r, "Floor", 1.8, 7.4, -27.6, -21.6, 0, "wood_world")
	slab(r, "Ceiling", 1.8, 7.4, -27.6, -21.6, 2.8, "concrete_world", false)
	wall(r, 0, -27.7, 1.7, 7.6, 2.8)
	wall(r, 0, -21.5, 1.7, 7.6, 2.8)
	wall(r, 2, 7.5, -27.7, -21.5, 2.8, [[mid_z, 1.6, 2.15]])
	box(r, "Rug", Vector3(2.7, 0.012, 2.5), Vector3(4.6, 0.006, mid_z), "fabric", 0.004)
	_child_bed(r, Vector3(3.0, 0, -27.15))
	var sr: Node3D = put(r, ShadowRoom.new(), "ShadowRoom", Vector3(wall_x, 0, mid_z))
	# the pale wall: it sinks into the floor when the rabbit is right
	var screen := group(sr, "Screen")
	box(screen, "Sheet", Vector3(0.03, 2.25, 1.7), Vector3(-0.015, 1.125, 0), "white", 0.002)
	for z in [-0.88, 0.88]:
		box(screen, "Frame", Vector3(0.05, 2.29, 0.05), Vector3(-0.025, 1.125, z), "wood", 0.006)
	for y in [0.0, 2.27]:
		box(screen, "Frame", Vector3(0.05, 0.05, 1.81), Vector3(-0.025, y + 0.0, 0), "wood", 0.006)
	solid(screen, Vector3(0.06, 2.25, 1.7), Vector3(-0.03, 1.125, 0))
	# the match meter on the wall, to the left of the screen
	var meter := group(sr, "Meter", Vector3(-0.02, 0, -1.45))
	box(meter, "Plate", Vector3(0.02, 1.5, 0.26), Vector3(0.0, 1.25, 0), "black", 0.004)
	box(meter, "Track", Vector3(0.02, 1.02, 0.07), Vector3(-0.012, 1.2, 0), "steel_dark", 0.003)
	var pivot := group(meter, "Pivot", Vector3(-0.022, 0.69, 0))
	var fill := box(pivot, "Fill", Vector3(0.012, 1.0, 0.05), Vector3(0, 0.5, 0), "tube", 0.002)
	fill.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	label(meter, "MATCH", Vector3(-0.012, 1.84, 0), Vector3(0, -90, 0), 0.06, Color(0.82, 0.80, 0.70)).name = "Title"
	label(meter, "0%", Vector3(-0.012, 0.55, 0), Vector3(0, -90, 0), 0.075, Color(0.88, 0.95, 0.92)).name = "Percent"
	# the three cut-outs, each on a rod from the floor
	for i in ShadowPuzzle.piece_count():
		var c := ShadowPuzzle.piece_center(i)
		var at := Vector3(-ShadowPuzzle.piece_depth(i), c.y, c.x)
		var piece: Node3D = interactive(sr, ShadowPiece.new(), "Piece%d" % i, {"index": i}, at)
		var body := StaticBody3D.new()
		put(piece, body, "Body")
		var shape := CollisionShape3D.new()
		shape.shape = SphereShape3D.new()
		shape.shape.radius = 0.2
		put(body, shape, "Shape")
		var stand := group(sr, "Stand%d" % i, Vector3(at.x, 0, at.z))
		_unshadowed(rod(stand, "Pole", Vector3(0.03, 0.02, 0), Vector3(0.03, at.y, 0), 0.008, "steel_dark", 8))
		_unshadowed(rod(stand, "Axle", Vector3(0.03, at.y, 0), Vector3(0.0, at.y, 0), 0.006, "steel_dark", 8))
		_unshadowed(lathe(stand, "Foot", [Vector2(0.001, 0), Vector2(0.11, 0), Vector2(0.11, 0.02), Vector2(0.02, 0.03)], "black", Vector3(0.03, 0, 0)))
		solid(stand, Vector3(0.22, 1.0, 0.22), Vector3(0.03, 0.5, 0))
	# the lamp, on a stand
	var lamp: Node3D = interactive(sr, ShadowLamp.new(), "Lamp", {"prompt": "Use the lamp"}, ShadowRoom.spot_position(Vector2i(0, 2)))
	_unshadowed(lathe(lamp, "Foot", [Vector2(0.001, 0), Vector2(0.15, 0), Vector2(0.15, 0.03), Vector2(0.03, 0.05)], "black"))
	_unshadowed(rod(lamp, "Pole", Vector3(0, 0.04, 0), Vector3(0, 0.98, 0), 0.014, "brass", 8))
	_unshadowed(lathe(lamp, "Shade", [Vector2(0.05, 1.28), Vector2(0.17, 1.02), Vector2(0.16, 1.0), Vector2(0.04, 1.24)], "white", Vector3.ZERO, Vector3.ZERO, 20))
	_unshadowed(mesh(lamp, "Bulb", _ball(0.045), "lamp_warm", Vector3(0, 1.1, 0)))
	var spot := SpotLight3D.new()
	spot.light_color = Color(1.0, 0.88, 0.68)
	spot.light_energy = 9.0
	spot.spot_range = 9.0
	spot.spot_angle = 40.0
	spot.spot_angle_attenuation = 0.5
	spot.shadow_enabled = true
	spot.shadow_bias = 0.02
	spot.shadow_normal_bias = 1.0
	put(lamp, spot, "Beam", Vector3(0.06, ShadowPuzzle.lamp_at(Vector2i(0, 0)).y, 0), Vector3(0, -90, 0))
	solid(lamp, Vector3(0.34, 1.3, 0.34), Vector3(0, 0.65, 0))
	# the marks on the floor. The one that matters has been scratched a lot
	var n := ShadowPuzzle.lamp_spots()
	for ui in n.x:
		for di in n.y:
			var at := ShadowRoom.spot_position(Vector2i(ui, di))
			var mark: Node3D = interactive(sr, ShadowMark.new(), "Mark%d_%d" % [ui, di], {"along": ui, "away": di}, at + Vector3(0, 0.014, 0))
			lathe(mark, "Disc", [Vector2(0.001, 0), Vector2(0.11, 0), Vector2(0.11, 0.004), Vector2(0.001, 0.004)], "white", Vector3.ZERO, Vector3.ZERO, 24)
			solid(mark, Vector3(0.34, 0.03, 0.34), Vector3(0, 0.0, 0))
			if Vector2i(ui, di) == ShadowPuzzle.solution_lamp():
				for yaw in [45.0, -45.0]:
					box(mark, "Scratch", Vector3(0.30, 0.003, 0.012), Vector3(0, 0.006, 0), "black", 0.001, Vector3(0, yaw, 0))
					box(mark, "Scratch", Vector3(0.24, 0.003, 0.006), Vector3(0.02, 0.0065, 0.03), "steel_dark", 0.001, Vector3(0, yaw + 8, 0))
	# the drawing pinned beside the door, and the shelf of loose shapes
	var dr: Node3D = interactive(r, Readable.new(), "RabbitDrawing", {"prompt": "Look at drawing", "clue": "evidence_rabbit"}, Vector3(3.6, 1.6, -21.612), 180)
	box(dr, "Pin", Vector3(0.44, 0.34, 0.006), Vector3(0, 0, -0.004), "white", 0.001)
	sheet(dr, "Paper", "draw_rabbit", Vector2(0.40, 0.30), Vector3(0, 0, 0.001), Vector3.ZERO)
	solid(dr, Vector3(0.44, 0.34, 0.06), Vector3(0, 0, -0.02))
	var shelf := group(r, "Shelf", Vector3(6.4, 0, -27.42))
	for y in [0.4, 0.9, 1.4]:
		box(shelf, "Board", Vector3(1.1, 0.03, 0.3), Vector3(0, y, 0), "wood", 0.006)
	for x in [-0.54, 0.54]:
		box(shelf, "Side", Vector3(0.03, 1.45, 0.3), Vector3(x, 0.72, 0), "wood", 0.006)
	var toys := ["orange", "locker", "white", "wood", "locker", "orange", "white"]
	for i in toys.size():
		box(shelf, "Shape", Vector3(0.10 + (i % 3) * 0.04, 0.14 + (i % 2) * 0.1, 0.012), Vector3(-0.4 + i * 0.13, 0.48 + (i % 3) * 0.5 + (0.07 + (i % 2) * 0.05) * 0.5, 0.03), toys[i], 0.003, Vector3(0, 0, (i * 23) % 40 - 20))
	solid(shelf, Vector3(1.14, 1.5, 0.32), Vector3(0, 0.75, 0))
	# a dim light to see by, and the sound of a music box
	var dim := OmniLight3D.new()
	dim.light_color = Color(1.0, 0.82, 0.62)
	dim.omni_range = 6.0
	dim.light_energy = 0.3
	put(r, dim, "Glow", Vector3(3.6, 2.3, -24.6))
	var song := group(r, "MusicBox", Vector3(4.6, 1.0, mid_z))
	song.set_script(load("res://scripts/worlds/room_ambience.gd"))

# --- Door 007: the study door ---------------------------------------------------------------
## A hall of shut study doors. One has a speaker, a brass knocker and a note. Behind it, a small study.
func _room_study(r: Node3D) -> void:
	var cz := -30.8
	slab(r, "Floor", -7.4, -1.8, -33.3, -28.3, 0, "wood_world")
	slab(r, "Ceiling", -7.4, -1.8, -33.3, -28.3, 2.8, "concrete_world", false)
	wall(r, 0, -28.2, -7.6, -1.7, 2.8)
	wall(r, 0, -33.4, -7.6, -1.7, 2.8)
	wall(r, 2, -7.5, -33.5, -28.1, 2.8, [[cz, 1.38, 2.28]])
	box(r, "Runner", Vector3(4.2, 0.012, 1.0), Vector3(-4.6, 0.006, cz), "fabric", 0.004)
	# the other study doors: shut, and nobody's
	for z in [-29.2, -32.4]:
		var blank: Node3D = interactive(r, Inspect.new(), "StudyDoor", {"prompt": "Try the door", "text": "Shut. It has the same note, and the same handle. Nobody answers."}, Vector3(-7.42, 0, z), 90)
		door_frame(blank)
		door_leaf(group(blank, "Leaf", Vector3(0, 1.06, 0.06)), "")
		solid(blank, Vector3(1.2, 2.2, 0.2), Vector3(0, 1.1, 0))
	# the study door itself
	var d: Node3D = put(r, KnockRoom.new(), "KnockDoor", Vector3(-7.5, 0, cz), Vector3(0, 90, 0))
	door_frame(d)
	var pivot := group(d, "Pivot", Vector3(-0.56, 0, 0))
	var leaf := AnimatableBody3D.new()
	leaf.sync_to_physics = false
	put(pivot, leaf, "Leaf", Vector3(0.56, 1.06, 0))
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(1.12, 2.12, 0.07)
	put(leaf, shape, "Shape")
	door_leaf(leaf, "")
	box(d, "Bolt", Vector3(0.34, 0.045, 0.045), Vector3(0.45, 1.3, 0.1), "brass", 0.008)
	box(d, "BoltKeep", Vector3(0.10, 0.07, 0.05), Vector3(0.62, 1.3, 0.09), "brass", 0.008)
	label(d, "STUDY", Vector3(0, 2.5, 0.16), Vector3.ZERO, 0.10, Color(0.70, 0.68, 0.60))
	var knocker: Node3D = interactive(leaf, Knocker.new(), "Knocker", {}, Vector3(0, 0.22, 0.07))
	box(knocker, "Plate", Vector3(0.14, 0.20, 0.014), Vector3.ZERO, "brass", 0.004)
	mesh(knocker, "Ring", _torus(0.032, 0.05), "brass", Vector3(0, -0.04, 0.02), Vector3(90, 0, 0))
	solid(knocker, Vector3(0.24, 0.30, 0.10), Vector3(0, 0, 0.02))
	var grille: Node3D = interactive(leaf, Inspect.new(), "Speaker", {"prompt": "Listen at the speaker", "text": "A speaker grille, warm, as if something was just said through it. It is waiting for you to go first."}, Vector3(0, 0.66, 0.06))
	box(grille, "Frame", Vector3(0.30, 0.18, 0.02), Vector3.ZERO, "black", 0.004)
	for i in 6:
		box(grille, "Slit", Vector3(0.24, 0.008, 0.004), Vector3(0, -0.06 + i * 0.024, 0.012), "steel_dark", 0.001)
	solid(grille, Vector3(0.32, 0.20, 0.08), Vector3.ZERO)
	var note: Node3D = interactive(leaf, Readable.new(), "KnockNote", {"prompt": "Read the note", "clue": "evidence_knock"}, Vector3(-0.22, -0.22, 0.06))
	box(note, "Paper", Vector3(0.20, 0.26, 0.004), Vector3.ZERO, "white", 0.001, Vector3(0, 0, 3))
	for i in 3:
		box(note, "Line", Vector3(0.12, 0.008, 0.003), Vector3(0, 0.07 - i * 0.04, 0.004), "black", 0.001)
	solid(note, Vector3(0.24, 0.30, 0.06), Vector3.ZERO)
	# her height, in crayon, low on the frame: the only yellow in the hall
	for y in [0.62, 0.86, 1.02]:
		box(d, "Mark", Vector3(0.012, 0.012, 0.004), Vector3(0.69, y, 0.165), "raincoat", 0.001)
	# behind the door: a small study
	slab(r, "NookFloor", -9.8, -7.5, -32.1, -29.5, 0, "wood_world")
	slab(r, "NookCeiling", -9.8, -7.5, -32.1, -29.5, 2.8, "concrete_world", false)
	wall(r, 2, -9.9, -32.2, -29.4, 2.8)
	for z in [-32.2, -29.4]:
		wall(r, 0, z, -9.9, -7.6, 2.8)
	var desk := group(r, "Desk", Vector3(-9.3, 0, cz))
	box(desk, "Top", Vector3(0.6, 0.05, 1.4), Vector3(0, 0.74, 0), "wood", 0.008)
	for z in [-0.6, 0.6]:
		box(desk, "Leg", Vector3(0.5, 0.72, 0.05), Vector3(0, 0.36, z), "wood", 0.006)
	box(desk, "Crayon", Vector3(0.012, 0.012, 0.09), Vector3(0.1, 0.775, 0.3), "raincoat", 0.002, Vector3(0, 25, 0))
	box(desk, "Paper", Vector3(0.28, 0.004, 0.2), Vector3(0.05, 0.768, 0.28), "white", 0.001, Vector3(0, 12, 0))
	solid(desk, Vector3(0.6, 0.78, 1.4), Vector3(0, 0.39, 0))
	var seat := group(r, "StudyChair", Vector3(-8.6, 0, cz))
	box(seat, "Seat", Vector3(0.42, 0.04, 0.42), Vector3(0, 0.45, 0), "wood", 0.006)
	box(seat, "Back", Vector3(0.04, 0.45, 0.42), Vector3(0.2, 0.7, 0), "wood", 0.006)
	for p in [[-0.18, -0.18], [-0.18, 0.18], [0.18, -0.18], [0.18, 0.18]]:
		box(seat, "Leg", Vector3(0.04, 0.44, 0.04), Vector3(p[0], 0.22, p[1]), "wood", 0.004)
	solid(seat, Vector3(0.44, 0.9, 0.44), Vector3(0, 0.45, 0))
	var glow := OmniLight3D.new()
	glow.light_color = Color(1.0, 0.82, 0.58)
	glow.omni_range = 3.0
	glow.light_energy = 0.7
	put(r, glow, "StudyGlow", Vector3(-8.8, 1.8, cz))
	fixture(r, "Light", Vector3(-4.6, 2.79, cz), 90, "steady", 0.9, false, 6.0)
	var fill := OmniLight3D.new()
	fill.light_color = Color(1.0, 0.86, 0.66)
	fill.omni_range = 5.0
	fill.light_energy = 0.25
	put(r, fill, "Fill", Vector3(-5.0, 2.0, cz))

# --- Door 008: the house floor ----------------------------------------------------------------
## Six places to hide, five notes, one notebook. Local +z faces the room for the far wall, so notes on the near wall are turned 180.
func _room_house(r: Node3D) -> void:
	var cz := -30.8
	slab(r, "Floor", 1.8, 7.4, -33.3, -28.3, 0, "wood_world")
	slab(r, "Ceiling", 1.8, 7.4, -33.3, -28.3, 2.8, "concrete_world", false)
	wall(r, 0, -28.2, 1.7, 7.6, 2.8)
	wall(r, 0, -33.4, 1.7, 7.6, 2.8)
	wall(r, 2, 7.5, -33.5, -28.1, 2.8, [[cz, 1.7, 2.3]])
	box(r, "Rug", Vector3(2.8, 0.012, 2.0), Vector3(4.5, 0.006, cz), "fabric", 0.004)
	# a carpet of children's shoes by the door
	var kinds := ["orange", "locker", "white", "wood", "black"]
	for i in 16:
		var at := Vector3(2.15 + fposmod(i * 0.37, 0.9), 0.03, -29.4 - fposmod(i * 0.61, 2.9))
		box(r, "Shoe", Vector3(0.11, 0.05, 0.05), at, kinds[i % 5], 0.01, Vector3(0, (i * 53) % 180, 0))
	# the notes
	var n1: Node3D = interactive(r, Readable.new(), "HideNote1", {"prompt": "Read the scrap", "clue": "hide_note_1"}, Vector3(2.7, 0.02, -31.9), 20)
	box(n1, "Paper", Vector3(0.26, 0.004, 0.2), Vector3.ZERO, "white", 0.001)
	solid(n1, Vector3(0.3, 0.05, 0.24), Vector3.ZERO)
	# the piano, with room beneath it
	var piano := group(r, "Piano", Vector3(4.6, 0, -28.95))
	box(piano, "Body", Vector3(1.5, 0.14, 1.1), Vector3(0, 0.72, 0), "black", 0.02)
	box(piano, "Lid", Vector3(1.46, 0.03, 0.8), Vector3(0, 1.0, 0.1), "black", 0.01, Vector3(0, 0, 0))
	box(piano, "Prop", Vector3(0.03, 0.02, 0.9), Vector3(0.6, 0.9, 0.1), "black", 0.004, Vector3(-18, 0, 0))
	box(piano, "Keybed", Vector3(1.34, 0.05, 0.24), Vector3(0, 0.76, -0.66), "black", 0.01)
	for x in [-0.69, 0.69]:
		box(piano, "Cheek", Vector3(0.05, 0.14, 0.24), Vector3(x, 0.8, -0.66), "black", 0.01)
	box(piano, "Fallboard", Vector3(1.34, 0.22, 0.04), Vector3(0, 0.88, -0.54), "black", 0.01)
	for p in [[-0.68, -0.48], [0.68, -0.48], [0.0, 0.46]]:
		box(piano, "Leg", Vector3(0.09, 0.66, 0.09), Vector3(p[0], 0.33, p[1]), "black", 0.01)
	for k in 20:
		box(piano, "Key", Vector3(0.06, 0.02, 0.18), Vector3(-0.57 + k * 0.06, 0.80, -0.68), "white", 0.002)
	solid(piano, Vector3(1.5, 0.2, 1.1), Vector3(0, 0.76, 0))
	var keys: Node3D = interactive(r, Inspect.new(), "PianoKeys", {"prompt": "Press a key", "text": "One low note. It hangs in the room for a long time."}, Vector3(4.6, 0.84, -29.5))
	solid(keys, Vector3(1.0, 0.1, 0.14), Vector3.ZERO)
	# the wardrobe
	var ward := group(r, "Wardrobe", Vector3(2.9, 0, -33.1))
	box(ward, "Body", Vector3(1.0, 2.0, 0.55), Vector3(0, 1.0, 0), "wood", 0.01)
	for x in [-0.25, 0.25]:
		box(ward, "Panel", Vector3(0.46, 1.8, 0.03), Vector3(x, 1.0, 0.29), "wood", 0.01)
		box(ward, "Knob", Vector3(0.03, 0.03, 0.03), Vector3(x * 0.2, 1.0, 0.32), "brass", 0.004)
	var wd: Node3D = interactive(ward, Inspect.new(), "WardrobeLook", {"prompt": "Look in the wardrobe", "text": "Coats, and the smell of coats. Nobody is in here."}, Vector3(0, 1.0, 0))
	solid(wd, Vector3(1.0, 2.0, 0.55), Vector3(0, 0, 0))
	var n3: Node3D = interactive(r, Readable.new(), "HideNote3", {"prompt": "Read the note", "clue": "hide_note_3"}, Vector3(3.7, 1.25, -33.29))
	box(n3, "Paper", Vector3(0.2, 0.26, 0.004), Vector3.ZERO, "white", 0.001, Vector3(0, 0, -4))
	solid(n3, Vector3(0.24, 0.3, 0.06), Vector3.ZERO)
	# the stairs, and the cupboard under them
	var stairs := group(r, "Stairs", Vector3(4.6, 0, -32.5))
	for x in [-0.5, 0.5]:
		box(stairs, "Side", Vector3(0.06, 0.9, 0.85), Vector3(x, 0.45, 0), "wood", 0.006)
		solid(stairs, Vector3(0.06, 0.9, 0.85), Vector3(x, 0.45, 0))
	box(stairs, "Top", Vector3(1.06, 0.06, 0.85), Vector3(0, 0.93, 0), "wood", 0.006)
	solid(stairs, Vector3(1.06, 0.06, 0.85), Vector3(0, 0.93, 0))
	box(stairs, "Back", Vector3(1.0, 0.9, 0.05), Vector3(0, 0.45, -0.4), "black", 0.004)
	solid(stairs, Vector3(1.0, 0.9, 0.05), Vector3(0, 0.45, -0.4))
	for i in 3:
		box(stairs, "Step", Vector3(1.06, 0.3, 0.28), Vector3(0, 1.11 + i * 0.3, 0.28 - i * 0.28), "wood", 0.006)
	var cup: Node3D = interactive(stairs, Openable.new(), "Cupboard", {"prompt": "Open the cupboard", "flag": "cupboard_open", "angle": -105.0}, Vector3(0, 0, 0))
	var hinge := group(cup, "Pivot", Vector3(-0.44, 0, 0.42))
	box(hinge, "Door", Vector3(0.88, 0.86, 0.04), Vector3(0.44, 0.45, 0), "wood", 0.006)
	box(hinge, "Knob", Vector3(0.03, 0.03, 0.03), Vector3(0.78, 0.45, 0.04), "brass", 0.004)
	solid(cup, Vector3(0.88, 0.86, 0.06), Vector3(0, 0.45, 0.42))
	var n5: Node3D = interactive(r, Readable.new(), "HideNote5", {"prompt": "Read the note", "clue": "hide_note_5"}, Vector3(4.6, 0.3, -32.4), 0)
	box(n5, "Paper", Vector3(0.22, 0.28, 0.004), Vector3.ZERO, "white", 0.001)
	solid(n5, Vector3(0.26, 0.3, 0.06), Vector3.ZERO)
	# the bed, and a way to look under it
	_child_bed(r, Vector3(2.9, 0, -28.7))
	var under: Node3D = interactive(r, Inspect.new(), "UnderBed", {"prompt": "Look under the bed", "text": "Dust. A sock. Nothing that giggles."}, Vector3(2.9, 0.1, -29.3))
	solid(under, Vector3(1.2, 0.2, 0.2), Vector3.ZERO)
	# the window and the curtain
	box(r, "Window", Vector3(0.9, 1.3, 0.04), Vector3(6.5, 1.5, -28.3), "white", 0.004)
	box(r, "Rod", Vector3(1.3, 0.025, 0.025), Vector3(6.5, 2.25, -28.42), "brass", 0.004)
	for x in [-0.3, 0.3]:
		box(r, "Curtain", Vector3(0.55, 1.95, 0.05), Vector3(6.5 + x, 1.25, -28.44), "fabric", 0.03)
	var cur: Node3D = interactive(r, Inspect.new(), "CurtainLook", {"prompt": "Look behind the curtain", "text": "A window, and a lot of dust on the sill. Nobody is behind it."}, Vector3(6.5, 1.25, -28.5))
	solid(cur, Vector3(1.4, 1.9, 0.12), Vector3.ZERO)
	var n2: Node3D = interactive(r, Readable.new(), "HideNote2", {"prompt": "Read the note", "clue": "hide_note_2"}, Vector3(5.7, 1.3, -28.5), 180)
	box(n2, "Paper", Vector3(0.2, 0.26, 0.004), Vector3.ZERO, "white", 0.001, Vector3(0, 0, 5))
	solid(n2, Vector3(0.24, 0.3, 0.06), Vector3.ZERO)
	# the bath, and a mat
	var bath := group(r, "Bath", Vector3(6.65, 0, -32.95))
	box(bath, "Tub", Vector3(1.5, 0.5, 0.75), Vector3(0, 0.25, 0), "white", 0.04)
	box(bath, "Inside", Vector3(1.3, 0.02, 0.55), Vector3(0, 0.505, 0), "black", 0.004)
	var bl: Node3D = interactive(bath, Inspect.new(), "BathLook", {"prompt": "Look in the bath", "text": "Bone dry. A bar of soap that has never been used."}, Vector3(0, 0.25, 0))
	solid(bl, Vector3(1.5, 0.5, 0.75), Vector3.ZERO)
	box(r, "Mat", Vector3(0.8, 0.012, 0.5), Vector3(6.5, 0.006, -32.25), "fabric", 0.004)
	var n4: Node3D = interactive(r, Readable.new(), "HideNote4", {"prompt": "Read the note", "clue": "hide_note_4"}, Vector3(6.5, 0.02, -32.25), 10)
	box(n4, "Paper", Vector3(0.22, 0.004, 0.17), Vector3.ZERO, "white", 0.001)
	solid(n4, Vector3(0.26, 0.05, 0.2), Vector3.ZERO)
	# the table and the notebook, and what happens when she is found
	var table := group(r, "Table", Vector3(4.6, 0, -31.0))
	box(table, "Top", Vector3(0.9, 0.04, 0.6), Vector3(0, 0.7, 0), "wood", 0.006)
	for p in [[-0.4, -0.25], [0.4, -0.25], [-0.4, 0.25], [0.4, 0.25]]:
		box(table, "Leg", Vector3(0.05, 0.68, 0.05), Vector3(p[0], 0.34, p[1]), "wood", 0.004)
	var hr: Node3D = put(r, HidingRoom.new(), "HidingRoom", Vector3(7.5, 0, cz))
	var book: Node3D = interactive(hr, Notebook.new(), "Notebook", {"prompt": "Open the notebook"}, Vector3(-2.9, 0.74, -0.2), 10)
	box(book, "Cover", Vector3(0.30, 0.03, 0.22), Vector3.ZERO, "leather", 0.006)
	box(book, "Pages", Vector3(0.27, 0.02, 0.19), Vector3(0, 0.02, 0), "white", 0.002)
	solid(book, Vector3(0.34, 0.08, 0.26), Vector3.ZERO)
	var panel := group(hr, "Panel")
	box(panel, "Sheet", Vector3(0.05, 2.34, 1.76), Vector3(-0.025, 1.17, 0), "white", 0.002)
	solid(panel, Vector3(0.06, 2.34, 1.76), Vector3(-0.03, 1.17, 0))
	var shoe: Node3D = interactive(hr, Readable.new(), "Shoe", {"prompt": "Look at the shoe", "clue": "evidence_shoe"}, Vector3(-2.9, 0.06, 1.4), 30)
	box(shoe, "Sole", Vector3(0.16, 0.025, 0.07), Vector3(0, 0, 0), "black", 0.006)
	box(shoe, "Upper", Vector3(0.12, 0.05, 0.065), Vector3(-0.015, 0.035, 0), "locker", 0.012)
	box(shoe, "Smear", Vector3(0.03, 0.004, 0.04), Vector3(0.05, 0.06, 0), "raincoat", 0.001)
	solid(shoe, Vector3(0.22, 0.10, 0.14), Vector3(0, 0.03, 0))
	fixture(r, "Light", Vector3(4.6, 2.79, cz), 90, "steady", 0.9, false, 6.0)
	var glow := OmniLight3D.new()
	glow.light_color = Color(1.0, 0.86, 0.66)
	glow.omni_range = 6.0
	glow.light_energy = 0.3
	put(r, glow, "Glow", Vector3(4.6, 2.2, cz))


# --- Door 009: the party ---------------------------------------------------------------------
## A party room stopped mid-song. Her letters are on the banner, the present's label and the cake. The card is on the table.
## Three small presents are hidden low around the room: under the balloons, behind a chair, and in the corner by the door.
func _room_party(r: Node3D) -> void:
	var cz := -37.0
	slab(r, "Floor", -7.4, -1.8, cz - 2.5, cz + 2.5, 0, "wood_world")
	slab(r, "Ceiling", -7.4, -1.8, cz - 2.5, cz + 2.5, 2.8, "concrete_world", false)
	wall(r, 0, cz + 2.6, -7.6, -1.7, 2.8)
	wall(r, 0, cz - 2.6, -7.6, -1.7, 2.8)
	wall(r, 2, -7.5, cz - 2.7, cz + 2.7, 2.8)
	box(r, "Rug", Vector3(3.2, 0.012, 2.6), Vector3(-4.8, 0.006, cz), "fabric", 0.004)
	var room: Node3D = put(r, PartyRoom.new(), "PartyRoom", Vector3(-5.0, 0, cz))
	# the table, with a cloth
	var table := group(r, "Table", Vector3(-5.0, 0, cz))
	box(table, "Top", Vector3(0.95, 0.05, 1.9), Vector3(0, 0.73, 0), "wood", 0.008)
	box(table, "Cloth", Vector3(1.05, 0.016, 2.0), Vector3(0, 0.763, 0), "white", 0.004)
	for p in [[-0.4, -0.85], [0.4, -0.85], [-0.4, 0.85], [0.4, 0.85]]:
		box(table, "Leg", Vector3(0.06, 0.71, 0.06), Vector3(p[0], 0.355, p[1]), "wood", 0.005)
	solid(table, Vector3(1.0, 0.8, 1.9), Vector3(0, 0.4, 0))
	# the cake: seven candles, and its word in icing
	var plate := lathe(room, "Plate", [Vector2(0.0, 0.0), Vector2(0.26, 0.0), Vector2(0.27, 0.012), Vector2(0.0, 0.012)], "chrome", Vector3(0, 0.771, 0), Vector3.ZERO, 32)
	lathe(room, "Cake", [Vector2(0.0, 0.0), Vector2(0.20, 0.0), Vector2(0.20, 0.085), Vector2(0.0, 0.085)], "white", Vector3(0, 0.783, 0), Vector3.ZERO, 32)
	lathe(room, "Icing", [Vector2(0.0, 0.0), Vector2(0.206, 0.0), Vector2(0.206, 0.02), Vector2(0.0, 0.02)], "orange", Vector3(0, 0.868, 0), Vector3.ZERO, 32)
	var flames := group(room, "Flames", Vector3(0, 0.89, 0))
	for i in 7:
		var a := TAU * i / 7.0
		var at := Vector3(cos(a) * 0.12, 0, sin(a) * 0.12)
		rod(room, "Candle", Vector3(at.x, 0.888, at.z), Vector3(at.x, 0.97, at.z), 0.007, "white", 8)
		lathe(flames, "Flame", [Vector2(0.001, 0.0), Vector2(0.011, 0.012), Vector2(0.001, 0.045)], "lamp_warm", at + Vector3(0, 0.08, 0), Vector3.ZERO, 8)
	var warm := OmniLight3D.new()
	warm.light_color = Color(1.0, 0.78, 0.5)
	warm.omni_range = 3.0
	warm.light_energy = 0.9
	put(flames, warm, "Glow", Vector3(0, 0.3, 0))
	var cake: Node3D = interactive(room, Inspect.new(), "CakeSign", {"prompt": "Look at the cake", "text": "Seven candles, and a word in icing, in her letters. You count the candles twice."}, Vector3(0.0, 0.85, 0.0))
	solid(cake, Vector3(0.5, 0.2, 0.5), Vector3.ZERO)
	var tag := group(room, "IcingSign", Vector3(0.30, 0.81, 0.0), 90)
	box(tag, "Board", Vector3(0.50, 0.10, 0.008), Vector3(0, 0.0, 0), "white", 0.002)
	_glyphs(tag, "SEVEN", Vector3(0, 0, 0.006), 0.07)
	# the present, and its label
	box(room, "Present", Vector3(0.30, 0.22, 0.30), Vector3(0.05, 0.874, -0.65), "locker", 0.01, Vector3(0, 12, 0))
	box(room, "Ribbon", Vector3(0.31, 0.225, 0.04), Vector3(0.05, 0.874, -0.65), "orange", 0.004, Vector3(0, 12, 0))
	box(room, "Ribbon", Vector3(0.04, 0.225, 0.31), Vector3(0.05, 0.874, -0.65), "orange", 0.004, Vector3(0, 12, 0))
	var label_clue: Node3D = interactive(room, Inspect.new(), "PresentLabel", {"prompt": "Look at the label", "text": "A present with a label on it, in her letters. It is wrapped badly, with a lot of tape. It is for someone."}, Vector3(0.38, 0.84, -0.66), 90)
	box(label_clue, "Board", Vector3(0.50, 0.10, 0.008), Vector3.ZERO, "white", 0.002)
	_glyphs(label_clue, "FOR DADDY", Vector3(0, 0, 0.006), 0.065)
	solid(label_clue, Vector3(0.54, 0.14, 0.06), Vector3.ZERO)
	# the card, standing on the table
	var card: Node3D = interactive(room, PartyCard.new(), "Card", {}, Vector3(0.28, 0.91, 0.62), 82)
	box(card, "Paper", Vector3(0.24, 0.30, 0.006), Vector3.ZERO, "white", 0.002, Vector3(-8, 0, 0))
	for e in [[0.0, 0.14, 0.24, 0.006], [0.0, -0.14, 0.24, 0.006], [-0.115, 0.0, 0.006, 0.28], [0.115, 0.0, 0.006, 0.28]]:
		box(card, "Edge", Vector3(e[2], e[3], 0.003), Vector3(e[0], e[1], 0.005), "raincoat", 0.001, Vector3(-8, 0, 0))
	label(card, "7", Vector3(0, 0.0, 0.006), Vector3(-8, 0, 0), 0.20, Color(0.93, 0.70, 0.20), "barlow-condensed-latin-600-normal", false)
	solid(card, Vector3(0.28, 0.34, 0.08), Vector3.ZERO)
	var foot := box(room, "CardFoot", Vector3(0.14, 0.012, 0.10), Vector3(0.30, 0.775, 0.62), "white", 0.002, Vector3(0, 82, 0))
	foot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# three small presents, hidden low: under the balloons, behind a chair, in the corner by the door
	var spots := [["balloons", Vector3(-7.0, 0.1, cz - 2.05), 20.0, "locker", "orange"], ["chair", Vector3(-6.9, 0.1, cz - 0.3), -15.0, "white", "orange"], ["door", Vector3(-2.3, 0.1, cz - 2.2), 40.0, "orange", "white"]]
	for sp in spots:
		var gift: Node3D = interactive(room, HiddenPresent.new(), "Present_" + sp[0], {"prompt": "Take the present", "id": sp[0]}, sp[1] - room.position, sp[2])
		box(gift, "Box", Vector3(0.22, 0.18, 0.22), Vector3.ZERO, sp[3], 0.01)
		box(gift, "Ribbon", Vector3(0.225, 0.185, 0.035), Vector3.ZERO, sp[4], 0.004)
		box(gift, "Ribbon", Vector3(0.035, 0.185, 0.225), Vector3.ZERO, sp[4], 0.004)
		solid(gift, Vector3(0.4, 0.3, 0.4), Vector3.ZERO)
	# paper hats, chairs, balloons: everyone has just got up
	var hats := [[-5.4, 0.79, cz - 0.3, "orange"], [-4.7, 0.79, cz + 0.2, "locker"], [-5.2, 0.79, cz + 0.8, "white"]]
	for h in hats:
		lathe(r, "Hat", [Vector2(0.07, 0.0), Vector2(0.065, 0.01), Vector2(0.0, 0.19)], h[3], Vector3(h[0], h[1] - 0.02, h[2]), Vector3(0, 0, 0), 14)
	lathe(r, "FallenHat", [Vector2(0.07, 0.0), Vector2(0.065, 0.01), Vector2(0.0, 0.19)], "orange", Vector3(-3.6, 0.07, cz - 0.9), Vector3(0, 0, 80), 14)
	for c in [[-5.0, cz - 1.45, 0.0], [-5.0, cz + 1.45, 180.0], [-6.0, cz - 0.3, 270.0], [-3.5, cz + 1.6, 100.0]]:
		_party_chair(r, Vector3(c[0], 0, c[1]), c[2])
	for b in [[-7.0, 2.4, cz - 2.3, "orange"], [-6.7, 2.25, cz - 2.2, "locker"], [-7.1, 2.1, cz - 2.35, "white"]]:
		var balloon := mesh(r, "Balloon", _ball(0.17), b[3], Vector3(b[0], b[1], b[2]))
		balloon.scale = Vector3(0.9, 1.15, 0.9)
		rod(r, "String", Vector3(b[0], b[1] - 0.2, b[2]), Vector3(-6.9, 1.1, cz - 2.3), 0.0025, "white", 4)
	# the banner: her letters, one to a flag, on the west wall
	var banner := group(r, "Banner", Vector3(-7.38, 2.12, cz), 90)
	var text := "HAPPY BIRTHDAY"
	var height := 0.27
	var step := height * 1.13
	var x := -MaraScript.width(text, height) * 0.5
	rod(banner, "Line", Vector3(-2.2, 0.26, 0.0), Vector3(2.2, 0.26, 0.0), 0.006, "white", 4)
	for ch in text:
		if ch == " ":
			x += step * 0.6
			continue
		box(banner, "Flag", Vector3(height * 0.9, height * 1.15, 0.008), Vector3(x + height * 0.4, 0.0, 0.0), "black" if int(x * 10) % 2 == 0 else "locker", 0.003)
		x += step
	_glyphs(banner, text, Vector3(0, 0.0, 0.007), height)
	var sign_clue: Node3D = interactive(room, Inspect.new(), "BannerLook", {"prompt": "Look at the banner", "text": "A banner across the wall, in her letters. One to a flag, in two words. You know what a banner like this says."}, Vector3(-2.3, 2.1, 0.0), 90)
	solid(sign_clue, Vector3(0.16, 0.5, 4.2), Vector3.ZERO)
	fixture(r, "Light", Vector3(-4.6, 2.79, cz), 90, "steady", 0.9, false, 6.0)
	var glow := OmniLight3D.new()
	glow.light_color = Color(1.0, 0.84, 0.62)
	glow.omni_range = 5.5
	glow.light_energy = 0.55
	put(r, glow, "Glow", Vector3(-4.6, 2.2, cz))

## Mara's letters as one flat yellow shape. Centred on `pos`, facing local +z.
func _glyphs(at: Node, text: String, pos: Vector3, height: float) -> void:
	var m := MaraScript.mesh(text, height, height * 0.13)
	var n := mesh(at, "Letters", m, "raincoat", pos + Vector3(-MaraScript.width(text, height) * 0.5, -height * 0.5, 0))
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.material_override = n.material_override.duplicate()
	n.material_override.cull_mode = BaseMaterial3D.CULL_DISABLED
	n.material_override.emission_enabled = true
	n.material_override.emission = Color(0.93, 0.62, 0.10)
	n.material_override.emission_energy_multiplier = 0.55

func _party_chair(r: Node, pos: Vector3, yaw: float) -> void:
	var c := group(r, "PartyChair", pos, yaw)
	box(c, "Seat", Vector3(0.42, 0.04, 0.42), Vector3(0, 0.45, 0), "wood", 0.006)
	box(c, "Back", Vector3(0.42, 0.45, 0.04), Vector3(0, 0.7, -0.19), "wood", 0.006)
	for p in [[-0.18, -0.18], [-0.18, 0.18], [0.18, -0.18], [0.18, 0.18]]:
		box(c, "Leg", Vector3(0.04, 0.44, 0.04), Vector3(p[0], 0.22, p[1]), "wood", 0.004)
	solid(c, Vector3(0.44, 0.9, 0.44), Vector3(0, 0.45, 0))

# --- Door 010: the house in the box ------------------------------------------------------------
## A table with a dollhouse, a glass wall, and the real room it was copied from. The real room is the model turned round.
func _room_dollhouse(r: Node3D) -> void:
	var cz := -37.0
	slab(r, "Floor", 1.8, 4.7, cz - 2.5, cz + 2.5, 0, "wood_world")
	slab(r, "RealFloor", 4.7, 7.4, cz - 2.5, cz + 2.5, 0, "concrete_world")
	slab(r, "Ceiling", 1.8, 7.4, cz - 2.5, cz + 2.5, 2.8, "concrete_world", false)
	wall(r, 0, cz + 2.6, 1.7, 7.6, 2.8)
	wall(r, 0, cz - 2.6, 1.7, 7.6, 2.8, [[3.25, 1.7, 2.3]])
	wall(r, 2, 7.5, cz - 2.7, cz + 2.7, 2.8)
	# the glass wall, floor to ceiling, in a steel frame
	var glass := group(r, "GlassWall", Vector3(4.7, 0, cz))
	for z in [-2.5, 0.0, 2.5]:
		box(glass, "Post", Vector3(0.12, 2.8, 0.1), Vector3(0, 1.4, z), "steel_dark", 0.008)
	for y in [0.06, 2.74]:
		box(glass, "Rail", Vector3(0.12, 0.12, 5.0), Vector3(0, y, 0), "steel_dark", 0.008)
	var pane := box(glass, "Pane", Vector3(0.02, 2.6, 4.9), Vector3(0, 1.4, 0), "glass", 0.0005)
	pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pane.material_override = pane.material_override.duplicate()     # no mirror: the ceiling lights would bloom in it
	pane.material_override.metallic = 0.0
	pane.material_override.roughness = 0.5
	pane.material_override.metallic_specular = 0.1
	solid(glass, Vector3(0.14, 2.8, 5.0), Vector3(0, 1.4, 0))
	# the real room: grid painted on the floor
	for i in 5:
		box(r, "Line", Vector3(0.012, 0.004, 4.2), Vector3(4.9 + i * 0.8, 0.002, cz), "black", 0.0005)
	for i in 5:
		box(r, "Line", Vector3(2.4, 0.004, 0.012), Vector3(6.1, 0.002, cz - 2.1 + i * 1.05), "black", 0.0005)
	box(r, "Window", Vector3(0.04, 1.3, 1.6), Vector3(7.4, 1.5, cz), "plaster", 0.004)
	var rl := OmniLight3D.new()
	rl.light_color = Color(1.0, 0.88, 0.7)
	rl.omni_range = 6.5
	rl.light_energy = 0.35
	var room: Node3D = put(r, LayoutRoom.new(), "LayoutRoom", Vector3(0, 0, cz))
	put(room, rl, "RealLight", Vector3(6.0, 2.4, 0))
	# the table and the little house on it
	var table := group(r, "Table", Vector3(4.05, 0, cz))
	box(table, "Top", Vector3(0.74, 0.05, 1.8), Vector3(0, 0.76, 0), "wood", 0.008)
	for p in [[-0.3, -0.8], [0.3, -0.8], [-0.3, 0.8], [0.3, 0.8]]:
		box(table, "Leg", Vector3(0.06, 0.74, 0.06), Vector3(p[0], 0.37, p[1]), "wood", 0.005)
	solid(table, Vector3(0.78, 0.8, 1.8), Vector3(0, 0.4, 0))
	var house := group(r, "Dollhouse", Vector3(0, 0, cz))
	box(house, "Floor", Vector3(0.52, 0.02, 0.92), Vector3(4.00, 0.80, 0), "white", 0.004)
	box(house, "Back", Vector3(0.025, 0.24, 0.92), Vector3(4.275, 0.92, 0), "plaster", 0.003)
	for z in [-0.455, 0.455]:
		box(house, "Side", Vector3(0.52, 0.22, 0.025), Vector3(4.00, 0.91, z), "plaster", 0.003)
	box(house, "Window", Vector3(0.012, 0.09, 0.12), Vector3(4.26, 0.95, 0.15), "black", 0.002)
	for i in 5:
		box(house, "Line", Vector3(0.002, 0.003, 0.84), Vector3(3.76 + i * 0.16, 0.811, 0), "black", 0.0003)
	for i in 5:
		box(house, "Line", Vector3(0.48, 0.003, 0.002), Vector3(4.00, 0.811, -0.42 + i * 0.21), "black", 0.0003)
	solid(house, Vector3(0.55, 0.05, 0.95), Vector3(4.0, 0.81, 0))
	# the twelve cells, then the six pieces and their twins
	for c in LayoutPuzzle.columns():
		for rw in LayoutPuzzle.rows():
			var cell := Vector2i(c, rw)
			var pos := LayoutRoom.model_pos(cell)
			var slot: Node3D = interactive(room, LayoutSlot.new(), "Slot_%d_%d" % [c, rw], {"cell": cell}, Vector3(pos.x, 0.83, pos.z))
			solid(slot, Vector3(0.15, 0.03, 0.20), Vector3.ZERO)
	for id in LayoutPuzzle.pieces():
		var m: Node3D = interactive(room, LayoutPiece.new(), "M_" + id, {"id": id}, Vector3.ZERO)
		_doll(m, id, 0.2)
		var h: float = {"bed": 0.5, "wardrobe": 1.6, "table": 0.75, "chair": 0.9, "lamp": 1.1, "shelf": 1.3}[id]
		solid(m, Vector3(0.14, h * 0.2, 0.19), Vector3(0, h * 0.1, 0))
		if LayoutPuzzle.is_locked(id):
			rod(m, "Pin", Vector3(0, -0.01, 0), Vector3(0, 0.012, 0), 0.009, "brass", 8)
		_doll(group(room, "R_" + id), id, 1.0)
	# what is on the table besides the house
	var note: Node3D = interactive(r, Readable.new(), "DollNote", {"prompt": "Read the note", "clue": "note_dollhouse"}, Vector3(3.7, 0.79, cz - 0.7), 80)
	box(note, "Paper", Vector3(0.20, 0.004, 0.26), Vector3.ZERO, "white", 0.001)
	box(note, "Crayon", Vector3(0.012, 0.012, 0.09), Vector3(0.12, 0.01, 0.0), "raincoat", 0.002, Vector3(0, 40, 0))
	solid(note, Vector3(0.24, 0.05, 0.3), Vector3.ZERO)
	var mini: Node3D = interactive(r, Readable.new(), "MiniDoor", {"prompt": "Look at the tiny door", "clue": "evidence_miniature"}, Vector3(4.0, 0.79, cz + 0.68))
	for x in [-0.045, 0.045]:
		box(mini, "Frame", Vector3(0.012, 0.19, 0.03), Vector3(x, 0.095, 0), "steel_dark", 0.002)
	box(mini, "Frame", Vector3(0.10, 0.012, 0.03), Vector3(0, 0.196, 0), "steel_dark", 0.002)
	box(mini, "Leaf", Vector3(0.008, 0.18, 0.08), Vector3(-0.05, 0.095, -0.05), "steel", 0.002, Vector3(0, -80, 0))
	label(mini, "001", Vector3(0, 0.222, 0.0), Vector3(0, -90, 0), 0.03, Color(0.80, 0.78, 0.68), "barlow-condensed-latin-600-normal", false)
	lathe(mini, "Body", [Vector2(0.001, 0.0), Vector2(0.012, 0.0), Vector2(0.014, 0.05), Vector2(0.001, 0.07)], "white", Vector3(0, 0.0, 0), Vector3.ZERO, 8)
	mesh(mini, "Head", _ball(0.011), "white", Vector3(0, 0.082, 0))
	solid(mini, Vector3(0.12, 0.24, 0.12), Vector3(0, 0.11, 0))
	# the floor plan on the south wall, drawn the way it looked through the glass
	var plan: Node3D = interactive(r, Readable.new(), "FloorPlan", {"prompt": "Read the floor plan", "clue": "floor_plan"}, Vector3(3.2, 1.45, cz + 2.48), 180)
	box(plan, "Sheet", Vector3(0.74, 0.58, 0.01), Vector3.ZERO, "white", 0.003)
	for c in 4:
		for rw in 3:
			var here := ""
			for id in LayoutPuzzle.pieces():
				if LayoutPuzzle.target(id) == Vector2i(c, rw):
					here = id[0].to_upper()
			var cell_x := -0.255 + c * 0.17
			var cell_y := -0.17 + rw * 0.17          # row 0 is nearest, drawn at the bottom
			box(plan, "Cell", Vector3(0.15, 0.15, 0.004), Vector3(cell_x, cell_y, 0.007), "steel_dark" if here != "" else "plastic", 0.002)
			if here != "":
				label(plan, here, Vector3(cell_x, cell_y, 0.011), Vector3.ZERO, 0.11, Color(0.92, 0.9, 0.82), "barlow-condensed-latin-600-normal", false)
	solid(plan, Vector3(0.8, 0.64, 0.06), Vector3.ZERO)
	# the pale wall, and the figure who stands behind the glass once the house is right
	var panel := group(room, "Panel", Vector3(3.25, 0, -2.6))
	box(panel, "Sheet", Vector3(1.76, 2.34, 0.05), Vector3(0, 1.17, 0), "white", 0.002)
	solid(panel, Vector3(1.76, 2.34, 0.06), Vector3(0, 1.17, 0))
	_stranger(room, Vector3(5.1, 0, -2.2), "Figure", -90)
	_alcove_north(r, 3.25, cz - 2.6, false)
	fixture(r, "Light", Vector3(3.0, 2.79, cz), 90, "steady", 0.9, false, 6.0)
	var glow := OmniLight3D.new()
	glow.light_color = Color(1.0, 0.86, 0.66)
	glow.omni_range = 5.0
	glow.light_energy = 0.5
	put(r, glow, "Glow", Vector3(3.0, 2.2, cz))

## One piece of furniture, `s` times its real size. Front faces -x. `at` stands on the floor, centred on its cell.
func _doll(at: Node3D, id: String, s: float) -> void:
	var b := func(n: String, size: Vector3, pos: Vector3, material: String) -> void:
		box(at, n, size * s, pos * s, material, 0.01 * s)
	match id:
		"bed":
			b.call("Frame", Vector3(0.62, 0.12, 0.9), Vector3(0, 0.2, 0), "wood")
			b.call("Mattress", Vector3(0.58, 0.10, 0.84), Vector3(0, 0.31, 0), "white")
			b.call("Blanket", Vector3(0.40, 0.04, 0.86), Vector3(-0.08, 0.38, 0), "orange")
			b.call("Pillow", Vector3(0.16, 0.06, 0.34), Vector3(0.22, 0.39, 0), "white")
			b.call("Head", Vector3(0.04, 0.50, 0.9), Vector3(0.31, 0.25, 0), "wood")
			for p in [[-0.28, -0.42], [-0.28, 0.42]]:
				b.call("Leg", Vector3(0.05, 0.16, 0.05), Vector3(p[0], 0.08, p[1]), "wood")
		"wardrobe":
			b.call("Body", Vector3(0.56, 1.6, 0.9), Vector3(0, 0.8, 0), "leather")
			b.call("Seam", Vector3(0.012, 1.5, 0.012), Vector3(-0.285, 0.8, 0), "black")
			for z in [-0.06, 0.06]:
				b.call("Knob", Vector3(0.03, 0.03, 0.03), Vector3(-0.30, 0.8, z * 1.2), "brass")
			b.call("Crown", Vector3(0.6, 0.06, 0.94), Vector3(0, 1.63, 0), "leather")
		"table":
			b.call("Top", Vector3(0.62, 0.05, 0.86), Vector3(0, 0.72, 0), "wood")
			for p in [[-0.26, -0.37], [0.26, -0.37], [-0.26, 0.37], [0.26, 0.37]]:
				b.call("Leg", Vector3(0.05, 0.70, 0.05), Vector3(p[0], 0.35, p[1]), "wood")
		"chair":
			b.call("Seat", Vector3(0.42, 0.04, 0.42), Vector3(0, 0.45, 0), "plastic")
			b.call("Back", Vector3(0.04, 0.45, 0.42), Vector3(0.19, 0.69, 0), "plastic")
			for p in [[-0.18, -0.18], [-0.18, 0.18], [0.18, -0.18], [0.18, 0.18]]:
				b.call("Leg", Vector3(0.04, 0.44, 0.04), Vector3(p[0], 0.22, p[1]), "plastic")
		"lamp":
			b.call("Base", Vector3(0.26, 0.04, 0.26), Vector3(0, 0.02, 0), "brass")
			b.call("Pole", Vector3(0.035, 0.9, 0.035), Vector3(0, 0.5, 0), "brass")
			lathe(at, "Shade", [Vector2(0.10 * s, 0.0), Vector2(0.20 * s, 0.0), Vector2(0.20 * s, 0.002 * s), Vector2(0.10 * s, 0.30 * s), Vector2(0.09 * s, 0.30 * s)], "white", Vector3(0, 0.82 * s, 0), Vector3.ZERO, 16)
		"shelf":
			b.call("SideA", Vector3(0.32, 1.3, 0.03), Vector3(0, 0.65, -0.39), "locker")
			b.call("SideB", Vector3(0.32, 1.3, 0.03), Vector3(0, 0.65, 0.39), "locker")
			b.call("Back", Vector3(0.02, 1.3, 0.8), Vector3(0.15, 0.65, 0), "locker")
			for y in [0.05, 0.4, 0.75, 1.1, 1.29]:
				b.call("Board", Vector3(0.32, 0.03, 0.8), Vector3(0, y, 0), "locker")
			for k in 5:
				b.call("Book", Vector3(0.18, 0.24, 0.05), Vector3(0.02, 0.54, -0.28 + k * 0.1), ["orange", "white", "black", "leather", "orange"][k])

## A small white room off the north wall, with the way out in it.
func _alcove_north(r: Node3D, cx: float, wz: float, with_exit := true) -> void:
	slab(r, "Floor", cx - 1.4, cx + 1.4, wz - 2.5, wz, 0, "white_void")
	box(r, "Back", Vector3(2.8, 3, 0.1), Vector3(cx, 1.5, wz - 2.5), "white_void")
	for x in [cx - 1.4, cx + 1.4]:
		box(r, "Side", Vector3(0.1, 3, 2.5), Vector3(x, 1.5, wz - 1.25), "white_void")
		solid(r, Vector3(0.1, 3, 2.5), Vector3(x, 1.5, wz - 1.25))
	box(r, "Top", Vector3(2.8, 0.1, 2.5), Vector3(cx, 2.85, wz - 1.25), "white_void")
	solid(r, Vector3(2.8, 3, 0.1), Vector3(cx, 1.5, wz - 2.5))
	var light := SpotLight3D.new()
	light.light_color = Color(1, 0.96, 0.88)
	light.light_energy = 14.0
	light.spot_range = 9.0
	light.spot_angle = 48.0
	light.shadow_enabled = true
	put(r, light, "Spill", Vector3(cx, 1.4, wz - 2.3), Vector3(0, 180, 0))
	if not with_exit:
		return
	var exit := Area3D.new()
	put(root, exit, "Exit", Vector3(cx, 1.2, wz - 1.4))
	var s := CollisionShape3D.new()
	s.shape = BoxShape3D.new()
	s.shape.size = Vector3(2.4, 2.4, 1.2)
	put(exit, s, "Shape")

# --- Door 011: Visitor --------------------------------------------------------------------------
## The reception on the day the facility opened: sunlight through tall windows, plants, a cut ribbon,
## a desk with a box of badges and the visitor book, and a turnstile in a glass barrier.
## Past the turnstile the memory ends in white light, in an alcove off the west wall.
func _room_reception(r: Node3D) -> void:
	var cz := -45.0
	slab(r, "Floor", -7.4, -1.8, cz - 2.5, cz + 2.5, 0, "floor_world")
	slab(r, "Ceiling", -7.4, -1.8, cz - 2.5, cz + 2.5, 2.8, "white", false)     # new: nothing has leaked yet
	wall(r, 0, cz + 2.6, -7.6, -1.7, 2.8)
	wall(r, 0, cz - 2.6, -7.6, -1.7, 2.8)
	wall(r, 2, -7.5, cz - 2.7, cz + 2.7, 2.8, [[cz, 1.38, 2.28]])
	var room: Node3D = put(r, ReceptionRoom.new(), "ReceptionRoom", Vector3(-4.6, 0, cz))
	# tall windows in the north wall, with the day behind them
	var day: StandardMaterial3D = mat("white_void").duplicate()
	day.emission_energy_multiplier = 2.2
	for x in [-5.0, -3.9, -2.8]:
		var w := box(r, "Window", Vector3(0.9, 2.0, 0.02), Vector3(x, 1.4, cz - 2.49), "white_void", 0.001)
		w.material_override = day
		_unshadowed(w)
		for e in [[0, 1.02, 0.94, 0.05], [0, -1.02, 0.94, 0.05], [-0.47, 0, 0.05, 2.08], [0.47, 0, 0.05, 2.08], [0, 0.25, 0.9, 0.03]]:
			box(r, "Mullion", Vector3(e[2], e[3], 0.05), Vector3(x + e[0], 1.4 + e[1], cz - 2.47), "steel_dark", 0.004)
	var sun := SpotLight3D.new()
	sun.light_color = Color(1.0, 0.96, 0.9)
	sun.spot_range = 9.0
	sun.spot_angle = 55.0
	sun.spot_attenuation = 0.6
	sun.shadow_enabled = true
	put(room, sun, "Sun", Vector3(0.7, 2.5, -2.3), Vector3(-38, 180, 0))
	var amb: RoomAmbience = put(room, RoomAmbience.new(), "Ambience")
	amb.sound = "reception"
	amb.inside = AABB(Vector3(-7.4, 0.0, cz - 2.5), Vector3(5.6, 3.0, 5.0))
	# the reception desk against the south wall, with the badges and the book on it
	var desk := group(r, "Desk", Vector3(-4.3, 0, cz + 2.0))
	box(desk, "Front", Vector3(2.0, 1.04, 0.5), Vector3(0, 0.52, 0), "wood", 0.01)
	box(desk, "Top", Vector3(2.1, 0.04, 0.62), Vector3(0, 1.06, -0.02), "white", 0.006)
	box(desk, "Kick", Vector3(2.0, 0.1, 0.02), Vector3(0, 0.05, -0.26), "rubber", 0.004)
	solid(desk, Vector3(2.1, 1.08, 0.62), Vector3(0, 0.54, -0.02))
	box(desk, "BadgeBox", Vector3(0.26, 0.05, 0.18), Vector3(0.6, 1.105, -0.05), "white", 0.006)
	for k in 4:
		box(desk, "Badge", Vector3(0.07, 0.003, 0.1), Vector3(0.52 + k * 0.05, 1.133, -0.06 + (k % 2) * 0.02), "white", 0.001, Vector3(0, k * 9 - 12, 0))
	var badge: Node3D = interactive(r, Pickup.new(), "VisitorBadge", {"prompt": "Take a visitor badge", "item": "visitor_badge", "thought": "VISITOR. LEVEL 1 ONLY. In the bottom of the box is a smaller one, on a child's clip."}, Vector3(-3.55, 1.14, cz + 1.84), 15)
	box(badge, "Card", Vector3(0.07, 0.004, 0.1), Vector3.ZERO, "white", 0.001)
	box(badge, "Stripe", Vector3(0.07, 0.005, 0.02), Vector3(0, 0.0005, -0.035), "steel_dark", 0.001)
	box(badge, "Clip", Vector3(0.02, 0.006, 0.03), Vector3(0, 0.002, -0.055), "chrome", 0.002)
	solid(badge, Vector3(0.24, 0.1, 0.22), Vector3(0, 0.03, 0))
	var book: Node3D = interactive(r, VisitorBook.new(), "VisitorBook", {}, Vector3(-4.5, 1.08, cz + 1.9), 180)
	for s in [-1.0, 1.0]:
		box(book, "Page", Vector3(0.22, 0.012, 0.3), Vector3(s * 0.112, 0.008, 0), "white", 0.003, Vector3(0, 0, -s * 3))
		for k in 7:
			box(book, "Line", Vector3(0.18, 0.001, 0.003), Vector3(s * 0.112, 0.0155, -0.11 + k * 0.035), "steel_dark", 0.0002)
	box(book, "Spine", Vector3(0.02, 0.016, 0.3), Vector3(0, 0.004, 0), "leather", 0.003)
	var letters := group(book, "Letters", Vector3(-0.112, 0.0175, -0.075))
	letters.rotation_degrees = Vector3(-90, 0, 0)
	_glyphs(letters, "MARA", Vector3.ZERO, 0.03)
	rod(book, "Pen", Vector3(0.05, 0.02, 0.06), Vector3(0.19, 0.02, 0.1), 0.004, "black", 6)
	solid(book, Vector3(0.5, 0.08, 0.36), Vector3(0, 0.02, 0))
	label(r, "WELCOME", Vector3(-4.3, 2.15, cz + 2.48), Vector3(0, 180, 0), 0.24, Color(0.82, 0.8, 0.72))
	# the directory on the corridor wall, with one name prised off
	var dir: Node3D = interactive(r, Inspect.new(), "Directory", {"prompt": "Read the directory", "text": "LEVEL 1. LABORATORIES 001 TO 100. Under DIRECTOR, the letters have been prised off. Only the screw holes are left."}, Vector3(-1.80, 1.5, cz + 1.5), -90)
	box(dir, "Board", Vector3(0.9, 0.62, 0.02), Vector3(0, 0, 0.01), "black", 0.004)
	label(dir, "LEVEL 1", Vector3(0, 0.2, 0.022), Vector3.ZERO, 0.09, Color(0.85, 0.84, 0.78))
	label(dir, "LABORATORIES   001 - 100", Vector3(0, 0.03, 0.022), Vector3.ZERO, 0.06, Color(0.85, 0.84, 0.78))
	label(dir, "DIRECTOR", Vector3(-0.22, -0.13, 0.022), Vector3.ZERO, 0.06, Color(0.85, 0.84, 0.78))
	for k in 5:
		lathe(dir, "Hole", [Vector2(0.004, 0), Vector2(0.001, 0.002)], "chrome", Vector3(0.04 + k * 0.06, -0.13, 0.022), Vector3(90, 0, 0), 6)
	solid(dir, Vector3(0.9, 0.62, 0.06), Vector3(0, 0, 0.02))
	# the glass barrier and the turnstile in its gap
	var gx := -5.8
	for span in [[cz - 2.5, cz - 0.5], [cz + 0.5, cz + 2.5]]:
		var mid: float = (span[0] + span[1]) * 0.5
		var long: float = span[1] - span[0]
		var pane := box(r, "Pane", Vector3(0.02, 0.9, long - 0.06), Vector3(gx, 0.6, mid), "glass", 0.0005)
		_unshadowed(pane)
		box(r, "Rail", Vector3(0.06, 0.05, long), Vector3(gx, 1.08, mid), "steel_dark", 0.006)
		for zz in [span[0] + 0.03, span[1] - 0.03]:
			box(r, "Post", Vector3(0.06, 1.1, 0.06), Vector3(gx, 0.55, zz), "steel_dark", 0.006)
		solid(r, Vector3(0.1, 1.2, long), Vector3(gx, 0.6, mid))
	var ts: Node3D = interactive(r, Turnstile.new(), "Turnstile", {}, Vector3(gx, 0, cz))
	box(ts, "Cabinet", Vector3(0.5, 1.0, 0.22), Vector3(0, 0.5, 0.4), "steel", 0.012)
	box(ts, "CabinetTop", Vector3(0.52, 0.03, 0.24), Vector3(0, 1.015, 0.4), "black", 0.006)
	box(ts, "Reader", Vector3(0.12, 0.03, 0.09), Vector3(0.12, 1.04, 0.4), "emergency", 0.006)
	var pivot := group(ts, "Pivot", Vector3(0, 0.88, 0.29))
	rod(pivot, "Arm", Vector3(0, 0, 0), Vector3(0, 0, -0.76), 0.022, "chrome", 12)
	mesh(pivot, "Hub", _ball(0.045), "steel_dark", Vector3.ZERO)
	solid(ts, Vector3(0.5, 1.0, 0.22), Vector3(0, 0.5, 0.4))
	var blocker := solid(ts, Vector3(0.12, 1.2, 0.78), Vector3(0, 0.6, -0.1))
	blocker.name = "Blocker"
	# opening day: plants, and the ribbon on the floor where it was cut
	for p in [[-2.3, cz - 2.1], [-5.4, cz - 2.1], [-6.9, cz + 2.1]]:
		var pot := group(r, "Plant", Vector3(p[0], 0, p[1]))
		lathe(pot, "Pot", [Vector2(0.001, 0), Vector2(0.16, 0), Vector2(0.2, 0.42), Vector2(0.18, 0.44), Vector2(0.001, 0.42)], "white", Vector3.ZERO, Vector3.ZERO, 18)
		for k in 7:
			var a := TAU * k / 7.0
			var leaf := mesh(pot, "Leaf", _ball(0.13), "kelp", Vector3(cos(a) * 0.13, 0.68 + (k % 3) * 0.14, sin(a) * 0.13))
			leaf.scale = Vector3(0.6, 1.6, 0.35)
			leaf.rotation_degrees = Vector3(cos(a) * 28, -rad_to_deg(a), sin(a) * 28)
		solid(pot, Vector3(0.4, 1.1, 0.4), Vector3(0, 0.55, 0))
	for c in [[gx + 0.45, cz - 0.3, 25.0], [gx + 0.7, cz + 0.45, -40.0]]:
		box(r, "Ribbon", Vector3(0.5, 0.003, 0.05), Vector3(c[0], 0.003, c[1]), "orange", 0.001, Vector3(0, c[2], 0))
	fixture(r, "Light", Vector3(-4.6, 2.79, cz), 90, "steady", 0.8, false, 6.0)
	_alcove_west(r, -7.5, cz, false)

# --- Door 012: Pairs ----------------------------------------------------------------------------
## A corner of the staff canteen at lunchtime: a table with twelve cards she drew, two chairs (one with a cushion),
## other tables with their chairs up, and a menu board. When every pair is up, the pale wall in the east wall sinks.
func _room_canteen(r: Node3D) -> void:
	var cz := -45.0
	slab(r, "Floor", 1.8, 7.4, cz - 2.5, cz + 2.5, 0, "floor_world")
	slab(r, "Ceiling", 1.8, 7.4, cz - 2.5, cz + 2.5, 2.8, "ceiling_world", false)
	wall(r, 0, cz + 2.6, 1.7, 7.6, 2.8)
	wall(r, 0, cz - 2.6, 1.7, 7.6, 2.8)
	wall(r, 2, 7.5, cz - 2.7, cz + 2.7, 2.8, [[cz, 1.7, 2.3]])
	var room: Node3D = put(r, PairsRoom.new(), "PairsRoom", Vector3(4.8, 0, cz))
	# the table, and the twelve cards on it
	var table := group(r, "Table", Vector3(4.8, 0, cz))
	box(table, "Top", Vector3(1.1, 0.04, 1.6), Vector3(0, PairsRoom.TABLE_Y - 0.02, 0), "white", 0.008)
	for p in [[-0.48, -0.72], [0.48, -0.72], [-0.48, 0.72], [0.48, 0.72]]:
		rod(table, "Leg", Vector3(p[0], 0, p[1]), Vector3(p[0], PairsRoom.TABLE_Y - 0.04, p[1]), 0.022, "chrome", 10)
	solid(table, Vector3(1.1, PairsRoom.TABLE_Y, 1.6), Vector3(0, PairsRoom.TABLE_Y * 0.5, 0))
	var back := "card_back"
	var down := Basis(Vector3(0, 0, 1), Vector3(-1, 0, 0), Vector3(0, -1, 0))     # face down, its top towards the player, so it reads upright once turned
	for i in PairsPuzzle.count():
		var c: Node3D = interactive(room, PairsCard.new(), "Card_%d" % i, {"index": i}, PairsRoom.card_pos(i) + Vector3(0, 0.004, 0))
		var pivot := group(c, "Pivot")
		box(pivot, "Card", Vector3(0.24, 0.004, 0.30), Vector3.ZERO, "white", 0.001)
		var top := sheet(pivot, "Back", back, Vector2(0.235, 0.295), Vector3.ZERO, Vector3.ZERO)
		top.transform = Transform3D(Basis(Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0)), Vector3(0, 0.0025, 0))
		var face := sheet(pivot, "Face", "card_" + PairsPuzzle.picture(i), Vector2(0.235, 0.295), Vector3.ZERO, Vector3.ZERO)
		face.transform = Transform3D(down, Vector3(0, -0.0025, 0))
		for m in [top, face]:
			_unshadowed(m)
		solid(c, Vector3(0.26, 0.03, 0.32), Vector3(0, 0.012, 0))
	# her chair with a cushion, and his
	for ch in [[4.8, cz + 1.05, 180.0, true], [4.8, cz - 1.05, 0.0, false]]:
		_party_chair(r, Vector3(ch[0], 0, ch[1]), ch[2])
		if ch[3]:
			box(r, "Cushion", Vector3(0.38, 0.12, 0.38), Vector3(ch[0], 0.53, ch[1]), "orange", 0.04)
	# the rest of the canteen: tables with their chairs up, a menu, a tray rack
	for t in [[6.6, cz - 1.6], [6.6, cz + 1.6]]:
		var o := group(r, "OtherTable", Vector3(t[0], 0, t[1]))
		box(o, "Top", Vector3(0.9, 0.04, 1.2), Vector3(0, 0.76, 0), "white", 0.008)
		for p in [[-0.38, -0.52], [0.38, -0.52], [-0.38, 0.52], [0.38, 0.52]]:
			rod(o, "Leg", Vector3(p[0], 0, p[1]), Vector3(p[0], 0.74, p[1]), 0.02, "chrome", 8)
		for k in [-0.3, 0.3]:
			var up_chair := group(o, "ChairUp", Vector3(0, 0.78, k))
			box(up_chair, "Seat", Vector3(0.4, 0.04, 0.4), Vector3(0, 0.02, 0), "plastic", 0.006)
			for p in [[-0.17, -0.17], [-0.17, 0.17], [0.17, -0.17], [0.17, 0.17]]:
				rod(up_chair, "Leg", Vector3(p[0], 0.04, p[1]), Vector3(p[0], 0.46, p[1]), 0.012, "chrome", 6)
		solid(o, Vector3(0.9, 1.3, 1.2), Vector3(0, 0.65, 0))
	var menu := group(r, "Menu", Vector3(4.2, 1.75, cz + 2.48), 180)
	box(menu, "Board", Vector3(1.2, 0.7, 0.02), Vector3.ZERO, "black", 0.004)
	label(menu, "TODAY", Vector3(0, 0.22, 0.012), Vector3.ZERO, 0.1, Color(0.85, 0.84, 0.78))
	label(menu, "SOUP   TOAST   JELLY", Vector3(0, 0.02, 0.012), Vector3.ZERO, 0.07, Color(0.85, 0.84, 0.78))
	label(menu, "CHILDREN EAT FREE", Vector3(0, -0.18, 0.012), Vector3.ZERO, 0.05, Color(0.7, 0.7, 0.66))
	var rack := group(r, "TrayRack", Vector3(2.4, 0, cz - 2.2))
	box(rack, "Frame", Vector3(0.5, 1.1, 0.36), Vector3(0, 0.55, 0), "steel", 0.01)
	for k in 6:
		box(rack, "Tray", Vector3(0.46, 0.015, 0.34), Vector3(0, 0.3 + k * 0.12, 0.01), "plastic", 0.004)
	solid(rack, Vector3(0.5, 1.1, 0.36), Vector3(0, 0.55, 0))
	# the pale wall in the east wall, onto the white room
	var panel := group(room, "Panel", Vector3(2.65, 0, 0))
	box(panel, "Sheet", Vector3(0.05, 2.3, 1.7), Vector3(0, 1.15, 0), "white", 0.002)
	solid(panel, Vector3(0.06, 2.3, 1.7), Vector3(0, 1.15, 0))
	fixture(r, "Light", Vector3(4.6, 2.79, cz), 90, "steady", 1.0, false, 6.5)
	var glow := OmniLight3D.new()
	glow.light_color = Color(1.0, 0.95, 0.88)
	glow.omni_range = 4.0
	glow.light_energy = 0.45
	put(r, glow, "Glow", Vector3(4.8, 2.0, cz))

# --- Door 014: Home for the Marble ---------------------------------------------------------------
## The workshop: a bench, with the marble board on it and four pads to tip it. Tools on a pegboard, offcuts, sawdust.
## Behind the east wall, a pale panel that sinks once the drawer is open (the prototype's way out).
func _room_workshop(r: Node3D) -> void:
	var cz := -51.2
	slab(r, "Floor", 1.8, 7.4, cz - 2.5, cz + 2.5, 0, "concrete_world")
	slab(r, "Ceiling", 1.8, 7.4, cz - 2.5, cz + 2.5, 2.8, "ceiling_world", false)
	wall(r, 0, cz + 2.6, 1.7, 7.6, 2.8)
	wall(r, 0, cz - 2.6, 1.7, 7.6, 2.8)
	wall(r, 2, 7.5, cz - 2.7, cz + 2.7, 2.8, [[cz, 1.7, 2.3]])
	var wall_panel: Node3D = put(r, PaleWall.new(), "WorkshopPanel", Vector3(7.46, 0, cz))
	wall_panel.flag = TiltRoom.OPEN
	wall_panel.delay = 0.8
	box(wall_panel, "Sheet", Vector3(0.05, 2.3, 1.7), Vector3(0, 1.15, 0), "white", 0.002)
	solid(wall_panel, Vector3(0.06, 2.3, 1.7), Vector3(0, 1.15, 0))
	# the bench
	var bx := 5.45
	var bench := group(r, "Bench", Vector3(bx, 0, cz))
	box(bench, "Top", Vector3(1.5, 0.05, 2.6), Vector3(0, 0.875, 0), "wood", 0.008)
	box(bench, "Apron", Vector3(1.4, 0.2, 2.5), Vector3(0, 0.75, 0), "wood", 0.008)
	for p in [[-0.65, -1.2], [-0.65, 1.2], [0.65, -1.2], [0.65, 1.2]]:
		box(bench, "Leg", Vector3(0.09, 0.65, 0.09), Vector3(p[0], 0.325, p[1]), "wood", 0.006)
	box(bench, "Shelf", Vector3(1.3, 0.03, 2.4), Vector3(0, 0.18, 0), "wood", 0.006)
	solid(bench, Vector3(1.45, 0.9, 2.6), Vector3(0.025, 0.45, 0))      # starts at the apron, so the drawer and the carving can be pointed at
	# the vice, a pencil, a tin of nails and sawdust: a bench someone worked at
	box(bench, "Vice", Vector3(0.14, 0.12, 0.2), Vector3(0.45, 0.96, -1.05), "steel_dark", 0.01)
	rod(bench, "VicePin", Vector3(0.45, 0.99, -1.15), Vector3(0.45, 0.99, -1.4), 0.012, "steel_dark", 8)
	lathe(bench, "Tin", [Vector2(0.001, 0), Vector2(0.06, 0), Vector2(0.065, 0.08), Vector2(0.001, 0.08)], "steel", Vector3(0.1, 0.9, 1.05))
	rod(bench, "Pencil", Vector3(-0.3, 0.915, 0.75), Vector3(-0.1, 0.915, 0.9), 0.006, "orange", 6)
	box(bench, "Sawdust", Vector3(0.5, 0.004, 0.4), Vector3(0.3, 0.902, -0.4), "plastic", 0.001, Vector3(0, 20, 0))
	# the room node stands at the middle of the board
	var room: Node3D = put(r, TiltRoom.new(), "TiltRoom", Vector3(bx + 0.05, 0.99, cz))
	var board := group(room, "Board")
	box(board, "Base", Vector3(0.66, 0.03, 0.66), Vector3(0, -0.015, 0), "wood", 0.004)
	for e in [[0.0, -0.3, 0.66, 0.03], [0.0, 0.3, 0.66, 0.03], [-0.3, 0.0, 0.03, 0.57], [0.3, 0.0, 0.03, 0.57]]:
		box(board, "Rim", Vector3(e[2], 0.04, e[3]), Vector3(e[0], 0.02, e[1]), "wood", 0.004)
	box(room, "Stand", Vector3(0.3, 0.06, 0.3), Vector3(0, -0.06, 0), "steel_dark", 0.004)
	var hole_at := TiltRoom.cell_pos(TiltPuzzle.hole())
	var hole := mesh(board, "Hole", CylinderMesh.new(), "void", hole_at + Vector3(0, 0.003, 0))
	hole.mesh.top_radius = 0.032
	hole.mesh.bottom_radius = 0.032
	hole.mesh.height = 0.002
	mesh(board, "HoleRing", _torus(0.032, 0.038), "raincoat", hole_at + Vector3(0, 0.003, 0))
	for c in TiltPuzzle.pegs():
		var pp := TiltRoom.cell_pos(c)
		rod(board, "Peg", pp, pp + Vector3(0, 0.05, 0), 0.02, "brass", 12)
	# her crayon, lying on the board beside the hole: HOME
	var crayon := group(board, "Crayon", TiltRoom.cell_pos(TiltPuzzle.hole() + Vector2i(0, -1)) + Vector3(0, 0.0035, 0))
	crayon.rotation_degrees = Vector3(-90, -90, 0)
	_glyphs(crayon, "HOME", Vector3.ZERO, 0.04)
	mesh(board, "Marble", _ball(TiltRoom.R), "raincoat", Vector3(0, TiltRoom.R, 0))
	# the pads: left, up, down, right, and a reset a little apart
	var pads := {"left": [-0.45, 0.0], "up": [-0.15, 0.0], "down": [0.15, 0.0], "right": [0.45, 0.0], "reset": [0.95, 0.0]}
	var yaws := {"up": 0.0, "down": 180.0, "left": 90.0, "right": -90.0}
	for k in pads:
		var pad: Node3D = interactive(room, TiltButton.new(), "Pad_" + k, {"dir": k}, Vector3(-0.5, -0.07, pads[k][0]))
		box(pad, "Pad", Vector3(0.14, 0.04, 0.2) if k != "reset" else Vector3(0.1, 0.04, 0.16), Vector3.ZERO, "steel_dark" if k != "reset" else "orange", 0.008)
		solid(pad, Vector3(0.16, 0.08, 0.22), Vector3(0, 0.01, 0))
		if k == "reset":
			label(pad, "RESET", Vector3(0, 0.0215, 0), Vector3(-90, -90, 0), 0.03, Color(0.95, 0.9, 0.8), "barlow-condensed-latin-600-normal", false)
		else:
			var dirn := group(pad, "Arrow", Vector3(0, 0.03, 0), yaws[k])
			var cone := CylinderMesh.new()
			cone.top_radius = 0.0
			cone.bottom_radius = 0.035
			cone.height = 0.1
			cone.radial_segments = 12
			mesh(dirn, "Cone", cone, "white", Vector3.ZERO, Vector3(0, 0, -90))
	# the little drawer in the bench, with the marble's tray
	var drawer := group(room, "Drawer", Vector3(-0.77, -0.23, 0))
	box(drawer, "Front", Vector3(0.04, 0.14, 0.5), Vector3.ZERO, "wood", 0.006)
	rod(drawer, "Knob", Vector3(-0.02, 0, 0), Vector3(-0.06, 0, 0), 0.016, "brass", 10)
	box(drawer, "Tray", Vector3(0.34, 0.02, 0.46), Vector3(0.19, -0.06, 0), "wood", 0.004)
	for z in [-0.23, 0.23]:
		box(drawer, "Side", Vector3(0.34, 0.06, 0.02), Vector3(0.19, -0.03, z), "wood", 0.004)
	var gift := Pickup.new()
	var pick: Node3D = interactive(drawer, gift, "Marble", {"item": "yellow_marble", "prompt": "Take the marble", "thought": "Yellow all the way through. It is heavier than it looks."}, Vector3(0.19, -0.04, 0))
	mesh(pick, "Glass", _ball(TiltRoom.R), "raincoat", Vector3(0, 0.02, 0))
	solid(pick, Vector3(0.1, 0.08, 0.1), Vector3(0, 0.02, 0))
	# the carving on the bench's apron, beside the drawer
	var carve := interactive(room, TiltCarving.new(), "Carving", {}, Vector3(-0.753, -0.24, 0.85))
	box(carve, "Sanded", Vector3(0.006, 0.07, 0.3), Vector3(0, 0, 0), "plaster", 0.001)
	label(carve, "FOR M.", Vector3(-0.004, 0.015, 0), Vector3(0, -90, 0), 0.03, Color(0.16, 0.09, 0.04), "caveat-latin-500-normal", false)
	solid(carve, Vector3(0.08, 0.12, 0.34), Vector3(0, 0, 0))
	# the rest of the workshop: a pegboard of tools, a shelf of jars, offcuts, a stool, sawdust on the floor
	var pegboard := group(r, "Pegboard", Vector3(7.4, 1.5, cz + 1.6), -90)
	box(pegboard, "Board", Vector3(1.6, 1.1, 0.03), Vector3.ZERO, "wood", 0.004)
	rod(pegboard, "Saw", Vector3(-0.5, 0.3, 0.03), Vector3(-0.5, -0.3, 0.03), 0.012, "steel", 6)
	box(pegboard, "SawBlade", Vector3(0.05, 0.5, 0.004), Vector3(-0.5, -0.05, 0.034), "steel", 0.001)
	rod(pegboard, "HammerShaft", Vector3(-0.1, 0.35, 0.03), Vector3(-0.1, -0.15, 0.03), 0.012, "wood", 6)
	box(pegboard, "HammerHead", Vector3(0.16, 0.06, 0.04), Vector3(-0.1, 0.34, 0.035), "steel_dark", 0.004)
	for k in 3:
		rod(pegboard, "Chisel", Vector3(0.25 + k * 0.12, 0.3, 0.03), Vector3(0.25 + k * 0.12, -0.1, 0.03), 0.01, "steel", 6)
	var shelf := group(r, "JarShelf", Vector3(4.0, 1.6, cz - 2.45))
	box(shelf, "Plank", Vector3(1.4, 0.03, 0.22), Vector3.ZERO, "wood", 0.004)
	for k in 5:
		lathe(shelf, "Jar", [Vector2(0.001, 0), Vector2(0.05, 0), Vector2(0.052, 0.14), Vector2(0.001, 0.14)], "steel_dark", Vector3(-0.5 + k * 0.25, 0.015, 0))
	for o in [[2.6, cz - 1.7, 15.0], [3.1, cz + 1.9, -25.0], [6.9, cz - 2.0, 40.0]]:
		box(r, "Offcut", Vector3(0.5, 0.05, 0.12), Vector3(o[0], 0.025, o[1]), "wood", 0.004, Vector3(0, o[2], 0))
	box(r, "Offcut", Vector3(0.3, 0.05, 0.12), Vector3(2.9, 0.075, cz - 1.75), "wood", 0.004, Vector3(0, 70, 0))
	for sdust in [[3.8, cz + 0.4, 0.9, 0.7], [4.4, cz - 0.8, 0.6, 0.5]]:
		box(r, "Sawdust", Vector3(sdust[2], 0.003, sdust[3]), Vector3(sdust[0], 0.0015, sdust[1]), "plastic", 0.001, Vector3(0, sdust[0] * 40, 0))
	var stool := group(r, "Stool", Vector3(3.4, 0, cz + 1.4))
	box(stool, "Seat", Vector3(0.34, 0.04, 0.34), Vector3(0, 0.6, 0), "wood", 0.006)
	for p in [[-0.13, -0.13], [-0.13, 0.13], [0.13, -0.13], [0.13, 0.13]]:
		rod(stool, "Leg", Vector3(p[0], 0, p[1]), Vector3(p[0] * 1.3, 0.6, p[1] * 1.3), 0.018, "wood", 8)
	solid(stool, Vector3(0.36, 0.65, 0.36), Vector3(0, 0.33, 0))
	fixture(r, "Light", Vector3(4.6, 2.79, cz), 90, "steady", 1.0, false, 6.5)
	var glow := OmniLight3D.new()
	glow.light_color = Color(1.0, 0.92, 0.8)
	glow.omni_range = 4.0
	glow.light_energy = 0.5
	put(r, glow, "Glow", Vector3(4.8, 2.0, cz))

# --- Door 015: Planets in a Row -----------------------------------------------------------------
## The director's office by day: bookshelves, a desk with the brass orrery on it and three cranks, and a child's drawing of
## three planets in a row on the west wall. Beside it, a pale panel that sinks once the drawer is open (the prototype's way out).
func _room_orrery(r: Node3D) -> void:
	var cz := -57.4
	slab(r, "Floor", -7.4, -1.8, cz - 2.5, cz + 2.5, 0, "wood_world")
	slab(r, "Ceiling", -7.4, -1.8, cz - 2.5, cz + 2.5, 2.8, "ceiling_world", false)
	wall(r, 0, cz + 2.6, -7.6, -1.7, 2.8)
	wall(r, 0, cz - 2.6, -7.6, -1.7, 2.8)
	wall(r, 2, -7.5, cz - 2.7, cz + 2.7, 2.8, [[cz, 1.7, 2.3]])
	var wall_panel: Node3D = put(r, PaleWall.new(), "OrreryPanel", Vector3(-7.46, 0, cz))
	wall_panel.flag = OrreryRoom.OPEN
	wall_panel.delay = 0.8
	box(wall_panel, "Sheet", Vector3(0.05, 2.3, 1.7), Vector3(0, 1.15, 0), "white", 0.002)
	solid(wall_panel, Vector3(0.06, 2.3, 1.7), Vector3(0, 1.15, 0))
	box(r, "Rug", Vector3(2.4, 0.012, 3.0), Vector3(-4.2, 0.006, cz), "fabric", 0.004)
	# the desk
	var desk := group(r, "Desk", Vector3(-4.6, 0, cz))
	box(desk, "Top", Vector3(1.3, 0.04, 1.9), Vector3(0, 0.74, 0), "wood", 0.008)
	box(desk, "Apron", Vector3(1.2, 0.14, 1.8), Vector3(0, 0.65, 0), "wood", 0.008)
	for p in [[-0.55, -0.85], [-0.55, 0.85], [0.55, -0.85], [0.55, 0.85]]:
		box(desk, "Leg", Vector3(0.08, 0.7, 0.08), Vector3(p[0], 0.35, p[1]), "wood", 0.006)
	solid(desk, Vector3(1.25, 0.78, 1.9), Vector3(-0.025, 0.39, 0))
	label(desk, "DIRECTOR", Vector3(0.62, 0.762, 0.78), Vector3(-90, 90, 0), 0.026, Color(0.25, 0.2, 0.12), "barlow-condensed-latin-600-normal", false)
	box(desk, "Plate", Vector3(0.12, 0.004, 0.32), Vector3(0.62, 0.762, 0.78), "brass", 0.001)
	for k in 3:
		box(desk, "Paper", Vector3(0.21, 0.003, 0.29), Vector3(-0.45, 0.762 + k * 0.003, -0.75 + k * 0.04), "white", 0.0005, Vector3(0, k * 17 - 10, 0))
	# the orrery. The node stands at the middle of its base, on the desk top.
	var room: Node3D = put(r, OrreryRoom.new(), "OrreryRoom", Vector3(-4.85, 0.76, cz))
	lathe(room, "Base", [Vector2(0.001, 0.0), Vector2(0.34, 0.0), Vector2(0.34, 0.025), Vector2(0.3, 0.04), Vector2(0.001, 0.04)], "brass", Vector3.ZERO, Vector3.ZERO, 32)
	mesh(room, "Sun", _ball(0.035), "brass", Vector3(0, 0.075, 0))
	# the row and the star: a thin brass line out to a small star, towards the left of the desk
	box(room, "Row", Vector3(0.012, 0.004, 0.27), Vector3(0, 0.042, 0.17), "steel", 0.001)
	for rot in [0.0, 45.0]:
		box(room, "Star", Vector3(0.05, 0.006, 0.012), Vector3(0, 0.044, 0.315), "star", 0.001, Vector3(0, rot, 0))
		box(room, "Star", Vector3(0.012, 0.006, 0.05), Vector3(0, 0.044, 0.315), "star", 0.001, Vector3(0, rot, 0))
	var sizes := [0.02, 0.028, 0.038]
	var colours := ["chrome", "orange", "kelp"]
	var radii := [0.1, 0.19, 0.28]
	for i in 3:
		var rg := group(room, "Ring_%d" % i, Vector3(0, 0.05 + i * 0.022, 0))
		mesh(rg, "Hoop", _torus(radii[i] - 0.007, radii[i] + 0.007), "brass")
		rod(rg, "Spoke", Vector3(0, 0, 0.0), Vector3(0, 0, radii[i]), 0.004, "brass", 6)
		mesh(rg, "Planet", _ball(sizes[i]), colours[i], Vector3(0, sizes[i] * 0.4, radii[i]))
	rod(room, "Post", Vector3(0, 0.04, 0), Vector3(0, 0.07, 0), 0.008, "brass", 8)
	# the three cranks, each with a brass plate that says which two rings it turns
	var plates := ["INNER + MIDDLE", "MIDDLE + OUTER", "OUTER + INNER"]
	for i in 3:
		var z := (i - 1) * 0.5
		var cr: Node3D = interactive(room, OrreryCrank.new(), "Crank_%d" % i, {"index": i}, Vector3(0.58, 0.0, z))
		lathe(cr, "Foot", [Vector2(0.001, 0), Vector2(0.05, 0), Vector2(0.045, 0.03), Vector2(0.001, 0.03)], "brass")
		rod(cr, "Post", Vector3(0, 0.03, 0), Vector3(0, 0.11, 0), 0.012, "brass", 8)
		var arm := group(cr, "Arm", Vector3(0, 0.11, 0))
		rod(arm, "Lever", Vector3.ZERO, Vector3(0.11, 0, 0), 0.01, "brass", 8)
		mesh(arm, "Knob", _ball(0.03), "orange", Vector3(0.11, 0.0, 0))
		solid(cr, Vector3(0.28, 0.2, 0.28), Vector3(0, 0.08, 0))
		box(room, "Plate", Vector3(0.1, 0.005, 0.3), Vector3(0.8, 0.0025, z), "brass", 0.001)
		label(room, plates[i], Vector3(0.8, 0.0065, z), Vector3(-90, 90, 0), 0.026, Color(0.15, 0.1, 0.05), "barlow-condensed-latin-600-normal", false)
	# the drawer in the east face of the desk, with the card in it
	var drawer := group(room, "Drawer", Vector3(0.865 - 0.0, -0.12, 0))
	box(drawer, "Front", Vector3(0.03, 0.11, 0.5), Vector3.ZERO, "wood", 0.006)
	rod(drawer, "Knob", Vector3(0.015, 0, 0), Vector3(0.06, 0, 0), 0.016, "brass", 10)
	box(drawer, "Tray", Vector3(0.34, 0.02, 0.46), Vector3(-0.19, -0.045, 0), "wood", 0.004)
	for z in [-0.23, 0.23]:
		box(drawer, "Side", Vector3(0.34, 0.05, 0.02), Vector3(-0.19, -0.02, z), "wood", 0.004)
	var card: Node3D = interactive(drawer, Readable.new(), "Card", {"clue": "evidence_id_card", "prompt": "Look at the director's card"}, Vector3(-0.1, -0.03, 0))
	box(card, "Card", Vector3(0.1, 0.006, 0.065), Vector3.ZERO, "white", 0.002, Vector3(0, 12, 0))
	box(card, "Lanyard", Vector3(0.012, 0.004, 0.2), Vector3(-0.09, 0.0, 0.0), "steel_dark", 0.001, Vector3(0, 12, 0))
	solid(card, Vector3(0.14, 0.05, 0.1), Vector3(0, 0.0, 0))
	# the chair, the shelves and the drawing
	var chair := group(r, "DeskChair", Vector3(-5.85, 0, cz), 90)
	box(chair, "Seat", Vector3(0.5, 0.06, 0.5), Vector3(0, 0.46, 0), "leather", 0.02)
	box(chair, "Back", Vector3(0.5, 0.55, 0.06), Vector3(0, 0.78, -0.22), "leather", 0.02)
	for p in [[-0.2, -0.2], [-0.2, 0.2], [0.2, -0.2], [0.2, 0.2]]:
		rod(chair, "Leg", Vector3(p[0], 0, p[1]), Vector3(p[0], 0.44, p[1]), 0.02, "steel_dark", 8)
	solid(chair, Vector3(0.5, 0.9, 0.5), Vector3(0, 0.45, 0))
	var book_looks := ["leather", "orange", "black", "fabric", "steel_dark"]
	for sx in [-3.3, -5.2]:
		var shelf := group(r, "Bookshelf", Vector3(sx, 0, cz - 2.34))
		box(shelf, "Frame", Vector3(1.3, 2.1, 0.3), Vector3(0, 1.05, 0), "wood", 0.01)
		solid(shelf, Vector3(1.3, 2.1, 0.3), Vector3(0, 1.05, 0))
		for row in 4:
			var x := -0.55
			var k := 0
			while x < 0.5:
				var w := 0.04 + 0.02 * ((k * 7 + row * 3) % 3)
				var h := 0.26 + 0.05 * ((k * 5 + row) % 3)
				box(shelf, "Book", Vector3(w, h, 0.2), Vector3(x + w * 0.5, 0.2 + row * 0.47 + h * 0.5, 0.07), book_looks[(k + row) % 5], 0.003)
				x += w + 0.004
				k += 1
	var drawing := group(r, "Drawing", Vector3(-7.38, 1.5, cz + 1.7), 90)
	box(drawing, "Paper", Vector3(0.62, 0.42, 0.006), Vector3.ZERO, "white", 0.002)
	var dots := [[-0.2, 0.03, "steel"], [-0.07, 0.05, "orange"], [0.1, 0.08, "kelp"]]
	for d in dots:
		var disc := mesh(drawing, "Planet", CylinderMesh.new(), d[2], Vector3(d[0], 0.0, 0.005), Vector3(90, 0, 0))
		disc.mesh.top_radius = d[1]
		disc.mesh.bottom_radius = d[1]
		disc.mesh.height = 0.004
	for rot in [0.0, 45.0]:
		var star := box(drawing, "Star", Vector3(0.1, 0.014, 0.004), Vector3(0.25, 0.0, 0.005), "raincoat", 0.001, Vector3(0, 0, rot))
		box(drawing, "Star", Vector3(0.014, 0.1, 0.004), Vector3(0.25, 0.0, 0.005), "raincoat", 0.001, Vector3(0, 0, rot))
	fixture(r, "Light", Vector3(-4.6, 2.79, cz), 90, "steady", 1.0, false, 6.5)
	var glow := OmniLight3D.new()
	glow.light_color = Color(1.0, 0.92, 0.8)
	glow.omni_range = 4.0
	glow.light_energy = 0.5
	put(r, glow, "Glow", Vector3(-4.6, 2.0, cz))

# --- Door 016: Wet Concrete ----------------------------------------------------------------------
## The new wing, unfinished: bare concrete, scaffolding, plastic sheets moving in a draught, work lamps. Two handprints lie in
## the floor, and beside them a square of concrete much newer than the rest. A tall steel door frame stands under a sheet at
## the far end. The pale panel in the east wall is the prototype's way out.
func _room_wing(r: Node3D) -> void:
	var cz := -57.4
	slab(r, "Floor", 1.8, 7.4, cz - 2.5, cz + 2.5, 0, "concrete_world")
	slab(r, "Ceiling", 1.8, 7.4, cz - 2.5, cz + 2.5, 2.8, "concrete_world", false)
	wall(r, 0, cz + 2.6, 1.7, 7.6, 2.8)
	wall(r, 0, cz - 2.6, 1.7, 7.6, 2.8)
	wall(r, 2, 7.5, cz - 2.7, cz + 2.7, 2.8, [[cz, 1.7, 2.3]])
	var wall_panel: Node3D = put(r, PaleWall.new(), "WingPanel", Vector3(7.46, 0, cz))
	wall_panel.flag = ConcreteRoom.OPEN
	wall_panel.delay = 0.8
	box(wall_panel, "Sheet", Vector3(0.05, 2.3, 1.7), Vector3(0, 1.15, 0), "white", 0.002)
	solid(wall_panel, Vector3(0.06, 2.3, 1.7), Vector3(0, 1.15, 0))
	var room: Node3D = put(r, ConcreteRoom.new(), "ConcreteRoom")
	var amb: RoomAmbience = put(room, RoomAmbience.new(), "Ambience")
	amb.sound = "building_site"
	amb.inside = AABB(Vector3(1.8, 0.0, cz - 2.5), Vector3(5.6, 3.0, 5.0))
	amb.loudness = -16.0
	# the handprints, fingers pointing away from the door: the large one, the small one, and the patch over the writing
	var px := 4.9
	var hand_mat := "wet"
	var finger_len := [0.07, 0.082, 0.076, 0.062]
	for which in ["large", "small"]:
		var k := 1.0 if which == "large" else 0.6
		var pz := cz + 0.05 if which == "large" else cz + 0.34
		var pr: Node3D = interactive(room, HandPrint.new(), "LargePrint" if which == "large" else "SmallPrint", {"which": which}, Vector3(px, 0.0, pz))
		box(pr, "Palm", Vector3(0.09 * k, 0.003, 0.10 * k), Vector3.ZERO, hand_mat, 0.001)
		for f in 4:
			var fz := (-0.036 + 0.024 * f) * k
			box(pr, "Finger", Vector3(finger_len[f] * k, 0.003, 0.02 * k), Vector3((0.045 + finger_len[f] * 0.5) * k, 0.0, fz), hand_mat, 0.001)
		box(pr, "Thumb", Vector3(0.06 * k, 0.003, 0.022 * k), Vector3(0.03 * k, 0.0, -0.07 * k), hand_mat, 0.001, Vector3(0, -35, 0))
		if which == "small":
			box(pr, "Crayon", Vector3(0.05, 0.004, 0.045), Vector3(0.0, 0.0015, 0.0), "raincoat", 0.001)
		solid(pr, Vector3(0.22 * k + 0.04, 0.02, 0.22 * k + 0.04), Vector3(0.05 * k, 0.01, -0.01 * k))
	var patch: Node3D = interactive(room, HandPrint.new(), "Patch", {"which": "patch"}, Vector3(px, 0.0, cz - 0.5))
	box(patch, "Square", Vector3(0.5, 0.008, 0.5), Vector3(0.0, 0.004, 0.0), "concrete", 0.002)
	solid(patch, Vector3(0.5, 0.02, 0.5), Vector3(0, 0.01, 0))
	var knee := Marker3D.new()
	put(room, knee, "Knee", Vector3(px - 0.55, 0.0, cz + 0.05))
	# scaffolding along the north wall, with the plastic sheets hung from the top bar
	for x in [2.6, 4.4, 6.2]:
		rod(r, "Upright", Vector3(x, 0, cz - 2.15), Vector3(x, 2.4, cz - 2.15), 0.024, "steel", 8)
		rod(r, "Upright", Vector3(x, 0, cz - 1.75), Vector3(x, 2.4, cz - 1.75), 0.024, "steel", 8)
	for y in [1.0, 2.35]:
		rod(r, "Bar", Vector3(2.6, y, cz - 2.15), Vector3(6.2, y, cz - 2.15), 0.024, "steel", 8)
		rod(r, "Bar", Vector3(2.6, y, cz - 1.75), Vector3(6.2, y, cz - 1.75), 0.024, "steel", 8)
	box(r, "Plank", Vector3(3.5, 0.04, 0.4), Vector3(4.4, 1.0, cz - 1.95), "wood", 0.004)
	var plastic := StandardMaterial3D.new()
	plastic.albedo_color = Color(0.8, 0.86, 0.9, 0.22)
	plastic.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	plastic.roughness = 0.3
	plastic.cull_mode = BaseMaterial3D.CULL_DISABLED
	var spots := [[2.9, cz - 1.45], [4.0, cz - 1.45], [5.1, cz - 1.45], [6.2, cz + 1.6], [3.4, cz + 2.0]]
	for i in spots.size():
		var sheet_pivot := group(room, "Sheet_%d" % i, Vector3(spots[i][0], 2.35, spots[i][1]))
		var sheet_mesh := box(sheet_pivot, "Plastic", Vector3(1.0, 2.1, 0.004), Vector3(0, -1.05, 0), "white", 0.001)
		sheet_mesh.material_override = plastic
		_unshadowed(sheet_mesh)
	rod(r, "Bar", Vector3(6.2, 2.35, cz + 1.0), Vector3(6.2, 2.35, cz + 2.4), 0.024, "steel", 8)
	rod(r, "Bar", Vector3(3.4, 2.35, cz + 1.4), Vector3(3.4, 2.35, cz + 2.4), 0.024, "steel", 8)
	# the steel door frame under its sheet, against the east wall, no door in it yet
	var frame := interactive(r, Inspect.new(), "SteelFrame", {"prompt": "Look at the shape under the sheet", "text": "A tall steel door frame under a plastic sheet, taped down at the edges. No door in it yet. The tape will not give."}, Vector3(7.25, 0, cz - 1.85))
	for z in [-0.6, 0.6]:
		box(frame, "Post", Vector3(0.14, 2.5, 0.12), Vector3(0, 1.25, z), "steel_dark", 0.008)
	box(frame, "Head", Vector3(0.14, 0.14, 1.32), Vector3(0, 2.45, 0), "steel_dark", 0.008)
	var cover := box(frame, "Cover", Vector3(0.04, 2.55, 1.4), Vector3(-0.1, 1.28, 0), "white", 0.001)
	cover.material_override = plastic
	solid(frame, Vector3(0.3, 2.5, 1.4), Vector3(0, 1.25, 0))
	# the rest: a mixer bucket, sacks, a trowel, two work lamps on stands
	lathe(r, "Bucket", [Vector2(0.001, 0), Vector2(0.14, 0), Vector2(0.17, 0.3), Vector2(0.001, 0.3)], "steel_dark", Vector3(2.5, 0, cz + 1.8))
	for k in 3:
		box(r, "Sack", Vector3(0.6, 0.14, 0.38), Vector3(2.4 + k * 0.05, 0.07 + k * 0.14, cz + 0.9 - k * 0.0), "plastic", 0.03, Vector3(0, k * 11, 0))
	box(r, "Trowel", Vector3(0.18, 0.006, 0.08), Vector3(5.7, 0.004, cz + 0.4), "steel", 0.001, Vector3(0, 25, 0))
	for lamp_at in [[3.0, cz + 1.2], [6.6, cz - 0.9]]:
		rod(r, "Stand", Vector3(lamp_at[0], 0, lamp_at[1]), Vector3(lamp_at[0], 1.5, lamp_at[1]), 0.015, "black", 8)
		var bulb := mesh(r, "WorkLamp", _ball(0.07), "lamp_warm", Vector3(lamp_at[0], 1.55, lamp_at[1]))
		_unshadowed(bulb)
		var wl := OmniLight3D.new()
		wl.light_color = Color(1.0, 0.86, 0.66)
		wl.omni_range = 5.5
		wl.light_energy = 0.9
		put(r, wl, "Light", Vector3(lamp_at[0], 1.5, lamp_at[1]))

# --- Door 020: security -------------------------------------------------------------------------------------------------------
## Part 1: a booth, then a dark hall of 5 by 7 steel plates with cameras and low consoles. Part 2: a round room behind a heavy door.
func _room_security(r: Node3D) -> void:
	var cz := -69.8
	var d := LevelManager.read_json("res://data/security_hall.json")
	slab(r, "Floor", 1.8, 10.5, cz - 2.5, cz + 2.5, 0, "concrete_world")
	slab(r, "Ceiling", 1.8, 10.5, cz - 2.5, cz + 2.5, 2.8, "concrete_world", false)
	wall(r, 0, cz + 2.6, 1.7, 10.7, 2.8)
	wall(r, 0, cz - 2.6, 1.7, 10.7, 2.8)
	wall(r, 2, 3.4, cz - 2.7, cz + 2.7, 2.8, [[cz, 1.4, 2.4]])
	wall(r, 2, 10.6, cz - 2.7, cz + 2.7, 2.8, [[cz, 1.6, 2.4]])
	var hall: Node3D = put(r, SecurityHall.new(), "SecurityHall")
	var hum: RoomAmbience = put(hall, RoomAmbience.new(), "Hum")
	hum.sound = "security_hum"
	hum.inside = AABB(Vector3(1.8, 0.0, cz - 3.3), Vector3(15.2, 3.0, 6.6))
	hum.loudness = -22.0
	# the plates, and the low things on them
	var plates := group(hall, "Plates")
	var blocked: Array = d.consoles.duplicate()
	blocked.append(d.desk)
	for c in range(int(d.columns)):
		for rw in range(int(d.rows)):
			var x := 4.0 + c
			var z := cz - 2.0 + rw
			if [c, rw] in blocked:
				continue
			var pl: Node3D = interactive(plates, HallPlate.new(), "Plate_%d_%d" % [c, rw], {"cell": Vector2i(c, rw)}, Vector3(x, 0.0, z))
			box(pl, "Tile", Vector3(0.94, 0.02, 0.94), Vector3(0, 0.01, 0), "steel", 0.003)
			solid(pl, Vector3(0.94, 0.02, 0.94), Vector3(0, 0.01, 0))
			var qm := QuadMesh.new()
			qm.size = Vector2(0.86, 0.86)
			for kind in ["Glow", "Danger"]:
				var q := mesh(pl, kind, qm, "void", Vector3(0, 0.024 if kind == "Glow" else 0.027, 0), Vector3(-90, 0, 0))
				q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				q.visible = false
	var back: Node3D = interactive(plates, HallPlate.new(), "Plate_back", {"cell": Vector2i(-1, 2)}, Vector3(3.0, 0.0, cz))
	box(back, "Mark", Vector3(0.7, 0.01, 0.7), Vector3(0, 0.005, 0), "steel_dark", 0.002)
	solid(back, Vector3(0.7, 0.02, 0.7), Vector3(0, 0.01, 0))
	for c in d.consoles:
		var con := interactive(r, Inspect.new(), "Console", {"prompt": "Look at the console", "text": "A low console, waist high. A camera cannot see past it."}, Vector3(4.0 + c[0], 0.0, cz - 2.0 + c[1]))
		box(con, "Case", Vector3(0.84, 0.9, 0.84), Vector3(0, 0.45, 0), "steel_dark", 0.02)
		box(con, "Screen", Vector3(0.5, 0.02, 0.3), Vector3(0, 0.91, 0), "black", 0.004, Vector3(0, 0, 0))
		solid(con, Vector3(0.86, 0.92, 0.86), Vector3(0, 0.46, 0))
	var dk := interactive(r, Inspect.new(), "LowDesk", {"prompt": "Look at the desk", "text": "A very low desk. A grown-up cannot fit under it. Small boots went in, and came out the other side."}, Vector3(4.0 + d.desk[0], 0.0, cz - 2.0 + d.desk[1]))
	box(dk, "Top", Vector3(0.9, 0.05, 0.8), Vector3(0, 0.57, 0), "wood", 0.006)
	for lx in [-0.4, 0.4]:
		for lz in [-0.34, 0.34]:
			box(dk, "Leg", Vector3(0.05, 0.55, 0.05), Vector3(lx, 0.275, lz), "wood", 0.004)
	solid(dk, Vector3(0.9, 0.6, 0.8), Vector3(0, 0.3, 0))
	# her wet footprints, through the whole hall, under the desk and out again
	var prints := group(r, "Footprints")
	var fp: Array = d.footprints
	for i in fp.size():
		var cell: Array = fp[i]
		var nxt: Array = fp[mini(i + 1, fp.size() - 1)]
		var dir := Vector2(nxt[0] - cell[0], nxt[1] - cell[1])
		if i == fp.size() - 1 or dir == Vector2.ZERO:
			dir = Vector2(1, 0)
		var yaw := rad_to_deg(atan2(dir.x, dir.y))
		for side in [-1.0, 1.0]:
			var off: Vector2 = Vector2(-dir.y, dir.x) * 0.09 * side
			var pr := box(prints, "Print", Vector3(0.07, 0.004, 0.15), Vector3(4.0 + cell[0] + off.x - dir.x * 0.1 * side, 0.026, cz - 2.0 + cell[1] + off.y - dir.y * 0.1 * side), "wet", 0.001, Vector3(0, yaw + 6.0 * side, 0))
			pr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# the cameras, on the walls, each with a lamp
	var cams := group(hall, "Cameras")
	var n := 0
	for cam in d.cameras:
		var cc: Array = cam.cell
		var mx := clampf(4.0 + cc[0], 3.55, 10.45)
		var mz := clampf(cz - 2.0 + cc[1], cz - 2.45, cz + 2.45)
		var cm := group(cams, "Cam%d" % n, Vector3(mx, 2.35, mz))
		box(cm, "Bracket", Vector3(0.05, 0.22, 0.05), Vector3(0, 0.12, 0.0), "steel_dark", 0.004)
		box(cm, "Body", Vector3(0.2, 0.17, 0.36), Vector3(0, 0, -0.2), "steel_dark", 0.02)
		lathe(cm, "Lens", [Vector2(0.0, 0.0), Vector2(0.06, 0.0), Vector2(0.07, 0.06), Vector2(0.0, 0.06)], "black", Vector3(0, 0, -0.38), Vector3(-90, 0, 0), 14)
		box(cm, "Lamp", Vector3(0.05, 0.05, 0.05), Vector3(0, 0.1, -0.12), "black", 0.01)
		n += 1
	# the booth: a counter, a monitor showing the hall from above, and two buttons
	box(r, "Counter", Vector3(1.3, 1.0, 0.6), Vector3(2.55, 0.5, cz + 2.2), "steel", 0.01)
	solid(r, Vector3(1.3, 1.0, 0.6), Vector3(2.55, 0.5, cz + 2.2))
	box(r, "Panel", Vector3(0.7, 0.55, 0.05), Vector3(2.55, 1.4, cz + 2.3), "black", 0.01)
	var mon := group(hall, "Monitor")
	for c in range(int(d.columns)):
		for rw in range(int(d.rows)):
			var cell_m := box(mon, "Cell_%d_%d" % [c, rw], Vector3(0.07, 0.07, 0.004), Vector3(2.55 - (rw - 2) * 0.088, 1.4 + (c - 3) * 0.088, cz + 2.27), "black", 0.001)
			cell_m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pv := label(hall, "NOW", Vector3(2.55, 1.74, cz + 2.268), Vector3(0, 180, 0), 0.05, Color(0.8, 0.85, 0.85), "barlow-condensed-latin-600-normal", false)
	pv.name = "PreviewLabel"
	var names := ["Show the next click ahead", "Show the hall as it is now"]
	for i in 2:
		var hb: Node3D = interactive(hall, HallButton.new(), "Button%d" % i, {"prompt": names[i], "by": 1 - i}, Vector3(2.3 + i * 0.5, 1.04, cz + 2.0))
		box(hb, "Cap", Vector3(0.14, 0.05, 0.1), Vector3.ZERO, "metal", 0.01)
		solid(hb, Vector3(0.2, 0.12, 0.16), Vector3.ZERO)
		label(hb, "NEXT" if i == 0 else "NOW", Vector3(0, 0.04, 0.0), Vector3(-90, 0, 0), 0.04, Color(0.1, 0.1, 0.1), "barlow-condensed-latin-600-normal", false)
	var card := interactive(r, Inspect.new(), "BoothCard", {"prompt": "Read the card", "text": "A laminated card taped to the wall. CAMERAS ADVANCE ON FLOOR CONTACT."}, Vector3(3.1, 1.5, cz + 2.48))
	box(card, "Sheet", Vector3(0.2, 0.28, 0.01), Vector3.ZERO, "white", 0.002)
	solid(card, Vector3(0.24, 0.32, 0.1), Vector3.ZERO)
	var bl := OmniLight3D.new()
	bl.light_color = Color(0.8, 0.95, 1.0)
	bl.light_energy = 0.9
	bl.omni_range = 4.5
	put(r, bl, "BoothLight", Vector3(2.6, 2.0, cz + 1.2))
	var hl := OmniLight3D.new()
	hl.light_color = Color(0.7, 0.85, 1.0)
	hl.light_energy = 0.5
	hl.omni_range = 8.0
	put(r, hl, "HallLight", Vector3(7.0, 2.5, cz))
	_room_core(r, cz)

func _room_core(r: Node3D, cz: float) -> void:
	var cx := 13.7
	var rad := 3.2
	slab(r, "CoreFloor", 10.5, 17.0, cz - 3.3, cz + 3.3, 0, "floor_world")
	slab(r, "CoreCeiling", 10.5, 17.0, cz - 3.3, cz + 3.3, 2.8, "concrete_world", false)
	for k in 24:
		if k in [11, 12, 13]:
			continue
		var th := deg_to_rad(k * 15.0)
		var pos := Vector3(cx + cos(th) * rad, 1.4, cz + sin(th) * rad)
		box(r, "CoreWall", Vector3(0.2, 2.8, 0.87), pos, "concrete_world", 0.002, Vector3(0, -k * 15.0, 0))
		solid(r, Vector3(0.2, 2.8, 0.87), pos, Vector3(0, -k * 15.0, 0))
	# the heavy door, in the hall's east wall
	var dp: Node3D = put(r, PaleWall.new(), "CoreDoor", Vector3(10.6, 0, cz))
	dp.flag = SecurityHall.CROSSED
	dp.delay = 0.4
	box(dp, "Sheet", Vector3(0.2, 2.4, 1.6), Vector3(0, 1.2, 0), "steel", 0.01)
	for y in [0.6, 1.8]:
		box(dp, "Plate", Vector3(0.02, 0.8, 1.3), Vector3(-0.11, y, 0), "steel_dark", 0.01)
	solid(dp, Vector3(0.2, 2.4, 1.6), Vector3(0, 1.2, 0))
	var core: Node3D = put(r, SecurityCore.new(), "SecurityCore")
	# the island with the three things on it
	var ix := 13.1
	box(core, "Island", Vector3(0.8, 0.95, 3.0), Vector3(ix, 0.475, cz), "steel_dark", 0.02)
	solid(core, Vector3(0.8, 0.95, 3.0), Vector3(ix, 0.475, cz))
	var face := ix - 0.2
	var reader: Node3D = interactive(core, CoreStation.new(), "Reader", {"kind": "badge", "prompt": "Try the badge"}, Vector3(face, 1.0, cz - 0.95))
	box(reader, "Body", Vector3(0.1, 0.26, 0.16), Vector3(0, 0.13, 0), "black", 0.01)
	box(reader, "Slot", Vector3(0.02, 0.012, 0.1), Vector3(-0.055, 0.2, 0), "metal", 0.002)
	solid(reader, Vector3(0.24, 0.34, 0.3), Vector3(0, 0.15, 0))
	var scanner: Node3D = interactive(core, CoreStation.new(), "Scanner", {"kind": "hand", "prompt": "Put your hand on the glass", "needs": "flag:badge_refused", "denied_text": "The glass stays dark. The reader has not been tried yet."}, Vector3(face, 0.96, cz))
	box(scanner, "Frame", Vector3(0.44, 0.03, 0.44), Vector3(0, 0.0, 0), "steel", 0.005)
	var pad := QuadMesh.new()
	pad.size = Vector2(0.38, 0.38)
	mesh(core, "HandGlow", pad, "void", Vector3(face, 0.978, cz), Vector3(-90, 0, 0))
	# the outline of the large handprint, fingers away from the player, cut out of the glow
	var hx := face
	for part in [[Vector3(0.1, 0.004, 0.11), Vector3(-0.035, 0, 0)], [Vector3(0.095, 0.004, 0.026), Vector3(0.095, 0, -0.04)], [Vector3(0.11, 0.004, 0.026), Vector3(0.1, 0, -0.012)], [Vector3(0.1, 0.004, 0.026), Vector3(0.095, 0, 0.016)], [Vector3(0.08, 0.004, 0.024), Vector3(0.085, 0, 0.043)]]:
		var fb := box(core, "HandShape", part[0], Vector3(hx, 0.981, cz) + part[1], "black", 0.001)
		fb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var thumb := box(core, "HandShape", Vector3(0.07, 0.004, 0.028), Vector3(hx + 0.01, 0.981, cz + 0.08), "black", 0.001, Vector3(0, 40, 0))
	thumb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	solid(scanner, Vector3(0.46, 0.1, 0.46), Vector3(0, 0.03, 0))
	var printer: Node3D = interactive(core, CoreStation.new(), "Printer", {"kind": "printer", "prompt": "Take what it prints", "needs": "flag:hand_scanned", "denied_text": "The printer waits. Nothing has told it who is asking."}, Vector3(face, 0.95, cz + 0.95))
	box(printer, "Body", Vector3(0.3, 0.2, 0.36), Vector3(0.04, 0.1, 0), "steel", 0.015)
	box(printer, "Slot", Vector3(0.012, 0.02, 0.26), Vector3(-0.112, 0.14, 0), "black", 0.002)
	solid(printer, Vector3(0.36, 0.26, 0.42), Vector3(0.02, 0.12, 0))
	var paper := box(core, "Paper", Vector3(0.24, 0.003, 0.2), Vector3(face - 0.1, 1.09, cz + 0.95), "white", 0.001)
	paper.visible = false
	var scr := label(core, "STANDBY", Vector3(face + 0.3, 1.5, cz), Vector3(0, -90, 0), 0.06, Color(0.7, 0.95, 0.88), "barlow-condensed-latin-600-normal", false)
	scr.name = "Screen"
	box(core, "ScreenPanel", Vector3(0.04, 0.5, 1.4), Vector3(face + 0.33, 1.5, cz), "black", 0.01)
	# the wall of monitors: one feed for each door, and the one for 100 that stays black
	var feeds := group(core, "Feeds")
	for i in 20:
		var th2 := deg_to_rad(-50.0 + 100.0 * (i % 10) / 9.0)
		var yrow := 1.15 if i < 10 else 1.62
		var fpos := Vector3(cx + cos(th2) * 3.0, yrow, cz + sin(th2) * 3.0)
		var yaw2 := rad_to_deg(atan2(-cos(th2), -sin(th2)))
		var fd := box(feeds, "Feed%03d" % (i + 1), Vector3(0.4, 0.27, 0.04), fpos, "black", 0.004, Vector3(0, yaw2, 0))
		fd.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		label(core, "%03d" % (i + 1), fpos + Vector3(-cos(th2), 0, -sin(th2)) * 0.03 + Vector3(0, -0.2, 0), Vector3(0, yaw2, 0), 0.05, Color(0.7, 0.72, 0.7), "barlow-condensed-latin-600-normal", false)
	var big := box(feeds, "Feed100", Vector3(0.9, 0.55, 0.05), Vector3(cx + 3.0, 2.2, cz), "black", 0.006, Vector3(0, 90, 0))
	big.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	label(core, "100", Vector3(cx + 2.96, 2.2, cz), Vector3(0, -90, 0), 0.12, Color(0.5, 0.5, 0.48), "barlow-condensed-latin-600-normal", false)
	var cl := OmniLight3D.new()
	cl.light_color = Color(0.75, 0.9, 1.0)
	cl.light_energy = 1.1
	cl.omni_range = 6.0
	put(core, cl, "CoreLight", Vector3(cx, 2.5, cz))
	var lp := OmniLight3D.new()
	lp.light_color = Color(0.7, 0.95, 0.9)
	lp.light_energy = 1.0
	lp.omni_range = 3.0
	put(core, lp, "CoreLamp", Vector3(face - 0.3, 1.6, cz))

# --- Door 019: the canteen at night -------------------------------------------------------------------------------------------
## Two plates, one small. A yellow raincoat on one chair. Rain on dark windows. A back door at the west end.
func _room_evening(r: Node3D) -> void:
	var cz := -69.8
	slab(r, "Floor", -7.4, -1.8, cz - 2.5, cz + 2.5, 0, "floor_world")
	slab(r, "Ceiling", -7.4, -1.8, cz - 2.5, cz + 2.5, 2.8, "ceiling_world", false)
	wall(r, 0, cz + 2.6, -7.6, -1.7, 2.8)
	wall(r, 0, cz - 2.6, -7.6, -1.7, 2.8)
	wall(r, 2, -7.5, cz - 2.7, cz + 2.7, 2.8, [[cz - 1.5, 0.9, 2.1]])
	var wall_panel: Node3D = put(r, PaleWall.new(), "BackDoorPanel", Vector3(-7.46, 0, cz - 1.5))
	wall_panel.flag = EveningRoom.OPEN
	wall_panel.delay = 0.8
	box(wall_panel, "Sheet", Vector3(0.05, 2.1, 0.9), Vector3(0, 1.05, 0), "white", 0.002)
	solid(wall_panel, Vector3(0.06, 2.1, 0.9), Vector3(0, 1.05, 0))
	var room: Node3D = put(r, EveningRoom.new(), "EveningRoom")
	var rain: RoomAmbience = put(room, RoomAmbience.new(), "Rain")
	rain.sound = "rain_window"
	rain.inside = AABB(Vector3(-7.4, 0.0, cz - 2.5), Vector3(5.6, 3.0, 5.0))
	rain.loudness = -24.0
	var radio: RoomAmbience = put(room, RoomAmbience.new(), "Radio")
	radio.sound = "radio_low"
	radio.inside = rain.inside
	radio.loudness = -22.0
	# dark windows in the south wall, with rain on them
	for wx in [-6.2, -4.6, -3.0]:
		box(r, "Window", Vector3(1.0, 1.2, 0.04), Vector3(wx, 1.65, cz + 2.47), "void", 0.01)
		for fx in [-0.5, 0.5]:
			box(r, "WindowFrame", Vector3(0.04, 1.28, 0.06), Vector3(wx + fx, 1.65, cz + 2.46), "steel_dark", 0.004)
		for fy in [1.01, 2.29]:
			box(r, "WindowFrame", Vector3(1.04, 0.04, 0.06), Vector3(wx, fy, cz + 2.46), "steel_dark", 0.004)
	# the table: two plates, one small, and her drawing
	var tx := -4.6
	box(r, "Table", Vector3(1.4, 0.05, 1.1), Vector3(tx, 0.75, cz), "wood", 0.008)
	for p in [[-0.62, -0.47], [-0.62, 0.47], [0.62, -0.47], [0.62, 0.47]]:
		box(r, "TableLeg", Vector3(0.05, 0.73, 0.05), Vector3(tx + p[0], 0.365, cz + p[1]), "wood", 0.004)
	solid(r, Vector3(1.4, 0.78, 1.1), Vector3(tx, 0.39, cz))
	for plate in [[0.0, 0.36, 0.13], [0.0, -0.36, 0.085]]:
		lathe(r, "Plate", [Vector2(0.0, 0.0), Vector2(plate[2], 0.0), Vector2(plate[2] + 0.01, 0.014), Vector2(plate[2] * 0.7, 0.012), Vector2(0.0, 0.006)], "white", Vector3(tx + plate[0] + 0.0, 0.775, cz + plate[1] * 1.0), Vector3.ZERO, 20)
	lathe(r, "Cup", [Vector2(0.0, 0.0), Vector2(0.04, 0.0), Vector2(0.045, 0.09), Vector2(0.0, 0.09)], "white", Vector3(tx + 0.4, 0.775, cz + 0.3), Vector3.ZERO, 14)
	var drawing: Node3D = interactive(room, Readable.new(), "Drawing", {"prompt": "Look at the drawing", "clue": "evidence_big_door"}, Vector3(tx - 0.35, 0.785, cz))
	box(drawing, "Paper", Vector3(0.3, 0.004, 0.22), Vector3.ZERO, "white", 0.001, Vector3(0, 12, 0))
	var bar := box(drawing, "Crayon", Vector3(0.12, 0.002, 0.012), Vector3(0, 0.003, 0.05), "raincoat", 0.0005, Vector3(0, 12, 0))
	bar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	solid(drawing, Vector3(0.34, 0.1, 0.26), Vector3(0, 0.02, 0))
	# her chair (north) with the yellow raincoat on its back, and the player's chair (south)
	for side in [-1.0, 1.0]:
		var cp := Vector3(tx, 0, cz + side * 0.95)
		box(r, "ChairSeat", Vector3(0.44, 0.04, 0.44), cp + Vector3(0, 0.45, 0), "wood", 0.006)
		box(r, "ChairBack", Vector3(0.44, 0.45, 0.04), cp + Vector3(0, 0.72, side * 0.2), "wood", 0.006)
		for q in [[-0.19, -0.19], [-0.19, 0.19], [0.19, -0.19], [0.19, 0.19]]:
			box(r, "ChairLeg", Vector3(0.04, 0.44, 0.04), cp + Vector3(q[0], 0.22, q[1]), "wood", 0.004)
	solid(r, Vector3(0.44, 0.9, 0.06), Vector3(tx, 0.7, cz - 0.95 - 0.2))
	var coat := group(r, "Raincoat", Vector3(tx, 0, cz - 1.19))
	box(coat, "Back", Vector3(0.40, 0.62, 0.05), Vector3(0, 0.78, 0), "raincoat", 0.02)
	box(coat, "Hood", Vector3(0.2, 0.16, 0.08), Vector3(0, 1.14, 0), "raincoat", 0.04)
	box(coat, "Puddle", Vector3(0.4, 0.003, 0.3), Vector3(0, 0.003, 0.2), "wet", 0.001)
	var chair: Node3D = interactive(room, EveningChair.new(), "Chair", {}, Vector3(tx, 0, cz + 0.95))
	solid(chair, Vector3(0.46, 0.9, 0.08), Vector3(0, 0.7, 0.2))
	put(room, Marker3D.new(), "SeatAt", Vector3(tx, 0.02, cz + 0.85))
	put(room, Marker3D.new(), "LookAt", Vector3(tx, 0.95, cz - 1.19))
	put(room, Marker3D.new(), "DripAt", Vector3(tx, 0.4, cz - 1.0))
	# small wet footprints from her chair to the back door
	var prints := group(room, "Prints")
	for i in 8:
		var fx := tx - 0.5 - i * 0.32
		var fz := cz - 1.2 + (0.5 - float(i % 2)) * 0.14 - (float(i) / 7.0) * 0.3
		box(prints, "Print%d" % i, Vector3(0.085, 0.003, 0.16), Vector3(fx, 0.003, fz), "wet", 0.001, Vector3(0, 90 + (5 if i % 2 == 0 else -5), 0))
	# a small radio on a shelf by the north wall, and a counter
	box(r, "Shelf", Vector3(0.6, 0.03, 0.25), Vector3(-2.6, 1.3, cz - 2.47), "wood", 0.004)
	box(r, "SmallRadio", Vector3(0.34, 0.2, 0.16), Vector3(-2.6, 1.42, cz - 2.46), "wood", 0.02)
	box(r, "Counter", Vector3(0.7, 0.95, 1.4), Vector3(-2.2, 0.475, cz + 1.6), "steel", 0.01)
	solid(r, Vector3(0.7, 0.95, 1.4), Vector3(-2.2, 0.475, cz + 1.6))
	fixture(r, "DimLight", Vector3(tx, 2.79, cz), 0, "steady", 0.8, false)

# --- Door 018: the listening room -------------------------------------------------------------------------------------------
## A valve radio on a desk against the east wall, a wall of tape reels, and one lamp. The door is behind the player.
func _room_listening(r: Node3D) -> void:
	var cz := -63.6
	slab(r, "Floor", 1.8, 7.4, cz - 2.5, cz + 2.5, 0, "wood_world")
	slab(r, "Ceiling", 1.8, 7.4, cz - 2.5, cz + 2.5, 2.8, "concrete_world", false)
	wall(r, 0, cz + 2.6, 1.7, 7.6, 2.8)
	wall(r, 0, cz - 2.6, 1.7, 7.6, 2.8)
	wall(r, 2, 7.5, cz - 2.7, cz + 2.7, 2.8, [[cz - 1.6, 1.2, 2.3]])
	var wall_panel: Node3D = put(r, PaleWall.new(), "ListenPanel", Vector3(7.46, 0, cz - 1.6))
	wall_panel.flag = ListeningRoom.OPEN
	wall_panel.delay = 0.8
	box(wall_panel, "Sheet", Vector3(0.05, 2.3, 1.2), Vector3(0, 1.15, 0), "white", 0.002)
	solid(wall_panel, Vector3(0.06, 2.3, 1.2), Vector3(0, 1.15, 0))
	var room: Node3D = put(r, ListeningRoom.new(), "ListeningRoom")
	var amb: RoomAmbience = put(room, RoomAmbience.new(), "Hiss")
	amb.sound = "radio_hiss"
	amb.inside = AABB(Vector3(1.8, 0.0, cz - 2.5), Vector3(5.6, 3.0, 5.0))
	amb.loudness = -10.0
	put(room, Marker3D.new(), "DoorAt", Vector3(1.7, 1.2, cz))
	# the desk, against the east wall
	var rz := cz + 0.7
	box(r, "DeskTop", Vector3(0.7, 0.05, 1.8), Vector3(7.05, 0.75, rz), "wood", 0.008)
	for p in [[6.75, rz - 0.8], [6.75, rz + 0.8], [7.3, rz - 0.8], [7.3, rz + 0.8]]:
		box(r, "DeskLeg", Vector3(0.05, 0.73, 0.05), Vector3(p[0], 0.365, p[1]), "wood", 0.004)
	solid(r, Vector3(0.7, 0.78, 1.8), Vector3(7.05, 0.39, rz))
	_lamp(r, Vector3(7.15, 0.775, rz + 0.78))
	box(r, "PhoneBand", Vector3(0.02, 0.012, 0.2), Vector3(6.8, 0.78, rz - 0.78), "black", 0.004)
	for z in [-0.1, 0.1]:
		box(r, "PhoneCup", Vector3(0.05, 0.09, 0.09), Vector3(6.8, 0.8, rz - 0.78 + z), "black", 0.012)
	# the radio: a wooden case, a glass scale, a needle, and four big buttons
	var case := group(r, "Radio", Vector3(7.1, 0, rz))
	box(case, "Case", Vector3(0.36, 0.52, 0.94), Vector3(0, 1.04, 0), "wood", 0.02)
	box(case, "Cloth", Vector3(0.01, 0.22, 0.78), Vector3(-0.185, 0.89, 0), "fabric", 0.004)
	solid(case, Vector3(0.38, 0.54, 0.96), Vector3(0, 1.04, 0))
	var fx := 7.1 - 0.185
	box(r, "ScalePlate", Vector3(0.01, 0.12, 0.76), Vector3(fx, 1.15, rz), "white", 0.002)
	box(r, "NeedlePlate", Vector3(0.01, 0.20, 0.30), Vector3(fx, 1.0 + 0.2, rz), "black", 0.004) if false else null
	for i in 9:
		var tz := rz - 0.36 + i * 0.09
		box(r, "Tick", Vector3(0.004, 0.03 if i % 2 == 0 else 0.018, 0.004), Vector3(fx - 0.007, 1.11, tz), "black", 0.001)
	var d := LevelManager.read_json("res://data/stations.json")
	var marks := group(room, "Marks")
	for st in d.stations:
		box(marks, "Mark", Vector3(0.006, 0.03, 0.012), Vector3(fx - 0.01, 1.2, rz + (float(st) / d.max - 0.5) * 0.72), "brass", 0.002)
	box(room, "Marker", Vector3(0.012, 0.09, 0.008), Vector3(fx - 0.012, 1.15, rz), "black", 0.002)
	# the crayon star on the glass, over the first station
	var sx := fx - 0.012
	var sz: float = rz + (float(d.stations[0]) / d.max - 0.5) * 0.72
	for a in [0, 60, 120]:
		var arm := box(r, "Star", Vector3(0.002, 0.09, 0.011), Vector3(sx - 0.004, 1.19, sz), "raincoat", 0.0005, Vector3(a, 0, 0))
		arm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# a round gauge above the scale, with the needle
	box(r, "GaugePlate", Vector3(0.01, 0.2, 0.3), Vector3(fx, 1.28, rz), "white", 0.004)
	for z in [-0.12, -0.06, 0.0, 0.06, 0.12]:
		box(r, "GaugeTick", Vector3(0.004, 0.02, 0.004), Vector3(fx - 0.007, 1.35, rz + z), "black", 0.001, Vector3(z * 380.0, 0, 0))
	var needle := group(room, "Needle", Vector3(fx - 0.012, 1.2, rz))
	box(needle, "Blade", Vector3(0.004, 0.14, 0.006), Vector3(0, 0.07, 0), "black", 0.001)
	var names := ["Turn the dial down a lot", "Turn the dial down a little", "Turn the dial up a little", "Turn the dial up a lot"]
	var shows := ["<<", "<", ">", ">>"]
	var steps := [-5, -1, 1, 5]
	for i in 4:
		var bz := rz - 0.3 + i * 0.2
		var b: Node3D = interactive(room, RadioButton.new(), "Button%d" % i, {"prompt": names[i], "by": steps[i]}, Vector3(fx - 0.03, 0.9, bz))
		box(b, "Cap", Vector3(0.06, 0.1, 0.15), Vector3.ZERO, "metal", 0.012)
		solid(b, Vector3(0.1, 0.14, 0.18), Vector3.ZERO)
		label(b, shows[i], Vector3(-0.032, 0.0, 0.0), Vector3(0, -90, 0), 0.05, Color(0.1, 0.1, 0.1), "barlow-condensed-latin-600-normal", false)
	# the wall of tape reels, on the north wall
	for row in 3:
		box(r, "Shelf", Vector3(0.22, 0.03, 4.0), Vector3(4.6, 0.85 + row * 0.5, cz - 2.48), "wood", 0.004).rotation_degrees.y = 90
		for col in 8:
			var reel := lathe(r, "Reel", [Vector2(0.0, -0.012), Vector2(0.095, -0.012), Vector2(0.095, 0.012), Vector2(0.03, 0.012), Vector2(0.03, 0.03), Vector2(0.0, 0.03)], "metal", Vector3(2.9 + col * 0.46, 1.0 + row * 0.5, cz - 2.52 + 0.025), Vector3(90, 0, 0), 14)
			reel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	solid(r, Vector3(4.0, 1.7, 0.2), Vector3(4.6, 1.3, cz - 2.4))
	label(r, "TAPE 09", Vector3(4.6, 1.65, cz - 2.52 + 0.03), Vector3(0, 0, 0), 0.08, Color(0.8, 0.78, 0.7), "barlow-condensed-latin-600-normal", false)
	var lamp_light := OmniLight3D.new()
	lamp_light.light_color = Color(1.0, 0.78, 0.5)
	lamp_light.light_energy = 1.6
	lamp_light.omni_range = 6.0
	lamp_light.shadow_enabled = false
	put(room, lamp_light, "Lamp", Vector3(6.6, 1.5, rz + 0.5))
	fixture(r, "DimLight", Vector3(4.2, 2.79, cz), 0, "steady", 0.7, false)

# --- Door 017: The Quiet Ward ------------------------------------------------------------------
## A ward at night: four beds with curtains on rails, a sink under a mirror, a heart monitor, a night light that is off.
## Bed 1 is the bed from the first room. The reflection in the mirror is a flat dark shape behind the glass that the room's
## script moves and grows (no real reflection: that would be too heavy). A white coat lies over the chair beside Bed 1.
## The pale panel in the west wall, beside the mirror, is the prototype's way out.
func _room_ward(r: Node3D) -> void:
	var cz := -63.6
	slab(r, "Floor", -7.4, -1.8, cz - 2.5, cz + 2.5, 0, "floor_world")
	slab(r, "Ceiling", -7.4, -1.8, cz - 2.5, cz + 2.5, 2.8, "ceiling_world", false)
	wall(r, 0, cz + 2.6, -7.6, -1.7, 2.8)
	wall(r, 0, cz - 2.6, -7.6, -1.7, 2.8)
	wall(r, 2, -7.5, cz - 2.7, cz + 2.7, 2.8, [[cz + 1.0, 0.9, 2.2]])
	var wall_panel: Node3D = put(r, PaleWall.new(), "WardPanel", Vector3(-7.46, 0, cz + 1.0))
	wall_panel.flag = WardRoom.OPEN
	wall_panel.delay = 0.8
	box(wall_panel, "Sheet", Vector3(0.05, 2.2, 0.9), Vector3(0, 1.1, 0), "white", 0.002)
	solid(wall_panel, Vector3(0.06, 2.2, 0.9), Vector3(0, 1.1, 0))
	var room: Node3D = put(r, WardRoom.new(), "WardRoom")
	var amb: RoomAmbience = put(room, RoomAmbience.new(), "Ambience")
	amb.sound = "ward_night"
	amb.inside = AABB(Vector3(-7.4, 0.0, cz - 2.5), Vector3(5.6, 3.0, 5.0))
	amb.loudness = -20.0
	# four beds, two against each long wall, with curtains on rails between them. Bed 1 is the north bed nearest the door.
	var beds := [[-3.8, cz - 2.0, 1], [-6.0, cz - 2.0, 2], [-3.8, cz + 2.0, 3], [-6.0, cz + 2.0, 4]]
	for b in beds:
		_bed(r, Vector3(b[0], 0, b[1]))
		r.get_child(r.get_child_count() - 1).rotation_degrees.y = 90
		var north: bool = b[1] < cz
		label(r, "BED %d" % b[2], Vector3(b[0], 1.5, cz - 2.49 if north else cz + 2.49), Vector3(0, 0 if north else 180, 0), 0.07, Color(0.75, 0.78, 0.76), "barlow-condensed-latin-600-normal", false)
	for rail in [[-4.9, cz - 1.5], [-4.9, cz + 1.5]]:
		rod(r, "CurtainRail", Vector3(rail[0], 2.35, rail[1] - 0.8), Vector3(rail[0], 2.35, rail[1] + 0.8), 0.012, "steel", 6)
		var curtain := box(r, "Curtain", Vector3(0.02, 1.6, 1.4), Vector3(rail[0], 1.5, rail[1]), "fabric", 0.01)
		curtain.scale = Vector3(1, 1, 1)
	# her sling hangs on Bed 1's rail, and the band appears there when the mirror is covered
	var sling := interactive(r, Inspect.new(), "Sling", {"prompt": "Look at the sling", "text": "A child's sling, on the rail of Bed 1. The cloth is faded to the colour of the wall."}, Vector3(-4.6, 0.9, cz - 2.43))
	box(sling, "Cloth", Vector3(0.22, 0.28, 0.02), Vector3.ZERO, "fabric", 0.02, Vector3(0, 0, 8))
	solid(sling, Vector3(0.26, 0.3, 0.1), Vector3.ZERO)
	var band: Node3D = interactive(room, Readable.new(), "Band", {"prompt": "Look at the hospital band", "clue": "evidence_band_mara"}, Vector3(-3.8, 0.8, cz - 1.5))
	box(band, "Strap", Vector3(0.22, 0.012, 0.035), Vector3.ZERO, "white", 0.003, Vector3(0, 20, 0))
	box(band, "Clasp", Vector3(0.025, 0.02, 0.04), Vector3(0.09, 0.0, 0.0), "steel", 0.004, Vector3(0, 20, 0))
	solid(band, Vector3(0.26, 0.1, 0.1), Vector3.ZERO)
	# the chair beside Bed 1, with the white coat over it
	var chair := group(r, "WardChair", Vector3(-2.9, 0, cz - 1.15), 20)
	box(chair, "Seat", Vector3(0.42, 0.04, 0.42), Vector3(0, 0.46, 0), "plastic", 0.006)
	box(chair, "Back", Vector3(0.42, 0.4, 0.04), Vector3(0, 0.7, -0.19), "plastic", 0.006)
	for p in [[-0.18, -0.18], [-0.18, 0.18], [0.18, -0.18], [0.18, 0.18]]:
		rod(chair, "Leg", Vector3(p[0], 0, p[1]), Vector3(p[0], 0.44, p[1]), 0.014, "chrome", 6)
	solid(chair, Vector3(0.44, 0.9, 0.44), Vector3(0, 0.45, 0))
	var drape: Node3D = interactive(chair, Pickup.new(), "Coat", {"item": "lab_coat", "prompt": "Take the white coat", "thought": "The same white coat. It is your size."}, Vector3(0, 0, 0))
	box(drape, "Over", Vector3(0.5, 0.05, 0.56), Vector3(0, 0.51, 0.0), "white", 0.02)
	box(drape, "Hanging", Vector3(0.5, 0.5, 0.05), Vector3(0, 0.27, 0.27), "white", 0.02)
	box(drape, "Behind", Vector3(0.46, 0.45, 0.04), Vector3(0, 0.68, -0.23), "white", 0.02)
	solid(drape, Vector3(0.5, 0.5, 0.5), Vector3(0, 0.4, 0.0))
	# the sink and the mirror on the west wall
	var sink := group(r, "Sink", Vector3(-7.2, 0, cz - 0.35))
	box(sink, "Basin", Vector3(0.5, 0.16, 0.55), Vector3(0, 0.88, 0), "white", 0.03)
	box(sink, "Pedestal", Vector3(0.2, 0.8, 0.26), Vector3(-0.1, 0.4, 0), "white", 0.02)
	rod(sink, "Tap", Vector3(-0.2, 0.96, 0), Vector3(-0.1, 1.06, 0), 0.015, "chrome", 8)
	solid(sink, Vector3(0.5, 1.0, 0.55), Vector3(0, 0.5, 0))
	var mirror := interactive(room, WardMirror.new(), "Mirror", {}, Vector3(-7.37, 1.55, cz - 0.35), 90)
	box(mirror, "Frame", Vector3(0.94, 1.24, 0.03), Vector3(0, 0, 0.012), "steel", 0.008)
	var glass_mat := StandardMaterial3D.new()
	glass_mat.albedo_color = Color(0.30, 0.38, 0.40)
	glass_mat.emission_enabled = true
	glass_mat.emission = Color(0.10, 0.14, 0.15)
	glass_mat.roughness = 0.1
	var glass := box(mirror, "Glass", Vector3(0.86, 1.16, 0.004), Vector3(0, 0, 0.03), "white", 0.001)
	glass.material_override = glass_mat
	_unshadowed(glass)
	# the reflection: a flat dark bust behind the glass, that the room's script moves and grows
	var ghost := StandardMaterial3D.new()
	ghost.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ghost.albedo_color = Color(0.03, 0.04, 0.06, 0.32)
	ghost.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var fig := group(mirror, "Figure", Vector3(0, -0.56, 0.036))
	var body := lathe(fig, "Body", [Vector2(0.001, 0.0), Vector2(0.27, 0.0), Vector2(0.27, 0.28), Vector2(0.2, 0.44), Vector2(0.07, 0.5), Vector2(0.001, 0.52)], "void", Vector3.ZERO, Vector3.ZERO, 20)
	body.scale = Vector3(1, 1, 0.03)
	var head := mesh(fig, "Head", _ball(0.11), "void", Vector3(0, 0.68, 0))
	head.scale = Vector3(0.9, 1.15, 0.03)
	var smear_mat := StandardMaterial3D.new()
	smear_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smear_mat.albedo_color = Color(0.55, 0.6, 0.62, 0.3)
	smear_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var smear := mesh(fig, "Smear", _ball(0.085), "white", Vector3(0, 0.68, 0.005))
	smear.scale = Vector3(0.9, 1.15, 0.03)
	smear.material_override = smear_mat
	for m in [body, head]:
		m.material_override = ghost
		_unshadowed(m)
	_unshadowed(smear)
	var cover := group(mirror, "Cover", Vector3(0, 0.1, 0.05))
	box(cover, "Coat", Vector3(0.9, 1.3, 0.05), Vector3(0, 0, 0), "white", 0.02)
	box(cover, "Collar", Vector3(0.3, 0.12, 0.07), Vector3(0, 0.62, 0.0), "white", 0.03)
	cover.visible = false
	solid(mirror, Vector3(0.94, 1.24, 0.12), Vector3(0, 0, 0.06))
	# the monitor, the night light and a cold light over the room
	var mon := group(room, "Monitor", Vector3(-7.0, 1.3, cz - 1.4))
	box(mon, "Case", Vector3(0.3, 0.24, 0.14), Vector3.ZERO, "black", 0.01)
	box(mon, "Screen", Vector3(0.26, 0.17, 0.01), Vector3(0, 0.0, 0.075), "screen_on", 0.002)
	rod(mon, "Pole", Vector3(0, -0.12, 0), Vector3(0, -1.3, 0), 0.015, "steel", 6)
	box(mon, "Foot", Vector3(0.4, 0.03, 0.4), Vector3(0, -1.3, 0), "steel_dark", 0.006)
	var mon_light := OmniLight3D.new()
	mon_light.light_color = Color(0.3, 1.0, 0.6)
	mon_light.light_energy = 0.25
	mon_light.omni_range = 2.5
	put(mon, mon_light, "Glow", Vector3(0, 0, 0.3))
	var bulb := mesh(room, "NightBulb", _ball(0.045), "white", Vector3(-6.6, 0.5, cz - 2.44))
	bulb.material_override = StandardMaterial3D.new()
	bulb.material_override.albedo_color = Color(0.9, 0.85, 0.75)
	bulb.material_override.emission_enabled = true
	bulb.material_override.emission = Color(1.0, 0.85, 0.6)
	bulb.material_override.emission_energy_multiplier = 0.0
	var nl := OmniLight3D.new()
	nl.light_color = Color(1.0, 0.82, 0.6)
	nl.omni_range = 4.5
	nl.light_energy = 0.0
	put(room, nl, "NightLight", Vector3(-6.6, 0.7, cz - 2.2))
	var cold := OmniLight3D.new()
	cold.light_color = Color(0.7, 0.82, 1.0)
	cold.omni_range = 6.0
	cold.light_energy = 0.55
	put(r, cold, "Cold", Vector3(-4.6, 2.4, cz))

# --- Door 013: The Coat on the Hook -------------------------------------------------------------
## Her father's office at night: a desk with a lamp that is off, a camp bed with a child's blanket, a shelf, and an inner door
## in the west wall with a frosted glass panel. Behind it, dark (and later the white light). The shape with no face stands
## in that doorway; the coat that it really was hangs on the back of the same door.
func _room_office(r: Node3D) -> void:
	var cz := -51.2
	slab(r, "Floor", -7.4, -1.8, cz - 2.5, cz + 2.5, 0, "wood_world")
	slab(r, "Ceiling", -7.4, -1.8, cz - 2.5, cz + 2.5, 2.8, "ceiling_world", false)
	wall(r, 0, cz + 2.6, -7.6, -1.7, 2.8)
	wall(r, 0, cz - 2.6, -7.6, -1.7, 2.8)
	wall(r, 2, -7.5, cz - 2.7, cz + 2.7, 2.8, [[cz, 0.96, 2.12]])
	var room: Node3D = put(r, CoatRoom.new(), "CoatRoom")
	box(r, "Rug", Vector3(2.6, 0.012, 1.8), Vector3(-4.3, 0.006, cz + 0.2), "fabric", 0.004)
	# the inner door, with frosted glass and a hook on the office side
	var inner := group(room, "InnerDoor", Vector3(-7.42, 0, cz + 0.46))
	for z in [0.03, -0.95]:
		box(r, "Jamb", Vector3(0.24, 2.14, 0.05), Vector3(-7.5, 1.07, cz + 0.46 + z - 0.02), "wood", 0.006)
	box(r, "Lintel", Vector3(0.24, 0.06, 1.0), Vector3(-7.5, 2.15, cz), "wood", 0.006)
	var pivot := group(inner, "Pivot")
	var leaf := group(pivot, "Leaf")
	box(leaf, "Panel", Vector3(0.045, 2.08, 0.9), Vector3(0, 1.04, -0.46), "wood", 0.006)
	var frost := StandardMaterial3D.new()
	frost.albedo_color = Color(0.55, 0.6, 0.62)
	frost.roughness = 0.9
	frost.emission_enabled = true
	frost.emission = Color(0.55, 0.7, 0.85)
	frost.emission_energy_multiplier = 0.9
	var glass := box(leaf, "Glass", Vector3(0.05, 0.62, 0.52), Vector3(0, 1.55, -0.46), "white", 0.002)
	glass.material_override = frost
	_unshadowed(glass)
	rod(leaf, "Handle", Vector3(0.03, 1.0, -0.82), Vector3(0.09, 1.0, -0.82), 0.012, "brass", 8)
	rod(leaf, "Hook", Vector3(0.025, 1.86, -0.46), Vector3(0.08, 1.88, -0.46), 0.008, "brass", 6)
	var coat: Node3D = interactive(leaf, CoatOnHook.new(), "Coat", {}, Vector3(0.12, 0, -0.46))
	var body := lathe(coat, "Body", [Vector2(0.24, 0.62), Vector2(0.23, 1.0), Vector2(0.21, 1.4), Vector2(0.22, 1.66), Vector2(0.15, 1.78), Vector2(0.05, 1.84)], "white", Vector3.ZERO, Vector3.ZERO, 20)
	body.scale = Vector3(0.35, 1.0, 1.0)
	for zz in [-0.21, 0.21]:
		var sleeve := lathe(coat, "Sleeve", [Vector2(0.045, -0.62), Vector2(0.05, -0.2), Vector2(0.06, 0.0), Vector2(0.02, 0.04)], "white", Vector3(0, 1.64, zz), Vector3(zz * 20, 0, 0), 10)
		sleeve.scale = Vector3(0.6, 1.0, 1.0)
	box(coat, "Badge", Vector3(0.01, 0.07, 0.05), Vector3(0.09, 1.42, 0.1), "white", 0.002)
	box(coat, "BadgeStripe", Vector3(0.012, 0.015, 0.05), Vector3(0.09, 1.45, 0.1), "steel_dark", 0.001)
	solid(coat, Vector3(0.16, 1.2, 0.5), Vector3(0.04, 1.2, 0))
	# the doorway stays shut to the player until the coat has been looked at
	var stop := solid(room, Vector3(0.12, 2.1, 0.95), Vector3(-7.62, 1.05, cz))
	stop.name = "Blocker"
	# the shape: tall, no face, standing just past the threshold
	var shape := group(room, "Shape", Vector3(-7.85, 0, cz))
	lathe(shape, "Body", [Vector2(0.001, 0.0), Vector2(0.26, 0.0), Vector2(0.27, 0.6), Vector2(0.25, 1.2), Vector2(0.27, 1.55), Vector2(0.2, 1.66), Vector2(0.07, 1.7), Vector2(0.001, 1.71)], "void", Vector3.ZERO, Vector3.ZERO, 20)
	var head := mesh(shape, "Head", _ball(0.115), "void", Vector3(0, 1.83, 0))
	head.scale = Vector3(0.9, 1.15, 0.95)
	for zz in [-0.27, 0.27]:
		rod(shape, "Arm", Vector3(0, 1.58, zz), Vector3(0.03, 0.9, zz * 1.05), 0.055, "void", 10)
	var haze := StandardMaterial3D.new()        # faint cold light behind it, so it shows as a shape and not as more dark
	haze.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	haze.albedo_color = Color(0.11, 0.14, 0.18)
	var back := box(shape, "Haze", Vector3(0.02, 2.4, 1.3), Vector3(-1.0, 1.2, 0), "white", 0.001)
	back.material_override = haze
	_unshadowed(back)
	var behind := OmniLight3D.new()
	behind.light_color = Color(0.6, 0.74, 0.92)
	behind.omni_range = 5.0
	behind.light_energy = 0.9
	behind.shadow_enabled = true
	put(room, behind, "Behind", Vector3(-8.9, 1.7, cz))
	# the desk and its lamp, which is off until the end
	var desk := group(r, "Desk", Vector3(-4.6, 0, cz - 1.95))
	box(desk, "Top", Vector3(1.5, 0.04, 0.7), Vector3(0, 0.76, 0), "wood", 0.008)
	box(desk, "Drawers", Vector3(0.45, 0.72, 0.62), Vector3(0.5, 0.37, 0), "wood", 0.008)
	for p in [[-0.7, -0.3], [-0.7, 0.3]]:
		box(desk, "Leg", Vector3(0.05, 0.74, 0.05), Vector3(p[0], 0.37, p[1]), "wood", 0.004)
	solid(desk, Vector3(1.5, 0.78, 0.7), Vector3(0, 0.39, 0))
	for k in 4:
		box(desk, "Paper", Vector3(0.21, 0.003, 0.29), Vector3(-0.45 + k * 0.12, 0.782 + k * 0.003, 0.05 * (k % 2)), "white", 0.0005, Vector3(0, k * 13 - 20, 0))
	lathe(desk, "LampBase", [Vector2(0.001, 0), Vector2(0.08, 0), Vector2(0.07, 0.02), Vector2(0.001, 0.025)], "black", Vector3(-0.55, 0.78, -0.2))
	rod(desk, "LampArm", Vector3(-0.55, 0.8, -0.2), Vector3(-0.45, 1.15, -0.1), 0.01, "black", 8)
	lathe(desk, "LampShade", [Vector2(0.03, 0.0), Vector2(0.09, -0.1), Vector2(0.085, -0.1), Vector2(0.025, 0.0)], "black", Vector3(-0.45, 1.17, -0.1), Vector3.ZERO, 16)
	var bulb := mesh(room, "LampBulb", _ball(0.03), "lamp_warm", Vector3(-5.05, 1.1, cz - 2.05))
	_unshadowed(bulb)
	var lamp := OmniLight3D.new()
	lamp.light_color = Color(1.0, 0.85, 0.65)
	lamp.omni_range = 5.5
	lamp.light_energy = 1.3
	put(room, lamp, "Lamp", Vector3(-5.05, 1.0, cz - 2.0))
	var chair := group(r, "DeskChair", Vector3(-4.7, 0, cz - 1.25), 180)
	box(chair, "Seat", Vector3(0.48, 0.06, 0.46), Vector3(0, 0.47, 0), "leather", 0.02)
	box(chair, "Back", Vector3(0.48, 0.55, 0.06), Vector3(0, 0.82, -0.22), "leather", 0.02)
	rod(chair, "Stem", Vector3(0, 0.05, 0), Vector3(0, 0.45, 0), 0.025, "chrome", 8)
	solid(chair, Vector3(0.5, 1.1, 0.5), Vector3(0, 0.55, 0))
	# the camp bed, with her blanket
	var bed: Node3D = interactive(room, CampBed.new(), "CampBed", {}, Vector3(-4.2, 0, cz + 1.85))
	for x in [-0.68, 0.68]:
		rod(bed, "Leg", Vector3(x, 0, -0.27), Vector3(x * 0.9, 0.3, 0.27), 0.012, "steel_dark", 6)
		rod(bed, "Leg", Vector3(x, 0, 0.27), Vector3(x * 0.9, 0.3, -0.27), 0.012, "steel_dark", 6)
	for zz in [-0.29, 0.29]:
		rod(bed, "Rail", Vector3(-0.72, 0.31, zz), Vector3(0.72, 0.31, zz), 0.014, "steel_dark", 8)
	box(bed, "Canvas", Vector3(1.42, 0.02, 0.58), Vector3(0, 0.31, 0), "fabric", 0.004)
	box(bed, "Pillow", Vector3(0.32, 0.08, 0.4), Vector3(0.52, 0.36, 0), "white", 0.03)
	box(bed, "Blanket", Vector3(0.95, 0.05, 0.62), Vector3(-0.18, 0.35, 0), "orange", 0.02, Vector3(0, 0, 2))
	box(bed, "BlanketDrop", Vector3(0.9, 0.22, 0.02), Vector3(-0.18, 0.24, -0.32), "orange", 0.008)
	solid(bed, Vector3(1.5, 0.42, 0.62), Vector3(0, 0.21, 0))
	# a shelf of files against the north wall, by the inner door
	var shelf := group(r, "Shelf", Vector3(-6.8, 0, cz - 2.25))
	box(shelf, "Frame", Vector3(0.9, 1.9, 0.32), Vector3(0, 0.95, 0), "steel_dark", 0.008)
	for k in 4:
		for j in 6:
			box(shelf, "File", Vector3(0.1, 0.3, 0.26), Vector3(-0.32 + j * 0.13, 0.3 + k * 0.42, 0.01), ["leather", "black", "plastic"][(j + k) % 3], 0.004)
	solid(shelf, Vector3(0.9, 1.9, 0.32), Vector3(0, 0.95, 0))
	clock(r, Vector3(-4.6, 2.1, cz - 2.48), 0, 2, 40)
	var amb: RoomAmbience = put(room, RoomAmbience.new(), "Ambience")
	amb.sound = "office_night"
	amb.inside = AABB(Vector3(-7.4, 0.0, cz - 2.5), Vector3(5.6, 3.0, 5.0))
	amb.loudness = -18.0
	# behind the inner door: the white light, once the coat has been looked at
	_alcove_west(group(room, "Beyond"), -7.5, cz, false)

## A small white room off the west wall of a room on the left of the corridor.
func _alcove_west(r: Node3D, wx: float, cz: float, with_exit: bool) -> void:
	slab(r, "AlcoveFloor", wx - 2.4, wx, cz - 1.4, cz + 1.4, 0, "white_void")
	box(r, "AlcoveBack", Vector3(0.1, 3, 2.8), Vector3(wx - 2.4, 1.5, cz), "white_void")
	solid(r, Vector3(0.1, 3, 2.8), Vector3(wx - 2.4, 1.5, cz))
	for z in [cz - 1.4, cz + 1.4]:
		box(r, "AlcoveSide", Vector3(2.4, 3, 0.1), Vector3(wx - 1.2, 1.5, z), "white_void")
		solid(r, Vector3(2.4, 3, 0.1), Vector3(wx - 1.2, 1.5, z))
	box(r, "AlcoveTop", Vector3(2.4, 0.1, 2.8), Vector3(wx - 1.2, 2.85, cz), "white_void")
	var light := SpotLight3D.new()
	light.light_color = Color(1, 0.96, 0.88)
	light.light_energy = 14.0
	light.spot_range = 9.0
	light.spot_angle = 48.0
	light.shadow_enabled = true
	put(r, light, "Spill", Vector3(wx - 2.2, 1.4, cz), Vector3(0, -90, 0))
	if not with_exit:
		return
	var exit := Area3D.new()
	put(root, exit, "Exit", Vector3(wx - 1.1, 1.2, cz))
	var s := CollisionShape3D.new()
	s.shape = BoxShape3D.new()
	s.shape.size = Vector3(1.2, 2.4, 2.4)
	put(exit, s, "Shape")

func _unshadowed(m: MeshInstance3D) -> MeshInstance3D:
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m

# --- Door 007 (placeholder): the white room at the end of what is built so far -----------------------------------------------
## It sits behind the pale wall of Door 006. When Door 007 is built, this room and the Exit trigger are what get replaced.
func _room_light(r: Node3D, cz: float, with_exit: bool) -> void:
	slab(r, "Floor", 7.4, 9.9, cz - 1.4, cz + 1.4, 0, "white_void")
	box(r, "Back", Vector3(0.1, 3, 2.8), Vector3(9.9, 1.5, cz), "white_void")
	for z in [cz - 1.4, cz + 1.4]:
		box(r, "Side", Vector3(2.3, 3, 0.1), Vector3(8.75, 1.5, z), "white_void")
		solid(r, Vector3(2.3, 3, 0.1), Vector3(8.75, 1.5, z))
	box(r, "Top", Vector3(2.3, 0.1, 2.8), Vector3(8.75, 2.85, cz), "white_void")
	solid(r, Vector3(0.1, 3, 2.8), Vector3(9.9, 1.5, cz))
	var light := SpotLight3D.new()
	light.light_color = Color(1, 0.96, 0.88)
	light.light_energy = 14.0
	light.spot_range = 9.0
	light.spot_angle = 48.0
	light.shadow_enabled = true
	put(r, light, "Spill", Vector3(9.7, 1.4, cz), Vector3(0, 90, 0))
	if not with_exit:
		return
	var exit := Area3D.new()
	put(root, exit, "Exit", Vector3(8.6, 1.2, cz))
	var s := CollisionShape3D.new()
	s.shape = BoxShape3D.new()
	s.shape.size = Vector3(1.2, 2.4, 2.4)
	put(exit, s, "Shape")

func _stranger(at: Node, pos := Vector3(0.45, 0, -23.4), node_name := "Stranger", yaw := 0.0) -> void:
	var s := group(at, node_name, pos, yaw)
	for x in [-0.10, 0.10]:
		lathe(s, "Boot", [Vector2(0.065, 0.0), Vector2(0.06, 0.12), Vector2(0.055, 0.50)], "rubber", Vector3(x, 0, 0), Vector3.ZERO, 14)
	lathe(s, "Coat", [Vector2(0.275, 0.40), Vector2(0.25, 0.70), Vector2(0.215, 1.00), Vector2(0.215, 1.22), Vector2(0.185, 1.33), Vector2(0.09, 1.42)], "raincoat", Vector3.ZERO, Vector3.ZERO, 28)
	for x in [-1.0, 1.0]:
		lathe(s, "Sleeve", [Vector2(0.062, -0.56), Vector2(0.055, -0.3), Vector2(0.072, 0.0), Vector2(0.02, 0.05)], "raincoat", Vector3(x * 0.225, 1.28, 0.01), Vector3(0, 0, x * 7), 14)
	var hood := mesh(s, "Hood", _ball(0.155), "raincoat", Vector3(0, 1.52, -0.02))
	hood.scale = Vector3(0.92, 1.15, 1.0)
	var face := mesh(s, "Face", _ball(0.118), "void", Vector3(0, 1.505, 0.052))
	face.scale = Vector3(0.86, 1.12, 1.0)

# --- The room behind the main menu --------------------------------------------------------
func _menu_set() -> void:
	root = Node3D.new()
	root.name = "MenuSet"
	_environment(root)
	slab(root, "Floor", -3.4, 3.4, -3, 9, 0, "floor_world")
	slab(root, "Ceiling", -3.4, 3.4, -3, 9, 3.4, "concrete_world", false)
	wall(root, 0, -1.1, -3.6, 3.6, 3.4, [[0.0, 1.96, 2.62]])
	for x in [-3.5, 3.5]:
		wall(root, 2, x, -1, 9, 3.4)
	var d := group(root, "Door100", Vector3(0, 0, -1.1))
	for x in [-1.02, 1.02]:
		box(d, "Frame", Vector3(0.14, 2.62, 0.32), Vector3(x, 1.31, 0), "steel_dark", 0.015)
	box(d, "Frame", Vector3(2.18, 0.14, 0.32), Vector3(0, 2.56, 0), "steel_dark", 0.015)
	var pivot := group(d, "Pivot", Vector3(-0.94, 0, 0))
	var leaf := group(pivot, "Leaf", Vector3(0.94, 1.24, 0))
	box(leaf, "Panel", Vector3(1.86, 2.46, 0.08), Vector3.ZERO, "steel", 0.014)
	for y in [-0.72, 0.72]:
		box(leaf, "Plate", Vector3(1.58, 0.92, 0.024), Vector3(0, y, 0.046), "steel", 0.012)
	label(leaf, "100", Vector3(0, 0.72, 0.060), Vector3.ZERO, 0.50, Color(0.84, 0.81, 0.70))
	box(leaf, "LockPlate", Vector3(0.15, 0.34, 0.02), Vector3(0.78, 0, 0.05), "metal", 0.008)
	rod(leaf, "Handle", Vector3(0.80, 0.02, 0.11), Vector3(0.58, 0.02, 0.11), 0.014, "chrome")
	rod(leaf, "Spindle", Vector3(0.78, 0.02, 0.03), Vector3(0.78, 0.02, 0.11), 0.016, "chrome")
	pivot.rotation_degrees.y = 9
	box(root, "Beyond", Vector3(3, 3, 0.1), Vector3(0.4, 1.5, -2.6), "lamp_warm")
	var spill := SpotLight3D.new()
	spill.light_color = Color(1.0, 0.80, 0.52)
	spill.light_energy = 26.0
	spill.spot_range = 14.0
	spill.spot_angle = 40.0
	spill.shadow_enabled = true
	put(root, spill, "Spill", Vector3(1.3, 1.5, -2.3), Vector3(-6, 168, 0))
	var top := SpotLight3D.new()
	top.light_color = Color(0.72, 0.90, 0.88)
	top.light_energy = 3.2
	top.spot_range = 6.0
	top.spot_angle = 42.0
	top.shadow_enabled = true
	put(root, top, "Top", Vector3(0.0, 3.3, 1.3), Vector3(-68, 0, 0))
	_probe(root, Vector3(0, 1.7, 3), Vector3(7, 3.6, 12.2))
	var cam := Camera3D.new()
	cam.fov = 46
	put(root, cam, "Camera", Vector3(-1.55, 1.35, 5.2), Vector3(1.5, 2, 0))
	finish("res://scenes/main/menu_set.tscn")
