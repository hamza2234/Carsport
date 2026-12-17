class_name Gate
extends Node3D
## One 3D barrier gate of a question row: glowing frame + Arabic label + solid wall.

const PANEL_W := 2.72
const PANEL_H := 2.25
## Cheerful, high-contrast board colours (one per lane) so the three choices are
## distinguishable from far away and look like a kids' game, not a road sign.
const BOARD_COLORS := [Color("#17BFB0"), Color("#8B6CFF"), Color("#FF9A1F")]

var is_correct := false
var option: Dictionary = {}
var lane := 1
var wall: StaticBody3D
var panel: MeshInstance3D
var label: Label3D
var _panel_mat: StandardMaterial3D
var _frame_mat: StandardMaterial3D
var _time := 0.0
var _state := 0  # 0 idle, 1 opened, 2 exploded
var _burst: CPUParticles3D
var _hidden := false


func build(opt: Dictionary, lane_index: int, madd_color: Color) -> void:
	option = opt
	is_correct = bool(opt.get("correct", false))
	lane = lane_index
	position = Vector3((float(lane_index) - 1.0) * 3.0, 0.0, 0.0)

	_frame_mat = Mats.frame(madd_color).duplicate()
	_panel_mat = Mats.board(BOARD_COLORS[lane_index % BOARD_COLORS.size()]).duplicate()

	var pillar_mesh := BoxMesh.new()
	pillar_mesh.size = Vector3(0.18, 3.1, 0.22)
	for side in [-1.0, 1.0]:
		var p := MeshInstance3D.new()
		p.mesh = pillar_mesh
		p.material_override = _frame_mat
		p.position = Vector3(side * 1.40, 1.55, 0)
		add_child(p)

	var beam := MeshInstance3D.new()
	var beam_mesh := BoxMesh.new()
	beam_mesh.size = Vector3(3.0, 0.20, 0.24)
	beam.mesh = beam_mesh
	beam.material_override = _frame_mat
	beam.position = Vector3(0, 3.02, 0)
	add_child(beam)

	var rim := MeshInstance3D.new()
	var rim_mesh := BoxMesh.new()
	rim_mesh.size = Vector3(PANEL_W + 0.16, PANEL_H + 0.16, 0.06)
	rim.mesh = rim_mesh
	rim.material_override = Mats.flat(Color(1, 1, 1, 1), 0.4)
	rim.position = Vector3(0, 1.58, -0.03)
	add_child(rim)

	panel = MeshInstance3D.new()
	var panel_mesh := BoxMesh.new()
	panel_mesh.size = Vector3(PANEL_W, PANEL_H, 0.10)
	panel.mesh = panel_mesh
	panel.material_override = _panel_mat
	panel.position = Vector3(0, 1.58, 0)
	add_child(panel)

	# Dark backing plate: the additive energy panel alone washes out the letters
	# against a bright sky, and the Arabic glyphs must stay readable at speed.
	var back_mat := StandardMaterial3D.new()
	back_mat.albedo_color = Color(0.04, 0.06, 0.14, 0.88)
	back_mat.roughness = 0.95
	back_mat.metallic = 0.0
	back_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	back_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var back := MeshInstance3D.new()
	var back_mesh := BoxMesh.new()
	back_mesh.size = Vector3(PANEL_W, PANEL_H, 0.08)
	back.mesh = back_mesh
	back.material_override = back_mat
	back.position = Vector3(0, 1.58, -0.07)
	add_child(back)

	label = Label3D.new()
	label.text = String(opt.get("text", ""))
	label.font = load("res://assets/fonts/Almarai-ExtraBold.ttf")
	label.text_direction = TextServer.DIRECTION_RTL
	label.language = "ar"
	label.pixel_size = 0.0068
	label.outline_size = 40
	label.outline_modulate = Color(0.03, 0.05, 0.12, 0.95)
	label.width = 400.0
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.line_spacing = -6.0
	_fit_label(String(opt.get("text", "")))
	label.modulate = Color(1, 1, 1, 1)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.position = Vector3(0, 1.60, 0.09)
	label.no_depth_test = false
	label.shaded = false
	label.double_sided = false
	add_child(label)

	wall = StaticBody3D.new()
	wall.collision_layer = 0 if is_correct else 2
	wall.collision_mask = 0
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(3.0, 3.2, 0.45)
	cs.shape = box
	cs.position = Vector3(0, 1.6, 0)
	wall.add_child(cs)
	wall.set_script(preload("res://scripts/gameplay/gate_wall.gd"))
	wall.set("gate", self)
	add_child(wall)

	_burst = CPUParticles3D.new()
	_burst.emitting = false
	_burst.one_shot = true
	_burst.amount = 42
	_burst.lifetime = 1.1
	_burst.explosiveness = 0.92
	_burst.direction = Vector3(0, 1, 0)
	_burst.spread = 70.0
	_burst.gravity = Vector3(0, -6.0, 0)
	_burst.initial_velocity_min = 4.0
	_burst.initial_velocity_max = 11.0
	_burst.scale_amount_min = 0.12
	_burst.scale_amount_max = 0.4
	_burst.position = Vector3(0, 1.6, 0)
	var pmesh := BoxMesh.new()
	pmesh.size = Vector3(0.16, 0.16, 0.16)
	var pmat := StandardMaterial3D.new()
	pmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pmat.vertex_color_use_as_albedo = true
	pmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pmesh.material = pmat
	_burst.mesh = pmesh
	_burst.color = madd_color
	add_child(_burst)


