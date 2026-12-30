class_name PrisonKit
extends BuildKit
## Pieces for the digital prison of World 3. It adds to BuildKit and does not change it, so the other builders cannot break.
## Palette: ink blue, steel grey, cold white, teal, and a dull red kept for the Administrator's lens. No yellow or orange.

const RADIUS := 16.0        ## the outer wall of every ring
const WALK := 3.6           ## how wide the upper walkways are
const RING_H := 8.0         ## from one ring to the next
const DOOR_HALF := 1.65     ## half the width of a cell door front

## Writes the prison materials only.
func make_prison_materials() -> void:
	DirAccess.make_dir_recursive_absolute(MAT)
	# name: [albedo, metallic, roughness]
	var plain := {
		"prison_floor": [Color(0.20, 0.25, 0.34), 0.2, 0.45], "prison_wall": [Color(0.26, 0.32, 0.43), 0.1, 0.7],
		"prison_steel": [Color(0.50, 0.56, 0.64), 0.4, 0.4], "prison_door": [Color(0.34, 0.40, 0.50), 0.3, 0.5],
		"prison_ghost": [Color(0.55, 0.57, 0.60), 0.0, 0.9], "prison_dark": [Color(0.015, 0.02, 0.035), 0.0, 0.9]}
	for id in plain:
		var m := StandardMaterial3D.new()
		m.albedo_color = plain[id][0]
		m.metallic = plain[id][1]
		m.roughness = plain[id][2]
		ResourceSaver.save(m, MAT + id + ".tres")
	var glows := {"prison_teal": [Color(0.30, 0.82, 0.78), 1.6], "prison_white": [Color(0.82, 0.90, 1.0), 2.0],
		"prison_paint_blue": [Color(0.16, 0.36, 0.95), 0.8], "prison_paint_green": [Color(0.14, 0.72, 0.36), 0.7],
		"prison_paint_pink": [Color(0.95, 0.34, 0.66), 0.8],
		"prison_lens": [Color(0.55, 0.06, 0.08), 2.2], "prison_lamp_on": [Color(0.55, 0.95, 0.92), 3.0]}
	for id in glows:
		var m := StandardMaterial3D.new()
		m.albedo_color = glows[id][0] * 0.4
		m.emission_enabled = true
		m.emission = glows[id][0]
		m.emission_energy_multiplier = glows[id][1]
		ResourceSaver.save(m, MAT + id + ".tres")
	# Door 060 is a bright room at the top of the tower: white enough to read as white, without the bloom of a lamp
	var bright := {"prison_room": [Color(0.80, 0.83, 0.87), 0.42], "prison_tile": [Color(0.62, 0.69, 0.78), 0.16]}
	for id in bright:
		var m := StandardMaterial3D.new()
		m.albedo_color = bright[id][0]
		m.emission_enabled = true
		m.emission = bright[id][0]
		m.emission_energy_multiplier = bright[id][1]
		m.roughness = 0.8
		ResourceSaver.save(m, MAT + id + ".tres")
	var off := StandardMaterial3D.new()
	off.albedo_color = Color(0.05, 0.07, 0.09)
	off.roughness = 0.3
	ResourceSaver.save(off, MAT + "prison_lamp_off.tres")
	var screen := StandardMaterial3D.new()     # a woken screen: dim enough for crayon to read on it
	screen.albedo_color = Color(0.10, 0.14, 0.22)
	screen.emission_enabled = true
	screen.emission = Color(0.30, 0.42, 0.62)
	screen.emission_energy_multiplier = 0.55
	ResourceSaver.save(screen, MAT + "prison_screen.tres")

