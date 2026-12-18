extends Node

## Captures the level list so the new word stages can be checked by eye.


func _ready() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(1.6).timeout
	main.ui.show_only("levels")
	await get_tree().create_timer(0.8).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://shots/levels_list.png")
	print("LEVELS_SHOT_OK")
	get_tree().quit()
