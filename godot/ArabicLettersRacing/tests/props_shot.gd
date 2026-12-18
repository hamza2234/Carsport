extends Node

## Lines up gifts and the reward gate in front of the camera for a visual check.


func _ready() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(1.2).timeout
	main.start_level(1)
	await get_tree().create_timer(0.8).timeout
	if main.race.paused:
		main.ui.hud.hide_feedback_panel()
		main._on_tutorial_closed()
	await get_tree().create_timer(2.0).timeout
	main.ui.show_only("race")
	main.race.active = false
	main.car.stopped = true
	main.car.target_speed = 0.0
	for row in main.race.rows:
		row.visible = false
	main.traffic.active = false
	for tc in main.traffic.get_children():
		tc.visible = false

	var car_z: float = main.car.global_position.z
	for i in 3:
		var g: Node3D = load("res://scripts/gameplay/gift.gd").new()
		main.race.add_child(g)
		g.position = Vector3((i - 1) * 3.4, 0.0, car_z - 7.0 - float(i) * 1.5)
	main.race._spawn_reward_gate()
	main.race._reward_gate.position.z = car_z - 17.0
	await get_tree().create_timer(1.2).timeout
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png("res://shots/props_1.png")
	print("SHOT_OK")
	get_tree().quit()
