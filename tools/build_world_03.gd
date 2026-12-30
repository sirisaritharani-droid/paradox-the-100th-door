extends PrisonKit
## Builds scenes/worlds/world_03_prison/prison.tscn.
## Run:  timeout 120 godot --headless res://tools/build_world_03.tscn
## It OVERWRITES that scene. Once you start moving things by hand in the editor, stop running it.
## It does not touch Worlds 1 and 2: it only writes the prison materials and prison.tscn.

const FIRST_DOOR_AT := 288.0    ## degrees clockwise from north. Five cells, 72 apart, leaving the south clear to arrive in.
const RINGS := ["Ring1_Saved", "Ring2_Deleted", "Ring3_Copies", "Ring4_Locked"]
const TOWER_H := 30.0
const BUILT := [41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60]     ## the doors that open: each has a room behind it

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
	_room_041()
	_room_042()
	_room_043()
	_room_044()
	_room_045()
	_room_046()
	_room_047()
	_room_048()
	_room_049()
	_room_050()
	_room_051()
	_room_052()
	_room_053()
	_room_054()
	_room_055()
	_room_056()
	_room_057()
	_room_058()
	_room_059()
	_room_060()
	_lift()
	var arrival: Array = Worlds.info(3).arrival
	_landing(group(root, "Landing", Vector3(arrival[0], 0, arrival[2])))
	var spawn := Marker3D.new()
	put(root, spawn, "Spawn", Vector3(arrival[0], arrival[1], arrival[2]), Vector3(0, rad_to_deg(arrival[3]), 0))
	DirAccess.make_dir_recursive_absolute("res://scenes/worlds/world_03_prison")
	finish("res://scenes/worlds/world_03_prison/prison.tscn")

const GONE := [3, 12, 19, 35]      ## the 9 degree pieces of ring 2 whose floor is missing: none in front of a door or the lift
const LIFT_AT := 252.0       ## degrees: between cell 045 below and cell 046 above
const LIFT_R := 11.2          ## the middle of the deck: its outer edge meets the walkway of ring 2

## The lift: a deck with three rails, open towards the ring, on an arm from the tower. In its own frame -z is outward.
func _lift() -> void:
	var lift: Node3D = put(root, Lift.new(), "Lift", around(LIFT_AT, LIFT_R), Vector3(0, -LIFT_AT, 0))
	box(lift, "Deck", Vector3(2.4, 0.2, 2.4), Vector3(0, -0.095, 0), "prison_steel", 0.02)
	solid(lift, Vector3(2.4, 0.2, 2.4), Vector3(0, -0.1, 0))
	box(lift, "Arm", Vector3(0.6, 0.25, 7.8), Vector3(0, -0.16, 5.1), "prison_door", 0.02)
	for side in [[Vector3(-1.17, 0, 0), Vector3(0.06, 0.08, 2.4)], [Vector3(1.17, 0, 0), Vector3(0.06, 0.08, 2.4)], [Vector3(0, 0, 1.17), Vector3(2.4, 0.08, 0.06)]]:
		box(lift, "Rail", side[1], side[0] + Vector3(0, 1.0, 0), "prison_teal", 0.01)
		solid(lift, Vector3(side[1].x, 1.1, side[1].z), side[0] + Vector3(0, 0.55, 0))
	for x in [-1.17, 1.17]:
		for z in [-1.17, 1.17]:
			box(lift, "Post", Vector3(0.08, 1.0, 0.08), Vector3(x, 0.5, z), "prison_steel", 0.01)
	for spot in [["Button", 1, 0.95], ["ButtonDown", -1, -0.95]]:
		var x: float = spot[2]
		var button: Node3D = interactive(lift, LiftButton.new(), spot[0], {"step": spot[1]}, Vector3(x, 1.05, 0.55))
		box(button, "Case", Vector3(0.14, 0.22, 0.22), Vector3.ZERO, "prison_door", 0.02)
		box(button, "Cap", Vector3(0.04, 0.12, 0.12), Vector3(-0.08 * signf(x), 0, 0), "prison_lamp_on" if spot[1] > 0 else "prison_white", 0.01)
		rod(button, "Stem", Vector3(0.1 * signf(x), -1.05, 0), Vector3(0.08 * signf(x), 0.0, 0), 0.025, "prison_steel", 6)
		solid(button, Vector3(0.2, 0.26, 0.26), Vector3.ZERO)

## What holds the player on an upper ring: an unseen rail along the inner edge, with a gap where the lift comes, and round
## the places where the floor is gone.
func _ring_edges(r: Node3D, gaps: bool) -> void:
	var inner := RADIUS - WALK
	var half := rad_to_deg(asin(1.2 / inner))
	for k in 40:
		var from := k * 9.0
		var to := from + 9.0
		if gaps and k in GONE:
			arc(r, "Edge", from, to, 1, RADIUS - 1.8, -0.15, 0.07, 0.05, "prison_teal")
			var chord := 2.0 * (RADIUS - 1.8) * sin(deg_to_rad(4.5))
			solid(r, Vector3(chord, 1.1, 0.1), around(from + 4.5, RADIUS - 1.8, 0.55), Vector3(0, -from - 4.5, 0))
			for deg in [from, to]:
				solid(r, Vector3(0.1, 1.1, 1.8), around(deg, inner + 0.9, 0.55), Vector3(0, -deg, 0))
			continue
		var parts := [[from, to]]
		if from < LIFT_AT + half and to > LIFT_AT - half:
			parts = []
			if from < LIFT_AT - half:
				parts.append([from, LIFT_AT - half])
			if to > LIFT_AT + half:
				parts.append([LIFT_AT + half, to])
		for p in parts:
			var chord: float = 2.0 * (inner + 0.05) * sin(deg_to_rad(p[1] - p[0]) * 0.5)
			var mid_deg: float = (p[0] + p[1]) * 0.5
			solid(r, Vector3(chord + 0.02, 1.1, 0.1), around(mid_deg, inner + 0.05, 0.55), Vector3(0, -mid_deg, 0))
			arc(r, "Rail", p[0], p[1], 1, inner, 1.0, 0.08, 0.08, "prison_steel")
			arc(r, "Edge", p[0], p[1], 1, inner - 0.02, -0.15, 0.07, 0.05, "prison_teal")

## One ring: its five cell doors and the wall between them. Ring 1 has the floor the player walks on.
## The rings above are only looked at, so they have no bodies.
func _ring(r: Node3D, i: int) -> void:
	var ground := i == 0
	var walkable := i <= 3
	if ground:
		floor_disc(r, RADIUS + 0.3, "prison_floor")
		for radius in [6.0, 11.0]:
			arc(r, "FloorLine", 0.0, 360.0, 48, radius, 0.006, 0.012, 0.06, "prison_teal")
		var wake := group(r, "Wake")
		for n in 5:
			var deg := FIRST_DOOR_AT + 72.0 * n
			box(wake, "Ray", Vector3(0.07, 0.012, 12.6), around(deg, 9.0, 0.007), "prison_white", 0.003, Vector3(0, -deg, 0))
	else:
		var mid := RADIUS - WALK * 0.5
		for k in 40:
			if i == 1 and k in GONE:      # pieces of the Deleted ring are gone, and grey blocks stand where things were
				# only the strip by the cells is left, and a grey block stands where the rest was
				arc(r, "Walk", k * 9.0, (k + 1) * 9.0, 1, RADIUS - 0.9, -0.15, 0.3, 1.8, "prison_floor", true)
				box(r, "Gone", Vector3(1.0, 0.8, 1.0), around(k * 9.0 + 4.5, mid - 1.0, -0.3), "prison_ghost", 0.02, Vector3(0, -k * 9.0, 0))
				continue
			arc(r, "Walk", k * 9.0, (k + 1) * 9.0, 1, mid, -0.15, 0.3, WALK, "prison_floor", walkable)
		if walkable:
			_ring_edges(r, i == 1)
		else:
			arc(r, "Rail", 0.0, 360.0, 40, RADIUS - WALK, 1.0, 0.08, 0.08, "prison_steel")
			arc(r, "Edge", 0.0, 360.0, 40, RADIUS - WALK - 0.02, -0.15, 0.07, 0.05, "prison_teal")
		for k in 20:
			if walkable and k == int(LIFT_AT / 18.0):
				continue
			box(r, "Post", Vector3(0.08, 1.0, 0.08), around(k * 18.0, RADIUS - WALK, 0.5), "prison_steel", 0.01)
	for n in 5:
		var deg := FIRST_DOOR_AT + 72.0 * n
		var number := 41 + i * 5 + n
		cell(r, number, deg, walkable, number in BUILT)
		var half := rad_to_deg(atan(DOOR_HALF / RADIUS))
		arc(r, "Wall", deg + half, deg + 72.0 - half, 6, RADIUS + 0.1, RING_H * 0.5 - 0.1, RING_H, 0.3, "prison_wall", walkable)
		arc(r, "Above", deg - half, deg + half, 1, RADIUS + 0.1, (RING_H + 3.9) * 0.5, RING_H - 3.9, 0.3, "prison_wall")
		if ground:
			arc(r, "Band", deg + half, deg + 72.0 - half, 6, RADIUS - 0.08, 4.7, 0.05, 0.04, "prison_teal")
		match i:
			2:      # Copies: the same chair again and again
				for k in 3:
					_chair(r, deg + 20.0 + k * 16.0)
			3:      # Locked: bars of white light
				for k in 4:
					box(r, "LightBar", Vector3(0.1, 4.0, 0.1), around(deg + 18.0 + k * 12.0, RADIUS - 0.12, 2.0), "prison_white", 0.01)
	if walkable:
		for deg in [324.0, 108.0]:
			var light := OmniLight3D.new()
			light.light_color = Color(0.62, 0.86, 0.95)
			light.light_energy = 1.6
			light.omni_range = 16.0
			put(r, light, "Light", around(deg, 9.0, 4.0))

func _chair(at: Node, deg: float) -> void:
	var c := group(at, "Chair", around(deg, RADIUS - 0.6), -deg)
	solid(c, Vector3(0.65, 1.2, 0.65), Vector3(0, 0.6, 0))
	box(c, "Seat", Vector3(0.6, 0.08, 0.6), Vector3(0, 0.55, 0), "prison_ghost", 0.02)
	box(c, "Back", Vector3(0.6, 0.7, 0.08), Vector3(0, 0.9, -0.26), "prison_ghost", 0.02)
	for x in [-0.24, 0.24]:
		box(c, "Leg", Vector3(0.08, 0.55, 0.5), Vector3(x, 0.275, 0), "prison_ghost", 0.01)

## Where the cell of door n is, in degrees round its ring.
func _deg(n: int) -> float:
	return FIRST_DOOR_AT + 72.0 * ((n - 41) % 5)

