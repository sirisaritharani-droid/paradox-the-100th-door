class_name TimeKit
extends PrisonKit
## Pieces for the broken timeline of World 4: one long hallway with a room behind each door.
## Palette: slate grey for now, sage green and pale rose for then, teal and white for the Chrono Core.
## No yellow or orange: those stay Mara's.

const HALL := 2.0          ## half the width of the hall
const WALL := 0.3
const HALL_H := 3.6
const DOOR_W := 1.6
const DOOR_H := 2.6

## The door of World 4 door n: along the hall (z) and which side (-1 left, 1 right).
static func door_z(n: int) -> float:
	return -4.0 - 6.0 * (n - 61)

static func side(n: int) -> float:
	return -1.0 if (n - 61) % 2 == 0 else 1.0

func make_time_materials() -> void:
	DirAccess.make_dir_recursive_absolute(MAT)
	# name: [albedo, metallic, roughness]
	var plain := {
		"time_wall_now": [Color(0.25, 0.28, 0.32), 0.0, 0.9], "time_floor_now": [Color(0.17, 0.19, 0.22), 0.0, 0.8],
		"time_wall_then": [Color(0.40, 0.55, 0.47), 0.0, 0.9], "time_floor_then": [Color(0.46, 0.30, 0.32), 0.0, 0.6],
		"time_wood": [Color(0.42, 0.24, 0.22), 0.0, 0.5], "time_wood_old": [Color(0.24, 0.23, 0.23), 0.0, 0.9],
		"time_rose": [Color(0.78, 0.46, 0.54), 0.0, 0.8], "time_green": [Color(0.26, 0.55, 0.34), 0.0, 0.7],
		"time_blue": [Color(0.28, 0.40, 0.72), 0.0, 0.6], "time_red": [Color(0.62, 0.17, 0.20), 0.0, 0.6],
		"time_white": [Color(0.82, 0.84, 0.86), 0.0, 0.7], "time_dark": [Color(0.02, 0.022, 0.03), 0.0, 0.9],
		"time_steel": [Color(0.52, 0.56, 0.62), 0.6, 0.35]}
	for id in plain:
		var m := StandardMaterial3D.new()
		m.albedo_color = plain[id][0]
		m.metallic = plain[id][1]
		m.roughness = plain[id][2]
		ResourceSaver.save(m, MAT + id + ".tres")
	var glows := {"time_glow": [Color(0.50, 0.92, 0.90), 2.2], "time_moon": [Color(0.62, 0.74, 0.95), 0.8],
		"time_lamp_on": [Color(0.60, 0.95, 0.90), 3.0]}
	for id in glows:
		var m := StandardMaterial3D.new()
		m.albedo_color = glows[id][0] * 0.4
		m.emission_enabled = true
		m.emission = glows[id][0]
		m.emission_energy_multiplier = glows[id][1]
		ResourceSaver.save(m, MAT + id + ".tres")
	var off := StandardMaterial3D.new()
	off.albedo_color = Color(0.05, 0.07, 0.09)
	off.roughness = 0.3
	ResourceSaver.save(off, MAT + "time_lamp_off.tres")

## A wall clock with its hands stopped.
func stopped_clock(at: Node, pos: Vector3, yaw: float, hour: float, minute: float, radius := 0.24) -> void:
	var c := group(at, "Clock", pos, yaw)
	var face := CylinderMesh.new()
	face.top_radius = radius
	face.bottom_radius = radius
	face.height = 0.04
	mesh(c, "Face", face, "time_white", Vector3.ZERO, Vector3(90, 0, 0))
	for hand in [[hour / 12.0 * 360.0, radius * 0.55, 0.025], [minute / 60.0 * 360.0, radius * 0.82, 0.016]]:
		var a := deg_to_rad(hand[0])
		rod(c, "Hand", Vector3(0, 0, 0.028), Vector3(sin(a) * hand[1], cos(a) * hand[1], 0.028), hand[2] * 0.5, "time_dark", 6)

