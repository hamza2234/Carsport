extends Node

## The car must stand still until the question has been read to the end, even if
## the child keeps the pedal down.


func _ready() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(1.0).timeout
	main.start_level(1)
	await get_tree().create_timer(0.6).timeout
	if main.race.paused:
		main.ui.hud.hide_feedback_panel()
		main._on_tutorial_closed()
	var sound: Node = get_node("/root/Sound")
	var guard := 0.0
	while main.car.stopped and guard < 12.0:
		await get_tree().create_timer(0.1).timeout
		guard += 0.1

	var seen := [false]
	main.race.prompt_started.connect(func(_q: Dictionary, _i: int, _t: int) -> void:
		seen[0] = true)
	guard = 0.0
	while not seen[0] and guard < 40.0:
		await get_tree().process_frame
		guard += get_process_delta_time()
	assert(seen[0], "the first question never started")

	# Pedal to the floor while the question is being read.
	main._on_boost_changed(true)
	var z0: float = main.car.global_position.z
	await get_tree().create_timer(1.2).timeout
	var moved: float = absf(main.car.global_position.z - z0)
	print("HOLD hold=%s speed=%.2f moved=%.3f boost=%s voice=%s" % [
		str(main.car.hold), main.car.current_speed, moved,
		str(main.car.boost), str(sound.is_voice_playing())])
	assert(main.car.hold, "the car must be held while the question is read")
	assert(main.car.current_speed < 0.4, "the car must not move while the question is read")
	assert(moved < 0.2, "the car drifted %.2f m while the question was read" % moved)
	assert(not main.car.boost, "boost must stay locked while the question is read")

	guard = 0.0
	while main.car.hold and guard < 30.0:
		await get_tree().create_timer(0.1).timeout
		guard += 0.1
	await get_tree().create_timer(0.4).timeout
	print("RELEASE hold=%s scale=%.2f speed=%.2f" % [
		str(main.car.hold), main.car.speed_scale, main.car.current_speed])
	assert(not main.car.hold, "the car must be released once the question ends")
	assert(main.car.speed_scale > 0.0, "the crawl must resume after the question")
	main._on_boost_changed(false)
	print("HOLD_OK")
	get_tree().quit()