func _fit_label(text: String) -> void:
	label.font_size = label_size_for(text)


## Shared by the row so all three boards use one size instead of each board
## shrinking only its own long word.
func label_size_for(text: String) -> int:
	var size := 210
	# Arabic shaping can be a little wider than the unshaped measurement, so
	# leave headroom instead of letting the label wrap onto a second line.
	while size > 84 and label.font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x * 1.2 > 320.0:
		size -= 6
	return size


func apply_label_size(size: int) -> void:
	label.font_size = size


func _process(delta: float) -> void:
	_time += delta
	if _state == 0:
		var pulse := 0.9 + 0.2 * sin(_time * 2.6)
		_panel_mat.emission_energy_multiplier = 0.35 * pulse


func hide_label() -> void:
	if _hidden:
		return
	_hidden = true
	label.text = "؟"
	label.modulate = Color(0.72, 0.80, 1.0, 0.85)


func reveal_label() -> void:
	if not _hidden or _state != 0:
		return
	_hidden = false
	label.text = String(option.get("text", ""))
	_fit_label(label.text)
	label.modulate = Color(1, 1, 1, 1)
	var tw := create_tween()
	label.scale = Vector3(0.55, 0.55, 0.55)
	tw.tween_property(label, "scale", Vector3.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func open() -> void:
	if _state != 0:
		return
	_state = 1
	wall.collision_layer = 0
	wall.collision_mask = 0
	_burst.color = Color(0.35, 1.0, 0.45)
	_burst.emitting = true
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(panel, "scale", Vector3(1.15, 0.05, 1.0), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.tween_property(label, "modulate", Color(0.5, 1.0, 0.6, 0.0), 0.35)
	tw.tween_property(_frame_mat, "emission_energy_multiplier", 3.0, 0.2)
	tw.chain().tween_callback(func() -> void:
		panel.visible = false
		label.visible = false)


func explode() -> void:
	if _state != 0:
		return
	_state = 2
	wall.collision_layer = 0
	wall.collision_mask = 0
	_burst.color = Color(1.0, 0.35, 0.25)
	_burst.emitting = true
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(panel, "scale", Vector3(1.25, 1.25, 1.25), 0.25)
	tw.tween_property(_panel_mat, "albedo_color", Color(1.0, 0.2, 0.15, 0.0), 0.25)
	tw.tween_property(label, "modulate", Color(1.0, 0.3, 0.25, 0.0), 0.25)
	tw.tween_property(_frame_mat, "emission_energy_multiplier", 0.0, 0.25)
	tw.chain().tween_callback(func() -> void:
		panel.visible = false
		label.visible = false)


func highlight_correct() -> void:
	_panel_mat.albedo_color = Color(0.25, 1.0, 0.4, 0.35)
	_panel_mat.emission = Color(0.3, 1.0, 0.45)
	_panel_mat.emission_energy_multiplier = 2.2
	label.modulate = Color(0.65, 1.0, 0.7, 1.0)
	var tw := create_tween().set_loops(4)
	tw.tween_property(label, "scale", Vector3(1.12, 1.12, 1.12), 0.22)
	tw.tween_property(label, "scale", Vector3.ONE, 0.22)


func reset_gate() -> void:
	_state = 0
	panel.visible = true
	label.visible = true
	panel.scale = Vector3.ONE
	label.scale = Vector3.ONE
	label.modulate = Color.WHITE
	wall.collision_layer = 0 if is_correct else 2


func hide_gate() -> void:
	visible = false
	wall.collision_layer = 0


func show_gate() -> void:
	visible = true
	reset_gate()