## A room behind a cell door of ring 1, with its own quiet bed of sound.
func _room(n: int, node_name: String, width: float, depth: float, ambience: String) -> Node3D:
	var r := cell_room(root, node_name, _deg(n), width, depth)
	r.position.y = RING_H * ((n - 41) / 5)      # rooms of an upper ring are up with their door
	var turn := Transform3D(Basis(Vector3.UP, deg_to_rad(-_deg(n))), r.position)
	var bed: RoomAmbience = put(r, RoomAmbience.new(), "Ambience")
	bed.sound = ambience
	bed.inside = turn * AABB(Vector3(3.75, -0.5, -7.5 - depth * 0.5), Vector3(width, 4.0, depth))
	bed.loudness = -16.0
	return r

## Door 041: a child's chair and a very big computer, asleep.
func _room_041() -> void:
	var r := _room(41, "Room041_SwitchOn", 8.0, 8.0, "bed_switch")
	var room: Node3D = put(r, SwitchRoom.new(), "SwitchRoom")
	block(room, "Desk", Vector3(1.4, 0.85, 3.4), Vector3(10.9, 0.425, -7.5), "prison_steel")
	box(room, "Neck", Vector3(0.4, 0.4, 0.9), Vector3(11.15, 1.05, -7.5), "prison_door", 0.04)
	block(room, "Monitor", Vector3(0.55, 1.95, 2.8), Vector3(11.15, 2.15, -7.5), "prison_ghost")
	box(room, "Screen", Vector3(0.04, 1.55, 2.3), Vector3(10.86, 2.18, -7.5), "prison_dark", 0.005)
	block(room, "Tower", Vector3(0.9, 1.5, 0.6), Vector3(11.0, 0.75, -10.1), "prison_ghost")
	for i in 14:
		for j in 3:
			box(room, "Key", Vector3(0.09, 0.04, 0.09), Vector3(10.45 + 0.12 * j, 0.87, -8.75 + 0.12 * i), "prison_ghost", 0.008)
	var button: Node3D = interactive(room, SwitchButton.new(), "Button", {}, Vector3(10.42, 0.85, -6.5))
	lathe(button, "Ring", [Vector2(0.24, 0.0), Vector2(0.22, 0.06), Vector2(0.001, 0.061)], "prison_door")
	var cap := group(button, "Cap")
	lathe(cap, "Top", [Vector2(0.17, 0.05), Vector2(0.15, 0.13), Vector2(0.001, 0.155)], "prison_lens")
	solid(button, Vector3(0.5, 0.2, 0.5), Vector3(0, 0.1, 0))
	# her drawing: a sun with two legs, on the glass
	var picture: Node3D = interactive(room, ScreenPicture.new(), "Drawing", {"clue": "evidence_first_file", "prompt": "Look at the picture"}, Vector3(10.825, 2.3, -7.5))
	for i in 12:
		var t0 := TAU * i / 12.0
		var t1 := TAU * (i + 1) / 12.0
		var wob := 0.3 + 0.02 * sin(i * 2.3)
		var wob2 := 0.3 + 0.02 * sin((i + 1) * 2.3)
		crayon(picture, Vector3(0, sin(t0), cos(t0)) * wob, Vector3(0, sin(t1), cos(t1)) * wob2)
		if sin(t0) > -0.6:
			crayon(picture, Vector3(0, sin(t0), cos(t0)) * 0.37, Vector3(0, sin(t0 + 0.08), cos(t0 + 0.08)) * 0.52)
	for z in [-0.12, 0.11]:
		crayon(picture, Vector3(0, -0.3, z), Vector3(0, -0.66, z * 1.4))
		crayon(picture, Vector3(0, -0.66, z * 1.4), Vector3(0, -0.66, z * 2.4))
	solid(picture, Vector3(0.04, 1.3, 1.5), Vector3(0.01, -0.1, 0))
	# the child's chair
	var chair := group(room, "Chair", Vector3(9.5, 0, -5.7), 20.0)
	box(chair, "Seat", Vector3(0.42, 0.06, 0.42), Vector3(0, 0.34, 0), "prison_ghost", 0.02)
	box(chair, "Back", Vector3(0.06, 0.42, 0.42), Vector3(-0.19, 0.56, 0), "prison_ghost", 0.02)
	for x in [-0.17, 0.17]:
		for z in [-0.17, 0.17]:
			box(chair, "Leg", Vector3(0.05, 0.34, 0.05), Vector3(x, 0.17, z), "prison_ghost", 0.01)
	solid(chair, Vector3(0.46, 0.8, 0.46), Vector3(0, 0.4, 0))
	var strips := group(room, "Strips")
	for z in [-11.3, -3.7]:
		box(strips, "Strip", Vector3(7.4, 0.06, 0.05), Vector3(7.75, 2.9, z), "prison_teal", 0.005)
	box(strips, "Strip", Vector3(0.05, 0.06, 7.4), Vector3(11.55, 3.5, -7.5), "prison_teal", 0.005)

## Door 042: two floors side by side behind a glass wall, and four big arrows to work them both.
func _room_042() -> void:
	var r := _room(42, "Room042_Copycat", 12.0, 11.0, "bed_copycat")
	var room: Node3D = put(r, TwinRoom.new(), "TwinRoom")
	var cell_size: float = TwinRoom.CELL
	var span := cell_size * 5.0
	var rules := TwinWalk.new()
	for i in 2:
		var mid: float = TwinRoom.MIDDLE_Z[i]
		var line := "prison_teal" if i == 0 else "prison_white"
		box(room, "Plate", Vector3(span + 0.1, 0.01, span + 0.1), Vector3(TwinRoom.NEAR_X + span * 0.5, 0.005, mid), "prison_wall", 0.002)
		for k in 6:
			box(room, "Line", Vector3(0.03, 0.008, span), Vector3(TwinRoom.NEAR_X + k * cell_size, 0.013, mid), "prison_steel", 0.002)
			box(room, "Line", Vector3(span, 0.008, 0.03), Vector3(TwinRoom.NEAR_X + span * 0.5, 0.013, mid - span * 0.5 + k * cell_size), "prison_steel", 0.002)
		var goal := TwinRoom.spot(i, rules.goal[i])
		box(room, "Light", Vector3(0.72, 0.012, 0.72), goal + Vector3(0, 0.02, 0), line, 0.003)
		for cell in rules.blocks[i]:
			box(room, "Block", Vector3(0.8, 0.45, 0.8), TwinRoom.spot(i, cell) + Vector3(0, 0.225, 0), "prison_ghost" if i == 1 else "prison_steel", 0.05)
		var walker := group(room, "Walker%d" % i, TwinRoom.spot(i, rules.start[i]))
		var look := "prison_lamp_on" if i == 0 else "white"
		walker.scale = Vector3.ONE * 1.15
		lathe(walker, "Body", [Vector2(0.24, 0.02), Vector2(0.14, 0.55), Vector2(0.001, 0.6)], look)
		var head := SphereMesh.new()
		head.radius = 0.15
		head.height = 0.3
		mesh(walker, "Head", head, look, Vector3(0, 0.74, 0))
	# the glass between them, from a little way in
	box(room, "Glass", Vector3(8.0, 1.7, 0.04), Vector3(11.7, 0.85, -7.5), "glass", 0.005)
	solid(room, Vector3(8.0, 1.7, 0.08), Vector3(11.7, 0.85, -7.5))
	box(room, "GlassTop", Vector3(8.0, 0.05, 0.07), Vector3(11.7, 1.72, -7.5), "prison_steel", 0.01)
	# the desk with the arrows: up is away from the player, left is -z
	block(room, "Stand", Vector3(0.5, 0.82, 0.5), Vector3(6.2, 0.41, -7.5), "prison_door")
	box(room, "Top", Vector3(1.15, 0.08, 1.75), Vector3(6.2, 0.86, -7.25), "prison_door", 0.02)
	for spot in [["up", Vector3(6.53, 0.9, -7.5), Vector2(1, 0)], ["down", Vector3(5.87, 0.9, -7.5), Vector2(-1, 0)],
			["left", Vector3(6.2, 0.9, -7.84), Vector2(0, -1)], ["right", Vector3(6.2, 0.9, -7.16), Vector2(0, 1)]]:
		var button: Node3D = interactive(room, TwinButton.new(), "Press_%s" % spot[0], {"dir": spot[0]}, spot[1])
		box(button, "Cap", Vector3(0.28, 0.07, 0.28), Vector3(0, 0.035, 0), "prison_steel", 0.02)
		var way := Vector3(spot[2].x, 0, spot[2].y)
		var side := Vector3(-way.z, 0, way.x)
		var tip := way * 0.09 + Vector3(0, 0.077, 0)
		for k in [-1.0, 1.0]:
			rod(button, "Arrow", tip, tip - way * 0.1 + side * 0.08 * k, 0.016, "prison_white", 6)
		rod(button, "Arrow", tip, tip - way * 0.18, 0.016, "prison_white", 6)
		solid(button, Vector3(0.3, 0.1, 0.3), Vector3(0, 0.05, 0))
	var again: Node3D = interactive(room, TwinButton.new(), "Press_again", {"dir": "again"}, Vector3(6.2, 0.9, -6.58))
	box(again, "Cap", Vector3(0.28, 0.07, 0.28), Vector3(0, 0.035, 0), "prison_lens", 0.02)
	label(again, "AGAIN", Vector3(0, 0.072, 0), Vector3(-90, -90, 0), 0.07, Color(0.9, 0.94, 1.0), "barlow-condensed-latin-600-normal", false)
	solid(again, Vector3(0.3, 0.1, 0.3), Vector3(0, 0.05, 0))

## Door 043: a long dark passage, screens down both sides that show it from behind, and a far door that is never locked.
func _room_043() -> void:
	var r := _room(43, "Room043_LiveFeed", 26.0, 4.0, "bed_feed")
	var room: Node3D = put(r, FeedHall.new(), "FeedHall")
	for i in FeedHall.PAIRS.size():
		for side in 2:
			var z := -8.77 if side == 0 else -6.23
			var yaw := -55.0 if side == 0 else -125.0
			_screen(room, "Screen%d_%d" % [i, side], Vector3(FeedHall.PAIRS[i], 1.85, z), yaw, 1.3, 1.0, FeedHall.SHAPE[i], -1.0 if side == 0 else 1.0)
	_screen(room, "LastScreen", Vector3(29.5, 1.85, -8.4), -90.0, 1.8, 1.35, 0.93, -1.0)
	for x in [9.9, 16.9, 23.9]:
		for z in [-9.33, -5.67]:
			box(room, "Strip", Vector3(2.0, 0.03, 0.03), Vector3(x, 0.03, z), "prison_teal", 0.003)
	# the far door, in the end wall
	var door: Node3D = interactive(room, FeedDoor.new(), "FarDoor", {}, Vector3(29.55, 0, -6.45))
	box(door, "Leaf", Vector3(0.08, 2.4, 1.1), Vector3(0, 1.2, 0), "prison_door", 0.01)
	for z in [-0.6, 0.6]:
		box(door, "Jamb", Vector3(0.12, 2.5, 0.08), Vector3(-0.02, 1.25, z), "prison_white", 0.01)
	box(door, "Head", Vector3(0.12, 0.08, 1.28), Vector3(-0.02, 2.5, 0), "prison_white", 0.01)
	box(door, "Handle", Vector3(0.08, 0.05, 0.18), Vector3(-0.08, 1.1, 0.34), "prison_steel", 0.01)
	solid(door, Vector3(0.2, 2.5, 1.3), Vector3(0, 1.25, 0))

