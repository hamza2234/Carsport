class_name Props
extends RefCounted
## Small hand-built meshes for the road props: a real five-pointed star and a
## wrapped present. Both are cheap enough to instance dozens of times per chunk.


static func star_mesh(points := 5, outer := 0.52, inner := 0.23, depth := 0.18) -> ArrayMesh:
	var ring: Array[Vector3] = []
	for i in points * 2:
		var a := TAU * float(i) / float(points * 2) - PI * 0.5
		var r := outer if i % 2 == 0 else inner
		ring.append(Vector3(cos(a) * r, sin(a) * r, 0.0))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var front := Vector3(0, 0, depth * 0.5)
	var back := Vector3(0, 0, -depth * 0.5)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		# front face, counter-clockwise seen from +z
		st.add_vertex(front)
		st.add_vertex(a)
		st.add_vertex(b)
		# back face
		st.add_vertex(back)
		st.add_vertex(b)
		st.add_vertex(a)
		# rim
		st.add_vertex(a + Vector3(0, 0, depth * 0.5))
		st.add_vertex(a + Vector3(0, 0, -depth * 0.5))
		st.add_vertex(b + Vector3(0, 0, -depth * 0.5))
		st.add_vertex(a + Vector3(0, 0, depth * 0.5))
		st.add_vertex(b + Vector3(0, 0, -depth * 0.5))
		st.add_vertex(b + Vector3(0, 0, depth * 0.5))
	st.generate_normals()
	return st.commit()


static func star(color := Color(1.0, 0.84, 0.24), glow := 1.5, scale := 1.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = star_mesh()
	mi.material_override = Mats.emissive(color, glow)
	mi.scale = Vector3.ONE * scale
	return mi


## Wrapped present: red box, gold ribbon crossing it and a bow on top.
static func gift(size := 1.0, wrap := Color(0.85, 0.16, 0.22), ribbon := Color(1.0, 0.83, 0.3)) -> Node3D:
	var root := Node3D.new()
	var body := BoxMesh.new()
	body.size = Vector3(0.9, 0.72, 0.9) * size
	var box := MeshInstance3D.new()
	box.mesh = body
	box.material_override = Mats.flat(wrap, 0.35, 0.55)
	box.position = Vector3(0, 0.36 * size, 0)
	root.add_child(box)

	var band := BoxMesh.new()
	band.size = Vector3(0.94, 0.76, 0.16) * size
	var gold := Mats.emissive(ribbon, 0.55)
	for rot in [0.0, 90.0]:
		var mi := MeshInstance3D.new()
		mi.mesh = band
		mi.material_override = gold
		mi.position = Vector3(0, 0.36 * size, 0)
		mi.rotation_degrees = Vector3(0, rot, 0)
		root.add_child(mi)

	var lid := BoxMesh.new()
	lid.size = Vector3(0.98, 0.16, 0.98) * size
	var lid_mi := MeshInstance3D.new()
	lid_mi.mesh = lid
	lid_mi.material_override = Mats.flat(wrap.darkened(0.15), 0.4, 0.6)
	lid_mi.position = Vector3(0, 0.78 * size, 0)
	root.add_child(lid_mi)

	# Bow: two flattened loops and a knot.
	var loop := TorusMesh.new()
	loop.inner_radius = 0.1 * size
	loop.outer_radius = 0.2 * size
	for side in [-1.0, 1.0]:
		var mi := MeshInstance3D.new()
		mi.mesh = loop
		mi.material_override = gold
		mi.position = Vector3(side * 0.16 * size, 0.9 * size, 0)
		mi.rotation_degrees = Vector3(90, 0, side * 22.0)
		mi.scale = Vector3(1.0, 1.0, 0.6)
		root.add_child(mi)
	var knot := SphereMesh.new()
	knot.radius = 0.09 * size
	knot.height = 0.18 * size
	var knot_mi := MeshInstance3D.new()
	knot_mi.mesh = knot
	knot_mi.material_override = gold
	knot_mi.position = Vector3(0, 0.9 * size, 0)
	root.add_child(knot_mi)
	return root
