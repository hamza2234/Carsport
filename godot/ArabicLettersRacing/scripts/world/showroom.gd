class_name Showroom
extends Node3D
## Main-menu stage: the selected car turns on a lit platform inside a dark studio.
## It replaces the road while the child is in the menu, so the menu has no street behind it.

const PLATFORM_RADIUS := 5.6
const SPIN_SPEED := 0.32
const FLOOR_RADIUS := 16.0

var turntable: Node3D
var _display: Node3D
var _ring_mat: StandardMaterial3D
var _active := true


func _ready() -> void:
	_build_environment()
	_build_backdrop()
	_build_platform()
	_build_lights()
	refresh_car(SaveGame.selected_car)


func set_active(value: bool) -> void:
	_active = value
	visible = value
	set_process(value)


func refresh_car(car_id: String) -> void:
	if _display != null and is_instance_valid(_display):
		_display.queue_free()
	var def := Content.car_by_id(car_id)
	var built := CarBuilder.build(Color(String(def.get("color", "#E53935"))),
			Color(String(def.get("accent", "#FFD54F"))), car_id)
	_display = built["root"]
	turntable.add_child(_display)


func _process(delta: float) -> void:
	if not _active or turntable == null:
		return
	turntable.rotation.y = fmod(turntable.rotation.y + delta * SPIN_SPEED, TAU)
	if _ring_mat != null:
		_ring_mat.emission_energy_multiplier = 2.2 + sin(Time.get_ticks_msec() / 850.0) * 0.5


func _build_environment() -> void:
	var we := WorldEnvironment.new()
	we.name = "ShowroomEnvironment"
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.03, 0.04, 0.08)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.44, 0.52, 0.74)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.05
	we.environment = env
	add_child(we)


func _build_backdrop() -> void:
	var wall := MeshInstance3D.new()
	wall.name = "Backdrop"
	var mesh := CylinderMesh.new()
	mesh.top_radius = 20.0
	mesh.bottom_radius = 20.0
	mesh.height = 18.0
	mesh.radial_segments = 48
	mesh.cap_top = false
	mesh.cap_bottom = false
	wall.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.055, 0.07, 0.12)
	mat.roughness = 0.95
	mat.cull_mode = BaseMaterial3D.CULL_FRONT
	wall.material_override = mat
	wall.position.y = 8.0
	add_child(wall)


func _build_platform() -> void:
	var floor_mesh := MeshInstance3D.new()
	floor_mesh.name = "Floor"
	var disc := CylinderMesh.new()
	disc.top_radius = FLOOR_RADIUS
	disc.bottom_radius = FLOOR_RADIUS
	disc.height = 0.2
	disc.radial_segments = 64
	floor_mesh.mesh = disc
	floor_mesh.position.y = -0.1
	floor_mesh.material_override = Mats.flat(Color(0.07, 0.08, 0.11), 0.22, 0.45)
	add_child(floor_mesh)

	var base := MeshInstance3D.new()
	base.name = "Platform"
	var base_mesh := CylinderMesh.new()
	base_mesh.top_radius = PLATFORM_RADIUS
	base_mesh.bottom_radius = PLATFORM_RADIUS + 0.3
	base_mesh.height = 0.32
	base_mesh.radial_segments = 48
	base.mesh = base_mesh
	base.position.y = 0.16
	base.material_override = Mats.flat(Color(0.12, 0.14, 0.2), 0.35, 0.6)
	add_child(base)

	var ring := MeshInstance3D.new()
	ring.name = "GlowRing"
	var torus := TorusMesh.new()
	torus.inner_radius = PLATFORM_RADIUS - 0.2
	torus.outer_radius = PLATFORM_RADIUS + 0.02
	torus.rings = 64
	torus.ring_segments = 12
	ring.mesh = torus
	_ring_mat = Mats.emissive(Color(0.25, 0.78, 1.0), 2.2).duplicate()
	ring.material_override = _ring_mat
	ring.position.y = 0.33
	add_child(ring)

	turntable = Node3D.new()
	turntable.name = "Turntable"
	turntable.position.y = 0.32
	add_child(turntable)


func _build_lights() -> void:
	var spots := [
		[Color(1.0, 0.72, 0.42), Vector3(-7.5, 8.5, 6.0)],
		[Color(0.35, 0.66, 1.0), Vector3(8.0, 7.5, 4.0)],
		[Color(1.0, 0.4, 0.72), Vector3(0.0, 9.0, -8.5)],
	]
	for spec in spots:
		var light := SpotLight3D.new()
		light.light_color = spec[0]
		light.light_energy = 9.0
		light.spot_range = 26.0
		light.spot_angle = 26.0
		light.spot_angle_attenuation = 1.4
		light.shadow_enabled = true
		light.position = spec[1]
		add_child(light)
		light.look_at(Vector3(0, 0.8, 0), Vector3.UP)

	var fill := DirectionalLight3D.new()
	fill.name = "FillLight"
	fill.light_color = Color(0.8, 0.86, 1.0)
	fill.light_energy = 0.35
	fill.rotation_degrees = Vector3(-52, 38, 0)
	add_child(fill)
