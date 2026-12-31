class_name FinalKit
extends TimeKit
## Pieces for World 5: the last corridor, and rooms that mix two earlier worlds. Its materials are the older ones
## (lab concrete, ruin stone, cell steel, the two times) and a few of its own. No yellow or orange: those stay Mara's.

const NEAR := 7.0         ## the corridor runs from here, behind the arrival spot
const FAR := -122.0

## Door n (81 to 99) stands where door n - 20 of World 4 does: left and right in turn, 6 m apart.
static func z5(n: int) -> float:
	return door_z(n - 20)

func make_final_materials() -> void:
	DirAccess.make_dir_recursive_absolute(MAT)
	# name: [albedo, metallic, roughness]
	var plain := {
		"final_wall": [Color(0.34, 0.39, 0.38), 0.0, 0.9], "final_floor": [Color(0.16, 0.18, 0.19), 0.1, 0.6],
		"final_paper": [Color(0.86, 0.88, 0.90), 0.0, 0.8], "final_ink": [Color(0.05, 0.07, 0.12), 0.0, 0.9],
		"final_teal": [Color(0.22, 0.58, 0.58), 0.0, 0.5], "final_rose": [Color(0.72, 0.34, 0.46), 0.0, 0.5],
		"final_slate": [Color(0.24, 0.28, 0.40), 0.0, 0.5], "final_cream": [Color(0.78, 0.80, 0.82), 0.0, 0.4]}
	for id in plain:
		var m := StandardMaterial3D.new()
		m.albedo_color = plain[id][0]
		m.metallic = plain[id][1]
		m.roughness = plain[id][2]
		ResourceSaver.save(m, MAT + id + ".tres")
	var glows := {"final_glow": [Color(0.45, 0.90, 0.86), 1.8], "final_warn": [Color(0.95, 0.30, 0.34), 1.8],
		"final_morning": [Color(0.80, 0.90, 0.98), 1.6], "mara_light": [Color(1.0, 0.80, 0.26), 1.3]}
	for id in glows:
		var m := StandardMaterial3D.new()
		m.albedo_color = glows[id][0] * 0.4
		m.emission_enabled = true
		m.emission = glows[id][0]
		m.emission_energy_multiplier = glows[id][1]
		ResourceSaver.save(m, MAT + id + ".tres")

## The room behind door n, in the room's own frame: -z goes in from the doorway. `wall` and `floor_material` say which
## two worlds it is made of. One or two real lights, no more.
func final_room(at: Node, n: int, node: Node3D, width: float, depth: float, ambience: String, wall: String, floor_material: String, wall_h := 3.6) -> Node3D:
	var pos := Vector3(side(n) * (HALL + WALL), 0, z5(n))
	put(at, node, "Room%03d" % n, pos, Vector3(0, -90.0 * side(n), 0))
	var w := width * 0.5
	solid(node, Vector3(width + 0.4, 0.2, depth), Vector3(0, -0.1, -depth * 0.5))
	box(node, "Floor", Vector3(width, 0.04, depth), Vector3(0, -0.02, -depth * 0.5), floor_material, 0.002)
	solid(node, Vector3(width + 0.4, wall_h, 0.2), Vector3(0, wall_h * 0.5, -depth - 0.1))
	box(node, "Wall", Vector3(width, wall_h, 0.04), Vector3(0, wall_h * 0.5, -depth + 0.02), wall, 0.004)
	for k in [-1.0, 1.0]:
		solid(node, Vector3(0.2, wall_h, depth), Vector3(k * (w + 0.1), wall_h * 0.5, -depth * 0.5))
		box(node, "Wall", Vector3(0.04, wall_h, depth), Vector3(k * (w - 0.02), wall_h * 0.5, -depth * 0.5), wall, 0.004)
		# the front wall beside the doorway, where the room is wider than what the corridor wall covers
		solid(node, Vector3(w - DOOR_W * 0.5, wall_h, 0.04), Vector3(k * (w + DOOR_W * 0.5) * 0.5, wall_h * 0.5, -0.02))
		box(node, "Wall", Vector3(w - DOOR_W * 0.5, wall_h, 0.04), Vector3(k * (w + DOOR_W * 0.5) * 0.5, wall_h * 0.5, -0.04), wall, 0.004)
	box(node, "Over", Vector3(DOOR_W, wall_h - DOOR_H, 0.04), Vector3(0, DOOR_H + (wall_h - DOOR_H) * 0.5, -0.04), wall, 0.004)
	box(node, "Roof", Vector3(width + 0.4, 0.2, depth + 0.1), Vector3(0, wall_h + 0.1, -depth * 0.5), "time_dark", 0.01)
	var light := OmniLight3D.new()
	light.light_color = Color(0.78, 0.90, 0.92)
	light.light_energy = 1.6
	light.omni_range = maxf(width, depth) + 1.0
	put(node, light, "Light", Vector3(0, wall_h - 0.5, -depth * 0.5))
	var bed: RoomAmbience = put(node, RoomAmbience.new(), "Ambience")
	bed.sound = ambience
	bed.inside = Transform3D(Basis(Vector3.UP, deg_to_rad(-90.0 * side(n))), pos) * AABB(Vector3(-width * 0.5, -0.5, -depth), Vector3(width, 4.0, depth))
	bed.loudness = -16.0
	return node

## A card on a wall with a few short lines on it, facing +z unless turned. The words come from the door's data file.
## `big` enlarges it, for a card that is read from across a long room.
func note_card(at: Node, text: String, pos: Vector3, yaw := 0.0, big := 1.0) -> void:
	var c := group(at, "NoteCard", pos, yaw)
	c.scale = Vector3(big, big, 1.0)
	var lines := text.count("\n") + 1
	box(c, "Card", Vector3(1.5, 0.14 * lines + 0.14, 0.02), Vector3.ZERO, "final_paper", 0.004)
	var l := label(c, text, Vector3(0, 0, 0.012), Vector3.ZERO, 0.11, Color(0.05, 0.07, 0.12), "caveat-latin-500-normal", false)
	l.line_spacing = -18.0
	if big > 1.0:     # thicker strokes, or thin handwriting fades out across a long room
		l.outline_size = int(big * 4.0)
		l.outline_modulate = l.modulate

## A post with a word on its cap, to tap.
func word_post(at: Node, node_name: String, what: String, word: String, pos: Vector3, yaw := 0.0) -> Node3D:
	var tap: Node3D = interactive(at, RoomTap.new(), node_name, {"what": what}, pos, yaw)
	rod(tap, "Post", Vector3.ZERO, Vector3(0, 0.8, 0), 0.035, "time_steel", 10)
	box(tap, "Cap", Vector3(0.36, 0.05, 0.18), Vector3(0, 0.82, 0), "time_dark", 0.015)
	label(tap, word, Vector3(0, 0.848, 0), Vector3(-90, 0, 0), 0.075, Color(0.95, 0.97, 1.0))
	solid(tap, Vector3(0.38, 0.9, 0.2), Vector3(0, 0.45, 0))
	return tap
