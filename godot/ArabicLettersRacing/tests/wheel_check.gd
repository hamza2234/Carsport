extends Node3D

var wheels: Array = []


func _ready() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.75, 0.82, 0.9)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(1, 1, 1)
	e.ambient_light_energy = 1.2
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 20, 0)
	sun.light_energy = 1.5
	add_child(sun)
	var built := CarBuilder.build(Color(0.9, 0.2, 0.25), Color(1, 0.9, 0.4), "car_red")
	add_child(built["root"])
	wheels = built["wheels"]
	var cam := Camera3D.new()
	cam.position = Vector3(3.2, 0.75, 2.6)
	add_child(cam)
	cam.look_at(Vector3(0.95, 0.38, 1.25))
	cam.current = true
	for a in [0.0, 0.6, 1.2, 1.8]:
		_set_angle(a)
		await get_tree().create_timer(0.35).timeout
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		img.save_png("res://shots/wheel_close_%s.png" % str(a))
		print("SHOT ", a)
	get_tree().quit()


func _set_angle(a: float) -> void:
	for w in wheels:
		var rig: Dictionary = w
		var spin := rig.get("spin") as Node3D
		spin.rotation.x = a
