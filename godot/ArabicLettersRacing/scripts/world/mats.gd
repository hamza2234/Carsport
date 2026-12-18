class_name Mats
extends RefCounted
## Cached material + texture factory. Everything is generated from the shipped assets.

static var _cache: Dictionary = {}


static func tex(name: String) -> Texture2D:
	var key := "tex:" + name
	if _cache.has(key):
		return _cache[key]
	var t: Texture2D = null
	var path := "res://assets/textures/%s.png" % name
	if ResourceLoader.exists(path):
		t = load(path)
	_cache[key] = t
	return t


static func _std(params: Dictionary) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	for k in params:
		m.set(String(k), params[k])
	return m


static func _cached(key: String, builder: Callable) -> Material:
	if _cache.has(key):
		return _cache[key]
	var m: Material = builder.call()
	_cache[key] = m
	return m


static func car_paint(color: Color) -> StandardMaterial3D:
	return _cached("paint:" + color.to_html(), func() -> StandardMaterial3D:
		return _std({
			"albedo_color": color,
			"metallic": 0.75,
			"roughness": 0.22,
			"clearcoat_enabled": true,
			"clearcoat": 0.9,
			"clearcoat_roughness": 0.08,
			"rim_enabled": true,
			"rim": 0.25,
			"rim_tint": 0.6,
		})) as StandardMaterial3D


static func glass() -> StandardMaterial3D:
	return _cached("glass", func() -> StandardMaterial3D:
		return _std({
			"albedo_color": Color(0.06, 0.09, 0.13, 1.0),
			"metallic": 0.9,
			"roughness": 0.08,
			"shading_mode": BaseMaterial3D.SHADING_MODE_PER_PIXEL,
		})) as StandardMaterial3D


static func tire() -> StandardMaterial3D:
	return _cached("tire", func() -> StandardMaterial3D:
		return _std({"albedo_color": Color(0.07, 0.07, 0.08), "roughness": 0.95})) as StandardMaterial3D


static func chrome() -> StandardMaterial3D:
	return _cached("chrome", func() -> StandardMaterial3D:
		return _std({"albedo_color": Color(0.85, 0.87, 0.9), "metallic": 1.0, "roughness": 0.15})) as StandardMaterial3D


static func rim() -> StandardMaterial3D:
	return _cached("rim", func() -> StandardMaterial3D:
		return _std({"albedo_color": Color(0.34, 0.36, 0.40), "metallic": 0.85, "roughness": 0.38})) as StandardMaterial3D


static func emissive(color: Color, energy: float = 2.0) -> StandardMaterial3D:
	return _cached("emit:%s:%.2f" % [color.to_html(), energy], func() -> StandardMaterial3D:
		return _std({
			"albedo_color": color,
			"emission_enabled": true,
			"emission": color,
			"emission_energy_multiplier": energy,
			"shading_mode": BaseMaterial3D.SHADING_MODE_UNSHADED,
		})) as StandardMaterial3D


## Photoscanned CC0 material from Poly Haven: albedo + normal + roughness maps.
static func pbr(folder: String, tiles_x: float, tiles_y: float, tint: Color = Color.WHITE) -> StandardMaterial3D:
	var key := "pbr:%s:%.2f:%.2f:%s" % [folder, tiles_x, tiles_y, tint.to_html()]
	return _cached(key, func() -> StandardMaterial3D:
		var m := StandardMaterial3D.new()
		var base := "res://assets/textures/pbr/%s/" % folder
		if ResourceLoader.exists(base + "albedo.jpg"):
			m.albedo_texture = load(base + "albedo.jpg")
		if ResourceLoader.exists(base + "normal.jpg"):
			m.normal_enabled = true
			m.normal_texture = load(base + "normal.jpg")
		if ResourceLoader.exists(base + "rough.jpg"):
			m.roughness_texture = load(base + "rough.jpg")
			m.roughness = 1.0
		m.albedo_color = tint
		m.uv1_scale = Vector3(tiles_x, tiles_y, 1.0)
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		return m) as StandardMaterial3D


static func road() -> StandardMaterial3D:
	return pbr("asphalt_02", 3.0, 13.0, Color(0.88, 0.88, 0.92))


static func ground(kind: String, tint: Color = Color.WHITE) -> StandardMaterial3D:
	match kind:
		"sand":
			return pbr("aerial_sand", 20.0, 6.0, tint)
		"grass":
			return pbr("aerial_grass_rock", 20.0, 6.0, tint)
		"snow":
			return pbr("snow_02", 16.0, 5.0, tint)
		"rock":
			return pbr("aerial_rocks_02", 10.0, 4.0, tint)
		"stk_grass":
			return stk_tex("grass3", 26.0, 8.0, tint)
		"stk_meadow":
			return stk_tex("grass_dark", 24.0, 7.0, tint)
		"stk_sand":
			return stk_tex("sand2", 22.0, 7.0, tint)
		"stk_beach":
			return stk_tex("sandgrass", 20.0, 6.0, tint)
		"stk_rock":
			return stk_tex("rock_brown", 14.0, 5.0, tint)
		"stk_cliff":
			return stk_tex("rock_grey", 12.0, 4.0, tint)
		"stk_paving":
			return stk_tex("Paving_stones_2", 18.0, 6.0, tint)
		_:
			return pbr("brushed_concrete", 12.0, 4.0, tint)


