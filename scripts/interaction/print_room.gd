class_name PrintRoom
extends Node3D
## Door 051: three walls of grey copies of one child's drawing, and among them the drawing itself, with its yellow.
## Children: Sheet (a RoomTap where the real one hangs). The copies are drawn here, one mesh of paper and one of lines.

const FOUND := "original_found"
const SOLVED := "original_taken"
const CLUE := "evidence_original"
const PAPER := Vector2(0.44, 0.34)
const STEP := Vector2(0.56, 0.47)
const LOW := 0.55                        ## the middle of the lowest row
const ROWS := 7
const REAL := Vector3(9.08, 1.49, -11.34)   ## in the room's frame: left wall, third row

var copies: Array = []                   ## the meshes of the copies
var count := 0

func _ready() -> void:
	_hang()
	var sheet: Node3D = get_node("Sheet")
	_solid_mesh(sheet, _paper(Transform3D.IDENTITY), "prison_screen")
	_solid_mesh(sheet, _drawing(Transform3D.IDENTITY, false), "prison_white")
	_solid_mesh(sheet, _drawing(Transform3D.IDENTITY, true), "mara_crayon").add_to_group("mara_yellow")
	if GameState.has_flag(FOUND):
		_clear()
	sheet.visible = not GameState.has_flag(SOLVED)

## Every slot on the three walls but the real one's.
func _hang() -> void:
	# [the first slot, the way along the wall, how many across, the turn that faces into the room]
	var walls := [[Vector3(5.16, 0.0, -11.34), Vector3.RIGHT, 12, 0.0],
		[Vector3(5.16, 0.0, -3.66), Vector3.RIGHT, 12, PI],
		[Vector3(11.59, 0.0, -10.86), Vector3.BACK, 13, -PI / 2.0]]
	for wall in walls:
		var paper := SurfaceTool.new()
		var lines := SurfaceTool.new()
		for i in wall[2]:
			for row in ROWS:
				var at: Vector3 = wall[0] + wall[1] * STEP.x * i + Vector3.UP * (LOW + STEP.y * row)
				if at.distance_to(REAL) < 0.2:
					continue
				var t := Transform3D(Basis(Vector3.UP, wall[3]), at)
				paper.append_from(_paper(t), 0, Transform3D.IDENTITY)
				lines.append_from(_drawing(t, false), 0, Transform3D.IDENTITY)
				lines.append_from(_drawing(t, true), 0, Transform3D.IDENTITY)
				count += 1
		copies.append(_solid_mesh(self, paper.commit(), "prison_steel"))
		copies.append(_solid_mesh(self, lines.commit(), "prison_white"))

func _solid_mesh(under: Node3D, mesh: Mesh, material: String) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = load("res://assets/materials/%s.tres" % material)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	under.add_child(n)
	return n

func _paper(t: Transform3D) -> Mesh:
	var box := BoxMesh.new()
	box.size = Vector3(PAPER.x, PAPER.y, 0.006)
	var s := SurfaceTool.new()
	s.append_from(box, 0, t)
	return s.commit()

## A tall man, a small girl, hands held, the ground under them; or (sun) the sun over them.
func _drawing(t: Transform3D, sun: bool) -> Mesh:
	var strokes: Array = []
	if sun:
		var c := Vector2(0.14, 0.085)
		for i in 8:
			var a := Vector2.from_angle(TAU * i / 8.0)
			var b := Vector2.from_angle(TAU * (i + 1) / 8.0)
			strokes.append([c + a * 0.016, c + b * 0.016, 0.026])
			strokes.append([c + a * 0.045, c + a * 0.066, 0.009])
	else:
		for man in [[-0.09, 1.0], [0.05, 0.62]]:
			var x: float = man[0]
			var k: float = man[1]
			var hip := Vector2(x, -0.12 + 0.07 * k)
			var neck := Vector2(x, -0.12 + 0.17 * k)
			strokes.append([hip, neck, 0.008])
			for side in [-1.0, 1.0]:
				strokes.append([hip, Vector2(x + side * 0.03 * k, -0.12), 0.008])
			for i in 6:
				var head := neck + Vector2(0, 0.03 * k)
				strokes.append([head + Vector2.from_angle(TAU * i / 6.0) * 0.028 * k, head + Vector2.from_angle(TAU * (i + 1) / 6.0) * 0.028 * k, 0.007])
		strokes.append([Vector2(-0.09, 0.02), Vector2(-0.02, -0.035), 0.007])
		strokes.append([Vector2(-0.02, -0.035), Vector2(0.05, -0.028), 0.007])
		strokes.append([Vector2(-0.18, -0.125), Vector2(0.17, -0.125), 0.007])
	var s := SurfaceTool.new()
	for stroke in strokes:
		var a: Vector2 = stroke[0]
		var b: Vector2 = stroke[1]
		var box := BoxMesh.new()
		box.size = Vector3(a.distance_to(b) + stroke[2] * 0.5, stroke[2], 0.002)
		var mid := (a + b) * 0.5
		s.append_from(box, 0, t * Transform3D(Basis(Vector3.BACK, (b - a).angle()), Vector3(mid.x, mid.y, 0.005)))
	return s.commit()

func _clear() -> void:
	for mesh in copies:
		mesh.visible = false

func prompt_for(_what: String) -> String:
	if GameState.has_flag(SOLVED):
		return ""
	return "Take it" if GameState.has_flag(FOUND) else "Press the one with yellow"

func press(_what: String) -> void:
	if GameState.has_flag(SOLVED):
		return
	if not GameState.has_flag(FOUND):
		GameState.set_flag(FOUND)
		Audio.at("copies_fade", to_global(REAL), 0.0)
		var fade := create_tween().set_parallel()
		for mesh in copies:
			fade.tween_property(mesh, "transparency", 1.0, 1.6)
		fade.chain().tween_callback(_clear)
		return
	Audio.sfx("paper")
	EventBus.open_document.emit(CLUE)
	Journal.add(CLUE)
	GameState.set_flag(SOLVED)
	get_node("Sheet").visible = false

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + FOUND and not (goal == "flag:door_052_open" and not GameState.has_flag(SOLVED)):
		return {}
	var say := "Take the drawing." if GameState.has_flag(FOUND) else "Press the drawing that has yellow."
	return {"say": say, "at": StepHelp.find(self, func(n): return n is RoomTap)}
