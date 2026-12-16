class_name WorldBuilder
extends Node3D
## Infinite three-lane road: recycling chunks + per-level environment (sky, light, props).

const CHUNK_LEN := 40.0
const CHUNK_COUNT := 9
const LANE_WIDTH := 3.0
const ROAD_WIDTH := 9.2

const ENVIRONMENTS := {
	"city": {
		"sky_top": Color(0.16, 0.42, 0.75),
		"sky_horizon": Color(0.72, 0.86, 0.97),
		"ground": "concrete",
		"fog": Color(0.72, 0.83, 0.95),
		"fog_density": 0.0035,
		"sun_color": Color(1.0, 0.96, 0.88),
		"sun_energy": 1.18,
		"sun_pitch": -48.0,
		"sun_yaw": 38.0,
		"ambient": 0.62,
		"props": {"building": 10, "lamp": 4, "tree": 4, "sign": 2},
		"building_colors": [Color(0.55, 0.6, 0.7), Color(0.72, 0.66, 0.6), Color(0.5, 0.56, 0.62), Color(0.66, 0.7, 0.76)],
		"emissive_buildings": false,
	},
	"desert": {
		"sky_top": Color(0.22, 0.5, 0.82),
		"sky_horizon": Color(0.97, 0.87, 0.7),
		"ground": "sand",
		"fog": Color(0.95, 0.86, 0.68),
		"fog_density": 0.005,
		"sun_color": Color(1.0, 0.93, 0.78),
		"sun_energy": 1.42,
		"sun_pitch": -38.0,
		"sun_yaw": -55.0,
		"ambient": 0.72,
		"props": {"dune": 6, "rock": 5, "cactus": 5, "palm": 2},
		"building_colors": [Color(0.85, 0.72, 0.5)],
		"emissive_buildings": false,
	},
	"forest": {
		"sky_top": Color(0.24, 0.55, 0.8),
		"sky_horizon": Color(0.78, 0.92, 0.82),
		"ground": "grass",
		"fog": Color(0.76, 0.9, 0.8),
		"fog_density": 0.008,
		"sun_color": Color(1.0, 0.97, 0.85),
		"sun_energy": 1.08,
		"sun_pitch": -55.0,
		"sun_yaw": 15.0,
		"ambient": 0.6,
		"props": {"tree": 14, "bush": 8, "rock": 4, "lamp": 2},
		"building_colors": [Color(0.4, 0.5, 0.42)],
		"emissive_buildings": false,
	},
	"highway": {
		"sky_top": Color(0.13, 0.36, 0.68),
		"sky_horizon": Color(0.8, 0.88, 0.96),
		"ground": "concrete",
		"fog": Color(0.8, 0.86, 0.95),
		"fog_density": 0.0025,
		"sun_color": Color(1.0, 0.98, 0.94),
		"sun_energy": 1.26,
		"sun_pitch": -62.0,
		"sun_yaw": -30.0,
		"ambient": 0.72,
		"props": {"lamp": 6, "sign": 3, "tree": 5, "building": 4},
		"building_colors": [Color(0.6, 0.63, 0.7), Color(0.75, 0.7, 0.65)],
		"emissive_buildings": false,
	},
	"city_night": {
		"sky_top": Color(0.03, 0.05, 0.16),
		"sky_horizon": Color(0.16, 0.2, 0.42),
		"ground": "concrete",
		"fog": Color(0.12, 0.15, 0.32),
		"fog_density": 0.008,
		"sun_color": Color(0.6, 0.7, 1.0),
		"sun_energy": 0.5,
		"sun_pitch": -50.0,
		"sun_yaw": 40.0,
		"ambient": 0.48,
		"props": {"building": 12, "lamp": 8, "sign": 2},
		"building_colors": [Color(0.22, 0.26, 0.38), Color(0.3, 0.28, 0.36), Color(0.18, 0.22, 0.34)],
		"emissive_buildings": true,
	},
}

var chunks: Array[Node3D] = []
var env_id: String = "city"
var env_config: Dictionary = {}
var world_environment: WorldEnvironment
var sun: DirectionalLight3D
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	_build_environment_nodes()
	for i in CHUNK_COUNT:
		var chunk := _build_chunk(i)
		chunk.position.z = -float(i) * CHUNK_LEN
		add_child(chunk)
		chunks.append(chunk)
	apply_environment("city")


