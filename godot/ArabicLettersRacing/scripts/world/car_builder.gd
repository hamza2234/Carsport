class_name CarBuilder
extends RefCounted
## Builds a stylised 3D car out of procedural lofted meshes + primitive parts.


static func _mi(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


static func _box(w: float, h: float, d: float) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = Vector3(w, h, d)
	return b


static func build(color: Color, accent: Color) -> Dictionary:
	var root := Node3D.new()
	root.name = "CarVisual"

	var body := Node3D.new()
	body.name = "Body"
	root.add_child(body)

	var paint := Mats.car_paint(color)
	var accent_mat := Mats.flat(accent, 0.35, 0.5)

	var chassis_sections: Array = []
	var profile := [
		[-2.20, 0.66, 0.30, 0.58],
		[-1.92, 0.84, 0.25, 0.74],
		[-1.20, 0.92, 0.23, 0.84],
		[-0.20, 0.95, 0.21, 0.90],
		[1.10, 0.94, 0.21, 0.90],
		[1.95, 0.85, 0.25, 0.80],
		[2.20, 0.70, 0.31, 0.62],
	]
	for p in profile:
		chassis_sections.append({
			"z": float(p[0]),
			"points": MeshKit.rounded_section(float(p[1]), float(p[2]), float(p[3]), 0.55, 20),
		})
	var chassis_mesh := MeshKit.loft(chassis_sections)
	if chassis_mesh != null:
		_mi(body, chassis_mesh, paint, Vector3.ZERO)

	var cabin_sections: Array = []
	var cabin_profile := [
		[-0.90, 0.50, 0.78, 0.86],
		[-0.28, 0.64, 0.78, 1.10],
		[0.52, 0.66, 0.78, 1.15],
		[1.20, 0.62, 0.78, 1.05],
		[1.55, 0.52, 0.78, 0.90],
	]
	for p in cabin_profile:
		cabin_sections.append({
			"z": float(p[0]),
			"points": MeshKit.rounded_section(float(p[1]), float(p[2]), float(p[3]), 0.7, 20),
		})
	var cabin_mesh := MeshKit.loft(cabin_sections)
	if cabin_mesh != null:
		_mi(body, cabin_mesh, Mats.glass(), Vector3.ZERO)

	# body-coloured roof shell hugging the glass so the cabin reads as a painted roof
	var roof_sections: Array = []
	for p in cabin_profile:
		roof_sections.append({
			"z": float(p[0]),
			"points": MeshKit.rounded_section(float(p[1]) * 1.02, float(p[3]) - 0.11, float(p[3]) + 0.02, 0.7, 20),
		})
	var roof_mesh := MeshKit.loft(roof_sections)
	if roof_mesh != null:
		_mi(body, roof_mesh, paint, Vector3.ZERO)
	# bumpers
	_mi(body, _box(1.78, 0.20, 0.24), paint, Vector3(0, 0.46, -2.16))
	_mi(body, _box(1.74, 0.22, 0.24), paint, Vector3(0, 0.48, 2.16))
	# grille + front splitter
	_mi(body, _box(0.94, 0.13, 0.08), Mats.flat(Color(0.05, 0.05, 0.06), 0.6), Vector3(0, 0.52, -2.24))
	_mi(body, _box(1.70, 0.06, 0.26), Mats.flat(Color(0.08, 0.08, 0.09), 0.5), Vector3(0, 0.30, -2.16))
	# side skirts
	_mi(body, _box(0.05, 0.14, 2.30), Mats.flat(Color(0.08, 0.08, 0.09), 0.5), Vector3(0.94, 0.28, 0.0))
	_mi(body, _box(0.05, 0.14, 2.30), Mats.flat(Color(0.08, 0.08, 0.09), 0.5), Vector3(-0.94, 0.28, 0.0))
	# spoiler
	_mi(body, _box(1.44, 0.05, 0.28), paint, Vector3(0, 0.99, 2.02))
	_mi(body, _box(0.06, 0.16, 0.08), accent_mat, Vector3(0.58, 0.90, 2.02))
	_mi(body, _box(0.06, 0.16, 0.08), accent_mat, Vector3(-0.58, 0.90, 2.02))
	# mirrors
	_mi(body, _box(0.18, 0.07, 0.09), accent_mat, Vector3(0.93, 0.92, -0.50))
	_mi(body, _box(0.18, 0.07, 0.09), accent_mat, Vector3(-0.93, 0.92, -0.50))
	# hood accent stripe
	_mi(body, _box(0.22, 0.015, 1.10), accent_mat, Vector3(0, 0.875, -1.42))

	var head_mat := Mats.emissive(Color(1.0, 0.97, 0.85), 3.0)
	_mi(body, _box(0.42, 0.13, 0.10), head_mat, Vector3(0.56, 0.63, -2.19))
	_mi(body, _box(0.42, 0.13, 0.10), head_mat, Vector3(-0.56, 0.63, -2.19))
	var tail_mat := Mats.emissive(Color(1.0, 0.15, 0.12), 2.4)
	_mi(body, _box(0.46, 0.11, 0.09), tail_mat, Vector3(0.56, 0.68, 2.20))
	_mi(body, _box(0.46, 0.11, 0.09), tail_mat, Vector3(-0.56, 0.68, 2.20))

	# wheels
	var wheels: Array = []
	var tire_mesh := CylinderMesh.new()
	tire_mesh.top_radius = 0.37
	tire_mesh.bottom_radius = 0.37
	tire_mesh.height = 0.30
	tire_mesh.radial_segments = 22
	tire_mesh.rings = 2
	var rim_mesh := CylinderMesh.new()
	rim_mesh.top_radius = 0.22
	rim_mesh.bottom_radius = 0.22
	rim_mesh.height = 0.32
	rim_mesh.radial_segments = 14

	for side in [-1.0, 1.0]:
		for front in [-1.0, 1.0]:
			var w := Node3D.new()
			w.name = "Wheel"
			w.position = Vector3(0.90 * side, 0.37, 1.42 * front)
			root.add_child(w)
			_mi(w, tire_mesh, Mats.tire(), Vector3.ZERO, Vector3(0, 0, 90))
			_mi(w, rim_mesh, Mats.rim(), Vector3.ZERO, Vector3(0, 0, 90))
			w.set_meta("front", front < 0.0)
			wheels.append(w)

	return {"root": root, "body": body, "wheels": wheels}