## A screen with a flat picture of the passage from behind: the player's own back and, when `tall` is above 0,
## a tall shape a few steps behind them, `tall` screens high and to one `side`.
func _screen(at: Node, node_name: String, pos: Vector3, yaw: float, w: float, h: float, tall: float, side: float) -> void:
	var s := group(at, node_name, pos, yaw)
	box(s, "Case", Vector3(w + 0.1, h + 0.1, 0.07), Vector3.ZERO, "prison_steel", 0.02)
	box(s, "Off", Vector3(w, h, 0.01), Vector3(0, 0, 0.036), "prison_dark", 0.002)
	box(s, "Lamp", Vector3(0.09, 0.05, 0.05), Vector3(0, h * 0.5 + 0.11, 0.02), "prison_lens", 0.01)
	solid(s, Vector3(w + 0.1, h + 0.1, 0.08), Vector3.ZERO)
	var p := group(s, "Picture", Vector3(0, 0, 0.048))
	box(p, "Back", Vector3(w, h, 0.008), Vector3.ZERO, "prison_screen", 0.002)
	var far := Vector2(w * 0.13, h * 0.17)
	var up := h * 0.08
	var corners := [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]
	for i in 4:
		var a: Vector2 = corners[i] * Vector2(far.x, far.y)
		var b: Vector2 = corners[(i + 1) % 4] * Vector2(far.x, far.y)
		var outer: Vector2 = corners[i] * Vector2(w * 0.49, h * 0.49)
		rod(p, "Line", Vector3(a.x, a.y + up, 0.008), Vector3(b.x, b.y + up, 0.008), 0.007, "prison_teal", 5)
		rod(p, "Line", Vector3(a.x, a.y + up, 0.008), Vector3(outer.x, outer.y, 0.008), 0.007, "prison_teal", 5)
	_figure(group(p, "You", Vector3(0, -h * 0.17, 0.016)), h * 0.36, "prison_white", false)
	if tall > 0.0:
		_figure(group(p, "Shape", Vector3(side * w * 0.27, -h * 0.5 + h * tall * 0.5, 0.028)), h * tall, "prison_dark", true)

## A flat standing figure `tall` high, round its own middle. The shape is thin, long in the arms, and can lift one.
func _figure(f: Node3D, tall: float, material: String, thin: bool) -> void:
	var half := tall * (0.11 if thin else 0.17)
	box(f, "Body", Vector3(half * 2.0, tall * 0.46, 0.006), Vector3(0, tall * 0.08, 0), material, 0.002)
	for x in [-half * 0.55, half * 0.55]:
		box(f, "Leg", Vector3(half * 0.6, tall * 0.36, 0.006), Vector3(x, -tall * 0.32, 0), material, 0.002)
	var head := SphereMesh.new()
	head.radius = tall * (0.09 if thin else 0.12)
	head.height = head.radius * 2.4
	var face := mesh(f, "Head", head, material, Vector3(0, tall * 0.41, 0))
	face.scale.z = 0.08
	if thin:
		for k in [-1.0, 1.0]:
			var arm := group(f, "Arm" if k > 0.0 else "OtherArm", Vector3(k * half, tall * 0.28, 0.004))
			box(arm, "Upper", Vector3(tall * 0.05, tall * 0.5, 0.006), Vector3(k * tall * 0.025, -tall * 0.25, 0), material, 0.002)

## A stand with a big button, its word on top. The player faces +x.
func _button(room: Node3D, node_name: String, what: String, word: String, prompt: String, solved: String, pos: Vector3, cap: String) -> void:
	block(room, "Stand", Vector3(0.3, pos.y, 0.3), Vector3(pos.x, pos.y * 0.5, pos.z), "prison_door")
	var button: Node3D = interactive(room, RoomButton.new(), node_name, {"what": what, "label": prompt, "solved": solved}, pos)
	box(button, "Cap", Vector3(0.28, 0.07, 0.34), Vector3(0, 0.035, 0), cap, 0.02)
	label(button, word, Vector3(0, 0.072, 0), Vector3(-90, -90, 0), 0.07, Color(0.04, 0.06, 0.1), "barlow-condensed-latin-600-normal", false)
	solid(button, Vector3(0.3, 0.1, 0.36), Vector3(0, 0.05, 0))

## Door 044: a low play table, four toys, a tin bin, and Undo and Start again.
func _room_044() -> void:
	var r := _room(44, "Room044_TidyUp", 8.0, 8.0, "bed_tidy")
	var room: Node3D = put(r, JumpRoom.new(), "JumpRoom")
	var s: float = JumpRoom.SQUARE
	var mid: Vector3 = JumpRoom.MIDDLE
	block(room, "Table", Vector3(s * 4.0 + 0.1, mid.y - 0.02, s * 4.0 + 0.1), Vector3(mid.x, (mid.y - 0.02) * 0.5, mid.z), "prison_door")
	for row in 4:
		for column in 4:
			var cell := Vector2i(column, row)
			var sq: Node3D = interactive(room, JumpSquare.new(), "Square_%d_%d" % [column, row], {"cell": cell}, JumpRoom.spot(cell))
			box(sq, "Tile", Vector3(s - 0.03, 0.016, s - 0.03), Vector3(0, -0.006, 0), "prison_steel" if (row + column) % 2 == 0 else "prison_wall", 0.004)
			var glow := group(sq, "Glow")
			for k in [-1.0, 1.0]:
				box(glow, "Edge", Vector3(s - 0.04, 0.012, 0.025), Vector3(0, 0.008, k * (s * 0.5 - 0.035)), "prison_lamp_on", 0.003)
				box(glow, "Edge", Vector3(0.025, 0.012, s - 0.04), Vector3(k * (s * 0.5 - 0.035), 0.008, 0), "prison_lamp_on", 0.003)
			glow.visible = false
			solid(sq, Vector3(s - 0.02, 0.03, s - 0.02), Vector3(0, 0.015, 0))
	var rules := JumpBoard.new()
	for i in 4:
		var toy := group(room, "Toy%d" % i, JumpRoom.spot(rules.start[i]))
		match i:
			0:
				var ball := SphereMesh.new()
				ball.radius = 0.1
				ball.height = 0.2
				mesh(toy, "Ball", ball, "prison_paint_blue", Vector3(0, 0.1, 0))
			1:
				box(toy, "Block", Vector3(0.17, 0.17, 0.17), Vector3(0, 0.085, 0), "prison_paint_green", 0.02)
			2:
				lathe(toy, "Top", [Vector2(0.01, 0.0), Vector2(0.11, 0.1), Vector2(0.02, 0.14), Vector2(0.018, 0.2), Vector2(0.001, 0.205)], "prison_paint_pink")
			3:
				lathe(toy, "Drum", [Vector2(0.11, 0.0), Vector2(0.11, 0.13), Vector2(0.001, 0.131)], "prison_white")
				lathe(toy, "Band", [Vector2(0.115, 0.04), Vector2(0.115, 0.08)], "prison_paint_blue")
	var bin := group(room, "Bin", Vector3(mid.x, 0, mid.z - 1.7))
	lathe(bin, "Tin", [Vector2(0.001, 0.02), Vector2(0.24, 0.02), Vector2(0.3, 0.5), Vector2(0.32, 0.52)], "prison_steel")
	lathe(bin, "Inside", [Vector2(0.31, 0.52), Vector2(0.29, 0.5), Vector2(0.235, 0.04), Vector2(0.001, 0.04)], "prison_door")
	solid(bin, Vector3(0.6, 0.5, 0.6), Vector3(0, 0.25, 0))
	_button(room, "Press_undo", "undo", "UNDO", "Undo", JumpRoom.SOLVED, Vector3(7.35, 0.85, -6.35), "prison_ghost")
	_button(room, "Press_again", "again", "AGAIN", "Start again", JumpRoom.SOLVED, Vector3(7.85, 0.85, -6.35), "prison_steel")

## Door 045: a small cell, a grey block on a stand, and the recorder that was there.
func _room_045() -> void:
	var r := _room(45, "Room045_KeepThisOne", 6.0, 6.0, "bed_recorder")
	var room: Node3D = put(r, RecorderRoom.new(), "RecorderRoom")
	block(room, "Stand", Vector3(0.7, 0.9, 1.1), Vector3(7.4, 0.45, -7.5), "prison_door")
	var ghost: Node3D = interactive(room, RoomButton.new(), "Ghost", {"what": "restore", "label": "Press the grey block", "solved": "recorder_back"}, Vector3(7.4, 0.9, -7.5))
	box(ghost, "Block", Vector3(0.34, 0.2, 0.56), Vector3(0, 0.1, 0), "prison_ghost", 0.02)
	solid(ghost, Vector3(0.34, 0.2, 0.56), Vector3(0, 0.1, 0))
	var rec := group(room, "Recorder", Vector3(7.4, 0.9, -7.5))
	box(rec, "Body", Vector3(0.34, 0.13, 0.56), Vector3(0, 0.065, 0), "prison_steel", 0.025)
	for i in 2:
		var reel := group(rec, "Reel%d" % i, Vector3(0.03, 0.135, -0.14 + 0.28 * i))
		lathe(reel, "Disc", [Vector2(0.1, 0.0), Vector2(0.095, 0.015), Vector2(0.001, 0.016)], "prison_dark")
		for k in 3:
			box(reel, "Spoke", Vector3(0.02, 0.006, 0.075), Vector3(sin(TAU * k / 3.0), 0, cos(TAU * k / 3.0)) * 0.045 + Vector3(0, 0.02, 0), "prison_white", 0.002, Vector3(0, 120.0 * k, 0))
	var play: Node3D = interactive(room, RoomButton.new(), "Press_play", {"what": "play", "label": "Press play", "solved": "recording_played"}, Vector3(7.19, 1.03, -7.5))
	box(play, "Cap", Vector3(0.07, 0.035, 0.11), Vector3(0, 0.015, 0), "prison_lamp_on", 0.008)
	solid(play, Vector3(0.14, 0.08, 0.3), Vector3(-0.01, 0.03, 0))
	# her file, on a small lit card that comes up after the humming
	var card: Node3D = interactive(room, GatedReadable.new(), "Card", {"clue": "evidence_recording", "prompt": "Look at the file"}, Vector3(7.55, 1.3, -6.75))
	box(card, "Sheet", Vector3(0.03, 0.34, 0.26), Vector3.ZERO, "prison_screen", 0.008)
	for k in 4:
		box(card, "Line", Vector3(0.008, 0.012, 0.17 - 0.02 * (k % 2)), Vector3(-0.022, 0.09 - 0.055 * k, 0), "prison_white", 0.002)
	rod(card, "Stem", Vector3(0, -0.4, 0), Vector3(0, -0.17, 0), 0.015, "prison_steel", 6)
	solid(card, Vector3(0.06, 0.36, 0.28), Vector3.ZERO)

