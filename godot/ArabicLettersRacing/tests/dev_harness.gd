extends Node
## Dev harness: boots the real game, drives it through a scripted session and
## saves screenshots so the visuals / flow can be reviewed without a device.
## Run: godot --path . --rendering-driver opengl3 --audio-driver Dummy res://tests/dev_harness.tscn

var main: Node
var out_dir := "res://shots"


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_dir))
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(1.2).timeout
	await _shot("01_menu")

	# car beauty shots
	main.camera.attract = false
	main.camera.set_process(false)
	main.camera.global_position = Vector3(4.6, 2.1, -5.4)
	main.camera.look_at(Vector3(0, 0.7, 0), Vector3.UP)
	await get_tree().create_timer(0.3).timeout
	await _shot("00_car_front")
	main.camera.global_position = Vector3(-4.4, 2.0, 5.6)
	main.camera.look_at(Vector3(0, 0.75, 0), Vector3.UP)
	await get_tree().create_timer(0.3).timeout
	await _shot("00_car_rear")
	main.camera.set_process(true)
	main.camera.attract = true

	# levels + garage + settings screens
	main.ui.show_only("levels")
	await get_tree().create_timer(0.5).timeout
	await _shot("02_levels")
	main.ui.show_only("garage")
	await get_tree().create_timer(0.5).timeout
	await _shot("03_garage")
	main.ui.show_only("settings")
	await get_tree().create_timer(0.5).timeout
	await _shot("04_settings")

	# start level 1
	main.start_level(1)
	await get_tree().create_timer(0.8).timeout
	if main.race.paused:
		# first run: the "how to play" card holds the race until it is dismissed
		await _shot("05_tutorial")
		main.ui.hud.hide_feedback_panel()
		main._on_tutorial_closed()
		await get_tree().create_timer(0.4).timeout
	await _shot("05_countdown")
	await get_tree().create_timer(3.2).timeout
	await _shot("06_race_start")
	await get_tree().create_timer(2.4).timeout
	await _shot("07_approaching")

	# a normal drag must be able to settle the car on the middle lane;
	# ambient traffic is parked for this pure steering check
	main.traffic.active = false
	main.car.collision_mask = 0
	main.car.lane = 2
	main.car.global_position.x = main.car.lane_center_x(2)
	for i in 26:
		main.car.steer_by_pixels(-7.0)
		await get_tree().process_frame
	main.car.release_steer()
	await get_tree().create_timer(1.0).timeout
	main.car.collision_mask = 2
	main.traffic.active = true
	print("MIDDLE x=%.2f lane=%d" % [main.car.global_position.x, main.car.lane])
	assert(absf(main.car.global_position.x) < 0.8)
	await _shot("07b_middle_lane")

	# steer into the correct gate of the nearest pending row, then a wrong one
	await _steer_to_answer(true)
	await get_tree().create_timer(1.1).timeout
	await _shot("08_correct")
	await get_tree().create_timer(2.0).timeout
	await _steer_to_answer(false)
	await get_tree().create_timer(1.2).timeout
	await _shot("09_wrong")
	main.race.resume_after_feedback()
	await get_tree().create_timer(2.5).timeout
	await _shot("10_resume")

	# finish the level quickly by answering everything correctly
	await _finish_level()
	await get_tree().create_timer(1.2).timeout
	await _shot("11_result")

	# world gallery + reward gate + new modes
	main.ui.show_only("race")
	main.race.active = false
	# the tour teleports the player, so clear the course for clean environment shots
	for row in main.race.rows:
		row.visible = false
	if is_instance_valid(main.race._finish_arch):
		main.race._finish_arch.visible = false
	main.traffic.active = false
	for tc in main.traffic.get_children():
		tc.visible = false
	main.car.stopped = true
	main.car.target_speed = 0.0
	for env_id in ["city", "forest", "desert", "island", "mountains", "snow"]:
		main.world.apply_environment(env_id)
		main.camera.snap()
		await get_tree().create_timer(0.8).timeout
		await _shot("12_world_" + env_id)
	for tc in main.traffic.get_children():
		tc.visible = true
	main.traffic.active = true

	main.world.apply_environment("city")
	main.race._spawn_reward_gate()
	await get_tree().create_timer(0.9).timeout
	await _shot("13_reward_gate")

	for mode_level in _levels_with_modes(["words", "complete", "train", "memory"]):
		main.start_level(mode_level)
		await get_tree().create_timer(3.4).timeout
		await _shot("14_mode_%d" % mode_level)
		# every level must produce a full question set with exactly one correct option
		for q in GameState.questions:
			var d: Dictionary = q
			var opts: Array = d.get("options", [])
			var correct := 0
			for o in opts:
				if bool((o as Dictionary).get("correct", false)):
					correct += 1
			assert(opts.size() == 3 and correct == 1)
	print("QUESTIONS_OK ", GameState.questions.size())
	# memory mode must keep every label hidden until the row is close, then reveal it
	main.start_level(_level_with_mode("memory"))
	await get_tree().create_timer(3.6).timeout
	var mem_row: QuestionRow = null
	for r in main.race.rows:
		var rr: QuestionRow = r
		if rr.state == 0 and (mem_row == null or rr.position.z > mem_row.position.z):
			mem_row = rr
	assert(mem_row != null and mem_row.hidden)
	main.car.global_position.z = mem_row.position.z + 26.0
	await get_tree().create_timer(0.8).timeout
	await _shot("15_memory_hidden")
	main.car.global_position.z = mem_row.position.z + 14.0
	await get_tree().create_timer(0.9).timeout
	assert(mem_row.revealed)
	await _shot("16_memory_revealed")
	print("MEMORY_OK")

	print("HARNESS_DONE")
	get_tree().quit()


