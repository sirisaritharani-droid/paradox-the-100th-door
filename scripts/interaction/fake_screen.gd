class_name FakeScreen
extends Node3D
## One screen of Door 050: a few seconds of a memory, drawn flat and played over and over. The screen is 1.5 by 1.15,
## x across and y up, facing +z.

const LOOP := 4.0
const FLOOR := -0.4

var scene := ""
var _parts := {}
var _time := 0.0

func show_scene(id: String) -> void:
	scene = id
	_time = 0.0
	for c in get_children():
		remove_child(c)
		c.queue_free()
	_parts = {}
	if id == "":
		return
	match id:
		"ball_drop", "balloon_rise", "leaf_fall", "cup_up":
			_box(self, Vector2(1.4, 0.03), Vector3(0, FLOOR - 0.03, 0.01), "prison_steel")
			match id:
				"ball_drop":
					_disc(_part("thing", self), 0.1, Vector3.ZERO, "prison_white")
				"balloon_rise":
					var b := _part("thing", self)
					_disc(b, 0.13, Vector3.ZERO, "prison_paint_pink")
					_box(b, Vector2(0.012, 0.3), Vector3(0, -0.27, 0), "prison_white")
				"leaf_fall":
					var l := _part("thing", self)
					_disc(l, 0.09, Vector3.ZERO, "prison_paint_green").scale = Vector3(1.6, 0.7, 0.05)
					_box(l, Vector2(0.1, 0.014), Vector3(0.17, 0, 0), "prison_paint_green")
				"cup_up":
					_box(self, Vector2(0.5, 0.04), Vector3(0, FLOOR + 0.2, 0.012), "prison_steel")
					_box(self, Vector2(0.04, 0.2), Vector3(0, FLOOR + 0.09, 0.012), "prison_steel")
					var c := _part("thing", self)
					_box(c, Vector2(0.16, 0.18), Vector3.ZERO, "prison_paint_blue")
					_box(c, Vector2(0.07, 0.025), Vector3(0.11, 0.04, 0), "prison_paint_blue")
					_box(c, Vector2(0.025, 0.09), Vector3(0.14, 0.0, 0), "prison_paint_blue")
					_box(c, Vector2(0.07, 0.025), Vector3(0.11, -0.05, 0), "prison_paint_blue")
		"ball_roll", "dog_walk", "seesaw", "swing_no_shadow":
			_box(self, Vector2(1.4, 0.02), Vector3(0, FLOOR - 0.11, 0.008), "prison_steel")
			# a post with its shadow in every one, so the sun is plain to see
			_box(self, Vector2(0.04, 0.42), Vector3(-0.6, FLOOR + 0.13, 0.012), "prison_steel")
			_shadow(self, -0.5, 0.24)
			match id:
				"ball_roll":
					_disc(_part("thing", self), 0.11, Vector3.ZERO, "prison_white")
					_shadow(_part("shade", self), 0.0, 0.2)
				"dog_walk":
					var d := _part("thing", self)
					_box(d, Vector2(0.3, 0.14), Vector3(0, 0.17, 0), "prison_white")
					_disc(d, 0.085, Vector3(0.18, 0.27, 0.001), "prison_white")
					_box(d, Vector2(0.03, 0.13), Vector3(-0.15, 0.27, 0), "prison_white")
					for i in 2:
						_box(_part("leg%d" % i, d), Vector2(0.04, 0.16), Vector3(-0.11 + 0.22 * i, 0.04, 0), "prison_white")
					_shadow(_part("shade", self), 0.0, 0.34)
				"seesaw":
					_box(self, Vector2(0.1, 0.16), Vector3(0.1, FLOOR, 0.012), "prison_steel")
					var plank := _part("thing", self)
					plank.position = Vector3(0.1, FLOOR + 0.1, 0.02)
					_box(plank, Vector2(0.8, 0.04), Vector3.ZERO, "prison_steel")
					_child(plank, Vector3(-0.33, 0.14, 0.004))
					_shadow(self, 0.25, 0.7)
				"swing_no_shadow":
					for x in [-0.25, 0.45]:
						_box(self, Vector2(0.04, 0.85), Vector3(x, FLOOR + 0.34, 0.012), "prison_steel")
						_shadow(self, x + 0.1, 0.24)
					_box(self, Vector2(0.74, 0.04), Vector3(0.1, FLOOR + 0.77, 0.012), "prison_steel")
					var swing := _part("thing", self)
					swing.position = Vector3(0.1, FLOOR + 0.75, 0.02)
					_box(swing, Vector2(0.012, 0.52), Vector3(0, -0.26, 0), "prison_white")
					_box(swing, Vector2(0.18, 0.025), Vector3(0, -0.52, 0), "prison_white")
					_child(swing, Vector3(0, -0.4, 0.006))
		_:
			# a tall mirror down the middle: the girl on the left, what the mirror shows on the right
			_box(self, Vector2(0.62, 0.92), Vector3(0.36, 0.0, 0.004), "prison_teal")
			_box(self, Vector2(0.56, 0.86), Vector3(0.36, 0.0, 0.007), "prison_dark")
			_box(self, Vector2(1.4, 0.02), Vector3(0, FLOOR - 0.06, 0.012), "prison_steel")
			for side in 2:
				var x := -0.36 if side == 0 else 0.36
				var girl := _part("girl%d" % side, self)
				girl.position = Vector3(x, FLOOR, 0.02)
				var body := _part("body%d" % side, girl)
				_box(body, Vector2(0.17, 0.26), Vector3(0, 0.2, 0), "prison_white")
				_disc(body, 0.09, Vector3(0, 0.43, 0.001), "prison_white")
				for k in 2:
					_box(girl, Vector2(0.045, 0.14), Vector3(-0.045 + 0.09 * k, 0.0, 0), "prison_white")
				var way := -1.0 if side == 0 else 1.0
				_box(body, Vector2(0.04, 0.2), Vector3(-way * 0.11, 0.2, 0), "prison_white")
				var arm := _part("arm%d" % side, body)
				arm.position = Vector3(way * 0.11, 0.3, 0)
				_box(arm, Vector2(0.04, 0.2), Vector3(0, -0.09, 0), "prison_white")
	_move(0.0)

