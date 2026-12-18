extends Node

## Traffic bumps must play the crash sound only: no wrong answer, no heart loss,
## no feedback panel, and the race keeps running.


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
	main.traffic.active = false
	var tc = main.traffic._cars[0]
	tc.node.position = Vector3(main.car.global_position.x, 0.0, main.car.global_position.z - 16.0)
	tc.speed = 0.0
	var hearts_before: int = GameState.hearts
	var wrong_before: int = GameState.wrong_count
	var lane_before: int = int(tc.target_lane)
	var resolved := [false]
	main.race.answer_resolved.connect(func(_c: bool, _q: Dictionary, _t: String, _g: int) -> void:
		resolved[0] = true)
	var waited := 0.0
	var hit := false
	var tick := 0.0
	while waited < 8.0:
		await get_tree().process_frame
		waited += get_process_delta_time()
		tick += get_process_delta_time()
		if tick >= 0.5:
			tick = 0.0
			print("  t=%.1f carz=%.1f spd=%.1f | gap=%.1f target_lane=%d crashed=%s" % [waited, main.car.global_position.z, main.car.current_speed, main.car.global_position.z - tc.node.global_position.z, int(tc.target_lane), str(tc.node.get_node_or_null("Hitbox").get("crashed"))])
		if int(tc.target_lane) != lane_before:
			hit = true
			break
	print("BUMP hit=", hit, " paused=", main.race.paused, " awaiting=", main.race.awaiting_continue,
		" hearts=", GameState.hearts, "/", hearts_before, " wrong=", GameState.wrong_count, "/", wrong_before,
		" feedback=", main.ui.hud._feedback.visible, " answered=", resolved[0], " lane=", tc.target_lane)
	assert(hit, "the traffic car should swerve after the bump")
	assert(not main.race.paused, "a bump must not pause the race")
	assert(not main.race.awaiting_continue, "a bump must not wait for a retry")
	assert(GameState.hearts == hearts_before, "a bump must not cost a heart")
	assert(GameState.wrong_count == wrong_before, "a bump is not a wrong answer")
	assert(not main.ui.hud._feedback.visible, "no wrong-answer panel on a bump")
	assert(not resolved[0], "a bump must not resolve the question")
	await get_tree().create_timer(1.0).timeout
	print("BUMP_AFTER speed=%.1f stopped=%s paused=%s" % [main.car.current_speed, str(main.car.stopped), str(main.race.paused)])
	assert(main.car.current_speed > 1.0, "the car keeps driving after a bump")
	print("BUMP_OK")
	get_tree().quit()