func _level_with_mode(mode: String) -> int:
	for lv in Content.levels:
		if String((lv as Dictionary).get("mode", "")) == mode:
			return int((lv as Dictionary).get("id", 1))
	return 1


func _levels_with_modes(modes: Array) -> Array:
	var ids: Array = []
	for mode in modes:
		ids.append(_level_with_mode(String(mode)))
	return ids


func _steer_to_answer(correct: bool) -> void:
	var row: QuestionRow = null
	var best := -1e9
	for r in main.race.rows:
		var rr: QuestionRow = r
		if rr.state == 0:
			var dist: float = rr.position.z - main.car.global_position.z
			if dist > best:
				best = dist
				row = rr
	if row == null:
		return
	var lane := row.correct_lane()
	if not correct:
		lane = (lane + 1) % 3
	main.car.lane = lane
	main.car.global_position.x = main.car.lane_center_x(lane)
	main.car.speed_scale = 1.0
	# wait until the row resolves
	var guard := 0
	while row.state == 0 and guard < 1500:
		await get_tree().process_frame
		guard += 1


func _finish_level() -> void:
	var started := Time.get_ticks_msec()
	var tick := 0
	while main.race.active and Time.get_ticks_msec() - started < 180000:
		if main.race.awaiting_continue:
			main.race.resume_after_feedback()
		var row: QuestionRow = null
		var nearest := -1e9
		for r in main.race.rows:
			var rr: QuestionRow = r
			if rr.state == 0 and rr.position.z > nearest:
				nearest = rr.position.z
				row = rr
		if row != null:
			# Jump close to the next question so a 16-question level runs in seconds.
			if nearest - main.car.global_position.z < -18.0:
				main.car.global_position.z = row.position.z + 16.0
			main.car.speed_scale = 1.0
			var lane := row.correct_lane()
			main.car.lane = lane
			main.car.global_position.x = main.car.lane_center_x(lane)
		if tick % 90 == 0:
			print("FIN z=%.1f q=%d/%d correct=%d wrong=%d hearts=%d" % [
				main.car.global_position.z, GameState.question_index, GameState.questions.size(),
				GameState.correct_count, GameState.wrong_count, GameState.hearts])
		tick += 1
		await get_tree().process_frame


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var path := "%s/%s.png" % [out_dir, name]
	img.save_png(path)
	var car_z: float = main.car.global_position.z
	print("SHOT ", path, " z=%.1f spd=%.1f correct=%d wrong=%d hearts=%d q=%d" % [
		car_z, main.car.current_speed, GameState.correct_count, GameState.wrong_count,
		GameState.hearts, GameState.question_index])
