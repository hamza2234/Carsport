extends Node

func _ready() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(1.0).timeout
	main.start_level(1)
	await get_tree().create_timer(0.6).timeout
	if main.race.paused:
		main.ui.hud.hide_feedback_panel()
		main._on_tutorial_closed()
	var guard := 0.0
	while main.car.stopped and guard < 12.0:
		await get_tree().create_timer(0.1).timeout
		guard += 0.1
	print("STARTED stopped=", main.car.stopped, " speed=", main.car.current_speed, " scale=", main.car.speed_scale)
	await get_tree().create_timer(0.5).timeout
	var tc = main.traffic._cars[0]
	main.traffic.active = false
	tc.node.position = Vector3(main.car.global_position.x, 0.0, main.car.global_position.z - 16.0)
	tc.speed = 0.0
	var before: int = GameState.hearts
	var waited := 0.0
	var tick := 0.0
	while not main.race.paused and waited < 6.0:
		await get_tree().process_frame
		waited += get_process_delta_time()
		tick += get_process_delta_time()
		if tick >= 0.5:
			tick = 0.0
			print("  car z=%.1f spd=%.1f scale=%.2f stopped=%s phys=%s | race paused=%s think=%.1f | tc z=%.1f" % [main.car.global_position.z, main.car.current_speed, main.car.speed_scale, str(main.car.stopped), str(main.car.is_physics_processing()), str(main.race.paused), float(main.race._think_timer), tc.node.global_position.z])
	print("CRASH paused=", main.race.paused, " hearts=", GameState.hearts, " before=", before, " waited=%.1f" % waited)
	assert(main.race.paused)
	assert(GameState.hearts == before - 1)
	main.race.resume_after_feedback()
	await get_tree().create_timer(0.8).timeout
	print("RESUME paused=", main.race.paused, " speed=%.1f" % main.car.current_speed, " stopped=", main.car.stopped)
	assert(not main.race.paused)
	assert(main.car.current_speed > 1.0)
	print("CRASH_OK")
	get_tree().quit()