## Door 046: a painted floor, three big pots to pour from, a counter, and Undo and Start again.
func _room_046() -> void:
	var r := _room(46, "Room046_SpiltPaint", 10.0, 10.0, "bed_paint")
	var room: Node3D = put(r, PaintRoom.new(), "PaintRoom")
	var rules := ColourFlood.new()
	var s: float = PaintRoom.SQUARE
	for square in 25:
		var tile := box(room, "Tile%d" % square, Vector3(s - 0.05, 0.016, s - 0.05), PaintRoom.spot(square) + Vector3(0, 0.008, 0), "prison_paint_%s" % PaintRoom.NAMES[rules.first[square]], 0.004)
		tile.name = "Tile%d" % square
	# a white drop frame round the square the spill began on
	var mark := group(room, "Start", PaintRoom.spot(rules.start) + Vector3(0, 0.024, 0))
	for k in [-1.0, 1.0]:
		box(mark, "Edge", Vector3(s - 0.1, 0.01, 0.05), Vector3(0, 0, k * (s * 0.5 - 0.08)), "prison_white", 0.003)
		box(mark, "Edge", Vector3(0.05, 0.01, s - 0.1), Vector3(k * (s * 0.5 - 0.08), 0, 0), "prison_white", 0.003)
	for colour in 3:
		var z := -8.3 + colour * 0.8
		block(room, "PotStand", Vector3(0.34, 0.4, 0.34), Vector3(6.7, 0.2, z), "prison_door")
		var pot: Node3D = interactive(room, RoomButton.new(), "Pot%d" % colour, {"what": str(colour), "label": "Pour %s" % PaintRoom.NAMES[colour], "solved": PaintRoom.SOLVED}, Vector3(6.7, 0.4, z))
		lathe(pot, "Pot", [Vector2(0.17, 0.0), Vector2(0.22, 0.34), Vector2(0.235, 0.36), Vector2(0.21, 0.36), Vector2(0.2, 0.31)], "prison_ghost")
		lathe(pot, "Paint", [Vector2(0.205, 0.31), Vector2(0.001, 0.312)], "prison_paint_%s" % PaintRoom.NAMES[colour])
		lathe(pot, "Band", [Vector2(0.188, 0.1), Vector2(0.205, 0.22)], "prison_paint_%s" % PaintRoom.NAMES[colour])
		solid(pot, Vector3(0.46, 0.38, 0.46), Vector3(0, 0.19, 0))
	_button(room, "Press_undo", "undo", "UNDO", "Undo", PaintRoom.SOLVED, Vector3(6.7, 0.85, -9.1), "prison_ghost")
	_button(room, "Press_again", "again", "AGAIN", "Start again", PaintRoom.SOLVED, Vector3(6.7, 0.85, -5.9), "prison_steel")
	var count := group(room, "Count", Vector3(7.2, 1.25, -9.7), 25.0)
	box(count, "Board", Vector3(0.05, 0.28, 0.6), Vector3.ZERO, "prison_dark", 0.01)
	rod(count, "Stem", Vector3(0, -1.25, 0), Vector3(0, -0.14, 0), 0.025, "prison_steel", 6)
	label(count, "Pours: 0", Vector3(-0.03, 0, 0), Vector3(0, -90, 0), 0.13, Color(0.85, 0.92, 1.0), "barlow-condensed-latin-600-normal", false)

## Door 047: a narrow hall of photographs, one for each birthday, turn and turn about on its two walls.
func _room_047() -> void:
	var r := _room(47, "Room047_Birthdays", 12.0, 3.4, "bed_frames")
	var room: Node3D = put(r, FrameHall.new(), "FrameHall")
	for n in range(1, 9):
		var left := n % 2 == 1
		var frame := group(room, "Frame%d" % n, Vector3(4.9 + 1.35 * (n - 1), 1.55, -9.0 if left else -6.0), 0.0 if left else 180.0)
		box(frame, "Board", Vector3(0.82, 1.0, 0.04), Vector3.ZERO, "prison_dark", 0.005)
		for x in [-0.43, 0.43]:
			box(frame, "Side", Vector3(0.06, 1.06, 0.07), Vector3(x, 0, 0.01), "prison_steel", 0.01)
		for y in [-0.53, 0.53]:
			box(frame, "Rail", Vector3(0.92, 0.06, 0.07), Vector3(0, y, 0.01), "prison_steel", 0.01)
		label(frame, str(n), Vector3(0, -0.68, 0.03), Vector3.ZERO, 0.14, Color(0.78, 0.86, 0.95, 0.9), "barlow-condensed-latin-600-normal", false)
		if n == 8:
			continue
		# the same door frame behind her every year, and her a little taller against it
		var photo := group(frame, "Photo", Vector3(0, 0, 0.028))
		box(photo, "Paper", Vector3(0.76, 0.94, 0.006), Vector3.ZERO, "prison_screen", 0.002)
		for x in [-0.2, 0.24]:
			box(photo, "Jamb", Vector3(0.03, 0.8, 0.006), Vector3(x, -0.05, 0.006), "prison_steel", 0.002)
		box(photo, "Head", Vector3(0.47, 0.03, 0.006), Vector3(0.02, 0.35, 0.006), "prison_steel", 0.002)
		for k in n:
			box(photo, "Mark", Vector3(0.06, 0.012, 0.006), Vector3(0.29, -0.2 + 0.065 * k, 0.008), "prison_white", 0.002)
		var tall := 0.24 + 0.055 * n
		var feet := -0.44
		lathe(photo, "Girl", [Vector2(0.085, 0.0), Vector2(0.04, tall * 0.68), Vector2(0.001, tall * 0.7)], "white", Vector3(-0.03, feet, 0.02))
		var head := SphereMesh.new()
		head.radius = 0.055 + 0.002 * n
		head.height = head.radius * 2.0
		mesh(photo, "Head", head, "white", Vector3(-0.03, feet + tall * 0.7 + head.radius * 0.8, 0.02))
	var eight: Node3D = interactive(room, RoomTap.new(), "Eight", {"what": "eight"}, Vector3(4.9 + 1.35 * 7, 1.55, -5.99))
	solid(eight, Vector3(0.9, 1.05, 0.06), Vector3(0, 0, -0.01))

## A board tilted up toward the player, who faces +x: across it is its x, up it is its -z, and out of it its y.
func _slant(room: Node3D, pos: Vector3, tilt := 60.0) -> Node3D:
	var t := deg_to_rad(tilt)
	room.transform = Transform3D(Basis(Vector3(0, 0, 1), Vector3(-sin(t), cos(t), 0), Vector3(-cos(t), -sin(t), 0)), pos)
	return room

## A square on a tilted board that can be tapped.
func _tile(board: Node3D, node_name: String, what: String, pos: Vector3, size: float, material: String) -> Node3D:
	var tile: Node3D = interactive(board, RoomTap.new(), node_name, {"what": what}, pos)
	box(tile, "Face", Vector3(size - 0.025, 0.016, size - 0.025), Vector3.ZERO, material, 0.004)
	solid(tile, Vector3(size - 0.01, 0.03, size - 0.01), Vector3.ZERO)
	return tile

## Door 048: the dolls' floor, tilted up like a drawing board, with tall blocks on it and three dolls beside it.
func _room_048() -> void:
	var r := _room(48, "Room048_KeepingWatch", 8.0, 8.0, "bed_watch")
	var board: Node3D = put(r, WatchRoom.new(), "WatchRoom")
	_slant(board, Vector3(9.0, 1.45, -7.5))
	var s: float = WatchRoom.SQUARE
	var rules := WatchLines.new()
	box(board, "Back", Vector3(s * 7 + 0.1, 0.05, s * 7 + 0.1), Vector3(0, -0.04, 0), "prison_door", 0.02)
	for row in 7:
		for column in 7:
			var cell := Vector2i(column, row)
			if cell in rules.blocks:
				box(board, "Tall", Vector3(s - 0.015, 0.13, s - 0.015), WatchRoom.spot(cell) + Vector3(0, 0.05, 0), "prison_steel", 0.02)
			else:
				_tile(board, "Tile_%d_%d" % [column, row], "%d_%d" % [column, row], WatchRoom.spot(cell), s, "prison_dark")
	box(board, "Shelf", Vector3(0.34, 0.03, 1.08), Vector3(WatchRoom.RACK_X, -0.02, 0), "prison_door", 0.01)
	for i in 3:
		var doll: Node3D = interactive(board, RoomTap.new(), "Doll%d" % i, {"what": "doll%d" % i}, WatchRoom.rack(i) + Vector3(0, 0.02, 0))
		lathe(doll, "Body", [Vector2(0.075, 0.0), Vector2(0.03, 0.13), Vector2(0.001, 0.14)], "prison_white", Vector3(0, 0.025, 0.1), Vector3(-90, 0, 0))
		var head := SphereMesh.new()
		head.radius = 0.062
		head.height = 0.124
		mesh(doll, "Head", head, "prison_ghost", Vector3(0, 0.04, -0.055))
		var eye := SphereMesh.new()
		eye.radius = 0.016
		eye.height = 0.032
		for x in [-0.024, 0.024]:
			mesh(doll, "Look", eye, "prison_lamp_on", Vector3(x, 0.098, -0.06))
		solid(doll, Vector3(0.18, 0.1, 0.23), Vector3(0, 0.04, 0.01))
	var again := _tile(board, "Again", "again", Vector3(-1.14, 0, 0.6), 0.34, "prison_steel")
	label(again, "AGAIN", Vector3(0, 0.015, 0), Vector3(-90, 0, 0), 0.07, Color(0.03, 0.05, 0.09), "barlow-condensed-latin-600-normal", false)
	block(r, "Stand", Vector3(0.5, 0.66, 1.5), Vector3(9.05, 0.33, -7.5), "prison_door")

## Door 049: a long walkway over the dark, with rails, and a far door that is never locked.
func _room_049() -> void:
	var r := _room(49, "Room049_Deleting", 20.0, 4.0, "bed_delete")
	var room: Node3D = put(r, DeleteWalk.new(), "DeleteWalk")
	box(room, "Dark", Vector3(19.9, 0.006, 3.9), Vector3(13.75, 0.004, -7.5), "prison_dark", 0.001)
	for i in DeleteWalk.PIECES:
		var piece := box(room, "Piece", Vector3(0.96, 0.012, 1.66), Vector3(DeleteWalk.FIRST_X + 0.5 + i, 0.016, -7.5), "prison_steel", 0.003)
		piece.name = "Piece%d" % i
	for z in [-8.4, -6.6]:
		box(room, "Rail", Vector3(19.2, 0.06, 0.06), Vector3(13.9, 1.0, z), "prison_teal", 0.01)
		solid(room, Vector3(19.4, 1.1, 0.08), Vector3(14.0, 0.55, z))
		for k in 10:
			box(room, "Post", Vector3(0.06, 1.0, 0.06), Vector3(4.4 + k * 2.1, 0.5, z), "prison_steel", 0.01)
	var wall := group(room, "Wall", Vector3(DeleteWalk.FIRST_X, 0, -7.5))
	solid(wall, Vector3(0.1, 1.6, 1.8), Vector3(-0.1, 0.8, 0))
	var door: Node3D = interactive(room, FeedDoor.new(), "FarDoor", {"done": DeleteWalk.DONE, "sigh": "long_exhale"}, Vector3(23.55, 0, -7.5))
	box(door, "Leaf", Vector3(0.08, 2.4, 1.1), Vector3(0, 1.2, 0), "prison_door", 0.01)
	for z in [-0.6, 0.6]:
		box(door, "Jamb", Vector3(0.12, 2.5, 0.08), Vector3(-0.02, 1.25, z), "prison_white", 0.01)
	box(door, "Head", Vector3(0.12, 0.08, 1.28), Vector3(-0.02, 2.5, 0), "prison_white", 0.01)
	solid(door, Vector3(0.2, 2.5, 1.3), Vector3(0, 1.25, 0))

