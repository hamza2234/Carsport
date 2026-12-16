class_name MeshKit
extends RefCounted
## Procedural mesh helpers: lofted bodies (car chassis / cabin) and rounded sections.


static func rounded_section(half_width: float, y_bottom: float, y_top: float, squarness: float = 0.62, steps: int = 16) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var cy := (y_bottom + y_top) * 0.5
	var hy := (y_top - y_bottom) * 0.5
	for i in steps:
		var a := TAU * float(i) / float(steps)
		var c := cos(a)
		var s := sin(a)
		var x := half_width * signf(c) * pow(absf(c), squarness)
		var y := cy + hy * signf(s) * pow(absf(s), squarness)
		pts.append(Vector2(x, y))
	return pts


static func loft(sections: Array) -> ArrayMesh:
	## sections: Array of Dictionary { "z": float, "points": PackedVector2Array }
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ring_count: int = sections.size()
	if ring_count < 2:
		return null
	var n: int = (sections[0]["points"] as PackedVector2Array).size()
	for r in range(ring_count - 1):
		var a: Dictionary = sections[r]
		var b: Dictionary = sections[r + 1]
		var pa: PackedVector2Array = a["points"]
		var pb: PackedVector2Array = b["points"]
		var za: float = a["z"]
		var zb: float = b["z"]
		for i in n:
			var j := (i + 1) % n
			var v0 := Vector3(pa[i].x, pa[i].y, za)
			var v1 := Vector3(pa[j].x, pa[j].y, za)
			var v2 := Vector3(pb[j].x, pb[j].y, zb)
			var v3 := Vector3(pb[i].x, pb[i].y, zb)
			_tri(st, v0, v1, v2)
			_tri(st, v0, v2, v3)
	_cap(st, sections[0], true)
	_cap(st, sections[ring_count - 1], false)
	st.generate_normals()
	return st.commit()


static func _cap(st: SurfaceTool, section: Dictionary, front: bool) -> void:
	var pts: PackedVector2Array = section["points"]
	var z: float = section["z"]
	var n := pts.size()
	var center := Vector3(0, 0, z)
	for p in pts:
		center += Vector3(p.x, p.y, 0)
	center /= float(n + 1)
	for i in n:
		var j := (i + 1) % n
		var v0 := Vector3(pts[i].x, pts[i].y, z)
		var v1 := Vector3(pts[j].x, pts[j].y, z)
		if front:
			_tri(st, center, v1, v0)
		else:
			_tri(st, center, v0, v1)


static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)
