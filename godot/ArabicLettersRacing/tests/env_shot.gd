extends Node

## Captures one clean screenshot per environment, with the course emptied so no
## gate row or finish arch ends up in front of the camera after the teleport.

const ENVS := ["city", "forest", "desert", "island", "mountains", "snow", "night_city"]


func _ready() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(1.2).timeout
	main.start_level(1)
	await get_tree().create_timer(0.8).timeout
	if main.race.paused:
		main.ui.hud.hide_feedback_panel()
		main._on_tutorial_closed()
	await get_tree().create_timer(2.6).timeout

	main.ui.show_only("race")
	main.race.active = false
	main.car.stopped = true
	main.car.target_speed = 0.0
	for row in main.race.rows:
		row.visible = false
	if is_instance_valid(main.race._finish_arch):
		main.race._finish_arch.visible = false
	main.traffic.active = false
	for tc in main.traffic.get_children():
		tc.visible = false

	for env_id in ENVS:
		main.world.apply_environment(env_id)
		main.camera.snap()
		await get_tree().create_timer(1.0).timeout
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		img.save_png("res://shots/env_%s.png" % env_id)
		print("ENV_SHOT ", env_id)

	print("ENV_SHOTS_DONE")
	get_tree().quit()
