class_name Geo
extends RefCounted
## Small modelling kit used by the world builders: rounded boxes, turned shapes and rods.

## Box whose edges are cut and shaded smooth, so they catch the light like real furniture.
static func rbox(size: Vector3, bevel := 0.01) -> ArrayMesh:
	var h := size * 0.5
	var b := minf(bevel, minf(h.x, minf(h.y, h.z)) * 0.9)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# corner(sign, axis) is the corner of the flat face that looks along that axis
	var corner := func(s: Vector3, axis: int) -> Vector3:
		var p := Vector3(s.x * (h.x - b), s.y * (h.y - b), s.z * (h.z - b))
		p[axis] = s[axis] * h[axis]
		return p
	var normal := func(s: Vector3, axis: int) -> Vector3:
		var n := Vector3.ZERO
		n[axis] = s[axis]
		return n
	for axis in 3:
		var u := (axis + 1) % 3
		var v := (axis + 2) % 3
		for side in [-1.0, 1.0]:
			var q := []
			for uv in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
				var s := Vector3.ZERO
				s[axis] = side
				s[u] = uv[0]
				s[v] = uv[1]
				q.append([corner.call(s, axis), normal.call(s, axis)])
			_quad(st, q)
		# the four cut edges that run along this axis
		for su in [-1.0, 1.0]:
			for sv in [-1.0, 1.0]:
				var a := Vector3.ZERO
				a[axis] = -1.0
				a[u] = su
				a[v] = sv
				var c := a
				c[axis] = 1.0
				_quad(st, [[corner.call(a, u), normal.call(a, u)], [corner.call(c, u), normal.call(c, u)], [corner.call(c, v), normal.call(c, v)], [corner.call(a, v), normal.call(a, v)]])
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			for sz in [-1.0, 1.0]:
				var s := Vector3(sx, sy, sz)
				_tri(st, [corner.call(s, 0), normal.call(s, 0)], [corner.call(s, 1), normal.call(s, 1)], [corner.call(s, 2), normal.call(s, 2)])
	return st.commit()

## Spins a list of (radius, height) points around the Y axis.
static func lathe(profile: PackedVector2Array, sides := 24) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in profile.size() - 1:
		var a := profile[i]
		var b := profile[i + 1]
		var d := (b - a).normalized()
		var n := Vector2(d.y, -d.x)
		for k in sides:
			var t0 := TAU * k / sides
			var t1 := TAU * (k + 1) / sides
			var at := func(p: Vector2, t: float) -> Array:
				return [Vector3(p.x * cos(t), p.y, p.x * sin(t)), Vector3(n.x * cos(t), n.y, n.x * sin(t)).normalized()]
			_quad(st, [at.call(a, t0), at.call(a, t1), at.call(b, t1), at.call(b, t0)])
	return st.commit()

static func _quad(st: SurfaceTool, q: Array) -> void:
	_tri(st, q[0], q[1], q[2])
	_tri(st, q[0], q[2], q[3])

## Adds a triangle facing the way its normals point, whatever order the corners came in.
static func _tri(st: SurfaceTool, a: Array, b: Array, c: Array) -> void:
	var face: Vector3 = (b[0] - a[0]).cross(c[0] - a[0])
	if face.length_squared() < 1e-14:
		return
	var order := [a, c, b] if face.dot(a[1] + b[1] + c[1]) > 0.0 else [a, b, c]
	for p in order:
		st.set_normal(p[1])
		st.add_vertex(p[0])
