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
	await get_tree().create_timer(2.0).timeout
	print("RELEASE speed=%.1f fx=%s" % [main.car.current_speed, str(main.ui.hud._speed_fx.visible)])
	assert(main.car.current_speed < fast)
	print("BOOST_OK")
	get_tree().quit()
