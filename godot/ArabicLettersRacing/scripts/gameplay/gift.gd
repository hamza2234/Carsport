class_name Gift
extends Node3D
## A wrapped present standing on the road. Drive into it to collect it.

signal collected(points: int)

const POINTS := 25

var _body: Node3D
var _halo: MeshInstance3D
var _time := 0.0
var _taken := false


func _ready() -> void:
	_body = Props.gift(1.0)
	add_child(_body)

	var halo_mesh := TorusMesh.new()
	halo_mesh.inner_radius = 0.72
	halo_mesh.outer_radius = 0.82
	_halo = MeshInstance3D.new()
	_halo.mesh = halo_mesh
	_halo.material_override = Mats.emissive(Color(1.0, 0.86, 0.42), 1.1)
	_halo.rotation_degrees = Vector3(90, 0, 0)
	_halo.position = Vector3(0, 0.06, 0)
	add_child(_halo)

	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.8, 0.4)
	light.light_energy = 1.4
	light.omni_range = 6.5
	light.position = Vector3(0, 1.2, 0)
	add_child(light)


func _process(delta: float) -> void:
	if _taken:
		return
	_time += delta
	if _body != null:
		_body.rotation.y += delta * 1.8
		_body.position.y = sin(_time * 2.4) * 0.12
	if _halo != null:
		var s := 1.0 + sin(_time * 3.1) * 0.08
		_halo.scale = Vector3(s, s, 1.0)


func collect() -> int:
	if _taken:
		return 0
	_taken = true
	var tw := create_tween()
	tw.tween_property(self, "position:y", position.y + 1.6, 0.35)
	tw.parallel().tween_property(self, "scale", Vector3(0.05, 0.05, 0.05), 0.35)
	tw.tween_callback(queue_free)
	collected.emit(POINTS)
	return POINTS