func _build_environment_nodes() -> void:
	world_environment = WorldEnvironment.new()
	world_environment.name = "WorldEnvironment"
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	sky.radiance_size = Sky.RADIANCE_SIZE_128
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_sky_contribution = 1.0
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.92
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_depth_begin = 70.0
	env.fog_depth_end = 340.0
	env.fog_depth_curve = 1.4
	world_environment.environment = env
	add_child(world_environment)

	sun = DirectionalLight3D.new()
	sun.name = "Sun"
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_max_distance = 90.0
	sun.directional_shadow_split_1 = 0.12
	sun.directional_shadow_split_2 = 0.3
	sun.directional_shadow_split_3 = 0.6
	sun.directional_shadow_blend_splits = true
	sun.shadow_bias = 0.04
	sun.shadow_normal_bias = 1.2
	add_child(sun)


func apply_environment(id: String) -> void:
	env_id = id if ENVIRONMENTS.has(id) else "city"
	env_config = ENVIRONMENTS[env_id]
	var env := world_environment.environment
	var sky_mat: ProceduralSkyMaterial = env.sky.sky_material
	sky_mat.sky_top_color = env_config["sky_top"]
	sky_mat.sky_horizon_color = env_config["sky_horizon"]
	sky_mat.ground_horizon_color = env_config["sky_horizon"]
	sky_mat.ground_bottom_color = env_config["sky_top"].darkened(0.35)
	sky_mat.sun_angle_max = 12.0
	sky_mat.sun_curve = 0.12
	env.ambient_light_energy = env_config["ambient"]
	env.fog_light_color = env_config["fog"]
	env.fog_density = env_config["fog_density"]
	sun.light_color = env_config["sun_color"]
	sun.light_energy = env_config["sun_energy"]
	sun.rotation_degrees = Vector3(env_config["sun_pitch"], env_config["sun_yaw"], 0.0)
	for chunk in chunks:
		_rebuild_props(chunk)


# ------------------------------------------------------------------ chunks
func _build_chunk(index: int) -> Node3D:
	var chunk := Node3D.new()
	chunk.name = "Chunk%d" % index

	var road := MeshInstance3D.new()
	var road_mesh := BoxMesh.new()
	road_mesh.size = Vector3(ROAD_WIDTH, 0.4, CHUNK_LEN)
	road.mesh = road_mesh
	road.material_override = Mats.road()
	road.position = Vector3(0, -0.2, -CHUNK_LEN * 0.5)
	chunk.add_child(road)

	var ground := MeshInstance3D.new()
	var ground_mesh := BoxMesh.new()
	ground_mesh.size = Vector3(150, 0.3, CHUNK_LEN)
	ground.mesh = ground_mesh
	ground.position = Vector3(0, -0.55, -CHUNK_LEN * 0.5)
	ground.name = "Ground"
	chunk.add_child(ground)

	for side in [-1.0, 1.0]:
		var shoulder := MeshInstance3D.new()
		var sm := BoxMesh.new()
		sm.size = Vector3(2.4, 0.36, CHUNK_LEN)
		shoulder.mesh = sm
		shoulder.material_override = Mats.concrete()
		shoulder.position = Vector3(side * (ROAD_WIDTH * 0.5 + 1.2), -0.18, -CHUNK_LEN * 0.5)
		chunk.add_child(shoulder)

		var rail := MeshInstance3D.new()
		var rm := BoxMesh.new()
		rm.size = Vector3(0.12, 0.30, CHUNK_LEN)
		rail.mesh = rm
		rail.material_override = Mats.metal_rail()
		rail.position = Vector3(side * (ROAD_WIDTH * 0.5 + 2.2), 0.75, -CHUNK_LEN * 0.5)
		chunk.add_child(rail)

		var posts := MultiMeshInstance3D.new()
		var post_mesh := BoxMesh.new()
		post_mesh.size = Vector3(0.12, 0.95, 0.12)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = post_mesh
		mm.instance_count = int(CHUNK_LEN / 4.0)
		for i in mm.instance_count:
			mm.set_instance_transform(i, Transform3D(Basis(), Vector3(side * (ROAD_WIDTH * 0.5 + 2.2), 0.35, -i * 4.0 - 2.0)))
		posts.multimesh = mm
		posts.material_override = Mats.metal_rail()
		chunk.add_child(posts)

	chunk.set_meta("ground", ground)
	chunk.set_meta("props", Node3D.new())
	(chunk.get_meta("props") as Node3D).name = "Props"
	chunk.add_child(chunk.get_meta("props"))
	_rebuild_props(chunk)
	return chunk


func _rebuild_props(chunk: Node3D) -> void:
	var ground := chunk.get_meta("ground") as MeshInstance3D
	ground.material_override = Mats.ground(String(env_config.get("ground", "concrete")))
	var holder := chunk.get_meta("props") as Node3D
	for child in holder.get_children():
		child.queue_free()
		holder.remove_child(child)

	var props: Dictionary = env_config.get("props", {})
	for kind in props:
		var count := int(props[kind])
		if count <= 0:
			continue
		_add_prop_group(holder, String(kind), count)


