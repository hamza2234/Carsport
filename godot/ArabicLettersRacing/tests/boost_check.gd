extends Node

## Two checks: the pedal still boosts on the open road, and it does nothing at
## all while the question is being read (the child must hear the letter first).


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
	await get_tree().create_timer(1.2).timeout
	var base: float = main.car.current_speed
	main.car.boost = true
	await get_tree().create_timer(2.0).timeout
	var fast: float = main.car.current_speed
	var fx: bool = main.ui.hud._speed_fx.visible
	print("BOOST base=%.1f fast=%.1f ratio=%.2f fx=%s" % [base, fast, fast / maxf(base, 0.1), str(fx)])
	assert(fast > base * 1.8)
	assert(fx)
	main.car.boost = false

	# Now hold the pedal while the next question is spoken.
	var prompted := [false]
	main.race.prompt_started.connect(func(_q: Dictionary, _i: int, _t: int) -> void:
		prompted[0] = true)
	guard = 0.0
	while not prompted[0] and guard < 40.0:
		await get_tree().process_frame
		guard += get_process_delta_time()
	main._on_boost_changed(true)
	await get_tree().create_timer(0.4).timeout
	var during: bool = main.car.boost
	var scale_during: float = main.car.speed_scale
	var locked: bool = main.car.boost_locked
	print("LISTEN boost=%s locked=%s scale=%.2f speed=%.1f" % [str(during), str(locked), scale_during, main.car.current_speed])
	assert(locked, "the pedal is locked while the letter is read")
	assert(not during, "holding the pedal must not turn boost on")
	assert(scale_during == 0.0, "the car is held while the letter is read")
	main._on_boost_changed(false)
	print("BOOST_OK")
	get_tree().quit()
