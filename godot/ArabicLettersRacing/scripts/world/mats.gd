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


static func road() -> StandardMaterial3D:
	return _cached("road", func() -> StandardMaterial3D:
		return _std({
			"albedo_texture": tex("road"),
			"albedo_color": Color(1.28, 1.28, 1.32),
			"uv1_scale": Vector3(1.0, 3.4, 1.0),
			"roughness": 0.78,
			"metallic": 0.0,
			"texture_filter": BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC,
		})) as StandardMaterial3D


static func ground(kind: String, tint: Color = Color(1.25, 1.25, 1.25)) -> StandardMaterial3D:
	return _cached("ground:%s:%s" % [kind, tint.to_html()], func() -> StandardMaterial3D:
		var t := tex(kind)
		return _std({
			"albedo_texture": t,
			"albedo_color": tint,
			"uv1_scale": Vector3(18.0, 18.0, 1.0),
			"roughness": 1.0,
		})) as StandardMaterial3D


static func concrete() -> StandardMaterial3D:
	return _cached("concrete", func() -> StandardMaterial3D:
		return _std({
			"albedo_texture": tex("concrete"),
			"uv1_scale": Vector3(1.0, 8.0, 1.0),
			"roughness": 0.9,
		})) as StandardMaterial3D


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