## A round floor, `radius` wide, its top at y = 0.
func floor_disc(at: Node, radius: float, material: String) -> void:
	var m := CylinderMesh.new()
	m.top_radius = radius
	m.bottom_radius = radius
	m.height = 0.2
	m.radial_segments = 96
	m.rings = 1
	mesh(at, "Floor", m, material, Vector3(0, -0.1, 0))
	var body := StaticBody3D.new()
	put(at, body, "FloorBody", Vector3(0, -0.1, 0))
	var shape := CollisionShape3D.new()
	shape.shape = CylinderShape3D.new()
	shape.shape.radius = radius
	shape.shape.height = 0.2
	put(body, shape, "Shape")

## The point at `deg` (clockwise from north, -z) and distance r from the tower.
static func around(deg: float, r: float, y := 0.0) -> Vector3:
	var a := deg_to_rad(deg)
	return Vector3(sin(a) * r, y, -cos(a) * r)

## Flat pieces along an arc, from `from` to `to` degrees, each facing the tower.
func arc(at: Node, node_name: String, from: float, to: float, pieces: int, r: float, y: float, size_y: float, thick: float, material: String, stops := false) -> void:
	var step := (to - from) / pieces
	var length := 2.0 * r * sin(deg_to_rad(step) * 0.5) + thick * 0.3
	for i in pieces:
		var deg := from + step * (i + 0.5)
		var size := Vector3(length, size_y, thick)
		box(at, node_name, size, around(deg, r, y), material, 0.01, Vector3(0, -deg, 0))
		if stops:
			solid(at, size, around(deg, r, y), Vector3(0, -deg, 0))

## A cell door in a ring wall: two posts, a lintel, the door and its bars, a lamp and the number.
## The lamp is named Eye and carries the door's number, so the world can light it when the door opens.
## `opens` is for a door that is built: its slab and bars hang under a CellDoor named Door, and the way through is left clear.
func cell(at: Node, number: int, deg: float, stops: bool, opens := false) -> Node3D:
	var c := group(at, "Cell%03d" % number, around(deg, RADIUS), -deg)
	for x in [-1.4, 1.4]:
		box(c, "Post", Vector3(0.5, 3.4, 0.7), Vector3(x, 1.7, 0), "prison_steel", 0.03)
	box(c, "Lintel", Vector3(3.3, 0.5, 0.7), Vector3(0, 3.65, 0), "prison_steel", 0.03)
	var leaf: Node3D = c
	if opens:
		leaf = interactive(c, CellDoor.new(), "Door", {"number": number}, Vector3.ZERO)
	box(leaf, "Slab", Vector3(2.3, 3.4, 0.2), Vector3(0, 1.7, -0.05), "prison_door", 0.02)
	for x in [-0.7, -0.23, 0.23, 0.7]:
		box(leaf, "Bar", Vector3(0.07, 2.9, 0.07), Vector3(x, 1.65, 0.09), "prison_steel", 0.01)
	var eye := box(c, "Eye", Vector3(0.6, 0.16, 0.06), Vector3(0, 3.65, 0.38), "prison_lamp_off", 0.02)
	eye.set_meta("number", number)
	label(c, "%03d" % number, Vector3(0, 4.35, 0.2), Vector3.ZERO, 0.45, Color(0.78, 0.86, 0.95, 0.35), "barlow-condensed-latin-600-normal", false)
	if opens:
		solid(leaf, Vector3(2.3, 3.4, 0.3), Vector3(0, 1.7, -0.05))
		for x in [-1.4, 1.4]:
			solid(c, Vector3(0.5, 3.4, 0.7), Vector3(x, 1.7, 0))
		solid(c, Vector3(3.3, 0.5, 0.7), Vector3(0, 3.65, 0))
	elif stops:
		solid(c, Vector3(3.3, 3.9, 0.5), Vector3(0, 1.95, -0.05))
	return c

## A block that stops the player and is seen.
func block(at: Node, node_name: String, size: Vector3, pos: Vector3, material: String) -> void:
	box(at, node_name, size, pos, material, 0.02)
	solid(at, size, pos)

