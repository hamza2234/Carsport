extends Node

var main: Node
var cam: Camera3D


func _ready() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(1.2).timeout
	main.start_level(1)
	await get_tree().create_timer(0.6).timeout
	if main.race.paused:
		main.ui.hud.hide_feedback_panel()
		main._on_tutorial_closed()
	main.race.active = false
	main.race.paused = false
	main.car.stopped = false
	main.car.speed_scale = 1.0
	main.car.target_speed = 24.0
	main.car.current_speed = 24.0
	main.traffic.active = false
	for tc in main.traffic.get_children():
		tc.visible = false
	cam = Camera3D.new()
	main.add_child(cam)
	cam.fov = 45.0
	cam.current = true
	await get_tree().create_timer(1.0).timeout
	for i in 6:
		cam.global_position = main.car.global_position + Vector3(2.6, 0.75, 1.9)
		cam.look_at(main.car.global_position + Vector3(0.95, 0.38, 1.25))
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		img.save_png("res://shots/drive_%d.png" % i)
		print("DRIVE ", i, " speed=", main.car.current_speed)
		await get_tree().create_timer(0.08).timeout
	get_tree().quit()
