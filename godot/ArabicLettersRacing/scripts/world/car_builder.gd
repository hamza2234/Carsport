class_name CarBuilder
extends RefCounted
## Builds the player car from the open source CarConcept GLB (Khronos glTF
## Sample Assets, CC BY 4.0) and repaints its body panels per garage car.
## Falls back to a simple primitive car if the model is missing.

const CAR_SCALE := 0.98
const REAL_MODEL := "carconcept"


static func build(color: Color, accent: Color, car_id: String = "") -> Dictionary:
	var scene := ModelKit.scene("real", REAL_MODEL)
	if scene == null:
		return _fallback(color, accent)

	var root := Node3D.new()
	root.name = "CarVisual"
	var body := Node3D.new()
	body.name = "Body"
	root.add_child(body)

	var model: Node3D = scene.instantiate()
	model.name = "Model"
	model.scale = Vector3.ONE * CAR_SCALE
	# The concept car points towards +Z; the track runs towards -Z.
	model.rotation_degrees.y = 180.0
	body.add_child(model)

	ModelKit.paint(model, "paint", color)
	ModelKit.paint(model, "interior 3", accent.darkened(0.25))

	var box := ModelKit.aabb_in(body)
	model.position.y = -box.position.y

	var wheels: Array = []
	for n in model.find_children("*", "Node3D", true, false):
		var node := n as Node3D
		var lname := String(node.name).to_lower()
		if not lname.begins_with("wheel"):
			continue
		var parent := node.get_parent() as Node3D
		if parent != null and String(parent.name).to_lower().begins_with("wheel"):
			continue
		node.set_meta("front", lname.contains("front"))
		node.set_meta("base_rot", node.rotation)
		wheels.append(node)

	return {"root": root, "body": body, "wheels": wheels}


static func _fallback(color: Color, accent: Color) -> Dictionary:
	var root := Node3D.new()
	root.name = "CarVisual"
	var body := Node3D.new()
	body.name = "Body"
	root.add_child(body)

	var shell := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(1.9, 0.8, 4.2)
	shell.mesh = box
	shell.material_override = Mats.car_paint(color)
	shell.position.y = 0.75
	body.add_child(shell)

	var cabin := MeshInstance3D.new()
	var cbox := BoxMesh.new()
	cbox.size = Vector3(1.6, 0.55, 1.9)
	cabin.mesh = cbox
	cabin.material_override = Mats.glass()
	cabin.position = Vector3(0, 1.35, 0.1)
	body.add_child(cabin)

	var wheels: Array = []
	var tire := CylinderMesh.new()
	tire.top_radius = 0.36
	tire.bottom_radius = 0.36
	tire.height = 0.3
	tire.radial_segments = 18
	for side in [-1.0, 1.0]:
		for front in [-1.0, 1.0]:
			var w := Node3D.new()
			w.name = "Wheel"
			w.position = Vector3(0.9 * side, 0.36, 1.35 * front)
			root.add_child(w)
			var mi := MeshInstance3D.new()
			mi.mesh = tire
			mi.material_override = Mats.tire()
			mi.rotation_degrees = Vector3(0, 0, 90)
			w.add_child(mi)
			w.set_meta("front", front < 0.0)
			wheels.append(w)

	return {"root": root, "body": body, "wheels": wheels}
