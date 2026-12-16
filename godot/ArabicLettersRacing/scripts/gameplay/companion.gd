class_name Companion
extends Node3D
## Cheerful mascot that hovers next to the car, celebrates good answers and
## droops after mistakes. Purely visual: it never touches the question flow.

const HOVER_HEIGHT := 1.9
const SIDE_OFFSET := 2.35

var _body: Node3D
var _eyes: Array[Node3D] = []
var _wings: Array[Node3D] = []
var _time := 0.0
var _excite := 0.0
var _droop := 0.0
var _follow: Node3D


func setup(target: Node3D) -> void:
	_follow = target


func _ready() -> void:
	_build()


func _build() -> void:
	_body = Node3D.new()
	_body.name = "Body"
	add_child(_body)

	var shell := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.46
	sphere.height = 0.92
	sphere.radial_segments = 20
	sphere.rings = 12
	shell.mesh = sphere
	shell.material_override = Mats.flat(Color(1.0, 0.78, 0.24), 0.35, 0.15)
	_body.add_child(shell)

	var belly := MeshInstance3D.new()
	var belly_mesh := SphereMesh.new()
	belly_mesh.radius = 0.30
	belly_mesh.height = 0.5
	belly.mesh = belly_mesh
	belly.material_override = Mats.flat(Color(1.0, 0.95, 0.85), 0.6)
	belly.position = Vector3(0, -0.12, 0.28)
	belly.scale = Vector3(1.0, 0.85, 0.6)
	_body.add_child(belly)

	for side in [-1.0, 1.0]:
		var eye := Node3D.new()
		var white := MeshInstance3D.new()
		var wm := SphereMesh.new()
		wm.radius = 0.13
		wm.height = 0.26
		white.mesh = wm
		white.material_override = Mats.flat(Color(1, 1, 1), 0.25)
		eye.add_child(white)
		var pupil := MeshInstance3D.new()
		var pm := SphereMesh.new()
		pm.radius = 0.062
		pm.height = 0.13
		pupil.mesh = pm
		pupil.material_override = Mats.flat(Color(0.06, 0.08, 0.14), 0.2)
		pupil.position = Vector3(0, 0, 0.10)
		eye.add_child(pupil)
		eye.position = Vector3(side * 0.17, 0.12, 0.38)
		_body.add_child(eye)
		_eyes.append(eye)

		var wing := MeshInstance3D.new()
		var wmesh := BoxMesh.new()
		wmesh.size = Vector3(0.10, 0.34, 0.5)
		wing.mesh = wmesh
		wing.material_override = Mats.flat(Color(0.96, 0.55, 0.18), 0.5)
		wing.position = Vector3(side * 0.44, 0.02, -0.04)
		wing.rotation_degrees = Vector3(0, 0, side * 18.0)
		_body.add_child(wing)
		_wings.append(wing)

	var cap := MeshInstance3D.new()
	var cap_mesh := TorusMesh.new()
	cap_mesh.inner_radius = 0.40
	cap_mesh.outer_radius = 0.5
	cap.mesh = cap_mesh
	cap.material_override = Mats.flat(Color(0.35, 0.78, 1.0), 0.3, 0.4)
	cap.position = Vector3(0, 0.34, 0)
	cap.rotation_degrees = Vector3(90, 0, 0)
	_body.add_child(cap)


func _process(delta: float) -> void:
	_time += delta
	_excite = maxf(0.0, _excite - delta * 1.4)
	_droop = maxf(0.0, _droop - delta * 0.9)
	var bob := sin(_time * 3.2) * 0.14 + _excite * sin(_time * 14.0) * 0.22 - _droop * 0.35
	_body.position.y = bob
	_body.rotation.z = sin(_time * 2.1) * 0.06 - _droop * 0.35
	_body.rotation.y = sin(_time * 1.3) * 0.22
	_body.scale = Vector3.ONE * (1.0 + _excite * 0.16)
	for wing in _wings:
		wing.rotation.z = sin(_time * (6.0 + _excite * 16.0)) * (0.35 + _excite * 0.4)
	for eye in _eyes:
		eye.scale = Vector3.ONE * (1.0 + _excite * 0.25)

	if is_instance_valid(_follow):
		var target := _follow.global_position + Vector3(SIDE_OFFSET, HOVER_HEIGHT, -0.4)
		global_position = global_position.lerp(target, clampf(delta * 6.0, 0.0, 1.0))


func cheer() -> void:
	_excite = 1.0
	_droop = 0.0


func sad() -> void:
	_droop = 1.0
	_excite = 0.0