## Door 050: four screens side by side on the far wall, and three lamps for the rounds done.
func _room_050() -> void:
	var r := _room(50, "Room050_NeverHappened", 8.0, 8.0, "bed_fake")
	var room: Node3D = put(r, FakeRoom.new(), "FakeRoom")
	for i in 4:
		var z := -10.2 + 1.8 * i
		box(room, "Case", Vector3(0.08, 1.27, 1.62), Vector3(11.56, 1.55, z), "prison_steel", 0.02)
		box(room, "Glass", Vector3(0.01, 1.15, 1.5), Vector3(11.515, 1.55, z), "prison_screen", 0.002)
		put(room, FakeScreen.new(), "Screen%d" % i, Vector3(11.5, 1.55, z), Vector3(0, -90, 0))
		var tap: Node3D = interactive(room, RoomTap.new(), "Tap%d" % i, {"what": str(i)}, Vector3(11.46, 1.55, z))
		solid(tap, Vector3(0.05, 1.2, 1.55), Vector3.ZERO)
	for i in 3:
		box(room, "Done%d" % i, Vector3(0.05, 0.1, 0.24), Vector3(11.56, 2.5, -7.95 + 0.45 * i), "prison_lamp_off", 0.02).name = "Done%d" % i
	_button(room, "Press_again", "again", "AGAIN", "Start this round again", FakeRoom.SOLVED, Vector3(9.2, 0.85, -6.2), "prison_steel")

## Door 051: her drawing hangs on the left wall among all its copies (the room's script draws them).
func _room_051() -> void:
	var r := _room(51, "Room051_Original", 8.0, 8.0, "bed_print")
	var room: Node3D = put(r, PrintRoom.new(), "PrintRoom")
	var sheet: Node3D = interactive(room, RoomTap.new(), "Sheet", {"what": "sheet"}, PrintRoom.REAL)
	solid(sheet, Vector3(PrintRoom.PAPER.x + 0.04, PrintRoom.PAPER.y + 0.04, 0.04), Vector3.ZERO)

## Door 052: the gap in the block bridge on a tilted board, two pieces to copy, and the real bridge along the far wall.
func _room_052() -> void:
	var r := _room(52, "Room052_CopyPaste", 8.0, 8.0, "bed_paste")
	var room: Node3D = put(r, PasteRoom.new(), "PasteRoom")
	var board: Node3D = put(room, TapBoard.new(), "Board")
	_slant(board, Vector3(9.0, 1.45, -7.5))
	var s: float = PasteRoom.SQUARE
	box(board, "Back", Vector3(s * 6 + 0.08, 0.05, s * 4 + 0.08), Vector3(0, -0.04, 0), "prison_door", 0.02)
	for y in 4:
		for x in 6:
			_tile(board, "Tile_%d_%d" % [x, y], "%d_%d" % [x, y], PasteRoom.spot(Vector2i(x, y)), s, "prison_dark")
	for spot in [["straight", -0.19], ["corner", 0.19]]:
		var sample: Node3D = interactive(board, RoomTap.new(), "Sample_" + spot[0], {"what": "sample_" + spot[0]}, Vector3(-0.78, 0, spot[1]))
		box(sample, "Plate", Vector3(0.34, 0.03, 0.34), Vector3(0, -0.015, 0), "prison_door", 0.01)
		for k in 3:
			var u: float = PasteRoom.SAMPLE - 0.008
			box(sample, "Block%d" % k, Vector3(u, 0.05, u), Vector3.ZERO, "prison_steel", 0.008).name = "Block%d" % k
		box(sample, "Dot", Vector3(0.028, 0.006, 0.028), Vector3.ZERO, "prison_dark", 0.003)
		var mark := group(sample, "Mark")
		for k in [-0.165, 0.165]:
			box(mark, "Edge", Vector3(0.34, 0.02, 0.016), Vector3(0, 0.008, k), "prison_teal", 0.003)
			box(mark, "Edge", Vector3(0.016, 0.02, 0.34), Vector3(k, 0.008, 0), "prison_teal", 0.003)
		label(sample, "4", Vector3(-0.23, 0.01, 0), Vector3(-90, 0, 0), 0.09, Color(0.82, 0.9, 1.0), "barlow-condensed-latin-600-normal", false).name = "Left"
		solid(sample, Vector3(0.34, 0.08, 0.34), Vector3(0, 0.02, 0))
	for spot in [["Turn", "turn", "TURN", -0.15], ["Again", "again", "AGAIN", 0.15]]:
		var key: Node3D = interactive(board, RoomTap.new(), spot[0], {"what": spot[1]}, Vector3(0.74, 0, spot[3]))
		box(key, "Cap", Vector3(0.32, 0.04, 0.22), Vector3.ZERO, "prison_steel", 0.015)
		label(key, spot[2], Vector3(0, 0.022, 0), Vector3(-90, 0, 0), 0.07, Color(0.04, 0.06, 0.1), "barlow-condensed-latin-600-normal", false)
		solid(key, Vector3(0.33, 0.08, 0.23), Vector3(0, 0.01, 0))
	block(room, "Stand", Vector3(0.3, 1.05, 1.5), Vector3(9.3, 0.525, -7.5), "prison_door")
	# the bridge of blocks along the far wall: two ends, the piece that fills it, and her wooden train
	for z in [-10.15, -4.85]:
		box(room, "BridgeEnd", Vector3(0.45, 0.22, 2.2), Vector3(11.35, 2.22, z), "prison_door", 0.03)
	var span := group(room, "Span", Vector3(11.35, 2.27, -7.5))
	for i in 6:
		box(span, "Piece", Vector3(0.45, 0.12, 0.5), Vector3(0, 0, -1.29 + 0.516 * i), ["prison_paint_blue", "prison_paint_green", "prison_paint_pink"][i % 3], 0.02)
	var train := group(room, "Train", Vector3(11.35, 2.33, -10.5))
	train.set_meta("there", -4.6)
	for i in 3:
		box(train, "Car", Vector3(0.22, 0.18 if i < 2 else 0.3, 0.28), Vector3(0, 0.19 if i < 2 else 0.25, 0.34 * i), ["prison_paint_blue", "prison_paint_green", "prison_paint_pink"][i], 0.04)
		for z in [-0.09, 0.09]:
			rod(train, "Axle", Vector3(-0.14, 0.07, 0.34 * i + z), Vector3(0.14, 0.07, 0.34 * i + z), 0.065, "prison_steel", 10)

## A wall clock facing -x, its two hands free to turn.
func _clock(at: Node, pos: Vector3, yaw: float) -> void:
	var c := group(at, "Clock", pos, yaw)
	rod(c, "Face", Vector3(0.03, 0, 0), Vector3(-0.03, 0, 0), 0.34, "prison_white", 24)
	for i in 12:
		var a := TAU * i / 12.0
		box(c, "Mark", Vector3(0.012, 0.05, 0.016), Vector3(-0.035, cos(a) * 0.28, sin(a) * 0.28), "prison_dark", 0.002).rotation.x = a
	for hand in [["HandLong", 0.27], ["HandShort", 0.18]]:
		var h := group(c, hand[0], Vector3(-0.042, 0, 0))
		box(h, "Arm", Vector3(0.008, hand[1], 0.022), Vector3(0, hand[1] * 0.5, 0), "prison_dark", 0.002)
		h.rotation.x = 2.1 if hand[0] == "HandShort" else 0.0

## A bed lying along x from its head at the node.
func _bed(b: Node3D, length: float) -> void:
	box(b, "Base", Vector3(length, 0.34, 1.3), Vector3(length * 0.5, 0.25, 0), "prison_door", 0.04)
	box(b, "Cover", Vector3(length - 0.5, 0.16, 1.34), Vector3(length * 0.5 + 0.2, 0.47, 0), "prison_paint_blue", 0.06)
	box(b, "Pillow", Vector3(0.42, 0.14, 0.9), Vector3(0.3, 0.5, 0), "prison_white", 0.06)
	box(b, "Head", Vector3(0.12, 1.1, 1.36), Vector3(0.02, 0.55, 0), "prison_steel", 0.03)

## Door 053: the wrong bedroom. The bright doorway is the one thing that does not change.
func _room_053() -> void:
	var r := _room(53, "Room053_WrongGoodnight", 8.0, 8.0, "bed_wrong")
	var room: Node3D = put(r, WrongRoom.new(), "WrongRoom")
	for z in [-8.66, -6.34]:
		box(room, "DoorPost", Vector3(0.08, 2.8, 0.1), Vector3(3.93, 1.4, z), "prison_lamp_on", 0.01)
	box(room, "DoorTop", Vector3(0.08, 0.1, 2.42), Vector3(3.93, 2.82, -7.5), "prison_lamp_on", 0.01)
	var bed := group(room, "Bed", Vector3(5.6, 0, -10.6))
	_bed(bed, 3.7)
	solid(bed, Vector3(3.7, 0.55, 1.3), Vector3(1.85, 0.27, 0))
	var note: Node3D = interactive(room, Readable.new(), "Note", {"clue": "evidence_wrong_room", "prompt": "Read the note"}, Vector3(7.1, 0.57, -10.25))
	box(note, "Paper", Vector3(0.24, 0.012, 0.32), Vector3.ZERO, "prison_white", 0.002).rotation.y = 0.25
	solid(note, Vector3(0.36, 0.1, 0.44), Vector3.ZERO)
	var clocks := group(room, "Clocks")
	_clock(clocks, Vector3(11.55, 2.4, -8.6), 0.0)
	# the man, in a chair, his back to the door
	var man := group(room, "Man", Vector3(9.4, 0, -6.0))
	solid(man, Vector3(0.7, 1.5, 0.7), Vector3(0, 0.75, 0))
	box(man, "Seat", Vector3(0.6, 0.08, 0.6), Vector3(0, 0.48, 0), "prison_door", 0.02)
	box(man, "Back", Vector3(0.08, 0.6, 0.6), Vector3(-0.3, 0.8, 0), "prison_door", 0.02)
	for x in [-0.25, 0.25]:
		for z in [-0.25, 0.25]:
			rod(man, "Leg", Vector3(x, 0, z), Vector3(x, 0.46, z), 0.028, "prison_door", 6)
	lathe(man, "Body", [Vector2(0.2, 0.0), Vector2(0.27, 0.45), Vector2(0.33, 0.68), Vector2(0.11, 0.8), Vector2(0.001, 0.82)], "prison_dark", Vector3(-0.06, 0.5, 0))
	var head := SphereMesh.new()
	head.radius = 0.17
	head.height = 0.4
	mesh(man, "Head", head, "prison_dark", Vector3(-0.02, 1.48, 0))
	for z in [-0.14, 0.14]:
		box(man, "Thigh", Vector3(0.55, 0.16, 0.18), Vector3(0.18, 0.58, z), "prison_dark", 0.05)
		box(man, "Shin", Vector3(0.14, 0.52, 0.16), Vector3(0.44, 0.27, z), "prison_dark", 0.04)
	# one: the bed grows (the script) and has a pillow at both ends. two: another bed, on the ceiling. three: clocks
	var one := group(room, "Change1")
	box(one, "Pillow", Vector3(0.42, 0.14, 0.9), Vector3(10.2, 0.55, -10.6), "prison_white", 0.06)
	var two := group(room, "Change2", Vector3(6.0, 4.55, -5.2))
	_bed(two, 3.4)
	two.rotation.x = PI
	var three := group(room, "Change3")
	for spot in [[11.55, 1.5, -6.2], [11.55, 3.4, -5.0], [11.55, 3.2, -10.4], [11.55, 1.3, -9.7]]:
		_clock(three, Vector3(spot[0], spot[1], spot[2]), 0.0)
	_clock(three, Vector3(8.0, 2.6, -11.3), 90.0)
	_clock(three, Vector3(7.0, 1.7, -3.7), -90.0)