## A door in a hall wall, in the hall's frame. Built doors open (a CellDoor slides into the floor); the rest stay shut.
## Its lamp carries the door's number, so the world can light it.
func hall_door(at: Node, n: int, opens: bool) -> Node3D:
	var x := side(n) * (HALL + WALL * 0.5)
	var d := group(at, "Door%03d" % n, Vector3(x, 0, door_z(n)), -90.0 * side(n))     # its own +z is into the hall
	for k in [-1.0, 1.0]:
		box(d, "Post", Vector3(0.14, DOOR_H + 0.1, WALL + 0.06), Vector3(k * (DOOR_W * 0.5 + 0.07), (DOOR_H + 0.1) * 0.5, 0), "time_steel", 0.02)
	box(d, "Lintel", Vector3(DOOR_W + 0.28, 0.14, WALL + 0.06), Vector3(0, DOOR_H + 0.07, 0), "time_steel", 0.02)
	var leaf: Node3D = d
	if opens:
		leaf = interactive(d, CellDoor.new(), "Leaf", {"number": n}, Vector3.ZERO)
	box(leaf, "Slab", Vector3(DOOR_W, DOOR_H, 0.1), Vector3(0, DOOR_H * 0.5, 0.02), "time_wood_old", 0.02)
	for y in [0.75, 1.85]:
		box(leaf, "Panel", Vector3(DOOR_W - 0.4, 0.75, 0.03), Vector3(0, y, 0.08), "time_wood_old", 0.02)
	box(leaf, "Knob", Vector3(0.07, 0.07, 0.07), Vector3(DOOR_W * 0.5 - 0.18, 1.05, 0.12), "time_steel", 0.03)
	solid(leaf, Vector3(DOOR_W, DOOR_H, 0.16), Vector3(0, DOOR_H * 0.5, 0.02))
	var lamp := box(d, "DoorLamp", Vector3(0.34, 0.09, 0.05), Vector3(0, DOOR_H + 0.28, WALL * 0.5 + 0.02), "time_lamp_off", 0.02)
	lamp.set_meta("number", n)
	label(d, "%03d" % n, Vector3(0, DOOR_H + 0.55, WALL * 0.5 + 0.03), Vector3.ZERO, 0.24, Color(0.80, 0.88, 0.95, 0.4), "barlow-condensed-latin-600-normal", false)
	return d

## The shell of the room behind door n, in the room's own frame: -z goes in from the doorway, x runs along the hall.
## `then_and_now` gives the room two linings, under Past and Present; a room with one time only is lined as `now`.
func time_shell(r: Node3D, width: float, depth: float, then_and_now := true, wall_h := 3.6) -> void:
	var w := width * 0.5
	solid(r, Vector3(width + 0.4, 0.2, depth), Vector3(0, -0.1, -depth * 0.5))
	solid(r, Vector3(width + 0.4, wall_h, 0.2), Vector3(0, wall_h * 0.5, -depth - 0.1))
	for k in [-1.0, 1.0]:
		solid(r, Vector3(0.2, wall_h, depth), Vector3(k * (w + 0.1), wall_h * 0.5, -depth * 0.5))
		# the front wall beside the doorway, where the room is wider than what the hall wall covers
		solid(r, Vector3(w - DOOR_W * 0.5, wall_h, 0.04), Vector3(k * (w + DOOR_W * 0.5) * 0.5, wall_h * 0.5, -0.02))
	box(r, "Roof", Vector3(width + 0.4, 0.2, depth + 0.1), Vector3(0, wall_h + 0.1, -depth * 0.5), "time_dark", 0.01)
	var times := [["Present", "time_wall_now", "time_floor_now"]]
	if then_and_now:
		times.append(["Past", "time_wall_then", "time_floor_then"])
	for t in times:
		var g := group(r, t[0])
		g.set_script(load("res://scripts/interaction/time_group.gd"))
		box(g, "Floor", Vector3(width, 0.04, depth), Vector3(0, -0.02, -depth * 0.5), t[2], 0.002)
		box(g, "Wall", Vector3(width, wall_h, 0.04), Vector3(0, wall_h * 0.5, -depth + 0.02), t[1], 0.004)
		for k in [-1.0, 1.0]:
			box(g, "Wall", Vector3(0.04, wall_h, depth), Vector3(k * (w - 0.02), wall_h * 0.5, -depth * 0.5), t[1], 0.004)
			box(g, "Wall", Vector3(w - DOOR_W * 0.5, wall_h, 0.04), Vector3(k * (w + DOOR_W * 0.5) * 0.5, wall_h * 0.5, -0.04), t[1], 0.004)
		box(g, "Over", Vector3(DOOR_W, wall_h - DOOR_H, 0.04), Vector3(0, DOOR_H + (wall_h - DOOR_H) * 0.5, -0.04), t[1], 0.004)
		var light := OmniLight3D.new()
		light.light_color = Color(1.0, 0.82, 0.84) if t[0] == "Past" else Color(0.70, 0.82, 1.0)
		light.light_energy = 1.5 if t[0] == "Past" else 1.8
		light.omni_range = maxf(width, depth)
		put(g, light, "Light", Vector3(0, wall_h - 0.5, -depth * 0.5))

## The room behind door n: the shell, its own quiet bed of sound, and `node` (its script) at the doorway.
func time_room(at: Node, n: int, node: Node3D, width: float, depth: float, ambience: String, then_and_now := true) -> Node3D:
	var pos := Vector3(side(n) * (HALL + WALL), 0, door_z(n))
	put(at, node, "Room%03d" % n, pos, Vector3(0, -90.0 * side(n), 0))
	time_shell(node, width, depth, then_and_now)
	var bed: RoomAmbience = put(node, RoomAmbience.new(), "Ambience")
	bed.sound = ambience
	bed.inside = Transform3D(Basis(Vector3.UP, deg_to_rad(-90.0 * side(n))), pos) * AABB(Vector3(-width * 0.5, -0.5, -depth), Vector3(width, 4.0, depth))
	bed.loudness = -16.0
	return node

