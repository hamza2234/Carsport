class_name RewardGate
extends Node3D
## Secret bonus lane that opens after a streak of correct answers.
## The car drives through it, collecting stars for extra points.

signal collected(points: int)

const WIDTH := 11.0
const HEIGHT := 4.6

var _stars: Array[Node3D] = []
var _ring: MeshInstance3D
var _taken := false
var _time := 0.0


func _ready() -> void:
	_build()


func _build() -> void:
	var gold := Color(1.0, 0.83, 0.26)

	var pillar := BoxMesh.new()
	pillar.size = Vector3(0.42, HEIGHT, 0.42)
	for side in [-1.0, 1.0]:
		var mi := MeshInstance3D.new()
		mi.mesh = pillar
		mi.material_override = Mats.flat(gold, 0.28, 0.7)
		mi.position = Vector3(side * WIDTH * 0.5, HEIGHT * 0.5, 0)
		add_child(mi)

	var beam := BoxMesh.new()
	beam.size = Vector3(WIDTH + 0.42, 0.5, 0.42)
	var top := MeshInstance3D.new()
	top.mesh = beam
	top.material_override = Mats.emissive(gold, 1.6)
	top.position = Vector3(0, HEIGHT, 0)
	add_child(top)

	_ring = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 1.05
	torus.outer_radius = 1.35
	_ring.mesh = torus
	_ring.material_override = Mats.emissive(Color(1.0, 0.92, 0.55), 1.8)
	_ring.position = Vector3(0, 2.0, 0)
	_ring.rotation_degrees = Vector3(90, 0, 0)
	add_child(_ring)

	var star_mesh := SphereMesh.new()
	star_mesh.radius = 0.34
	star_mesh.height = 0.68
	for lane in 3:
		var star := Node3D.new()
		var mi := MeshInstance3D.new()
		mi.mesh = star_mesh
		mi.material_override = Mats.emissive(Color(1.0, 0.9, 0.4), 1.4)
		star.add_child(mi)
		star.position = Vector3((lane - 1) * 3.0, 1.5, 0)
		add_child(star)
		_stars.append(star)

	var light := OmniLight3D.new()
	light.light_color = gold
	light.light_energy = 3.2
	light.omni_range = 18.0
	light.position = Vector3(0, 2.4, 0)
	add_child(light)


func _process(delta: float) -> void:
	_time += delta
	if _ring != null:
		_ring.rotation.y += delta * 1.4
	for i in _stars.size():
		var star := _stars[i]
		star.rotation.y += delta * 2.4
		star.position.y = 1.5 + sin(_time * 3.0 + float(i)) * 0.22


func collect() -> int:
	if _taken:
		return 0
	_taken = true
	var points := 0
	for i in _stars.size():
		points += 50
		var tw := create_tween()
		tw.tween_property(_stars[i], "scale", Vector3.ZERO, 0.3).set_delay(float(i) * 0.05)
	collected.emit(points)
	var fade := create_tween()
	fade.tween_property(self, "position:y", position.y + 3.0, 0.6)
	fade.parallel().tween_property(self, "scale", Vector3(0.01, 0.01, 0.01), 0.6)
	return points
