extends Control
## Garage: unlock and pick a car (purely cosmetic, stars gated).

signal car_chosen(car_id: String)
signal back_pressed

var _list: VBoxContainer
var _preview_holder: Node3D
var _preview_car: Node3D
var _preview_spin := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(UiTheme.gradient_bg(Color(0.03, 0.05, 0.12, 0.5), Color(0.02, 0.03, 0.09, 0.97)))
	_build()


func _build() -> void:
	var v := UiTheme.vbox(18)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 28
	v.offset_right = -28
	v.offset_top = 28
	v.offset_bottom = -28
	add_child(v)

	var head := UiTheme.hbox(12)
	var back := UiTheme.icon_button("back", 66)
	back.pressed.connect(func() -> void:
		Sound.play_sfx("click")
		back_pressed.emit())
	head.add_child(back)
	head.add_child(UiTheme.label("السيارات", 42, UiTheme.COL_TEXT, "heavy", HORIZONTAL_ALIGNMENT_RIGHT))
	head.add_child(UiTheme.spacer())
	var total := UiTheme.hbox(6)
	total.add_child(UiTheme.icon_texture("star", 30, UiTheme.COL_ACCENT))
	total.add_child(UiTheme.label(str(SaveGame.total_stars()), 26, UiTheme.COL_ACCENT, "heavy", HORIZONTAL_ALIGNMENT_LEFT))
	head.add_child(total)
	v.add_child(head)

	v.add_child(_build_preview())

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	_list = UiTheme.vbox(16)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)
	_populate()


func _build_preview() -> Control:
	var frame := UiTheme.panel(Color(0.05, 0.07, 0.14, 0.85), 28, Color(1, 1, 1, 0.08))
	frame.custom_minimum_size = Vector2(0, 260)

	var container := SubViewportContainer.new()
	container.stretch = true
	container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.add_child(container)

	var viewport := SubViewport.new()
	viewport.transparent_bg = true
	viewport.own_world_3d = true
	viewport.size = Vector2i(640, 320)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	container.add_child(viewport)

	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.background_color = Color(0, 0, 0, 0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.78, 0.85, 1.0)
	env.ambient_light_energy = 1.6
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = env
	viewport.add_child(world_env)

	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-42, 38, 0)
	key.light_energy = 2.4
	viewport.add_child(key)

	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-18, -150, 0)
	rim.light_energy = 1.1
	rim.light_color = Color(0.7, 0.82, 1.0)
	viewport.add_child(rim)

	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(60, 60)
	var floor := MeshInstance3D.new()
	floor.mesh = floor_mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.05, 0.06, 0.09)
	mat.roughness = 0.95
	mat.metallic_specular = 0.15
	floor.material_override = mat
	floor.position.y = -0.02
	viewport.add_child(floor)

	_preview_holder = Node3D.new()
	viewport.add_child(_preview_holder)

	var cam := Camera3D.new()
	cam.fov = 30
	viewport.add_child(cam)
	cam.look_at_from_position(Vector3(3.7, 2.05, 4.5), Vector3(0, 0.55, 0))
	cam.current = true
	return frame


func _update_preview() -> void:
	if _preview_holder == null:
		return
	if _preview_car != null and is_instance_valid(_preview_car):
		_preview_holder.remove_child(_preview_car)
		_preview_car.queue_free()
	_preview_car = null
	var car := Content.car_by_id(SaveGame.selected_car)
	if car.is_empty():
		return
	var built := CarBuilder.build(Color(String(car.get("color", "#E53935"))), Color(String(car.get("accent", "#FFD54F"))), SaveGame.selected_car)
	_preview_car = built.get("root") as Node3D
	if _preview_car != null:
		_preview_holder.add_child(_preview_car)


func _process(delta: float) -> void:
	if _preview_holder == null:
		return
	_preview_spin = fmod(_preview_spin + delta * 0.35, TAU)
	_preview_holder.rotation.y = _preview_spin


func _populate() -> void:
	for c in _list.get_children():
		c.queue_free()
	for car in Content.cars:
		var cid := String(car.get("id", ""))
		var unlocked := SaveGame.is_car_unlocked(cid)
		var selected := SaveGame.selected_car == cid
		var card := UiTheme.panel(UiTheme.COL_CARD if unlocked else Color(0.09, 0.11, 0.2, 0.9), 26,
			UiTheme.COL_ACCENT if selected else Color(1, 1, 1, 0.08))
		var h := UiTheme.hbox(16)

		var swatch := Panel.new()
		swatch.custom_minimum_size = Vector2(84, 84)
		swatch.add_theme_stylebox_override("panel", UiTheme.stylebox(Color(String(car.get("color", "#E53935"))), 22,
			Color(String(car.get("accent", "#FFD54F"))), 3))
		h.add_child(swatch)

		var info := UiTheme.vbox(4)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_child(UiTheme.label(String(car.get("name", "")), 30, UiTheme.COL_TEXT if unlocked else Color(1, 1, 1, 0.45), "bold", HORIZONTAL_ALIGNMENT_RIGHT))
		var need := int(car.get("unlock_level", 0))
		var sub := "مفتوحة" if unlocked else "أكمل المرحلة %d" % need
		if selected:
			sub = "مُختارة الآن"
		info.add_child(UiTheme.label(sub, 21, UiTheme.COL_MUTED, "regular", HORIZONTAL_ALIGNMENT_RIGHT))
		h.add_child(info)

		if unlocked and not selected:
			var btn := UiTheme.button("اختيار", 24, false, 60)
			btn.pressed.connect(func() -> void:
				Sound.play_sfx("click")
				car_chosen.emit(cid))
			h.add_child(btn)
		elif not unlocked:
			h.add_child(UiTheme.icon_texture("lock", 36, Color(1, 1, 1, 0.35)))
		else:
			h.add_child(UiTheme.icon_texture("check", 34, UiTheme.COL_GREEN))
		card.add_child(h)
		_list.add_child(card)
	_update_preview()


func refresh() -> void:
	if _list != null:
		_populate()
