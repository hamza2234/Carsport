extends Node
## Fast visual check of every world with the bundled GLB models.
## Run: xvfb-run godot --path . --rendering-driver opengl3 --audio-driver Dummy res://tests/world_gallery.tscn

var main: Node
var out_dir := "res://shots"


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_dir))
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(1.0).timeout
	main.ui.show_only("profile")
	await get_tree().create_timer(0.6).timeout
	await _shot("g_profile")
	main.ui.show_only("race")
	main.car.stopped = true
	main.race.active = false
	main.camera.attract = false
	main.camera.set_process(true)
	await get_tree().create_timer(0.5).timeout
	for env_id in ["city", "city_night", "highway", "forest", "desert", "island", "mountains", "snow",
	                "olivermath", "dunas", "paradiso"]:
		main.world.apply_environment(env_id)
		main.camera.snap()
		await get_tree().create_timer(0.7).timeout
		await _shot("g_" + env_id)
	# open world: the road cycles through regions as the car advances
	main.world.apply_environment("city")
	var dist := 0.0
	while dist < 2800.0:
		dist += 20.0
		main.car.global_position.z = -dist
		main.world.update_for_car(-dist)
		if int(dist) % 900 == 0:
			main.camera.snap()
			await get_tree().create_timer(0.4).timeout
			await _shot("g_region_%d" % int(dist))
	main.car.global_position.z = 0.0
	main.world.reset_chunks()
	main.world.apply_environment("city")
	main.camera.snap()
	main.race.start_level(GameState.current_level)
	await get_tree().create_timer(1.0).timeout
	main.race._spawn_reward_gate()
	await get_tree().create_timer(0.8).timeout
	await _shot("g_reward_gate")

	# gates up close
	main.ui.hud.hide_feedback_panel()
	var row: Node3D = null
	for r in main.race.rows:
		var rr := r as Node3D
		if row == null or rr.position.z > row.position.z:
			row = rr
	if row != null:
		main.car.global_position.z = row.position.z + 26.0
		main.car.stopped = true
		main.camera.snap()
		await get_tree().create_timer(1.0).timeout
		await _shot("g_gates")
	main.ui.hud.show_correct(109, "بطل")
	await get_tree().create_timer(0.6).timeout
	await _shot("g_feedback")
	print("GALLERY_DONE")
	get_tree().quit()


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png("%s/%s.png" % [out_dir, name])
	print("SHOT ", name)
