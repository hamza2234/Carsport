class_name LessonSign
extends Node3D
## A roadside board that repeats the element of the current question (letter,
## syllable or word) so the child sees the shape of the sound while driving.
## Two of these are recycled along the road: no per-chunk cost, no collisions.

const FONT := "res://assets/fonts/Almarai-ExtraBold.ttf"

var _label: Label3D
var _plate_mat: StandardMaterial3D
var _pole_mat: StandardMaterial3D


func build(board_color: Color) -> void:
	_pole_mat = Mats.concrete()
	_plate_mat = Mats.flat(board_color, 0.35, 0.35).duplicate()

	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.09
	pole_mesh.bottom_radius = 0.12
	pole_mesh.height = 3.2
	pole.mesh = pole_mesh
	pole.material_override = _pole_mat
	pole.position = Vector3(0, 1.6, 0)
	add_child(pole)

	var plate := MeshInstance3D.new()
	var plate_mesh := BoxMesh.new()
	plate_mesh.size = Vector3(3.2, 2.0, 0.12)
	plate.mesh = plate_mesh
	plate.material_override = _plate_mat
	plate.position = Vector3(0, 3.2, 0)
	add_child(plate)

	var rim := MeshInstance3D.new()
	var rim_mesh := BoxMesh.new()
	rim_mesh.size = Vector3(3.45, 2.2, 0.08)
	rim.mesh = rim_mesh
	rim.material_override = Mats.flat(Color(1, 1, 1), 0.4)
	rim.position = Vector3(0, 3.2, -0.05)
	add_child(rim)

	_label = Label3D.new()
	_label.font = load(FONT)
	_label.text_direction = TextServer.DIRECTION_RTL
	_label.language = "ar"
	_label.pixel_size = 0.0075
	_label.outline_size = 34
	_label.outline_modulate = Color(0.03, 0.05, 0.12, 0.95)
	_label.width = 380.0
	_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.no_depth_test = false
	_label.shaded = false
	_label.position = Vector3(0, 3.22, 0.10)
	add_child(_label)
	set_text("")


func set_text(text: String) -> void:
	if _label == null:
		return
	_label.text = text
	_label.font_size = 300 if text.length() <= 2 else (200 if text.length() <= 4 else 140)


func set_board_color(color: Color) -> void:
	if _plate_mat != null:
		_plate_mat.albedo_color = color
