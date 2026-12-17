class_name ModelKit
extends RefCounted
## Loads and spawns the bundled CC0 (Kenney) GLB models.
## Scenes are cached so repeated spawns only pay the instantiation cost.

const DIRS := {
	"cars": "res://assets/models/cars/",
	"city": "res://assets/models/city/",
	"race": "res://assets/models/race/",
	"nature": "res://assets/models/nature/",
}

static var _cache: Dictionary = {}
static var _mat_cache: Dictionary = {}


static func scene(kind: String, id: String) -> PackedScene:
	var key := kind + "/" + id
	if _cache.has(key):
		return _cache[key]
	var path: String = String(DIRS.get(kind, "")) + id + ".glb"
	var packed: PackedScene = load(path) if ResourceLoader.exists(path) else null
	_cache[key] = packed
	return packed


static func spawn(parent: Node, kind: String, id: String, pos: Vector3, yaw_deg: float = 0.0,
		target_height: float = 0.0) -> Node3D:
	var packed := scene(kind, id)
	if packed == null:
		return null
	var node: Node3D = packed.instantiate()
	tune_materials(node)
	if target_height > 0.0:
		var h := height_of(node)
		if h > 0.001:
			node.scale = Vector3.ONE * (target_height / h)
	node.position = pos
	node.rotation_degrees.y = yaw_deg
	parent.add_child(node)
	return node


## Kenney exports untextured props with metallic = 1, which renders like plastic
## chrome under our sky light. Matte them out once per source material.
static func tune_materials(node: Node3D) -> void:
	for c in node.find_children("*", "MeshInstance3D", true, false):
		var mi := c as MeshInstance3D
		if mi.mesh == null:
			continue
		for i in mi.mesh.get_surface_count():
			var mat := mi.get_active_material(i)
			if not (mat is BaseMaterial3D):
				continue
			var bm := mat as BaseMaterial3D
			if bm.albedo_texture != null:
				continue
			if not _mat_cache.has(bm):
				var copy: BaseMaterial3D = bm.duplicate()
				copy.metallic = 0.0
				copy.roughness = 0.88
				_mat_cache[bm] = copy
			mi.set_surface_override_material(i, _mat_cache[bm])


## Replaces every material whose name contains `match_name` with a flat colour.
## Used to give the Kenney foliage a natural green instead of its teal palette.
static func recolor(node: Node3D, match_name: String, color: Color) -> void:
	if node == null:
		return
	var key := match_name + ":" + color.to_html()
	for c in node.find_children("*", "MeshInstance3D", true, false):
		var mi := c as MeshInstance3D
		if mi.mesh == null:
			continue
		for i in mi.mesh.get_surface_count():
			var mat := mi.get_active_material(i)
			if not (mat is BaseMaterial3D):
				continue
			var bm := mat as BaseMaterial3D
			if not bm.resource_name.to_lower().contains(match_name):
				continue
			if not _mat_cache.has(key):
				var copy: BaseMaterial3D = bm.duplicate()
				copy.albedo_color = color
				copy.albedo_texture = null
				copy.metallic = 0.0
				copy.roughness = 0.9
				_mat_cache[key] = copy
			mi.set_surface_override_material(i, _mat_cache[key])


static func height_of(node: Node3D) -> float:
	var box := AABB()
	var first := true
	for c in node.find_children("*", "MeshInstance3D", true, false):
		var mi := c as MeshInstance3D
		if mi.mesh == null:
			continue
		var b: AABB = mi.transform * mi.get_aabb()
		box = b if first else box.merge(b)
		first = false
	return 0.0 if first else box.size.y