## Door 054: the bead tray tilted up at table height, and on the far wall the picture of how it should be.
func _room_054() -> void:
	var r := _room(54, "Room054_BeadTray", 8.0, 8.0, "bed_beads")
	var room: Node3D = put(r, BeadRoom.new(), "BeadRoom")
	var board: Node3D = put(room, TapBoard.new(), "Board")
	_slant(board, Vector3(9.0, 1.45, -7.5))
	var s: float = BeadRoom.SPACE
	var rules := BeadTurns.new()
	box(board, "Back", Vector3(s * 4 + 0.08, 0.05, s * 4 + 0.08), Vector3(0, -0.03, 0), "prison_door", 0.02)
	var bead := SphereMesh.new()
	bead.radius = 0.072
	bead.height = 0.11
	for y in 4:
		for x in 4:
			mesh(board, "Bead_%d_%d" % [x, y], bead, "prison_white", BeadRoom.spot(Vector2i(x, y))).name = "Bead_%d_%d" % [x, y]
	for y in 3:
		for x in 3:
			var knob: Node3D = interactive(board, RoomTap.new(), "Knob_%d_%d" % [x, y], {"what": "%d_%d" % [x, y]}, Vector3((x - 1) * s, 0.02, (y - 1) * s))
			rod(knob, "Cap", Vector3(0, -0.02, 0), Vector3(0, 0.035, 0), 0.036, "prison_steel", 12)
			box(knob, "Grip", Vector3(0.052, 0.008, 0.012), Vector3(0, 0.04, 0), "prison_dark", 0.002)
			solid(knob, Vector3(0.1, 0.08, 0.1), Vector3(0, 0.03, 0))
	for spot in [["Undo", "undo", "UNDO", -0.15], ["Again", "again", "AGAIN", 0.15]]:
		var key: Node3D = interactive(board, RoomTap.new(), spot[0], {"what": spot[1]}, Vector3(0.64, 0, spot[3]))
		box(key, "Cap", Vector3(0.3, 0.04, 0.22), Vector3.ZERO, "prison_steel", 0.015)
		label(key, spot[2], Vector3(0, 0.022, 0), Vector3(-90, 0, 0), 0.07, Color(0.04, 0.06, 0.1), "barlow-condensed-latin-600-normal", false)
		solid(key, Vector3(0.31, 0.08, 0.23), Vector3(0, 0.01, 0))
	block(room, "Stand", Vector3(0.3, 1.0, 0.9), Vector3(9.3, 0.5, -7.5), "prison_door")
	var picture := group(room, "Picture", Vector3(11.55, 2.75, -7.5))
	box(picture, "Board", Vector3(0.04, 0.98, 0.98), Vector3.ZERO, "prison_dark", 0.01)
	for y in 4:
		for x in 4:
			rod(picture, "Dot", Vector3(-0.02, (1.5 - y) * 0.22, (x - 1.5) * 0.22), Vector3(-0.035, (1.5 - y) * 0.22, (x - 1.5) * 0.22), 0.085, rules.rows[y], 16)

## Door 055: the big chair facing his desk, the screen with her lock on it, one button and, after it, the badge.
func _room_055() -> void:
	var r := _room(55, "Room055_BossChair", 8.0, 8.0, "bed_boss")
	var room: Node3D = put(r, BossRoom.new(), "BossRoom")
	var chair: Node3D = interactive(room, RoomTap.new(), "Chair", {"what": "chair"}, Vector3(8.2, 0, -7.5))
	box(chair, "Seat", Vector3(1.3, 0.2, 1.5), Vector3(0, 0.45, 0), "prison_steel", 0.06)
	box(chair, "Back", Vector3(0.22, 2.7, 1.7), Vector3(-0.72, 1.7, 0), "prison_door", 0.1)
	for y in [1.35, 2.35]:
		box(chair, "Padding", Vector3(0.1, 0.8, 1.36), Vector3(-0.83, y, 0), "prison_steel", 0.06)
	for z in [-0.86, 0.86]:
		box(chair, "Arm", Vector3(1.3, 0.16, 0.22), Vector3(0, 0.92, z), "prison_door", 0.05)
		box(chair, "ArmPost", Vector3(0.18, 0.4, 0.18), Vector3(0.45, 0.68, z), "prison_door", 0.03)
	rod(chair, "Stem", Vector3(0, 0.1, 0), Vector3(0, 0.38, 0), 0.12, "prison_dark", 12)
	box(chair, "Foot", Vector3(1.2, 0.1, 0.16), Vector3(0, 0.06, 0), "prison_dark", 0.02)
	box(chair, "Foot", Vector3(0.16, 0.1, 1.2), Vector3(0, 0.06, 0), "prison_dark", 0.02)
	box(chair, "Cushion", Vector3(0.4, 0.09, 0.4), Vector3(-0.2, 0.58, 0), "prison_paint_pink", 0.04)
	solid(chair, Vector3(1.55, 1.3, 1.9), Vector3(-0.05, 0.65, 0))
	# his desk
	block(room, "DeskTop", Vector3(1.2, 0.1, 3.0), Vector3(10.3, 0.82, -7.5), "prison_door")
	for z in [-8.9, -6.1]:
		block(room, "DeskSide", Vector3(1.1, 0.78, 0.12), Vector3(10.3, 0.39, z), "prison_door")
	box(room, "Neck", Vector3(0.12, 0.3, 0.3), Vector3(10.85, 1.02, -7.5), "prison_steel", 0.02)
	box(room, "Screen", Vector3(0.1, 0.95, 1.5), Vector3(10.85, 1.6, -7.5), "prison_dark", 0.02)
	var picture := group(room, "Picture", Vector3(10.78, 1.6, -7.5))
	# her lock, in crayon: a fat body with a hole in it, and the loop that lifts
	for edge in [[0.34, 0.03, -0.02, 0.0], [0.34, 0.03, -0.26, 0.0], [0.03, 0.27, -0.14, -0.16], [0.03, 0.27, -0.14, 0.16]]:
		box(picture, "Body", Vector3(0.008, edge[1], edge[0]), Vector3(0, edge[2], edge[3]), "prison_paint_pink", 0.003)
	rod(picture, "Hole", Vector3(0.004, -0.11, 0), Vector3(-0.004, -0.11, 0), 0.035, "prison_white", 10)
	box(picture, "Slot", Vector3(0.008, 0.08, 0.022), Vector3(0, -0.16, 0), "prison_white", 0.002)
	var shackle := group(picture, "Shackle")
	for z in [-0.1, 0.1]:
		rod(shackle, "Side", Vector3(0, -0.02, z), Vector3(0, 0.1, z), 0.016, "prison_white", 8)
	for i in 6:
		var a := PI * i / 6.0
		var b := PI * (i + 1) / 6.0
		rod(shackle, "Top", Vector3(0, 0.1 + sin(a) * 0.08, cos(a) * 0.1), Vector3(0, 0.1 + sin(b) * 0.08, cos(b) * 0.1), 0.016, "prison_white", 8)
	label(picture, "ASK NICELY", Vector3(-0.005, 0.34, 0), Vector3(0, -90, 0), 0.13, Color(0.9, 0.95, 1.0), "barlow-condensed-latin-600-normal", false)
	var please: Node3D = interactive(room, RoomTap.new(), "Please", {"what": "please"}, Vector3(9.9, 0.9, -7.25))
	box(please, "Cap", Vector3(0.24, 0.06, 0.38), Vector3.ZERO, "prison_teal", 0.02)
	label(please, "PLEASE", Vector3(0, 0.032, 0), Vector3(-90, -90, 0), 0.085, Color(0.04, 0.06, 0.1), "barlow-condensed-latin-600-normal", false)
	solid(please, Vector3(0.26, 0.1, 0.4), Vector3(0, 0.02, 0))
	var badge: Node3D = interactive(room, RoomTap.new(), "Badge", {"what": "badge"}, Vector3(9.9, 0.89, -7.8))
	rod(badge, "Paper", Vector3(0, 0, 0), Vector3(0, 0.012, 0), 0.13, "prison_white", 20)
	rod(badge, "Ring", Vector3(0, 0.012, 0), Vector3(0, 0.016, 0), 0.09, "prison_paint_blue", 20)
	rod(badge, "Middle", Vector3(0, 0.016, 0), Vector3(0, 0.02, 0), 0.065, "prison_white", 20)
	solid(badge, Vector3(0.28, 0.08, 0.28), Vector3(0, 0.02, 0))