## SuperTuxKart track textures are albedo only (CC BY-SA 3.0), so they get a
## matte material instead of the Poly Haven albedo/normal/rough set.
static func stk_tex(file: String, tiles_x: float, tiles_y: float, tint: Color = Color.WHITE) -> StandardMaterial3D:
	var key := "stk:%s:%.2f:%.2f:%s" % [file, tiles_x, tiles_y, tint.to_html()]
	return _cached(key, func() -> Material:
		var m := StandardMaterial3D.new()
		m.albedo_texture = stk_image(file)
		m.albedo_color = tint
		m.roughness = 0.94
		m.metallic = 0.0
		m.uv1_scale = Vector3(tiles_x, tiles_y, 1.0)
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		return m)


static func stk_image(file: String) -> Texture2D:
	var key := "stk_img:" + file
	if _cache.has(key):
		return _cache[key]
	var t: Texture2D = null
	for ext in ["jpg", "png"]:
		var path := "res://assets/textures/stk/%s.%s" % [file, ext]
		if ResourceLoader.exists(path):
			t = load(path)
			break
	_cache[key] = t
	return t


static func concrete() -> StandardMaterial3D:
	return pbr("brushed_concrete", 1.0, 9.0)


## Real sky from a Poly Haven HDRI (CC0), cached per region.
static func hdri(name: String) -> Texture2D:
	var key := "hdri:" + name
	if _cache.has(key):
		return _cache[key]
	var t: Texture2D = null
	var path := "res://assets/hdri/%s.hdr" % name
	if ResourceLoader.exists(path):
		t = load(path)
	_cache[key] = t
	return t


static func sky(name: String) -> Sky:
	var key := "sky:" + name
	if _cache.has(key):
		return _cache[key]
	var tex := hdri(name)
	var sky := Sky.new()
	sky.radiance_size = Sky.RADIANCE_SIZE_256
	sky.process_mode = Sky.PROCESS_MODE_QUALITY
	if tex != null:
		var mat := PanoramaSkyMaterial.new()
		mat.panorama = tex
		mat.energy_multiplier = 1.0
		sky.sky_material = mat
	_cache[key] = sky
	return sky


static func metal_rail() -> StandardMaterial3D:
	return _cached("rail", func() -> StandardMaterial3D:
		return _std({"albedo_color": Color(0.72, 0.75, 0.8), "metallic": 0.9, "roughness": 0.35})) as StandardMaterial3D


static func building(albedo: Color, emission: bool = false) -> StandardMaterial3D:
	return _cached("building:%s:%s" % [albedo.to_html(), str(emission)], func() -> StandardMaterial3D:
		var m := _std({
			"albedo_color": albedo,
			"albedo_texture": tex("facade" if emission else "facade_day"),
			"uv1_triplanar": true,
			"uv1_scale": Vector3(1.1, 1.1, 1.1),
			"roughness": 0.8,
			"metallic": 0.1,
		})
		if emission:
			m.set("emission_enabled", true)
			m.set("emission", Color(1.0, 0.72, 0.36))
			m.set("emission_texture", tex("facade_emit"))
			m.set("emission_energy_multiplier", 0.8)
		return m) as StandardMaterial3D


static func flat(color: Color, roughness: float = 0.8, metallic: float = 0.0) -> StandardMaterial3D:
	return _cached("flat:%s:%.2f:%.2f" % [color.to_html(), roughness, metallic], func() -> StandardMaterial3D:
		return _std({"albedo_color": color, "roughness": roughness, "metallic": metallic})) as StandardMaterial3D


static func water() -> StandardMaterial3D:
	return _cached("water", func() -> StandardMaterial3D:
		return _std({
			"albedo_color": Color(0.05, 0.33, 0.55, 1.0),
			"roughness": 0.28,
			"metallic": 0.12,
		})) as StandardMaterial3D


static func energy_panel(color: Color) -> StandardMaterial3D:
	return _cached("panel:" + color.to_html(), func() -> StandardMaterial3D:
		return _std({
			"albedo_color": Color(color.r, color.g, color.b, 0.16),
			"emission_enabled": true,
			"emission": color,
			"emission_energy_multiplier": 1.4,
			"transparency": BaseMaterial3D.TRANSPARENCY_ALPHA,
			"shading_mode": BaseMaterial3D.SHADING_MODE_UNSHADED,
			"cull_mode": BaseMaterial3D.CULL_DISABLED,
			"blend_mode": BaseMaterial3D.BLEND_MODE_ADD,
		})) as StandardMaterial3D


## Bright opaque board for the question gates: saturated kid colour, a little
## glow so it reads at distance, and no metallic sheen.
static func board(color: Color) -> StandardMaterial3D:
	return _cached("board:" + color.to_html(), func() -> StandardMaterial3D:
		return _std({
			"albedo_color": color,
			"roughness": 0.55,
			"metallic": 0.0,
			"emission_enabled": true,
			"emission": color,
			"emission_energy_multiplier": 0.35,
			"shading_mode": BaseMaterial3D.SHADING_MODE_UNSHADED,
		})) as StandardMaterial3D


static func frame(color: Color) -> StandardMaterial3D:
	return _cached("frame:" + color.to_html(), func() -> StandardMaterial3D:
		return _std({
			"albedo_color": color,
			"metallic": 0.6,
			"roughness": 0.3,
			"emission_enabled": true,
			"emission": color,
			"emission_energy_multiplier": 0.6,
		})) as StandardMaterial3D
