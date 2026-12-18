class_name ModelKit
extends RefCounted
## Loads and spawns the bundled CC0 (Kenney) GLB models.
## Scenes are cached so repeated spawns only pay the instantiation cost.

const DIRS := {
	"cars": "res://assets/models/cars/",
	"city": "res://assets/models/city/",
	"race": "res://assets/models/race/",
	"nature": "res://assets/models/nature/",
	"commercial": "res://assets/models/commercial/",
	"suburban": "res://assets/models/suburban/",
	"industrial": "res://assets/models/industrial/",
	"roads": "res://assets/models/roads/",
	"water": "res://assets/models/water/",
	"real": "res://assets/models/real/",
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

## Returns the first mesh of a GLB with its per-surface materials tuned for our
## lighting, plus the transform of the mesh node inside the scene. Used by the
## world builder to feed static props into a MultiMesh instead of instancing
## hundreds of nodes.
static func mesh_entry(kind: String, id: String) -> Dictionary:
	var key := "mesh:" + kind + "/" + id
	if _cache.has(key):
		return _cache[key]
	var entry := {}
	var packed := scene(kind, id)
	if packed != null:
		var inst: Node3D = packed.instantiate()
		for c in inst.find_children("*", "MeshInstance3D", true, false):
			var mi := c as MeshInstance3D
			if mi == null or mi.mesh == null:
				continue
			var mesh: Mesh = mi.mesh.duplicate()
			for i in mesh.get_surface_count():
				var mat := mi.get_active_material(i)
				if mat is BaseMaterial3D and (mat as BaseMaterial3D).albedo_texture == null:
					var tuned := _matte(mat as BaseMaterial3D)
					mesh.surface_set_material(i, tuned)
			entry = {"mesh": mesh, "xform": mi.transform if mi != null else Transform3D.IDENTITY}
		inst.free()
	_cache[key] = entry
	return entry


static func _matte(bm: BaseMaterial3D) -> BaseMaterial3D:
	if not _mat_cache.has(bm):
		var copy: BaseMaterial3D = bm.duplicate()
		copy.metallic = 0.0
		copy.roughness = 0.88
		_mat_cache[bm] = copy
	return _mat_cache[bm]


static func pick(ids: Array, rng: RandomNumberGenerator) -> String:
	if ids.is_empty():
		return ""
	return String(ids[rng.randi_range(0, ids.size() - 1)])

## Multiplies the albedo of textured materials so a whole kit reads warmer,
## colder or darker without touching the shared Kenney colormap.
static func tint(node: Node3D, color: Color) -> void:
	if node == null:
		return
	var key := "tint:" + color.to_html()
	for c in node.find_children("*", "MeshInstance3D", true, false):
		var mi := c as MeshInstance3D
		if mi.mesh == null:
			continue
		for i in mi.mesh.get_surface_count():
			var mat := mi.get_active_material(i)
			if not (mat is BaseMaterial3D):
				continue
			var bm := mat as BaseMaterial3D
			if bm.albedo_texture == null:
				continue
			var ck := key + ":" + str(bm.get_instance_id())
			if not _mat_cache.has(ck):
				var copy: BaseMaterial3D = bm.duplicate()
				copy.albedo_color = color
				_mat_cache[ck] = copy
			mi.set_surface_override_material(i, _mat_cache[ck])

## Recolours every material whose name contains `name_part` (e.g. "paint" for
## the CarConcept body panels), keeping the original gloss and textures.
static func paint(node: Node3D, name_part: String, color: Color) -> void:
	if node == null:
		return
	var part := name_part.to_lower()
	for c in node.find_children("*", "MeshInstance3D", true, false):
		var mi := c as MeshInstance3D
		if mi.mesh == null:
			continue
		for i in mi.mesh.get_surface_count():
			var mat := mi.get_active_material(i)
			if not (mat is BaseMaterial3D):
				continue
			var bm := mat as BaseMaterial3D
			if not bm.resource_name.to_lower().contains(part):
				continue
			var ck := "paint:%s:%s" % [bm.get_instance_id(), color.to_html()]
			if not _mat_cache.has(ck):
				var copy: BaseMaterial3D = bm.duplicate()
				copy.albedo_color = color
				_mat_cache[ck] = copy
			mi.set_surface_override_material(i, _mat_cache[ck])


## Re-parents every wheel of a downloaded car onto two pivots in car space:
## `steer` (Y, front wheels only) and `spin` (X). Spinning the model's own node
## rotates it around whatever local axis the exporter baked in, which makes the
## wheels tumble like rolling stones; a pivot in car space always spins on the
## lateral axle. Returns [{spin, steer, front, radius}].
static func rig_wheels(body: Node3D, model: Node3D) -> Array:
	var rigs: Array = []
	var nodes: Array = []
	for n in model.find_children("*", "Node3D", true, false):
		var node := n as Node3D
		var lname := String(node.name).to_lower()
		if not lname.begins_with("wheel"):
			continue
		var parent := node.get_parent()
		if parent is Node3D and String(parent.name).to_lower().begins_with("wheel"):
			continue
		nodes.append(node)
	for n in nodes:
		var node := n as Node3D
		var body_xform := _relative_xform(node, body)
		# glTF wheels often keep their mesh offset in the vertices and sit at the
		# model origin, so pivot on the tyre centre or it would orbit the car.
		var tyre := _largest_mesh_in(node, body_xform)
		var p := tyre.get_center()
		var radius := maxf(tyre.size.y * 0.5, 0.18)
		var steer := Node3D.new()
		steer.name = "SteerPivot"
		steer.transform = Transform3D(Basis.IDENTITY, p)
		body.add_child(steer)
		var spin := Node3D.new()
		spin.name = "SpinPivot"
		steer.add_child(spin)
		var local := Transform3D(Basis.IDENTITY, -p) * body_xform
		var old_parent := node.get_parent()
		if old_parent != null:
			old_parent.remove_child(node)
		spin.add_child(node)
		node.transform = local
		rigs.append({
			"spin": spin,
			"steer": steer,
			"front": String(node.name).to_lower().contains("front"),
			"radius": maxf(radius, 0.18),
			"axle": _axle_axis(tyre.size),
			"side": 1.0 if p.x >= 0.0 else -1.0,
		})
	# Every tyre of a car has the same size: one shared radius keeps the four
	# wheels rolling at the same rate and the body at one height.
	var radii: Array = []
	for r in rigs:
		radii.append(float((r as Dictionary).get("radius", 0.0)))
	radii.sort()
	var shared := 0.0
	if not radii.is_empty():
		shared = float(radii[radii.size() / 2])
	for r in rigs:
		(r as Dictionary)["radius"] = shared
	return rigs


## The tyre is a short cylinder: its thinnest side is the axle it spins around.
## The sign is normalised so every wheel of a car rolls the same way.
static func _axle_axis(size: Vector3) -> Vector3:
	var axis := Vector3.RIGHT
	if size.y <= size.x and size.y <= size.z:
		axis = Vector3.UP
	elif size.z <= size.x and size.z <= size.y:
		axis = Vector3.BACK
	var major := axis.x if absf(axis.x) > 0.0 else (axis.y if absf(axis.y) > 0.0 else axis.z)
	return axis if major > 0.0 else -axis


## The tyre is the biggest mesh of a wheel; its bounds in body space tell us
## where the wheel really sits and how tall it is, even when the exporter kept
## the mesh offset in the vertices and left the node at the model origin.
static func _largest_mesh_in(node: Node3D, body_xform: Transform3D) -> AABB:
	var tyre := AABB(body_xform.origin, Vector3.ZERO)
	var best := 0.0
	for c in node.find_children("*", "MeshInstance3D", true, false):
		var mi := c as MeshInstance3D
		var b: AABB = (body_xform * _relative_xform(mi, node)) * mi.get_aabb()
		if b.size.y > best:
			best = b.size.y
			tyre = b
	return tyre


## Drops the body so the lowest tyre, not the body skirt, touches y = 0.
static func ground_on_wheels(body: Node3D, rigs: Array) -> void:
	var bottom := INF
	for r in rigs:
		var rig: Dictionary = r
		var steer := rig.get("steer") as Node3D
		if steer == null:
			continue
		bottom = minf(bottom, steer.position.y - float(rig.get("radius", 0.35)))
	if bottom < INF and absf(bottom) > 0.005:
		body.position.y -= bottom


## Axis aligned bounds of every mesh under `root`, expressed in root space, so
## downloaded models of unknown scale and pivot can be dropped onto the road.
static func aabb_in(root: Node3D) -> AABB:
	var box := AABB()
	var first := true
	for c in root.find_children("*", "MeshInstance3D", true, false):
		var mi := c as MeshInstance3D
		var xf := _relative_xform(mi, root)
		var b: AABB = xf * mi.get_aabb()
		box = b if first else box.merge(b)
		first = false
	return box


static func _relative_xform(node: Node3D, ancestor: Node3D) -> Transform3D:
	var xf := node.transform
	var p := node.get_parent()
	while p != null and p != ancestor:
		if p is Node3D:
			xf = (p as Node3D).transform * xf
		p = p.get_parent()
	return xf