## Door 056: a long table, five boxes, and her rabbit with its yellow ribbon and one bent ear.
func _room_056() -> void:
	var r := _room(56, "Room056_WhichRabbit", 8.0, 8.0, "bed_rabbit")
	var room: Node3D = put(r, BoxRoom.new(), "BoxRoom")
	block(room, "Table", Vector3(0.8, BoxRoom.TOP, 3.3), Vector3(9.55, BoxRoom.TOP * 0.5, -7.5), "prison_door")
	for i in 5:
		var tap: Node3D = interactive(room, RoomTap.new(), "Box%d" % i, {"what": str(i)}, Vector3(9.5, BoxRoom.TOP, -7.5 + (i - 2) * BoxRoom.SPACE))
		box(tap, "Floor", Vector3(0.36, 0.02, 0.36), Vector3(0, 0.01, 0), "prison_steel", 0.004)
		for k in [-0.17, 0.17]:
			box(tap, "Wall", Vector3(0.36, 0.23, 0.02), Vector3(0, 0.125, k), "prison_steel", 0.004)
			box(tap, "Wall", Vector3(0.02, 0.23, 0.32), Vector3(k, 0.125, 0), "prison_steel", 0.004)
		var lid := group(tap, "Lid", Vector3(0, 0.25, 0))
		box(lid, "Top", Vector3(0.39, 0.035, 0.39), Vector3.ZERO, "prison_teal", 0.01)
		solid(tap, Vector3(0.38, 0.29, 0.38), Vector3(0, 0.14, 0))
	var rabbit := group(room, "Rabbit", Vector3(9.5, BoxRoom.TOP, -7.5))
	lathe(rabbit, "Body", [Vector2(0.075, 0.02), Vector2(0.085, 0.08), Vector2(0.04, 0.15), Vector2(0.001, 0.16)], "prison_white")
	var head := SphereMesh.new()
	head.radius = 0.062
	head.height = 0.12
	mesh(rabbit, "Head", head, "prison_white", Vector3(0, 0.2, 0))
	rod(rabbit, "Ear", Vector3(0, 0.24, -0.032), Vector3(0, 0.36, -0.04), 0.018, "prison_white", 8)
	rod(rabbit, "Ear", Vector3(0, 0.24, 0.032), Vector3(0, 0.31, 0.042), 0.018, "prison_white", 8)
	rod(rabbit, "EarBent", Vector3(0, 0.31, 0.042), Vector3(-0.035, 0.325, 0.09), 0.018, "prison_white", 8)
	var ribbon := rod(rabbit, "Ribbon", Vector3(0, 0.138, 0), Vector3(0, 0.162, 0), 0.052, "mara_crayon", 14)
	ribbon.add_to_group("mara_yellow", true)
	for z in [-0.028, 0.028]:
		box(rabbit, "Bow", Vector3(0.02, 0.03, 0.045), Vector3(-0.055, 0.148, z), "mara_crayon", 0.006).add_to_group("mara_yellow", true)
	for spot in [-0.03, 0.03]:
		var dot := SphereMesh.new()
		dot.radius = 0.008
		dot.height = 0.016
		mesh(rabbit, "Button", dot, "prison_dark", Vector3(-0.058, 0.212, spot))
	for i in 3:
		box(room, "Done%d" % i, Vector3(0.05, 0.1, 0.24), Vector3(11.56, 2.2, -7.95 + 0.45 * i), "prison_lamp_off", 0.02).name = "Done%d" % i
	block(room, "Stand", Vector3(0.3, 0.9, 0.3), Vector3(8.95, 0.45, -6.1), "prison_door")
	var key: Node3D = interactive(room, RoomTap.new(), "Show", {"what": "show"}, Vector3(8.95, 0.93, -6.1))
	box(key, "Cap", Vector3(0.28, 0.06, 0.34), Vector3.ZERO, "prison_teal", 0.02)
	label(key, "SHOW", Vector3(0, 0.032, 0), Vector3(-90, -90, 0), 0.08, Color(0.04, 0.06, 0.1), "barlow-condensed-latin-600-normal", false)
	solid(key, Vector3(0.3, 0.1, 0.36), Vector3(0, 0.02, 0))

## Door 057: a long passage of cells, five a side, shutters up; at the far end a lit doorway and a screen beside it.
func _room_057() -> void:
	var r := _room(57, "Room057_Lockdown", 22.0, 3.6, "bed_lockdown")
	var room: Node3D = put(r, Lockdown.new(), "Lockdown")
	for i in 10:
		var left := i < 5
		var cell := group(room, "Cell%d" % i, Vector3(6.2 + 3.5 * (i % 5), 0, -9.13 if left else -5.87), 0.0 if left else 180.0)
		box(cell, "Dark", Vector3(1.6, 2.7, 0.02), Vector3(0, 1.35, 0), "prison_dark", 0.003)
		for x in [-0.86, 0.86]:
			box(cell, "Post", Vector3(0.12, 2.75, 0.14), Vector3(x, 1.375, 0.04), "prison_steel", 0.02)
		box(cell, "Head", Vector3(1.84, 0.14, 0.14), Vector3(0, 2.8, 0.04), "prison_steel", 0.02)
		box(cell, "Lamp", Vector3(0.4, 0.09, 0.05), Vector3(0, 2.98, 0.04), "prison_lamp_on", 0.02).name = "Lamp"
		var shutter := group(cell, "Shutter", Vector3(0, 4.1, 0.05))
		box(shutter, "Plate", Vector3(1.6, 2.65, 0.06), Vector3.ZERO, "prison_door", 0.02)
		for x in [-0.45, -0.15, 0.15, 0.45]:
			box(shutter, "Bar", Vector3(0.06, 2.55, 0.04), Vector3(x, 0, 0.045), "prison_steel", 0.01)
	var lens := group(room, "Lens", Vector3(17.5, 5.6, -7.5))
	rod(lens, "Arm", Vector3(0, 0.3, 0), Vector3(0, 2.4, 0), 0.07, "prison_dark", 8)
	var ball := SphereMesh.new()
	ball.radius = 0.34
	ball.height = 0.68
	mesh(lens, "Case", ball, "prison_steel")
	var eye := SphereMesh.new()
	eye.radius = 0.16
	eye.height = 0.32
	mesh(lens, "Glass", eye, "prison_lens", Vector3(-0.24, -0.08, 0))
	# the one door that stays: a frame of light on the far wall
	for z in [-8.95, -7.65]:
		box(room, "LitPost", Vector3(0.08, 2.6, 0.1), Vector3(25.58, 1.3, z), "prison_lamp_on", 0.01)
	box(room, "LitHead", Vector3(0.08, 0.1, 1.4), Vector3(25.58, 2.62, -8.3), "prison_lamp_on", 0.01)
	box(room, "ScreenCase", Vector3(0.08, 1.75, 1.3), Vector3(25.57, 1.65, -6.6), "prison_steel", 0.03)
	box(room, "Screen", Vector3(0.02, 1.6, 1.16), Vector3(25.52, 1.65, -6.6), "prison_screen", 0.004)
	# someone in a yellow raincoat, seen from behind
	var figure := group(room, "Figure", Vector3(25.49, 1.25, -6.6))
	var coat := lathe(figure, "Coat", [Vector2(0.19, 0.0), Vector2(0.11, 0.38), Vector2(0.075, 0.45), Vector2(0.001, 0.47)], "mara_crayon", Vector3(0, -0.25, 0))
	coat.scale.x = 0.1
	coat.add_to_group("mara_yellow", true)
	var hood := SphereMesh.new()
	hood.radius = 0.095
	hood.height = 0.19
	var head := mesh(figure, "Hood", hood, "mara_crayon", Vector3(0, 0.28, 0))
	head.scale.x = 0.1
	head.add_to_group("mara_yellow", true)
	for z in [-0.06, 0.06]:
		box(figure, "Leg", Vector3(0.01, 0.2, 0.055), Vector3(0, -0.34, z), "prison_dark", 0.004)
	var look: Node3D = interactive(room, RoomTap.new(), "Look", {"what": "look"}, Vector3(25.5, 1.65, -6.6))
	solid(look, Vector3(0.1, 1.7, 1.25), Vector3.ZERO)

## Door 058: a floor of squares over the dark, a tall block, a square hole, and four arrows.
func _room_058() -> void:
	var r := _room(58, "Room058_EndOverEnd", 8.0, 8.0, "bed_block")
	var room: Node3D = put(r, BlockRoom.new(), "BlockRoom")
	var rules := RollingBlock.new()
	box(room, "Dark", Vector3(1.04, 0.04, 1.44), Vector3(9.35, 0.3, -7.5), "prison_dark", 0.004)
	box(room, "Stand", Vector3(0.3, 0.28, 0.4), Vector3(9.35, 0.14, -7.5), "prison_door", 0.02)
	solid(room, Vector3(1.04, 0.72, 1.44), Vector3(9.35, 0.36, -7.5))
	for cell: Vector2i in rules.floor_at:
		var at := BlockRoom.square(cell.x, cell.y)
		if cell == rules.hole:
			for k in [-0.093, 0.093]:
				box(room, "Rim", Vector3(0.014, 0.03, 0.2), at + Vector3(k, -0.015, 0), "prison_teal", 0.003)
				box(room, "Rim", Vector3(0.172, 0.03, 0.014), at + Vector3(0, -0.015, k), "prison_teal", 0.003)
			continue
		box(room, "Square", Vector3(0.184, 0.03, 0.184), at + Vector3(0, -0.015, 0), "prison_steel", 0.004)
	var tall := group(room, "Block", BlockRoom.square(rules.start.x, rules.start.y) + Vector3(0, BlockRoom.LONG * 0.5, 0))
	box(tall, "Wood", Vector3(BlockRoom.SHORT - 0.012, BlockRoom.LONG, BlockRoom.SHORT - 0.012), Vector3.ZERO, "prison_door", 0.018)
	for y in [-BlockRoom.LONG * 0.5 + 0.02, BlockRoom.LONG * 0.5 - 0.02]:
		box(tall, "Band", Vector3(BlockRoom.SHORT, 0.022, BlockRoom.SHORT), Vector3(0, y, 0), "prison_white", 0.008)
	var middle := Vector3(8.92, 0.77, -6.4)
	block(room, "KeyStand", Vector3(0.52, 0.73, 0.52), Vector3(middle.x, 0.365, middle.z), "prison_door")
	for what: String in BlockRoom.WAYS:
		var way: Vector3 = BlockRoom.WAYS[what]
		var key: Node3D = interactive(room, RoomTap.new(), what.capitalize(), {"what": what}, middle + way * 0.17)
		box(key, "Cap", Vector3(0.155, 0.05, 0.155), Vector3.ZERO, "prison_teal", 0.014)
		var head := PrismMesh.new()
		head.size = Vector3(0.096, 0.06, 0.008)
		# a prism points up: laid flat it points away along -z, then it is turned the way of the key
		var turn := atan2(-way.x, -way.z)
		mesh(key, "Arrow", head, "prison_dark", Vector3(0, 0.03, 0) + way * 0.024).rotation = Vector3(-PI * 0.5, turn, 0)
		box(key, "Shaft", Vector3(0.032, 0.008, 0.062), Vector3(0, 0.03, 0) - way * 0.034, "prison_dark", 0.002).rotation.y = turn
		solid(key, Vector3(0.16, 0.08, 0.16), Vector3(0, 0.01, 0))
	var again: Node3D = interactive(room, RoomTap.new(), "Again", {"what": "again"}, Vector3(9.45, 0.82, -6.4))
	block(room, "AgainStand", Vector3(0.2, 0.79, 0.3), Vector3(9.45, 0.395, -6.4), "prison_door")
	box(again, "Cap", Vector3(0.17, 0.05, 0.28), Vector3.ZERO, "prison_white", 0.016)
	label(again, "AGAIN", Vector3(0, 0.027, 0), Vector3(-90, -90, 0), 0.055, Color(0.04, 0.06, 0.1), "barlow-condensed-latin-600-normal", false)
	solid(again, Vector3(0.18, 0.08, 0.3), Vector3(0, 0.01, 0))