func _part(id: String, under: Node3D) -> Node3D:
	var n := Node3D.new()
	under.add_child(n)
	_parts[id] = n
	return n

func _box(under: Node3D, size: Vector2, at: Vector3, material: String) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(size.x, size.y, 0.004)
	return _mesh(under, mesh, at, material)

func _disc(under: Node3D, radius: float, at: Vector3, material: String) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	var n := _mesh(under, mesh, at, material)
	n.scale.z = 0.05
	return n

func _mesh(under: Node3D, mesh: Mesh, at: Vector3, material: String) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = load("res://assets/materials/%s.tres" % material)
	n.position = at
	under.add_child(n)
	return n

## A long dark patch on the ground, lying to the right of what casts it.
func _shadow(under: Node3D, x: float, wide: float) -> void:
	_disc(under, wide * 0.5, Vector3(x + 0.08, FLOOR - 0.075, 0.016), "prison_dark").scale = Vector3(1.3, 0.22, 0.05)

func _child(under: Node3D, at: Vector3) -> void:
	_box(under, Vector2(0.11, 0.17), at, "prison_white")
	_disc(under, 0.065, at + Vector3(0, 0.15, 0.001), "prison_white")

func _process(delta: float) -> void:
	if scene != "" and is_visible_in_tree():
		_time = fmod(_time + delta, LOOP)
		_move(_time)

func _move(t: float) -> void:
	var k := t / LOOP
	var thing: Node3D = _parts.get("thing")
	match scene:
		"ball_drop":
			var drop := minf(k * 2.2, 1.0)
			var y := lerpf(0.42, FLOOR + 0.1, drop * drop)
			if drop >= 1.0 and k < 0.75:
				y += absf(sin((k * 2.2 - 1.0) * 5.0)) * 0.18 * (1.0 - k)
			thing.position = Vector3(0, y, 0.03)
		"balloon_rise":
			thing.position = Vector3(sin(t * 1.7) * 0.07, lerpf(-0.1, 0.4, k), 0.03)
		"leaf_fall":
			thing.position = Vector3(sin(t * 2.6) * 0.3, lerpf(0.45, FLOOR + 0.05, k), 0.03)
			thing.rotation.z = sin(t * 2.6 + 1.2) * 0.6
		"cup_up":
			var up := clampf((k - 0.3) * 2.0, 0.0, 1.0)
			thing.position = Vector3(0, FLOOR + 0.31 + up * up * 0.9, 0.03)
			thing.visible = thing.position.y < 0.47
		"ball_roll":
			var x := lerpf(-0.35, 0.5, k)
			thing.position = Vector3(x, FLOOR, 0.03)
			thing.rotation.z = -k * TAU * 2.0
			_parts.shade.position.x = x
		"dog_walk":
			var x := lerpf(-0.3, 0.45, k)
			thing.position = Vector3(x, FLOOR - 0.1, 0.03)
			for i in 2:
				_parts["leg%d" % i].rotation.z = sin(t * 9.0 + i * PI) * 0.07
			_parts.shade.position.x = x
		"seesaw":
			thing.rotation.z = sin(t * TAU / 2.0) * 0.2
		"swing_no_shadow":
			thing.rotation.z = sin(t * TAU / 2.0) * 0.55
		_:
			for side in 2:
				var way := -1.0 if side == 0 else 1.0
				var waves := scene == "both_wave" or (scene == "only_reflection_waves" and side == 1)
				_parts["arm%d" % side].rotation.z = way * (2.4 + sin(t * 7.0) * 0.45) if waves and k > 0.2 else 0.0
				if scene == "both_jump":
					_parts["girl%d" % side].position.y = FLOOR + maxf(0.0, sin(t * TAU / 1.4)) * 0.17
				elif scene == "both_bow":
					_parts["body%d" % side].rotation.z = way * maxf(0.0, sin(t * TAU / 2.6)) * 0.45