func _add_prop_group(holder: Node3D, kind: String, count: int) -> void:
	match kind:
		"building":
			_add_buildings(holder, count)
		"lamp":
			_add_lamps(holder, count)
		"tree":
			_add_trees(holder, count)
		"bush":
			_add_bushes(holder, count)
		"rock":
			_add_rocks(holder, count)
		"dune":
			_add_dunes(holder, count)
		"cactus":
			_add_cacti(holder, count)
		"palm":
			_add_palms(holder, count)
		"sign":
			_add_signs(holder, count)


func _multimesh(parent: Node3D, mesh: Mesh, mat: Material, transforms: Array, colors: Array = []) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	if colors.size() > 0:
		mm.use_colors = true
	mm.instance_count = transforms.size()
	for i in transforms.size():
		mm.set_instance_transform(i, transforms[i])
		if colors.size() > 0:
			mm.set_instance_color(i, colors[i % colors.size()])
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.extra_cull_margin = 60.0
	parent.add_child(mmi)
	return mmi


func _side_x(min_off: float, max_off: float) -> float:
	var side := -1.0 if _rng.randf() < 0.5 else 1.0
	return side * _rng.randf_range(min_off, max_off)


func _add_buildings(holder: Node3D, count: int) -> void:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1, 1, 1)
	var transforms: Array = []
	var colors: Array = []
	var palette: Array = env_config.get("building_colors", [Color(0.6, 0.6, 0.65)])
	for i in count:
		var h := _rng.randf_range(10.0, 46.0)
		var w := _rng.randf_range(7.0, 15.0)
		var d := _rng.randf_range(7.0, 15.0)
		var x := _side_x(16.0, 62.0)
		var z := -_rng.randf_range(0.0, CHUNK_LEN)
		var basis := Basis().scaled(Vector3(w, h, d))
		transforms.append(Transform3D(basis, Vector3(x, h * 0.5 - 0.4, z)))
		colors.append(palette[_rng.randi_range(0, palette.size() - 1)])
	var mat := Mats.building(Color.WHITE, bool(env_config.get("emissive_buildings", false)))
	_multimesh(holder, mesh, mat, transforms, colors)


func _add_lamps(holder: Node3D, count: int) -> void:
	var pole := CylinderMesh.new()
	pole.top_radius = 0.11
	pole.bottom_radius = 0.15
	pole.height = 6.4
	pole.radial_segments = 8
	var head := BoxMesh.new()
	head.size = Vector3(0.9, 0.22, 0.42)
	var pole_t: Array = []
	var head_t: Array = []
	for i in count:
		var x := _side_x(6.2, 7.0)
		var z := -_rng.randf_range(0.0, CHUNK_LEN)
		pole_t.append(Transform3D(Basis(), Vector3(x, 3.0, z)))
		var dir := -1.0 if x > 0.0 else 1.0
		head_t.append(Transform3D(Basis(), Vector3(x + dir * 0.55, 6.15, z)))
	_multimesh(holder, pole, Mats.flat(Color(0.35, 0.37, 0.4), 0.5, 0.7), pole_t)
	_multimesh(holder, head, Mats.emissive(Color(1.0, 0.9, 0.65), 1.6), head_t)


func _add_trees(holder: Node3D, count: int) -> void:
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.16
	trunk.bottom_radius = 0.28
	trunk.height = 3.0
	trunk.radial_segments = 7
	var leaf := SphereMesh.new()
	leaf.radius = 1.0
	leaf.height = 2.0
	leaf.radial_segments = 10
	leaf.rings = 6
	var trunk_t: Array = []
	var leaf_t: Array = []
	var leaf_c: Array = []
	for i in count:
		var x := _side_x(7.5, 40.0)
		var z := -_rng.randf_range(0.0, CHUNK_LEN)
		var s := _rng.randf_range(0.8, 1.5)
		trunk_t.append(Transform3D(Basis().scaled(Vector3(s, s, s)), Vector3(x, 1.5 * s, z)))
		var lh := _rng.randf_range(1.5, 2.4) * s
		leaf_t.append(Transform3D(Basis().scaled(Vector3(1.5 * s, lh, 1.5 * s)), Vector3(x, 3.0 * s + lh * 0.4, z)))
		leaf_c.append(Color(0.16, 0.42 + _rng.randf_range(-0.06, 0.1), 0.18))
	_multimesh(holder, trunk, Mats.flat(Color(0.32, 0.22, 0.14), 0.9), trunk_t)
	_multimesh(holder, leaf, Mats.flat(Color(0.2, 0.5, 0.22), 0.85), leaf_t, leaf_c)


