class_name WorldBuilder
extends Node3D
## Infinite three-lane road: recycling chunks + per-level environment (sky, light, props).

const CHUNK_LEN := 40.0
const CHUNK_COUNT := 9
const LANE_WIDTH := 3.0
const ROAD_WIDTH := 9.2

const CITY_BUILDINGS := ["building-a", "building-b", "building-c", "building-d", "building-e",
	"building-f", "building-g", "building-h", "building-i", "building-j", "building-k", "building-l",
	"building-m", "building-n", "building-skyscraper-a", "building-skyscraper-b",
	"building-skyscraper-c", "building-skyscraper-d", "building-skyscraper-e"]

const TREE_VARIANTS := ["tree_default", "tree_default_dark", "tree_detailed", "tree_fat", "tree_oak",
	"tree_simple", "tree_small", "tree_tall", "tree_thin", "tree_cone", "tree_blocks"]
const PINE_VARIANTS := ["tree_pineDefaultA", "tree_pineDefaultB", "tree_pineRoundA", "tree_pineRoundC",
	"tree_pineTallA", "tree_pineTallB", "tree_pineSmallA"]
const PALM_VARIANTS := ["tree_palm", "tree_palmTall", "tree_palmShort"]
const BUSH_VARIANTS := ["plant_bush", "plant_bushDetailed", "plant_bushLarge", "plant_bushSmall"]
const ROCK_VARIANTS := ["rock_largeA", "rock_largeB", "rock_largeC", "rock_largeD", "rock_smallA",
	"rock_smallB", "rock_smallC", "rock_tallA", "rock_tallB", "stone_largeA", "stone_smallA"]
const CLIFF_VARIANTS := ["cliff_large_rock", "cliff_rock"]
const COMMERCIAL_BUILDINGS := ["building-a", "building-b", "building-c", "building-d", "building-e",
	"building-f", "building-g", "building-h", "building-i", "building-j", "building-k", "building-l",
	"building-m", "building-n", "building-skyscraper-a", "building-skyscraper-b", "building-skyscraper-c",
	"building-skyscraper-d", "building-skyscraper-e", "low-detail-building-a", "low-detail-building-c",
	"low-detail-building-e", "low-detail-building-g", "low-detail-building-i", "low-detail-building-k",
	"low-detail-building-m"]
const HOUSE_BUILDINGS := ["building-type-a", "building-type-b", "building-type-c", "building-type-d",
	"building-type-e", "building-type-f", "building-type-g", "building-type-h", "building-type-i",
	"building-type-j", "building-type-k", "building-type-l", "building-type-m", "building-type-n",
	"building-type-o", "building-type-p"]
const WAREHOUSE_BUILDINGS := ["building-a", "building-c", "building-e", "building-g", "building-i",
	"building-k", "building-m", "building-o", "building-q", "building-s"]
const BOAT_MODELS := ["boat-speed-a", "boat-speed-b", "boat-speed-c", "boat-sail-a", "boat-row-small", "boat-house-a"]

