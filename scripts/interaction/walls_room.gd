class_name WallsRoom
extends Node3D
## Door 038: the drawing on the left wall, its stone copy on the right. Children: Drawing and Copy (each with a WallTap and
## Ring0 to Ring3), and Note. The player comes in facing +x; the drawing is at -z and the copy at +z.

const DONE := "differences_found"
const CENTRE_X := 8.5
const FOOT := -2.45          ## the foot of both pictures, in the room's y
const DRAWING_Z := -11.8     ## the face of the paper
const COPY_Z := -3.3         ## the face of the stone

var puzzle := TwoWalls.new()

## A point of a picture in the room's frame. The same `u` is to the viewer's right on both walls.
static func spot(copy: bool, p: Vector2) -> Vector3:
	return Vector3(CENTRE_X - p.x if copy else CENTRE_X + p.x, FOOT + p.y, COPY_Z if copy else DRAWING_Z)

func _ready() -> void:
	var done := GameState.has_flag(DONE)
	if done:
		puzzle.found = range(puzzle.differences.size())
		$Copy.position.y = -3.4
	$Behind.visible = done
	_rings()

func _rings() -> void:
	for wall in [$Drawing, $Copy]:
		for i in puzzle.differences.size():
			wall.get_node("Ring%d" % i).visible = i in puzzle.found

## The player pointed at a wall: work out where on the picture.
func tap(player: Player, copy: bool) -> void:
	if GameState.has_flag(DONE):
		return
	var from := to_local(player.camera.global_position)
	var toward := to_local(player.camera.global_position - player.camera.global_basis.z) - from
	var face := COPY_Z if copy else DRAWING_Z
	if absf(toward.z) < 0.001:
		return
	var hit := from + toward * ((face - from.z) / toward.z)
	var u := (CENTRE_X - hit.x) if copy else (hit.x - CENTRE_X)
	Audio.at("stone_tap" if copy else "pencil_tap", to_global(hit), -8.0, randf_range(0.92, 1.08))
	var i := puzzle.tap(Vector2(u, hit.y - FOOT))
	if i < 0:
		return
	_rings()
	Audio.at("difference_ring", to_global(spot(copy, puzzle.at(i))), -4.0, 1.0 + 0.12 * (puzzle.found.size() - 1))
	if puzzle.solved():
		GameState.set_flag(DONE)
		var t := create_tween()
		t.tween_interval(1.4)
		t.tween_callback(func(): Audio.at("gate_grind", to_global(spot(true, Vector2.ZERO)), -4.0))
		t.tween_callback($Behind.show)
		t.tween_property($Copy, "position:y", -3.4, 3.0).set_trans(Tween.TRANS_SINE)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + DONE:
		return {}
	for i in puzzle.differences.size():
		if not i in puzzle.found:
			var at := to_global(spot(true, puzzle.at(i)))
			var player: Player = get_tree().get_first_node_in_group("player")
			return {"say": "Point at this spot on the copy.", "at": at, "key": "walls%d" % i, "act": func():
				player.global_position = to_global(Vector3(to_local(at).x, -2.95, COPY_Z - 3.0))
				player.velocity = Vector3.ZERO
				player.camera.look_at(at)
				tap(player, true)}
	return {}
