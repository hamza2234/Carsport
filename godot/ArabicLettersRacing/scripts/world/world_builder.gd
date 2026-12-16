class_name WorldBuilder
extends Node3D
## Infinite three-lane road: recycling chunks + per-level environment (sky, light, props).

const CHUNK_LEN := 40.0
const CHUNK_COUNT := 9
const LANE_WIDTH := 3.0
const ROAD_WIDTH := 9.2

const ENVIRONMENTS := {
"city": {
"sky_top": Color(0.11, 0.33, 0.66),
"sky_horizon": Color(0.66, 0.8, 0.94),
"ground": "concrete",
"fog": Color(0.68, 0.79, 0.92),
"fog_density": 0.0022,
"sun_color": Color(1.0, 0.94, 0.84),
"sun_energy": 1.22,
"sun_pitch": -44.0,
"sun_yaw": 38.0,
"ambient": 0.78,
"exposure": 1.02,
"props": {"building": 11, "lamp": 5, "tree": 5, "sign": 2, "hill": 2},
"building_colors": [Color(0.72, 0.77, 0.85), Color(0.86, 0.79, 0.7), Color(0.66, 0.72, 0.8), Color(0.8, 0.83, 0.88)],
"emissive_buildings": false,
"leaf": Color(0.16, 0.4, 0.19),
"hill": Color(0.34, 0.42, 0.5),
"curb": Color(0.62, 0.63, 0.66),
},
"desert": {
"sky_top": Color(0.16, 0.44, 0.78),
"sky_horizon": Color(0.93, 0.8, 0.6),
"ground": "sand",
"fog": Color(0.9, 0.79, 0.62),
"fog_density": 0.0032,
"sun_color": Color(1.0, 0.9, 0.7),
"sun_energy": 1.3,
"sun_pitch": -34.0,
"sun_yaw": -55.0,
"ambient": 0.8,
"exposure": 1.0,
"props": {"dune": 7, "rock": 6, "cactus": 5, "palm": 2, "hill": 3},
"building_colors": [Color(0.85, 0.72, 0.5)],
"emissive_buildings": false,
"leaf": Color(0.24, 0.42, 0.22),
"hill": Color(0.72, 0.58, 0.42),
"curb": Color(0.78, 0.66, 0.46),
},
"forest": {
"sky_top": Color(0.14, 0.4, 0.66),
"sky_horizon": Color(0.72, 0.86, 0.78),
"ground": "grass",
"fog": Color(0.68, 0.82, 0.72),
"fog_density": 0.0055,
"sun_color": Color(1.0, 0.95, 0.8),
"sun_energy": 1.18,
"sun_pitch": -52.0,
"sun_yaw": 15.0,
"ambient": 0.74,
"exposure": 1.0,
"props": {"tree": 16, "bush": 9, "rock": 4, "lamp": 2, "hill": 3},
"building_colors": [Color(0.4, 0.5, 0.42)],
"emissive_buildings": false,
"leaf": Color(0.14, 0.36, 0.16),
"hill": Color(0.26, 0.38, 0.3),
"curb": Color(0.5, 0.52, 0.5),
},
"highway": {
"sky_top": Color(0.09, 0.29, 0.6),
"sky_horizon": Color(0.74, 0.84, 0.95),
"ground": "concrete",
"fog": Color(0.74, 0.82, 0.93),
"fog_density": 0.0018,
"sun_color": Color(1.0, 0.97, 0.92),
"sun_energy": 1.2,
"sun_pitch": -58.0,
"sun_yaw": -30.0,
"ambient": 0.78,
"exposure": 1.0,
"props": {"lamp": 7, "sign": 3, "tree": 6, "building": 4, "hill": 2},
"building_colors": [Color(0.5, 0.54, 0.62), Color(0.66, 0.6, 0.54)],
"emissive_buildings": false,
"leaf": Color(0.18, 0.4, 0.2),
"hill": Color(0.36, 0.42, 0.5),
"curb": Color(0.58, 0.6, 0.64),
},
"city_night": {
"sky_top": Color(0.02, 0.03, 0.1),
"sky_horizon": Color(0.12, 0.16, 0.34),
"ground": "concrete",
"fog": Color(0.09, 0.12, 0.26),
"fog_density": 0.006,
"sun_color": Color(0.55, 0.66, 1.0),
"sun_energy": 0.62,
"sun_pitch": -50.0,
"sun_yaw": 40.0,
"ambient": 0.62,
"exposure": 1.0,
"props": {"building": 13, "lamp": 9, "sign": 2, "hill": 2},
"building_colors": [Color(0.18, 0.21, 0.32), Color(0.26, 0.24, 0.32), Color(0.14, 0.18, 0.3)],
"emissive_buildings": true,
"leaf": Color(0.1, 0.24, 0.14),
"hill": Color(0.1, 0.13, 0.22),
"curb": Color(0.36, 0.38, 0.44),
},
"snow": {
"sky_top": Color(0.2, 0.42, 0.68),
"sky_horizon": Color(0.88, 0.93, 0.99),
"ground": "snow",
"fog": Color(0.86, 0.91, 0.98),
"fog_density": 0.0045,
"sun_color": Color(1.0, 0.99, 0.96),
"sun_energy": 1.05,
"sun_pitch": -30.0,
"sun_yaw": 62.0,
"ambient": 0.86,
"exposure": 0.96,
"props": {"tree": 14, "rock": 6, "bush": 5, "lamp": 3, "hill": 3},
"building_colors": [Color(0.7, 0.74, 0.8)],
"emissive_buildings": false,
"leaf": Color(0.86, 0.9, 0.95),
"hill": Color(0.72, 0.8, 0.9),
"curb": Color(0.82, 0.86, 0.92),
"pine": true,
},
"island": {
"sky_top": Color(0.07, 0.42, 0.72),
"sky_horizon": Color(0.62, 0.87, 0.95),
"ground": "sand",
"fog": Color(0.68, 0.87, 0.93),
"fog_density": 0.0028,
"sun_color": Color(1.0, 0.97, 0.86),
"sun_energy": 1.3,
"sun_pitch": -56.0,
"sun_yaw": 24.0,
"ambient": 0.86,
"exposure": 1.0,
"props": {"palm": 14, "rock": 4, "bush": 6, "hill": 2},
"ground_width": 34.0,
"ground_y": -0.22,
"building_colors": [Color(0.9, 0.85, 0.7)],
"emissive_buildings": false,
"leaf": Color(0.18, 0.5, 0.24),
"hill": Color(0.86, 0.78, 0.58),
"curb": Color(0.95, 0.9, 0.76),
"water": true,
},
"mountains": {
"sky_top": Color(0.12, 0.3, 0.58),
"sky_horizon": Color(0.78, 0.86, 0.95),
"ground": "snow",
"fog": Color(0.8, 0.87, 0.95),
"fog_density": 0.0065,
"sun_color": Color(0.95, 0.97, 1.0),
"sun_energy": 1.05,
"sun_pitch": -22.0,
"sun_yaw": -70.0,
"ambient": 0.9,
"exposure": 0.95,
"props": {"rock": 10, "pine": 10, "hill": 6, "bush": 3},
"building_colors": [Color(0.6, 0.66, 0.74)],
"emissive_buildings": false,
"leaf": Color(0.9, 0.93, 0.98),
"hill": Color(0.86, 0.9, 0.97),
"curb": Color(0.9, 0.93, 0.98),
"pine": true,
"mountain": true,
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
	# One extra chunk behind the start line so the chase camera never sees the road edge.
	for i in CHUNK_COUNT + 1:
		var chunk := _build_chunk(i)
		chunk.position.z = -float(i - 1) * CHUNK_LEN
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
	env.tonemap_exposure = 0.82
	env.tonemap_white = 6.0
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_depth_begin = 95.0
	env.fog_depth_end = 420.0
	env.fog_depth_curve = 1.5
	env.fog_sky_affect = 0.25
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
	env.tonemap_exposure = float(env_config.get("exposure", 0.82))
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

	var water := MeshInstance3D.new()
	var water_mesh := BoxMesh.new()
	water_mesh.size = Vector3(600, 0.2, CHUNK_LEN)
	water.mesh = water_mesh
	water.position = Vector3(0, -0.30, -CHUNK_LEN * 0.5)
	water.name = "Water"
	water.visible = false
	chunk.add_child(water)

	_add_road_marks(chunk)
	_add_curbs(chunk)

	chunk.set_meta("ground", ground)
	chunk.set_meta("props", Node3D.new())
	(chunk.get_meta("props") as Node3D).name = "Props"
	chunk.add_child(chunk.get_meta("props"))
	_rebuild_props(chunk)
	return chunk


func _rebuild_props(chunk: Node3D) -> void:
	var ground := chunk.get_meta("ground") as MeshInstance3D
	ground.material_override = Mats.ground(String(env_config.get("ground", "concrete")))
	var ground_box := ground.mesh as BoxMesh
	if ground_box != null:
		ground_box.size.x = float(env_config.get("ground_width", 150.0))
	ground.position.y = float(env_config.get("ground_y", -0.55))
	var holder := chunk.get_meta("props") as Node3D
	for child in holder.get_children():
		child.queue_free()
		holder.remove_child(child)

	var water := chunk.get_node_or_null("Water") as MeshInstance3D
	if water != null:
		water.visible = bool(env_config.get("water", false))
		water.material_override = Mats.water()

	var props: Dictionary = env_config.get("props", {})
	for kind in props:
		var count := int(props[kind])
		if count <= 0:
			continue
		_add_prop_group(holder, String(kind), count)


func _add_road_marks(chunk: Node3D) -> void:
	var dash := BoxMesh.new()
	dash.size = Vector3(0.18, 0.03, 2.8)
	var transforms: Array = []
	var per := int(CHUNK_LEN / 7.0)
	for lane_x in [-LANE_WIDTH * 0.5, LANE_WIDTH * 0.5]:
		for i in per:
			transforms.append(Transform3D(Basis(), Vector3(lane_x, 0.02, -i * 7.0 - 2.0)))
	_multimesh(chunk, dash, Mats.flat(Color(0.93, 0.93, 0.88), 0.55, 0.25), transforms)


func _add_curbs(chunk: Node3D) -> void:
	var kerb := BoxMesh.new()
	kerb.size = Vector3(0.5, 0.16, CHUNK_LEN)
	var transforms: Array = []
	for side in [-1.0, 1.0]:
		transforms.append(Transform3D(Basis(), Vector3(side * (ROAD_WIDTH * 0.5 + 0.35), 0.05, -CHUNK_LEN * 0.5)))
	var mmi := _multimesh(chunk, kerb, Mats.concrete(), transforms)
	mmi.set_meta("curb", true)
	chunk.set_meta("curb_mmi", mmi)


func _add_hills(holder: Node3D, count: int) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.0
	mesh.bottom_radius = 1.0
	mesh.height = 1.0
	mesh.radial_segments = 5
	mesh.rings = 1
	var t: Array = []
	for i in count:
		var x := _side_x(70.0, 150.0)
		var z := -_rng.randf_range(0.0, CHUNK_LEN * 1.4)
		var s := _rng.randf_range(40.0, 95.0)
		var basis := Basis(Vector3.UP, _rng.randf_range(0.0, TAU)).scaled(Vector3(s * 0.9, s * 0.55, s * 0.9))
		t.append(Transform3D(basis, Vector3(x, -2.0, z)))
	_multimesh(holder, mesh, Mats.flat(env_config.get("hill", Color(0.4, 0.45, 0.5)), 0.98), t)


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
		"hill":
			_add_hills(holder, count)
		"pine":
			_add_pines(holder, count)
		"mountain":
			_add_mountains(holder, count)


func _add_pines(holder: Node3D, count: int) -> void:
	var cone := CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = 1.0
	cone.height = 1.0
	cone.radial_segments = 7
	cone.rings = 2
	var trunks: Array = []
	var crowns: Array = []
	var caps: Array = []
	var leaf: Color = env_config.get("leaf", Color(0.16, 0.4, 0.2))
	for i in count:
		var x := _side_x(9.0, 46.0)
		var z := -_rng.randf_range(0.0, CHUNK_LEN * 1.3)
		var h := _rng.randf_range(6.0, 13.0)
		var w := h * _rng.randf_range(0.24, 0.34)
		trunks.append(Transform3D(Basis().scaled(Vector3(0.32, h * 0.35, 0.32)), Vector3(x, h * 0.16, z)))
		crowns.append(Transform3D(Basis().scaled(Vector3(w, h * 0.72, w)), Vector3(x, h * 0.52, z)))
		caps.append(Transform3D(Basis().scaled(Vector3(w * 0.52, h * 0.3, w * 0.52)), Vector3(x, h * 0.82, z)))
	_multimesh(holder, cone, Mats.flat(leaf.darkened(0.35), 0.85), trunks)
	_multimesh(holder, cone, Mats.flat(leaf, 0.8), crowns)
	_multimesh(holder, cone, Mats.flat(Color(0.95, 0.97, 1.0), 0.7), caps)


func _add_mountains(holder: Node3D, count: int) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.0
	mesh.bottom_radius = 1.0
	mesh.height = 1.0
	mesh.radial_segments = 6
	mesh.rings = 1
	var rock: Array = []
	var caps: Array = []
	for i in count:
		var x := _side_x(80.0, 210.0)
		var z := -_rng.randf_range(0.0, CHUNK_LEN * 1.6)
		var sc := _rng.randf_range(70.0, 160.0)
		var spin := Basis(Vector3.UP, _rng.randf_range(0.0, TAU))
		rock.append(Transform3D(spin.scaled(Vector3(sc * 0.8, sc * 0.85, sc * 0.8)), Vector3(x, -6.0, z)))
		caps.append(Transform3D(spin.scaled(Vector3(sc * 0.34, sc * 0.3, sc * 0.34)), Vector3(x, sc * 0.6, z)))
	_multimesh(holder, mesh, Mats.flat(Color(0.52, 0.56, 0.63), 0.95), rock)
	_multimesh(holder, mesh, Mats.flat(Color(0.97, 0.98, 1.0), 0.75), caps)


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
	var mmi := _multimesh(holder, mesh, mat, transforms, colors)
	# Tall blocks would otherwise throw giant shadows across the road and leave the
	# player car unreadable; skipping them also saves fill rate on low-end phones.
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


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
	var pine := bool(env_config.get("pine", false))
	var leaf: Mesh
	if pine:
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = 1.55
		cone.height = 3.4
		cone.radial_segments = 8
		cone.rings = 1
		leaf = cone
	else:
		var sphere := SphereMesh.new()
		sphere.radius = 1.0
		sphere.height = 2.0
		sphere.radial_segments = 10
		sphere.rings = 6
		leaf = sphere
	var base_leaf: Color = env_config.get("leaf", Color(0.2, 0.5, 0.22))
	var trunk_t: Array = []
	var leaf_t: Array = []
	var leaf_c: Array = []
	for i in count:
		var x := _side_x(7.5, 40.0)
		var z := -_rng.randf_range(0.0, CHUNK_LEN)
		var s := _rng.randf_range(0.8, 1.5)
		trunk_t.append(Transform3D(Basis().scaled(Vector3(s, s, s)), Vector3(x, 1.5 * s, z)))
		var lh := _rng.randf_range(1.5, 2.4) * s
		if pine:
			leaf_t.append(Transform3D(Basis().scaled(Vector3(s * 1.1, lh * 1.5, s * 1.1)), Vector3(x, 2.4 * s + lh * 0.7, z)))
		else:
			leaf_t.append(Transform3D(Basis().scaled(Vector3(1.5 * s, lh, 1.5 * s)), Vector3(x, 3.0 * s + lh * 0.4, z)))
		leaf_c.append(base_leaf.lightened(_rng.randf_range(-0.06, 0.12)))
	_multimesh(holder, trunk, Mats.flat(Color(0.32, 0.22, 0.14), 0.9), trunk_t)
	_multimesh(holder, leaf, Mats.flat(base_leaf, 0.85), leaf_t, leaf_c)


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
func reset_chunks() -> void:
	# Chunks only ever slide backwards, so a level restart must re-lay them around z=0.
	for i in chunks.size():
		var chunk: Node3D = chunks[i]
		chunk.position.z = -float(i - 1) * CHUNK_LEN
		_rebuild_props(chunk)


func update_for_car(car_z: float) -> void:
	for chunk in chunks:
		if chunk.position.z > car_z + CHUNK_LEN:
			chunk.position.z -= CHUNK_LEN * float(chunks.size())
			_rebuild_props(chunk)
