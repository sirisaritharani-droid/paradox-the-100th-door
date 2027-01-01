extends SceneTree
## Makes the app icons (assets/icons) and the itch.io cover (docs/store). Opens a window, so it cannot run headless.
##   godot --path . -s res://tools/store_art.gd

func _initialize() -> void:
	_run()

func _view(size: Vector2i) -> SubViewport:
	var v := SubViewport.new()
	v.size = size
	v.own_world_3d = true
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	v.msaa_3d = Viewport.MSAA_4X
	root.add_child(v)
	return v

func _save(v: SubViewport, name: String, size: Vector2i) -> Image:
	for i in 40:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := v.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	img.resize(size.x, size.y, Image.INTERPOLATE_LANCZOS)
	img.save_png(name)
	v.queue_free()
	return img

func _set3d(v: SubViewport, pos: Vector3, look: Vector3, fov: float, ajar: float, v_off := 0.0, h_off := 0.0) -> void:
	var set_: Node3D = load("res://scenes/main/menu_set.tscn").instantiate()
	v.add_child(set_)
	var env: Environment = set_.get_node("WorldEnvironment").environment
	env.ambient_light_energy = 0.12
	env.volumetric_fog_density = 0.004
	env.glow_intensity = 0.4
	env.tonemap_exposure = 1.1
	var cam: Camera3D = set_.get_node("Camera")
	cam.look_at_from_position(pos, look)
	cam.fov = fov
	cam.v_offset = v_off
	cam.h_offset = h_off
	cam.current = true
	set_.get_node("Door100/Pivot").rotation_degrees.y = ajar
	var number: Label3D = set_.get_node("Door100/Pivot/Leaf/Label")
	number.shaded = false
	number.font_size = 215
	number.outline_size = 22
	number.modulate = Color(0.93, 0.92, 0.86)
	number.outline_modulate = number.modulate

func _label(parent: Node, text: String, font: String, size: int, color: Color, pos: Vector2, spacing := 0) -> void:
	var f := FontVariation.new()
	f.base_font = load("res://assets/fonts/barlow-condensed-latin-%s-normal.woff2" % font)
	f.spacing_glyph = spacing
	var l := Label.new()
	l.text = text
	l.position = pos
	l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("shadow_offset_y", 4)
	parent.add_child(l)

func _run() -> void:
	var v := _view(Vector2i(2048, 2048))
	_set3d(v, Vector3(-0.45, 1.5, 2.9), Vector3(0.08, 1.38, -1.1), 39.0, 14.0)
	var icon := await _save(v, "res://docs/store/icon_full.png", Vector2i(1024, 1024))
	# Windows: nearly the whole square. macOS: the usual rounded tile with a clear margin around it.
	var win := icon.duplicate() as Image
	_round(win)
	win.save_png("res://assets/icons/icon.png")
	var tile := icon.duplicate() as Image
	tile.resize(824, 824, Image.INTERPOLATE_LANCZOS)
	_round(tile)
	var mac := Image.create(1024, 1024, false, Image.FORMAT_RGBA8)
	mac.blit_rect(tile, Rect2i(0, 0, 824, 824), Vector2i(100, 100))
	mac.save_png("res://assets/icons/icon_mac.png")
	DirAccess.remove_absolute("res://docs/store/icon_full.png")

	v = _view(Vector2i(1260, 1000))
	_set3d(v, Vector3(-1.6, 1.4, 5.2), Vector3(-1.1, 1.6, -1.1), 45.0, 10.0)
	var ui := Control.new()
	v.add_child(ui)
	_label(ui, "PARADOX", "600", 196, Color(0.88, 0.87, 0.81), Vector2(62, 40), 2)
	_label(ui, "THE 100TH DOOR", "400", 71, Color(0.66, 0.68, 0.64), Vector2(68, 248), 5)
	await _save(v, "res://docs/store/cover_630x500.png", Vector2i(630, 500))

	quit()

func _round(img: Image) -> void:
	img.convert(Image.FORMAT_RGBA8)
	var s := img.get_width()
	var r := s * 0.225
	for y in s:
		for x in s:
			var d := Vector2(maxf(maxf(r - x - 0.5, x + 0.5 - (s - r)), 0.0), maxf(maxf(r - y - 0.5, y + 0.5 - (s - r)), 0.0)).length()
			if d > r - 0.5:
				var px := img.get_pixel(x, y)
				px.a = clampf(r + 0.5 - d, 0.0, 1.0)
				img.set_pixel(x, y, px)
