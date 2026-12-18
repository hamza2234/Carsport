extends Node

var main: Node


func _ready() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(1.2).timeout
	main.start_level(1)
	await get_tree().create_timer(0.6).timeout
	if main.race.paused:
		main.ui.hud.hide_feedback_panel()
		main._on_tutorial_closed()
	main.car.stopped = false
	main.car.speed_scale = 1.0
	main.car.target_speed = 30.0
	main.car.current_speed = 30.0
	for step in 14:
		main.car.stopped = false
		main.race.paused = false
		main.race.awaiting_continue = false
		main.ui.hud.hide_feedback_panel()
		main.car.speed_scale = 1.0
		main.car.target_speed = 30.0
		await get_tree().create_timer(1.0).timeout
		var z: float = main.car.global_position.z
		var near := 0
		var total := 0
		var bands := [0, 0, 0, 0]
		for tc in main.traffic.get_children():
			if not tc.visible:
				continue
			total += 1
			var gap: float = z - float(tc.global_position.z)
			if gap > 0.0 and gap < 220.0:
				near += 1
			if gap > 0.0:
				if gap < 50.0: bands[0] += 1
				elif gap < 100.0: bands[1] += 1
				elif gap < 200.0: bands[2] += 1
				elif gap < 320.0: bands[3] += 1
		var gaps: Array = []
		for tc in main.traffic.get_children():
			if tc.visible:
				gaps.append(int(z - float(tc.global_position.z)))
		gaps.sort()
		print("TRAFFIC z=%.0f ahead220=%d bands=%s nearest=%s" % [z, near, str(bands), str(gaps.slice(0, 6))])
		if step % 4 == 3:
			await RenderingServer.frame_post_draw
			var img := get_viewport().get_texture().get_image()
			img.save_png("res://shots/traffic_%d.png" % step)
	print("TRAFFIC_DONE")
	get_tree().quit()
