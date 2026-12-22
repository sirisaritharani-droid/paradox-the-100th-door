class_name MaraScript
extends RefCounted
## Mara's invented alphabet. Door 009 uses it for the signs in the party room, and World 2 will use it later. One glyph per letter, from data/mara_script.json.
## A glyph is a path through four points of a 3 x 3 grid, and sometimes a dot. Points run 0 to 2, y up.

static var _data := {}

static func data() -> Dictionary:
	if _data.is_empty():
		_data = LevelManager.read_json("res://data/mara_script.json")
	return _data

static func path(letter: String) -> Array:
	return data()[letter].path

static func dot(letter: String):
	return data()[letter].dot

## Triangles for 3D signs: text laid out along +x, facing +z, `height` tall, with `thick` strokes. Spaces gap the words.
static func mesh(text: String, height: float, thick: float, gap := 0.35) -> ArrayMesh:
	var verts := PackedVector3Array()
	var step := height * (0.78 + gap)
	var x := 0.0
	var unit := (height - thick) / 2.0
	var seg := func(a: Vector2, b: Vector2) -> void:
		var d := (b - a).normalized()
		var n := Vector2(-d.y, d.x) * thick * 0.5
		var q := [a + n, a - n, b - n, b + n]
		for i in [0, 1, 2, 0, 2, 3]:
			verts.append(Vector3(q[i].x, q[i].y, 0))
	for ch in text:
		if ch == " ":
			x += step * 0.6
			continue
		var p: Array = path(ch)
		var at := func(v: Array) -> Vector2: return Vector2(x + thick * 0.5 + v[0] * unit * 0.78, thick * 0.5 + v[1] * unit)
		for i in p.size() - 1:
			seg.call(at.call(p[i]), at.call(p[i + 1]))
		var d = dot(ch)
		if d != null:
			var c: Vector2 = at.call(d)
			seg.call(c - Vector2(thick * 0.3, 0), c + Vector2(thick * 0.3, 0))
		x += step
	var normals := PackedVector3Array()
	normals.resize(verts.size())
	normals.fill(Vector3.BACK)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return m

## Width the text above takes up, so signs can be centred.
static func width(text: String, height: float, gap := 0.35) -> float:
	var step := height * (0.78 + gap)
	var w := 0.0
	for ch in text:
		w += step * (0.6 if ch == " " else 1.0)
	return w - height * gap