## A line of Mara's yellow crayon from a to b. Yellow is only ever hers, so it is marked.
func crayon(at: Node, a: Vector3, b: Vector3, width := 0.035) -> void:
	var stroke := rod(at, "Crayon", a, b, width * 0.5, "mara_crayon", 6)
	stroke.add_to_group("mara_yellow", true)
	stroke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

## The room behind a cell door, in the door's own frame: x along the ring wall, -z outward. A short passage goes out,
## turns right, and the room is through a doorway, so it is never seen before it is entered.
## The room spans x 3.75 to 3.75 + width and is centred on z = -7.5.
func cell_room(at: Node, node_name: String, deg: float, width: float, depth: float, wall_h := 4.6) -> Node3D:
	var r := group(at, node_name, around(deg, RADIUS), -deg)
	var h := 3.8
	block(r, "PassageFloor", Vector3(2.4, 0.2, 8.4), Vector3(0, -0.1, -4.5), "prison_floor")
	block(r, "PassageFloor", Vector3(2.55, 0.2, 2.4), Vector3(2.475, -0.1, -7.5), "prison_floor")
	block(r, "PassageWall", Vector3(0.3, h, 8.55), Vector3(-1.35, h * 0.5, -4.575), "prison_wall")
	block(r, "PassageWall", Vector3(0.3, h, 5.85), Vector3(1.35, h * 0.5, -3.225), "prison_wall")
	block(r, "EndWall", Vector3(5.4, h, 0.3), Vector3(1.2, h * 0.5, -8.85), "prison_wall")
	block(r, "TurnWall", Vector3(2.4, h, 0.3), Vector3(2.7, h * 0.5, -6.15), "prison_wall")
	box(r, "PassageRoof", Vector3(2.7, 0.2, 8.7), Vector3(0, h + 0.1, -4.6), "prison_dark", 0.01)
	box(r, "PassageRoof", Vector3(2.4, 0.2, 2.7), Vector3(2.55, h + 0.1, -7.5), "prison_dark", 0.01)
	box(r, "PassageLine", Vector3(0.05, 0.012, 7.0), Vector3(0, 0.008, -4.0), "prison_teal", 0.003)
	var x0 := 3.75
	var x1 := x0 + width
	var z0 := -7.5 - depth * 0.5
	var z1 := -7.5 + depth * 0.5
	block(r, "Floor", Vector3(width + 0.3, 0.2, depth + 0.3), Vector3((x0 + x1) * 0.5, -0.1, -7.5), "prison_floor")
	box(r, "Roof", Vector3(width + 0.3, 0.2, depth + 0.3), Vector3((x0 + x1) * 0.5, wall_h + 0.1, -7.5), "prison_dark", 0.01)
	for z in [z0, z1]:
		block(r, "RoomWall", Vector3(width + 0.3, wall_h, 0.3), Vector3((x0 + x1) * 0.5, wall_h * 0.5, z), "prison_wall")
	block(r, "RoomWall", Vector3(0.3, wall_h, depth), Vector3(x1, wall_h * 0.5, -7.5), "prison_wall")
	for span in [[z0, -8.7], [-6.3, z1]]:
		var d: float = span[1] - span[0]
		if d > 0.05:
			block(r, "RoomWall", Vector3(0.3, wall_h, d), Vector3(x0, wall_h * 0.5, span[0] + d * 0.5), "prison_wall")
	block(r, "Lintel", Vector3(0.3, wall_h - 2.8, 2.4), Vector3(x0, 2.8 + (wall_h - 2.8) * 0.5, -7.5), "prison_wall")
	for spot in [["PassageLight", Vector3(0, 3.0, -6.0), 0.5, 7.0], ["RoomLight", Vector3(x0 + width * 0.5, wall_h - 0.8, -7.5), 1.4, maxf(width, depth)]]:
		var light := OmniLight3D.new()
		light.light_color = Color(0.66, 0.84, 1.0)
		light.light_energy = spot[2]
		light.omni_range = spot[3]
		put(r, light, spot[0], spot[1])
	return r