func _add_bushes(holder: Node3D, count: int) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 1.6
	mesh.radial_segments = 8
	mesh.rings = 5
	var t: Array = []
	var c: Array = []
	for i in count:
		var x := _side_x(6.4, 20.0)
		var z := -_rng.randf_range(0.0, CHUNK_LEN)
		var s := _rng.randf_range(0.5, 1.1)
		t.append(Transform3D(Basis().scaled(Vector3(s * 1.3, s, s * 1.3)), Vector3(x, s * 0.5, z)))
		c.append(Color(0.22, 0.48, 0.2))
	_multimesh(holder, mesh, Mats.flat(Color(0.25, 0.5, 0.25), 0.9), t, c)


func _add_rocks(holder: Node3D, count: int) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 1.4
	mesh.radial_segments = 7
	mesh.rings = 4
	var t: Array = []
	for i in count:
		var x := _side_x(8.0, 30.0)
		var z := -_rng.randf_range(0.0, CHUNK_LEN)
		var s := _rng.randf_range(0.5, 1.8)
		var basis := Basis(Vector3.UP, _rng.randf_range(0.0, TAU)).scaled(Vector3(s * 1.4, s, s * 1.2))
		t.append(Transform3D(basis, Vector3(x, s * 0.25, z)))
	_multimesh(holder, mesh, Mats.flat(Color(0.45, 0.43, 0.4), 0.95), t)


func _add_dunes(holder: Node3D, count: int) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 1.0
	mesh.radial_segments = 12
	mesh.rings = 6
	var t: Array = []
	for i in count:
		var x := _side_x(18.0, 70.0)
		var z := -_rng.randf_range(0.0, CHUNK_LEN)
		var s := _rng.randf_range(6.0, 16.0)
		var basis := Basis().scaled(Vector3(s, s * 0.35, s * 0.8))
		t.append(Transform3D(basis, Vector3(x, -1.0, z)))
	_multimesh(holder, mesh, Mats.ground("sand"), t)


func _add_cacti(holder: Node3D, count: int) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.28
	mesh.bottom_radius = 0.34
	mesh.height = 2.6
	mesh.radial_segments = 8
	var t: Array = []
	for i in count:
		var x := _side_x(9.0, 26.0)
		var z := -_rng.randf_range(0.0, CHUNK_LEN)
		var s := _rng.randf_range(0.7, 1.3)
		t.append(Transform3D(Basis().scaled(Vector3(s, s, s)), Vector3(x, 1.3 * s, z)))
	_multimesh(holder, mesh, Mats.flat(Color(0.24, 0.45, 0.26), 0.9), t)


func _add_palms(holder: Node3D, count: int) -> void:
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.16
	trunk.bottom_radius = 0.26
	trunk.height = 5.5
	trunk.radial_segments = 7
	var crown := SphereMesh.new()
	crown.radius = 1.7
	crown.height = 0.9
	crown.radial_segments = 8
	crown.rings = 4
	var trunk_t: Array = []
	var crown_t: Array = []
	for i in count:
		var x := _side_x(9.0, 24.0)
		var z := -_rng.randf_range(0.0, CHUNK_LEN)
		trunk_t.append(Transform3D(Basis(), Vector3(x, 2.75, z)))
		crown_t.append(Transform3D(Basis(), Vector3(x, 5.6, z)))
	_multimesh(holder, trunk, Mats.flat(Color(0.4, 0.31, 0.2), 0.9), trunk_t)
	_multimesh(holder, crown, Mats.flat(Color(0.22, 0.5, 0.22), 0.9), crown_t)


func _add_signs(holder: Node3D, count: int) -> void:
	var pole := CylinderMesh.new()
	pole.top_radius = 0.09
	pole.bottom_radius = 0.09
	pole.height = 4.2
	pole.radial_segments = 6
	var board := BoxMesh.new()
	board.size = Vector3(2.6, 1.4, 0.1)
	var pole_t: Array = []
	var board_t: Array = []
	for i in count:
		var x := _side_x(7.0, 8.5)
		var z := -_rng.randf_range(0.0, CHUNK_LEN)
		pole_t.append(Transform3D(Basis(), Vector3(x, 2.1, z)))
		board_t.append(Transform3D(Basis(), Vector3(x, 3.9, z)))
	_multimesh(holder, pole, Mats.metal_rail(), pole_t)
	_multimesh(holder, board, Mats.flat(Color(0.1, 0.42, 0.28), 0.6), board_t)


# ------------------------------------------------------------------ recycling
func update_for_car(car_z: float) -> void:
	for chunk in chunks:
		if chunk.position.z > car_z + CHUNK_LEN:
			chunk.position.z -= CHUNK_LEN * float(CHUNK_COUNT)
			_rebuild_props(chunk)