const REGION_LEN := 900.0
const REGION_BLEND := 140.0
const REGION_CYCLE := ["city", "forest", "desert", "island", "mountains", "city_night", "snow", "highway",
                      "olivermath", "dunas", "paradiso"]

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
"hdri": "kloppenheim_06_puresky",
"props": {"building": 10, "lamp": 6, "tree": 7, "sign": 2, "hill": 2, "grass": 12, "flower": 4},
"buildings": "commercial",
"building_tint": Color(0.99, 0.99, 1.0),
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
"ground_tint": Color(1.04, 0.97, 0.84),
"fog": Color(0.9, 0.79, 0.62),
"fog_density": 0.0032,
"sun_color": Color(1.0, 0.9, 0.7),
"sun_energy": 1.3,
"sun_pitch": -34.0,
"sun_yaw": -55.0,
"ambient": 0.8,
"exposure": 1.0,
"hdri": "syferfontein_18d_clear_puresky",
"props": {"house": 4, "dune": 6, "rock": 7, "cactus": 5, "palm": 3, "hill": 3, "camp": 1},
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
"hdri": "kloofendal_48d_partly_cloudy",
"props": {"tree": 13, "pine": 4, "bush": 8, "rock": 4, "lamp": 2, "hill": 3, "camp": 1, "grass": 14, "flower": 6},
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
"hdri": "syferfontein_18d_clear_puresky",
"props": {"lamp": 8, "sign": 4, "tree": 6, "warehouse": 5, "hill": 2, "cone": 3},
"building_colors": [Color(0.5, 0.54, 0.62), Color(0.66, 0.6, 0.54)],
"emissive_buildings": false,
"leaf": Color(0.18, 0.4, 0.2),
"hill": Color(0.36, 0.42, 0.5),
"curb": Color(0.58, 0.6, 0.64),
},
"city_night": {
"sky_top": Color(0.03, 0.05, 0.13),
"sky_horizon": Color(0.15, 0.19, 0.38),
"ground": "concrete",
"fog": Color(0.10, 0.14, 0.30),
"fog_density": 0.0042,
"sun_color": Color(0.62, 0.74, 1.0),
"sun_energy": 1.05,
"sun_pitch": -50.0,
"sun_yaw": 40.0,
"ambient": 0.70,
"exposure": 1.30,
"hdri": "rogland_clear_night",
"props": {"building": 12, "lamp": 10, "sign": 2, "hill": 2, "grass": 8},
"buildings": "commercial",
"building_tint": Color(0.30, 0.36, 0.60),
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
"hdri": "kloppenheim_06_puresky",
"props": {"pine": 12, "tree": 4, "rock": 6, "bush": 4, "lamp": 3, "hill": 3},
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
"ground_tint": Color(1.0, 0.94, 0.82),
"fog": Color(0.68, 0.87, 0.93),
"fog_density": 0.0028,
"sun_color": Color(1.0, 0.97, 0.86),
"sun_energy": 1.3,
"sun_pitch": -56.0,
"sun_yaw": 24.0,
"ambient": 0.86,
"exposure": 1.0,
"hdri": "sunflowers_puresky",
"props": {"palm": 12, "rock": 4, "bush": 6, "hill": 2, "boat": 3, "grass": 8},
"ground_width": 34.0,
"ground_y": -0.22,
"building_colors": [Color(0.9, 0.85, 0.7)],
"emissive_buildings": false,
"leaf": Color(0.18, 0.5, 0.24),
"hill": Color(0.86, 0.78, 0.58),
"curb": Color(0.95, 0.9, 0.76),
"water": true,
},
"olivermath": {
"sky_top": Color(0.13, 0.38, 0.68),
"sky_horizon": Color(0.74, 0.87, 0.86),
"ground": "stk_grass",
"fog": Color(0.72, 0.85, 0.78),
"fog_density": 0.0048,
"sun_color": Color(1.0, 0.95, 0.82),
"sun_energy": 1.2,
"sun_pitch": -50.0,
"sun_yaw": 28.0,
"ambient": 0.76,
"exposure": 1.0,
"hdri": "kloofendal_48d_partly_cloudy",
"props": {"pine": 11, "house": 5, "rock": 5, "hill": 4, "grass": 12, "flower": 5, "sign": 2, "camp": 1},
"building_colors": [Color(0.62, 0.5, 0.4), Color(0.72, 0.66, 0.55)],
"emissive_buildings": false,
"leaf": Color(0.13, 0.34, 0.16),
"hill": Color(0.3, 0.4, 0.32),
"curb": Color(0.55, 0.55, 0.52),
},
"dunas": {
"sky_top": Color(0.14, 0.42, 0.76),
"sky_horizon": Color(0.95, 0.83, 0.63),
"ground": "stk_sand",
"fog": Color(0.92, 0.81, 0.64),
"fog_density": 0.0030,
"sun_color": Color(1.0, 0.91, 0.72),
"sun_energy": 1.32,
"sun_pitch": -32.0,
"sun_yaw": -48.0,
"ambient": 0.82,
"exposure": 1.0,
"hdri": "syferfontein_18d_clear_puresky",
"props": {"dune": 9, "rock": 6, "palm": 3, "cactus": 4, "hill": 3, "camp": 1},
"building_colors": [Color(0.86, 0.74, 0.53)],
"emissive_buildings": false,
"leaf": Color(0.26, 0.44, 0.24),
"hill": Color(0.78, 0.62, 0.44),
"curb": Color(0.84, 0.72, 0.52),
},
"paradiso": {
"sky_top": Color(0.08, 0.44, 0.74),
"sky_horizon": Color(0.66, 0.89, 0.95),
"ground": "stk_beach",
"fog": Color(0.7, 0.88, 0.94),
"fog_density": 0.0026,
"sun_color": Color(1.0, 0.97, 0.87),
"sun_energy": 1.32,
"sun_pitch": -58.0,
"sun_yaw": 20.0,
"ambient": 0.88,
"exposure": 1.0,
"hdri": "sunflowers_puresky",
"props": {"palm": 14, "rock": 4, "bush": 6, "boat": 3, "grass": 8, "hill": 2},
"building_colors": [Color(0.92, 0.87, 0.72)],
"emissive_buildings": false,
"leaf": Color(0.16, 0.5, 0.26),
"hill": Color(0.88, 0.8, 0.6),
"curb": Color(0.96, 0.92, 0.78),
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
"hdri": "kloppenheim_06_puresky",
"props": {"pine": 12, "rock": 8, "cliff": 4, "hill": 6, "bush": 3},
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
var region_ring: Array = []
var open_world := true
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
	region_ring = _build_ring(env_id)
	env_config = ENVIRONMENTS[env_id]
	_apply_env_values(env_config)
	for chunk in chunks:
		_rebuild_props(chunk)


func _build_ring(start: String) -> Array:
	var ring: Array = [start]
	for id in REGION_CYCLE:
		if id != start and ENVIRONMENTS.has(id):
			ring.append(id)
	return ring


func _region_index_at(distance: float) -> int:
	if region_ring.is_empty():
		return 0
	return int(maxf(distance, 0.0) / REGION_LEN) % region_ring.size()


func _region_id_at(distance: float) -> String:
	return String(region_ring[_region_index_at(distance)])


## Sky, fog and sun for the region under the car, cross-fading into the next
## region so the open world changes scenery without a visible seam.
func _region_mix(distance: float) -> Dictionary:
	if not open_world or region_ring.size() < 2:
		return ENVIRONMENTS[env_id]
	var idx := _region_index_at(distance)
	var nxt := (idx + 1) % region_ring.size()
	var local := fmod(maxf(distance, 0.0), REGION_LEN)
	var t := clampf((local - (REGION_LEN - REGION_BLEND)) / REGION_BLEND, 0.0, 1.0)
	var a: Dictionary = ENVIRONMENTS[String(region_ring[idx])]
	if t <= 0.0:
		return a
	return _blend_env(a, ENVIRONMENTS[String(region_ring[nxt])], t)


func _blend_env(a: Dictionary, b: Dictionary, t: float) -> Dictionary:
	var out := a.duplicate(true)
	for k in ["sky_top", "sky_horizon", "fog", "sun_color", "leaf", "hill", "curb"]:
		if a.has(k) and b.has(k):
			out[k] = (a[k] as Color).lerp(b[k] as Color, t)
	for k in ["fog_density", "sun_energy", "ambient", "exposure", "sun_pitch", "sun_yaw"]:
		if a.has(k) and b.has(k):
			out[k] = lerpf(float(a[k]), float(b[k]), t)
	var dom: Dictionary = b if t >= 0.5 else a
	for k in ["ground", "props", "buildings", "emissive_buildings", "building_colors", "pine", "water", "ground_width", "ground_y"]:
		out[k] = dom.get(k, a.get(k))
	return out


func _apply_env_values(cfg: Dictionary) -> void:
	var env := world_environment.environment
	var hdri_name := String(cfg.get("hdri", ""))
	if hdri_name != "":
		var sky := Mats.sky(hdri_name)
		if sky != null:
			env.sky = sky
			env.background_energy_multiplier = float(cfg.get("sky_energy", 1.0))
	if env.sky != null and env.sky.sky_material is ProceduralSkyMaterial:
		var sky_mat: ProceduralSkyMaterial = env.sky.sky_material
		sky_mat.sky_top_color = cfg["sky_top"]
		sky_mat.sky_horizon_color = cfg["sky_horizon"]
		sky_mat.ground_horizon_color = cfg["sky_horizon"]
		sky_mat.ground_bottom_color = (cfg["sky_top"] as Color).darkened(0.35)
		sky_mat.sun_angle_max = 12.0
		sky_mat.sun_curve = 0.12
	env.ambient_light_sky_contribution = 1.0
	env.ambient_light_energy = float(cfg.get("ambient", 0.78))
	env.tonemap_exposure = float(cfg.get("exposure", 0.82))
	env.fog_light_color = cfg["fog"]
	env.fog_density = float(cfg.get("fog_density", 0.0022))
	# Keep the photographed sky crisp instead of washing it out with distance fog.
	env.fog_sky_affect = 0.0
	sun.light_color = cfg["sun_color"]
	sun.light_energy = float(cfg.get("sun_energy", 1.2))
	sun.rotation_degrees = Vector3(float(cfg.get("sun_pitch", -44.0)), float(cfg.get("sun_yaw", 38.0)), 0.0)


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


func _env_for_chunk(chunk: Node3D) -> Dictionary:
	if not open_world or region_ring.is_empty():
		return env_config
	return ENVIRONMENTS[_region_id_at(-chunk.position.z)]


func _rebuild_props(chunk: Node3D) -> void:
	var cfg := _env_for_chunk(chunk)
	chunk.set_meta("env", cfg)
	var ground := chunk.get_meta("ground") as MeshInstance3D
	ground.material_override = Mats.ground(String(cfg.get("ground", "concrete")), cfg.get("ground_tint", Color.WHITE))
	var ground_box := ground.mesh as BoxMesh
	if ground_box != null:
		ground_box.size.x = float(cfg.get("ground_width", 150.0))
	ground.position.y = float(cfg.get("ground_y", -0.55))
	var curb := chunk.get_meta("curb_mmi", null) as MultiMeshInstance3D
	if curb != null:
		curb.material_override = Mats.flat(cfg.get("curb", Color(0.62, 0.63, 0.66)), 0.85)
	var holder := chunk.get_meta("props") as Node3D
	for child in holder.get_children():
		holder.remove_child(child)
		child.queue_free()

	var water := chunk.get_node_or_null("Water") as MeshInstance3D
	if water != null:
		water.visible = bool(cfg.get("water", false))
		water.material_override = Mats.water()

	var props: Dictionary = cfg.get("props", {})
	for kind in props:
		var count := int(props[kind])
		if count <= 0:
			continue
		_add_prop_group(holder, String(kind), count, cfg)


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


func _add_hills(holder: Node3D, count: int, cfg: Dictionary) -> void:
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
		var sc := _rng.randf_range(40.0, 95.0)
		var basis := Basis(Vector3.UP, _rng.randf_range(0.0, TAU)).scaled(Vector3(sc * 0.9, sc * 0.55, sc * 0.9))
		t.append(Transform3D(basis, Vector3(x, -2.0, z)))
	_multimesh(holder, mesh, Mats.flat(cfg.get("hill", Color(0.4, 0.45, 0.5)), 0.98), t)


func _add_prop_group(holder: Node3D, kind: String, count: int, cfg: Dictionary) -> void:
	match kind:
		"building":
			_add_buildings(holder, count, cfg)
		"warehouse":
			_add_warehouses(holder, count, cfg)
		"house":
			_add_houses(holder, count, cfg)
		"lamp":
			_add_lamps(holder, count, cfg)
		"tree":
			_add_trees(holder, count, cfg)
		"pine":
			_add_pines(holder, count, cfg)
		"palm":
			_add_palms(holder, count, cfg)
		"bush":
			_add_bushes(holder, count, cfg)
		"rock":
			_add_rocks(holder, count, cfg)
		"cliff":
			_add_cliffs(holder, count, cfg)
		"dune":
			_add_dunes(holder, count, cfg)
		"cactus":
			_add_cacti(holder, count, cfg)
		"sign":
			_add_signs(holder, count, cfg)
		"hill":
			_add_hills(holder, count, cfg)
		"mountain":
			_add_mountains(holder, count, cfg)
		"grass":
			_add_grass(holder, count, cfg)
		"flower":
			_add_flowers(holder, count, cfg)
		"camp":
			_add_camp(holder, count, cfg)
		"boat":
			_add_boats(holder, count, cfg)
		"cone":
			_add_cones(holder, count, cfg)


func _add_buildings(holder: Node3D, count: int, cfg: Dictionary) -> void:
	var ids: Array = COMMERCIAL_BUILDINGS
	if String(cfg.get("buildings", "commercial")) == "suburban":
		ids = HOUSE_BUILDINGS
	var tint: Color = cfg.get("building_tint", Color.WHITE)
	for i in count:
		var id := ModelKit.pick(ids, _rng)
		var x := _side_x(32.0, 96.0)
		var z := -_rng.randf_range(0.0, CHUNK_LEN)
		var h := _rng.randf_range(12.0, 44.0)
		var yaw := _rng.randf_range(-14.0, 14.0) + (180.0 if x > 0.0 else 0.0)
		var node := ModelKit.spawn(holder, "commercial", id, Vector3(x, -0.45, z), yaw, h)
		ModelKit.tint(node, tint)
		_no_shadow(node)


func _add_warehouses(holder: Node3D, count: int, cfg: Dictionary) -> void:
	for i in count:
		var id := ModelKit.pick(WAREHOUSE_BUILDINGS, _rng)
		var x := _side_x(24.0, 70.0)
		var z := -_rng.randf_range(0.0, CHUNK_LEN)
		var h := _rng.randf_range(8.0, 18.0)
		var yaw := _rng.randf_range(-10.0, 10.0) + (180.0 if x > 0.0 else 0.0)
		var node := ModelKit.spawn(holder, "industrial", id, Vector3(x, -0.45, z), yaw, h)
		ModelKit.tint(node, cfg.get("building_tint", Color.WHITE))
		_no_shadow(node)


func _add_houses(holder: Node3D, count: int, cfg: Dictionary) -> void:
	for i in count:
		var id := ModelKit.pick(HOUSE_BUILDINGS, _rng)
		var x := _side_x(20.0, 60.0)
		var z := -_rng.randf_range(0.0, CHUNK_LEN)
		var h := _rng.randf_range(5.0, 9.5)
		var yaw := _rng.randf_range(-18.0, 18.0) + (180.0 if x > 0.0 else 0.0)
		var node := ModelKit.spawn(holder, "suburban", id, Vector3(x, -0.45, z), yaw, h)
		ModelKit.tint(node, cfg.get("building_tint", Color.WHITE))
		_no_shadow(node)


func _add_lamps(holder: Node3D, count: int, cfg: Dictionary) -> void:
	var glow := BoxMesh.new()
	glow.size = Vector3(0.66, 0.16, 0.32)
	var glow_t: Array = []
	for i in count:
		var x := _side_x(6.4, 7.2)
		var z := -_rng.randf_range(0.0, CHUNK_LEN)
		var yaw := -90.0 if x > 0.0 else 90.0
		_no_shadow(ModelKit.spawn(holder, "roads", "light-square", Vector3(x, -0.05, z), yaw, 6.6))
		var dir := -1.0 if x > 0.0 else 1.0
		glow_t.append(Transform3D(Basis(), Vector3(x + dir * 0.62, 6.28, z)))
	_multimesh(holder, glow, Mats.emissive(Color(1.0, 0.92, 0.7), 1.6), glow_t)


func _add_signs(holder: Node3D, count: int, cfg: Dictionary) -> void:
	for i in count:
		var x := _side_x(7.2, 8.4)
		var z := -_rng.randf_range(0.0, CHUNK_LEN)
		_no_shadow(ModelKit.spawn(holder, "roads", "sign-highway", Vector3(x, -0.05, z), 0.0, 3.4))


func _add_cones(holder: Node3D, count: int, cfg: Dictionary) -> void:
	for i in count:
		var x := _side_x(5.4, 6.6)
		var z := -_rng.randf_range(0.0, CHUNK_LEN)
		if _rng.randf() < 0.6:
			_no_shadow(ModelKit.spawn(holder, "roads", "construction-cone", Vector3(x, -0.05, z), 0.0, 0.9))
		else:
			_no_shadow(ModelKit.spawn(holder, "roads", "construction-barrier", Vector3(x, -0.05, z), 90.0, 1.1))


func _add_trees(holder: Node3D, count: int, cfg: Dictionary) -> void:
	var leaf: Color = cfg.get("leaf", Color(0.2, 0.45, 0.2))
	for i in count:
		var id := ModelKit.pick(TREE_VARIANTS, _rng)
		var x := _side_x(7.6, 44.0)
		var z := -_rng.randf_range(0.0, CHUNK_LEN)
		var h := _rng.randf_range(5.0, 11.0)
		var tree := ModelKit.spawn(holder, "nature", id, Vector3(x, -0.1, z), _rng.randf_range(0.0, 360.0), h)
		if tree == null:
			continue
		ModelKit.recolor(tree, "leaf", leaf)
		ModelKit.recolor(tree, "wood", Color(0.34, 0.22, 0.13))


func _add_pines(holder: Node3D, count: int, cfg: Dictionary) -> void:
	var leaf: Color = (cfg.get("leaf", Color(0.16, 0.4, 0.2)) as Color).darkened(0.12)
	for i in count:
		var id := ModelKit.pick(PINE_VARIANTS, _rng)
		var x := _side_x(9.0, 52.0)
		var z := -_rng.randf_range(0.0, CHUNK_LEN)
		var h := _rng.randf_range(7.0, 14.5)
		var tree := ModelKit.spawn(holder, "nature", id, Vector3(x, -0.1, z), _rng.randf_range(0.0, 360.0), h)
		if tree == null:
			continue
		ModelKit.recolor(tree, "leaf", leaf)
		ModelKit.recolor(tree, "wood", Color(0.3, 0.2, 0.12))


func _add_palms(holder: Node3D, count: int, cfg: Dictionary) -> void:
	for i in count:
		var id := ModelKit.pick(PALM_VARIANTS, _rng)
		var x := _side_x(8.4, 30.0)
		var z := -_rng.randf_range(0.0, CHUNK_LEN)
		var h := _rng.randf_range(6.0, 11.5)
		var tree := ModelKit.spawn(holder, "nature", id, Vector3(x, -0.1, z), _rng.randf_range(0.0, 360.0), h)
		if tree == null:
			continue
		ModelKit.recolor(tree, "leaf", Color(0.2, 0.52, 0.24))
		ModelKit.recolor(tree, "wood", Color(0.45, 0.34, 0.2))


func _add_bushes(holder: Node3D, count: int, cfg: Dictionary) -> void:
	var leaf: Color = cfg.get("leaf", Color(0.25, 0.5, 0.25))
	for i in count:
		var id := ModelKit.pick(BUSH_VARIANTS, _rng)
		var x := _side_x(6.2, 24.0)
		var z := -_rng.randf_range(0.0, CHUNK_LEN)
		var h := _rng.randf_range(0.6, 1.8)
		var bush := ModelKit.spawn(holder, "nature", id, Vector3(x, -0.05, z), _rng.randf_range(0.0, 360.0), h)
		ModelKit.recolor(bush, "leaf", leaf)


func _add_rocks(holder: Node3D, count: int, cfg: Dictionary) -> void:
	for i in count:
		var id := ModelKit.pick(ROCK_VARIANTS, _rng)
		var x := _side_x(8.5, 36.0)
		var z := -_rng.randf_range(0.0, CHUNK_LEN)
		var h := _rng.randf_range(0.8, 3.4)
		ModelKit.spawn(holder, "nature", id, Vector3(x, -0.15, z), _rng.randf_range(0.0, 360.0), h)


func _add_cliffs(holder: Node3D, count: int, cfg: Dictionary) -> void:
	for i in count:
		var id := ModelKit.pick(CLIFF_VARIANTS, _rng)
		var x := _side_x(46.0, 120.0)
		var z := -_rng.randf_range(0.0, CHUNK_LEN * 1.2)
		var h := _rng.randf_range(9.0, 26.0)
		_no_shadow(ModelKit.spawn(holder, "nature", id, Vector3(x, -2.0, z), _rng.randf_range(0.0, 360.0), h))


func _add_mountains(holder: Node3D, count: int, cfg: Dictionary) -> void:
	for i in count:
		var id := ModelKit.pick(CLIFF_VARIANTS, _rng)
		var x := _side_x(95.0, 240.0)
		var z := -_rng.randf_range(0.0, CHUNK_LEN * 1.6)
		var h := _rng.randf_range(45.0, 95.0)
		_no_shadow(ModelKit.spawn(holder, "nature", id, Vector3(x, -6.0, z), _rng.randf_range(0.0, 360.0), h))


func _add_dunes(holder: Node3D, count: int, cfg: Dictionary) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 1.0
	mesh.radial_segments = 12
	mesh.rings = 6
	var t: Array = []
	for i in count:
		var x := _side_x(18.0, 70.0)
		var z := -_rng.randf_range(0.0, CHUNK_LEN)
		var sc := _rng.randf_range(6.0, 16.0)
		var basis := Basis().scaled(Vector3(sc, sc * 0.35, sc * 0.8))
		t.append(Transform3D(basis, Vector3(x, -1.0, z)))
	_multimesh(holder, mesh, Mats.ground(String(cfg.get("ground", "sand")), cfg.get("ground_tint", Color.WHITE)), t)


func _add_cacti(holder: Node3D, count: int, cfg: Dictionary) -> void:
	for i in count:
		var id := "cactus_tall" if _rng.randf() < 0.5 else "cactus_short"
		var x := _side_x(9.0, 30.0)
		var z := -_rng.randf_range(0.0, CHUNK_LEN)
		var h := _rng.randf_range(1.8, 3.6)
		var cac := ModelKit.spawn(holder, "nature", id, Vector3(x, -0.1, z), _rng.randf_range(0.0, 360.0), h)
		ModelKit.recolor(cac, "leaf", Color(0.18, 0.55, 0.24))


func _add_grass(holder: Node3D, count: int, cfg: Dictionary) -> void:
	var entry := ModelKit.mesh_entry("nature", "grass")
	var mesh: Mesh = entry.get("mesh")
	if mesh == null:
		return
	var xf: Transform3D = entry.get("xform", Transform3D.IDENTITY)
	var t: Array = []
	for i in count:
		var x := _side_x(5.2, 30.0)
		var z := -_rng.randf_range(0.0, CHUNK_LEN)
		var sc := _rng.randf_range(0.8, 1.8)
		var basis := Basis(Vector3.UP, _rng.randf_range(0.0, TAU)).scaled(Vector3(sc, sc, sc))
		t.append(Transform3D(basis, Vector3(x, -0.1, z)) * xf)
	_multimesh(holder, mesh, null, t)


func _add_flowers(holder: Node3D, count: int, cfg: Dictionary) -> void:
	var ids := ["flower_redA", "flower_purpleA", "flower_yellowA"]
	var per := maxi(count / ids.size(), 1)
	for id in ids:
		var entry := ModelKit.mesh_entry("nature", String(id))
		var mesh: Mesh = entry.get("mesh")
		if mesh == null:
			continue
		var xf: Transform3D = entry.get("xform", Transform3D.IDENTITY)
		var t: Array = []
		for i in per:
			var x := _side_x(5.0, 20.0)
			var z := -_rng.randf_range(0.0, CHUNK_LEN)
			var sc := _rng.randf_range(0.9, 1.7)
			var basis := Basis(Vector3.UP, _rng.randf_range(0.0, TAU)).scaled(Vector3(sc, sc, sc))
			t.append(Transform3D(basis, Vector3(x, -0.08, z)) * xf)
		_multimesh(holder, mesh, null, t)


func _add_camp(holder: Node3D, count: int, cfg: Dictionary) -> void:
	for i in count:
		var x := _side_x(14.0, 26.0)
		var z := -_rng.randf_range(0.0, CHUNK_LEN)
		ModelKit.spawn(holder, "nature", "tent_detailedOpen", Vector3(x, -0.05, z), _rng.randf_range(0.0, 360.0), 2.6)
		ModelKit.spawn(holder, "nature", "campfire_logs", Vector3(x + 2.8, -0.05, z + 1.2), _rng.randf_range(0.0, 360.0), 0.5)
		ModelKit.spawn(holder, "nature", "log", Vector3(x - 2.6, -0.05, z - 1.4), _rng.randf_range(0.0, 360.0), 0.6)


func _add_boats(holder: Node3D, count: int, cfg: Dictionary) -> void:
	for i in count:
		var id := ModelKit.pick(BOAT_MODELS, _rng)
		var x := _side_x(20.0, 48.0)
		var z := -_rng.randf_range(0.0, CHUNK_LEN)
		_no_shadow(ModelKit.spawn(holder, "water", id, Vector3(x, -0.16, z), _rng.randf_range(0.0, 360.0), 2.2))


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


# ------------------------------------------------------------------ recycling
func reset_chunks() -> void:
	# Chunks only ever slide backwards, so a level restart must re-lay them around z=0.
	for i in chunks.size():
		var chunk: Node3D = chunks[i]
		chunk.position.z = -float(i - 1) * CHUNK_LEN
		_rebuild_props(chunk)


func update_for_car(car_z: float) -> void:
	if open_world and region_ring.size() > 1:
		_apply_env_values(_region_mix(-car_z))
	for chunk in chunks:
		if chunk.position.z > car_z + CHUNK_LEN:
			chunk.position.z -= CHUNK_LEN * float(chunks.size())
			_rebuild_props(chunk)


func _no_shadow(node: Node3D) -> void:
	if node == null:
		return
	for c in node.find_children("*", "MeshInstance3D", true, false):
		(c as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