## Door 059: a huge store with its files all gone, row after row of their outlines, and one small block still solid.
func _room_059() -> void:
	var r := _room(59, "Room059_LastFile", 20.0, 12.0, "bed_file")
	var room: Node3D = put(r, LastFile.new(), "LastFile")
	for side in [-1.0, 1.0]:
		for row in 3:
			var z: float = -7.5 + side * (1.9 + 1.45 * row)
			for i in 14:
				var x := 6.4 + 1.2 * i
				box(room, "Gone", Vector3(0.75, 1.5, 0.55), Vector3(x, 0.75, z), "prison_ghost", 0.03)
				box(room, "Foot", Vector3(0.79, 0.03, 0.59), Vector3(x, 0.015, z), "prison_steel", 0.005)
			solid(room, Vector3(16.4, 1.5, 0.6), Vector3(14.2, 0.75, z))
	block(room, "Stand", Vector3(0.42, 0.95, 0.42), Vector3(20.6, 0.475, -7.5), "prison_door")
	var file: Node3D = interactive(room, RoomTap.new(), "File", {"what": "file"}, Vector3(20.6, 0.95, -7.5))
	box(file, "Block", Vector3(0.24, 0.24, 0.24), Vector3(0, 0.17, 0), "prison_white", 0.025)
	box(file, "Band", Vector3(0.246, 0.03, 0.246), Vector3(0, 0.17, 0), "prison_teal", 0.004)
	solid(file, Vector3(0.3, 0.3, 0.3), Vector3(0, 0.17, 0))
	block(room, "SheetStand", Vector3(0.34, 0.82, 0.5), Vector3(20.5, 0.41, -6.55), "prison_door")
	var sheet: Node3D = interactive(room, RoomTap.new(), "Sheet", {"what": "sheet"}, Vector3(20.5, 0.83, -6.55))
	box(sheet, "Page", Vector3(0.28, 0.01, 0.38), Vector3.ZERO, "prison_white", 0.002)
	for i in 6:
		box(sheet, "Line", Vector3(0.012, 0.004, 0.28 - 0.05 * (i % 3)), Vector3(0.09 - 0.035 * i, 0.007, -0.02), "prison_dark", 0.001)
	solid(sheet, Vector3(0.32, 0.08, 0.42), Vector3(0, 0.02, 0))
	var glow := OmniLight3D.new()
	glow.position = Vector3(20.3, 2.0, -7.5)
	glow.light_color = Color(0.85, 0.92, 1.0)
	glow.light_energy = 0.9
	glow.omni_range = 4.0
	put(room, glow, "Glow")

## Door 060: a bright white room, a board of tiles over the dark with a rail round it, and the Administrator.
func _room_060() -> void:
	var r := _room(60, "Room060_Administrator", 10.0, 9.0, "bed_admin")
	var room: Node3D = put(r, AdminRoom.new(), "AdminRoom")
	var c: Vector3 = AdminRoom.CENTRE
	var ink := Color(0.04, 0.07, 0.12)
	var face := "barlow-condensed-latin-600-normal"
	# white linings over the block's ink blue
	box(room, "Lining", Vector3(9.9, 0.008, 8.8), Vector3(8.75, 0.004, -7.5), "prison_room", 0.002)
	box(room, "Lining", Vector3(0.04, 4.5, 8.8), Vector3(13.57, 2.25, -7.5), "prison_room", 0.004)
	for z in [-11.83, -3.17]:
		box(room, "Lining", Vector3(9.8, 4.5, 0.04), Vector3(8.75, 2.25, z), "prison_room", 0.004)
	for span in [[-11.85, -8.7], [-6.3, -3.15]]:
		box(room, "Lining", Vector3(0.04, 4.5, span[1] - span[0]), Vector3(3.93, 2.25, (span[0] + span[1]) * 0.5), "prison_room", 0.004)
	# the dark under the board, and what keeps the player off it
	box(room, "Dark", Vector3(3.14, 0.012, 3.14), Vector3(c.x, 0.015, c.z), "prison_dark", 0.002)
	solid(room, Vector3(3.18, 0.45, 3.18), Vector3(c.x, 0.225, c.z))
	for side in [-1.7, 1.7]:
		rod(room, "Rail", Vector3(c.x + side, 0.86, c.z - 1.7), Vector3(c.x + side, 0.86, c.z + 1.7), 0.02, "prison_steel", 8)
		rod(room, "Rail", Vector3(c.x - 1.7, 0.86, c.z + side), Vector3(c.x + 1.7, 0.86, c.z + side), 0.02, "prison_steel", 8)
		for k in [-1.7, 0.0, 1.7]:
			rod(room, "Post", Vector3(c.x + side, 0, c.z + k), Vector3(c.x + side, 0.86, c.z + k), 0.022, "prison_steel", 8)
			rod(room, "Post", Vector3(c.x + k, 0, c.z + side), Vector3(c.x + k, 0.86, c.z + side), 0.022, "prison_steel", 8)
	for i in 49:
		var tile: Node3D = interactive(room, RoomTap.new(), "Tile%d" % i, {"what": str(i)}, c)
		box(tile, "Slab", Vector3(0.41, 0.05, 0.41), Vector3(0, -0.025, 0), "prison_tile", 0.008).name = "Slab"
		solid(tile, Vector3(0.43, 0.05, 0.43), Vector3(0, -0.025, 0))
	# him: a text cursor
	var admin := group(room, "Admin", c)
	var cursor := group(admin, "Cursor")
	box(cursor, "Block", Vector3(0.2, 0.3, 0.2), Vector3(0, 0.17, 0), "prison_white", 0.012)
	for k in [-0.11, 0.11]:
		box(admin, "Edge", Vector3(0.012, 0.012, 0.23), Vector3(k, 0.008, 0), "prison_dark", 0.002)
		box(admin, "Edge", Vector3(0.23, 0.012, 0.012), Vector3(0, 0.008, k), "prison_dark", 0.002)
	var arrow := group(room, "Arrow", c)
	var head := PrismMesh.new()
	head.size = Vector3(0.2, 0.14, 0.025)
	mesh(arrow, "Head", head, "prison_door", Vector3(0, 0, -0.07)).rotation = Vector3(-PI * 0.5, 0, 0)
	box(arrow, "Shaft", Vector3(0.07, 0.025, 0.14), Vector3(0, 0, 0.07), "prison_door", 0.004)
	# the ways out: small open doors
	for k in 4:
		var out := group(room, "Out%d" % k, c)
		for x in [-0.17, 0.17]:
			box(out, "Jamb", Vector3(0.04, 0.42, 0.04), Vector3(x, 0.19, 0), "prison_teal", 0.008)
		box(out, "Head", Vector3(0.38, 0.04, 0.04), Vector3(0, 0.42, 0), "prison_teal", 0.008)
		var leaf := group(out, "Leaf", Vector3(-0.15, 0, 0), -65.0)
		box(leaf, "Door", Vector3(0.29, 0.38, 0.018), Vector3(0.145, 0.19, 0), "prison_door", 0.004)
	# on the near rail and again on the far one, so there is never a walk back round
	for side in [["", -1.0, -90.0], ["Far", 1.0, 90.0]]:
		for spot in [["Undo", "undo", -6.45, "UNDO"], ["Again", "again", -8.55, "AGAIN"]]:
			var key: Node3D = interactive(room, RoomTap.new(), spot[0] + side[0], {"what": spot[1]}, Vector3(c.x + 1.72 * side[1], 0.93, spot[2]))
			box(key, "Cap", Vector3(0.18, 0.06, 0.38), Vector3.ZERO, "prison_door", 0.02)
			label(key, spot[3], Vector3(0, 0.032, 0), Vector3(-90, side[2], 0), 0.085, Color(1, 1, 1), face, false)
			solid(key, Vector3(0.2, 0.1, 0.4), Vector3(0, 0.01, 0))
	# the far wall: how many, the window on the lens, and the way out
	label(room, "Stop him:  1 of 3", Vector3(13.53, 2.55, -5.0), Vector3(0, -90, 0), 0.24, ink, face, false).name = "Which"
	label(room, "Deleted 0    Fewest 3", Vector3(13.53, 2.15, -5.0), Vector3(0, -90, 0), 0.17, ink, face, false).name = "Count"
	for i in 3:
		box(room, "Done%d" % i, Vector3(0.04, 0.09, 0.22), Vector3(13.53, 1.8, -5.45 + 0.45 * i), "prison_lamp_off", 0.02).name = "Done%d" % i
	box(room, "Window", Vector3(0.03, 1.6, 2.2), Vector3(13.545, 2.6, -7.5), "prison_dark", 0.004)
	for y in [1.77, 3.43]:
		box(room, "Frame", Vector3(0.1, 0.08, 2.34), Vector3(13.52, y, -7.5), "prison_steel", 0.01)
	for z in [-8.63, -6.37]:
		box(room, "Frame", Vector3(0.1, 1.74, 0.08), Vector3(13.52, 2.6, z), "prison_steel", 0.01)
	var lens := group(room, "Lens", Vector3(13.58, 2.6, -7.5))
	var ball := SphereMesh.new()
	ball.radius = 0.46
	ball.height = 0.92
	mesh(lens, "Ball", ball, "prison_steel", Vector3.ZERO)
	var pupil := SphereMesh.new()
	pupil.radius = 0.17
	pupil.height = 0.34
	mesh(lens, "Pupil", pupil, "prison_lens", Vector3(-0.38, 0, 0))
	box(room, "Doorway", Vector3(0.02, 2.5, 1.5), Vector3(13.54, 1.25, -10.3), "prison_white", 0.004)
	box(room, "ExitPanel", Vector3(0.08, 2.5, 1.5), Vector3(13.5, 1.25, -10.3), "prison_door", 0.01).name = "ExitPanel"
	# the box that asks
	var login := group(room, "Login", c + Vector3(0, 1.0, 0))
	box(login, "Panel", Vector3(1.3, 0.78, 0.04), Vector3.ZERO, "prison_dark", 0.015)
	box(login, "Top", Vector3(1.3, 0.035, 0.05), Vector3(0, 0.39, 0), "prison_teal", 0.006)
	label(login, "ADMINISTRATOR.\nPASSWORD?", Vector3(0, 0.17, 0.025), Vector3.ZERO, 0.11, Color(0.92, 0.96, 1.0), face, false).name = "Ask"
	label(login, "", Vector3(0, -0.08, 0.025), Vector3.ZERO, 0.14, Color(0.55, 0.95, 0.92), face, false).name = "Typed"
	var use_mine: Node3D = interactive(room, RoomTap.new(), "UseMine", {"what": "sign"}, c + Vector3(0, 0.75, 0))
	box(use_mine, "Cap", Vector3(0.9, 0.17, 0.035), Vector3.ZERO, "prison_teal", 0.015)
	label(use_mine, "USE MY PASSWORD", Vector3(0, 0, 0.02), Vector3.ZERO, 0.085, ink, face, false)
	solid(use_mine, Vector3(0.94, 0.2, 0.05), Vector3.ZERO)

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
