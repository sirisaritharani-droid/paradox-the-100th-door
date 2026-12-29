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
		"prison_lens": [Color(0.55, 0.06, 0.08), 2.2], "prison_lamp_on": [Color(0.55, 0.95, 0.92), 3.0]}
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
	ResourceSaver.save(off, MAT + "prison_lamp_off.tres")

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

## A shut cell door in a ring wall: two posts, a lintel, the door and its bars, a lamp and the number.
## The lamp is named Eye and carries the door's number, so the world can light it when the door opens.
func cell(at: Node, number: int, deg: float, stops: bool) -> Node3D:
	var c := group(at, "Cell%03d" % number, around(deg, RADIUS), -deg)
	for x in [-1.4, 1.4]:
		box(c, "Post", Vector3(0.5, 3.4, 0.7), Vector3(x, 1.7, 0), "prison_steel", 0.03)
	box(c, "Lintel", Vector3(3.3, 0.5, 0.7), Vector3(0, 3.65, 0), "prison_steel", 0.03)
	box(c, "Slab", Vector3(2.3, 3.4, 0.2), Vector3(0, 1.7, -0.05), "prison_door", 0.02)
	for x in [-0.7, -0.23, 0.23, 0.7]:
		box(c, "Bar", Vector3(0.07, 2.9, 0.07), Vector3(x, 1.65, 0.09), "prison_steel", 0.01)
	var eye := box(c, "Eye", Vector3(0.6, 0.16, 0.06), Vector3(0, 3.65, 0.38), "prison_lamp_off", 0.02)
	eye.set_meta("number", number)
	label(c, "%03d" % number, Vector3(0, 4.35, 0.2), Vector3.ZERO, 0.45, Color(0.78, 0.86, 0.95, 0.35), "barlow-condensed-latin-600-normal", false)
	if stops:
		solid(c, Vector3(3.3, 3.9, 0.5), Vector3(0, 1.95, -0.05))
	return c
