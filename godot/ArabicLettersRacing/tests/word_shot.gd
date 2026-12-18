extends Node


func _ready() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(1.5).timeout
	main.start_level(4)
	await get_tree().create_timer(1.0).timeout
	if main.race.paused:
		main.ui.hud.hide_feedback_panel()
		main._on_tutorial_closed()
	await get_tree().create_timer(3.4).timeout
	# Park the car just before the first gate row so the question is read.
	var row: Node3D = main.race.rows[0]
	main.car.global_position.z = row.position.z + 24.0
	await get_tree().create_timer(2.6).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://shots/word_stage.png")
	print("WORD_SHOT_OK")
	get_tree().quit()