## The Chrono Core on its stand. `lit` is false for a stand that has no core in it yet.
func core_stand(at: Node, pos: Vector3, node_name := "Core", what := "core") -> Node3D:
	var tap: Node3D = interactive(at, RoomTap.new(), node_name, {"what": what}, pos)
	lathe(tap, "Foot", [Vector2(0.17, 0.0), Vector2(0.15, 0.04), Vector2(0.04, 0.08), Vector2(0.035, 0.9), Vector2(0.13, 0.96), Vector2(0.001, 0.97)], "time_steel")
	var core := group(tap, "Crystal", Vector3(0, 1.09, 0))
	lathe(core, "Gem", [Vector2(0.001, -0.1), Vector2(0.075, -0.03), Vector2(0.075, 0.03), Vector2(0.001, 0.1)], "time_glow")
	for y in [-0.105, 0.105]:
		rod(core, "Cap", Vector3(0, y - 0.008, 0), Vector3(0, y + 0.008, 0), 0.05, "time_steel", 12)
	solid(tap, Vector3(0.28, 1.25, 0.28), Vector3(0, 0.62, 0))
	return tap

## A person in a yellow raincoat, hood up, holding a wooden rabbit by one ear. `s` is her size against a grown woman's.
func _her(g: Node3D, s: float) -> void:
	var yellow := []
	for x in [-0.09, 0.09]:
		box(g, "Leg", Vector3(0.11, 0.6, 0.12) * s, Vector3(x, 0.3, 0) * s, "time_dark", 0.03 * s)
	yellow.append(lathe(g, "Coat", [Vector2(0.001, 0.52 * s), Vector2(0.28 * s, 0.52 * s), Vector2(0.17 * s, 1.34 * s), Vector2(0.09 * s, 1.42 * s), Vector2(0.001, 1.42 * s)], "raincoat"))
	lathe(g, "Head", [Vector2(0.001, -0.13 * s), Vector2(0.09 * s, -0.09 * s), Vector2(0.115 * s, 0.01 * s), Vector2(0.085 * s, 0.1 * s), Vector2(0.001, 0.13 * s)], "time_rose", Vector3(0, 1.55, 0) * s)
	box(g, "Hair", Vector3(0.25, 0.2, 0.17) * s, Vector3(0, 1.6, -0.05) * s, "time_dark", 0.08 * s)
	var hood := group(g, "Hood", Vector3(0, 1.58, -0.02) * s)
	yellow.append(box(hood, "Back", Vector3(0.34, 0.36, 0.14) * s, Vector3(0, 0.02, -0.11) * s, "raincoat", 0.06 * s))
	yellow.append(box(hood, "Top", Vector3(0.34, 0.09, 0.3) * s, Vector3(0, 0.18, -0.02) * s, "raincoat", 0.04 * s))
	for x in [-0.15, 0.15]:
		yellow.append(box(hood, "Side", Vector3(0.06, 0.34, 0.24) * s, Vector3(x, 0.02, -0.03) * s, "raincoat", 0.025 * s))
	# the arm that knocks
	var knock := group(g, "Knock", Vector3(-0.2, 1.3, 0.02) * s)
	yellow.append(rod(knock, "Arm", Vector3.ZERO, Vector3(-0.09, -0.3, 0.14) * s, 0.055 * s, "raincoat", 10))
	box(knock, "Hand", Vector3(0.08, 0.08, 0.08) * s, Vector3(-0.1, -0.33, 0.16) * s, "time_rose", 0.03 * s)
	# and the one that holds the rabbit
	yellow.append(rod(g, "Holding", Vector3(0.2, 1.3, 0.02) * s, Vector3(0.36, 1.0, 0.2) * s, 0.055 * s, "raincoat", 10))
	box(g, "Ear", Vector3(0.035, 0.2, 0.025) * s, Vector3(0.36, 0.9, 0.22) * s, "time_wood", 0.01 * s)
	box(g, "OtherEar", Vector3(0.035, 0.17, 0.025) * s, Vector3(0.43, 0.86, 0.22) * s, "time_wood", 0.01 * s, Vector3(0, 0, -35))
	box(g, "RabbitHead", Vector3(0.12, 0.12, 0.1) * s, Vector3(0.37, 0.76, 0.22) * s, "time_wood", 0.05 * s)
	box(g, "RabbitBody", Vector3(0.15, 0.22, 0.12) * s, Vector3(0.38, 0.6, 0.22) * s, "time_wood", 0.06 * s)
	for m: Node in yellow:
		m.add_to_group("mara_yellow", true)
