class_name PoliceCheckpoint
extends Node3D
## A police car parked on the shoulder next to the question being asked, with a
## flashing lightbar and a raised stop sign. Display only: no collision, the car
## stops for the question through CarController.hold.

const FONT := "res://assets/fonts/Almarai-ExtraBold.ttf"
const SHOULDER_X := 8.4
const FLASH_TIME := 0.22

var _red: MeshInstance3D
var _blue: MeshInstance3D
var _red_light: OmniLight3D
var _blue_light: OmniLight3D
var _flash := 0.0
var _on_red := true


func _ready() -> void:
	_build_car()
	_build_lightbar()
	_build_stop_sign()
	visible = false


func place(z: float, side: float = 1.0) -> void:
	position = Vector3(SHOULDER_X * side, 0.0, z)
	visible = true


func _process(delta: float) -> void:
	if not visible:
		return
	_flash += delta
	if _flash < FLASH_TIME:
		return
	_flash = 0.0
	_on_red = not _on_red
	if _red != null:
		_red.visible = _on_red
	if _blue != null:
		_blue.visible = not _on_red
	if _red_light != null:
		_red_light.visible = _on_red
	if _blue_light != null:
		_blue_light.visible = not _on_red


func _build_car() -> void:
	var model := ModelKit.spawn(self, "cars", "police", Vector3.ZERO, 0.0)
	if model == null:
		model = _fallback_body()
	else:
		var box := ModelKit.aabb_in(model)
		model.position.y -= box.position.y
		ModelKit.paint(model, "paint", Color(0.92, 0.94, 0.98))


func _fallback_body() -> Node3D:
	var holder := Node3D.new()
	holder.name = "PoliceBody"
	var body := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1.9, 1.2, 4.2)
	body.mesh = mesh
	body.position.y = 0.7
	body.material_override = Mats.flat(Color(0.92, 0.94, 0.98), 0.4, 0.2)
	holder.add_child(body)
	add_child(holder)
	return holder


func _build_lightbar() -> void:
	var red_mat := Mats.emissive(Color(1.0, 0.16, 0.2), 3.4).duplicate()
	var blue_mat := Mats.emissive(Color(0.2, 0.42, 1.0), 3.4).duplicate()
	_red = _bar(red_mat, Vector3(-0.33, 0, 0))
	_blue = _bar(blue_mat, Vector3(0.33, 0, 0))

	_red_light = _bar_light(Color(1.0, 0.2, 0.22), Vector3(-0.33, 0.25, 0))
	_blue_light = _bar_light(Color(0.25, 0.45, 1.0), Vector3(0.33, 0.25, 0))
	_blue.visible = false
	_blue_light.visible = false


func _bar(mat: StandardMaterial3D, offset: Vector3) -> MeshInstance3D:
	var bar := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.58, 0.16, 0.34)
	bar.mesh = mesh
	bar.material_override = mat
	bar.position = Vector3(offset.x, 1.62, offset.z)
	add_child(bar)
	return bar


func _bar_light(color: Color, offset: Vector3) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = 2.4
	light.omni_range = 9.0
	light.position = Vector3(offset.x, 1.62 + offset.y, offset.z)
	add_child(light)
	return light


func _build_stop_sign() -> void:
	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.06
	pole_mesh.bottom_radius = 0.08
	pole_mesh.height = 2.5
	pole.mesh = pole_mesh
	pole.position = Vector3(1.55, 1.25, 0.9)
	pole.material_override = Mats.concrete()
	add_child(pole)

	var plate := MeshInstance3D.new()
	var plate_mesh := CylinderMesh.new()
	plate_mesh.top_radius = 0.62
	plate_mesh.bottom_radius = 0.62
	plate_mesh.height = 0.08
	plate_mesh.radial_segments = 8
	plate.mesh = plate_mesh
	plate.rotation_degrees = Vector3(90, 0, 0)
	plate.position = Vector3(1.55, 2.55, 0.9)
	plate.material_override = Mats.flat(Color(0.85, 0.12, 0.14), 0.4)
	add_child(plate)

	var label := Label3D.new()
	label.font = load(FONT)
	label.text = "توقّف"
	label.text_direction = TextServer.DIRECTION_RTL
	label.language = "ar"
	label.font_size = 120
	label.pixel_size = 0.0052
	label.outline_size = 18
	label.outline_modulate = Color(1, 1, 1, 0.85)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.shaded = false
	label.no_depth_test = false
	label.position = Vector3(1.55, 2.55, 0.86)
	add_child(label)
