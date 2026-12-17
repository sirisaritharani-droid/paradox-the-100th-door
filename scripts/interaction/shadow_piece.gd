class_name ShadowPiece
extends Interactable
## A wooden cut-out on a rod. Using it turns it one step. Its outline comes from the same data as the shadow.

@export var index := 0

func _ready() -> void:
	var outline := ShadowPuzzle.piece_outline(index)
	var flat := Array(Geometry2D.triangulate_polygon(outline))
	var verts := PackedVector3Array()
	for p in outline:
		verts.append(Vector3(0, p.y, p.x))          # along the wall is z, up is y
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array(flat)
	var normals := PackedVector3Array()
	normals.resize(verts.size())
	normals.fill(Vector3.LEFT)
	arrays[Mesh.ARRAY_NORMAL] = normals
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var cut := MeshInstance3D.new()
	cut.mesh = m
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.55, 0.40, 0.24)
	material.roughness = 0.8
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	cut.material_override = material
	cut.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	cut.name = "Cut"
	add_child(cut)

func prompt_text() -> String:
	return "" if GameState.has_flag(ShadowRoom.SOLVED) else "Turn the %s" % ShadowPuzzle.piece_name(index)

func use(_player: Player) -> void:
	(get_parent() as ShadowRoom).turn_piece(index)
