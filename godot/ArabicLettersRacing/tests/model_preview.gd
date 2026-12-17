extends Node3D

const MODELS := [
	"res://assets/models/cars/race.glb",
	"res://assets/models/cars/sedan.glb",
	"res://assets/models/race/barrierRed.glb",
	"res://assets/models/city/building-a.glb",
	"res://assets/models/nature/tree_default.glb",
]


func _ready() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.environment = e
	add_child(env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	sun.light_energy = 1.4
	sun.shadow_enabled = true
	add_child(sun)

	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(80, 80)
	ground.mesh = pm
	add_child(ground)

	var x := -12.0
	for n in MODELS:
		var ps: PackedScene = load(n)
		if ps == null:
			print("MISSING ", n)
			continue
		var inst: Node3D = ps.instantiate()
		inst.position = Vector3(x, 0, 0)
		add_child(inst)
		print("MODEL ", n.get_file(), " aabb=", _aabb(inst))
		x += 8.0

	var cam := Camera3D.new()
	add_child(cam)
	cam.look_at_from_position(Vector3(0, 10, 20), Vector3(0, 2, 0))

	await get_tree().create_timer(1.0).timeout
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png("res://shots/preview_models.png")
	print("PREVIEW_OK")
	get_tree().quit()


func _aabb(n: Node3D) -> AABB:
	var out := AABB()
	var first := true
	for c in n.find_children("*", "MeshInstance3D", true, false):
		var mi := c as MeshInstance3D
		if mi.mesh == null:
			continue
		var box: AABB = mi.global_transform * mi.get_aabb()
		if first:
			out = box
			first = false
		else:
			out = out.merge(box)
	return out
