extends Node

## Headless check for the menu stage and the police checkpoint: the menu must show
## the showroom and no road, a level must swap back to the road, and the police car
## must sit on the shoulder of the question the child is driving to.

var main: Node


func _ready() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(1.2).timeout

	var menu_ok: bool = main.showroom.visible and not main.world.visible and not main.car.visible
	var lobby_ok: bool = main.camera.lobby
	print("menu showroom=", main.showroom.visible, " world=", main.world.visible,
			" car=", main.car.visible, " lobby_cam=", main.camera.lobby)

	var level_id := int((Content.levels[0] as Dictionary).get("id", 1))
	main.start_level(level_id)
	await get_tree().create_timer(0.8).timeout
	if main.race.paused:
		main._on_tutorial_closed()
	await get_tree().create_timer(0.5).timeout

	var race_ok: bool = not main.showroom.visible and main.world.visible and main.car.visible
	var police: Node3D = main.race._police
	var police_ok: bool = police != null and police.visible
	var row_ok := false
	if police_ok:
		var row: Node3D = main.race._police_row()
		row_ok = row != null and absf(police.position.z - (row.position.z + 6.0)) < 1.0
		print("police z=", police.position.z, " x=", police.position.x, " row z=", row.position.z)

	# The camera button must be a real button, and the pedal hint must show while
	# the countdown still holds the car.
	var hud_ok: bool = main.ui.hud._cam_btn != null and main.ui.hud._cam_btn.custom_minimum_size.x <= 80.0
	var hint_ok: bool = main.ui.hud._pedal_hint != null
	main.ui.hud.set_pedal_hint(true)
	var hint_visible: bool = main.ui.hud._pedal_hint.visible

	main.camera.cycle_view()
	var view_ok: bool = main.camera.view_mode == 1

	print("race=", race_ok, " police=", police_ok, " police_row=", row_ok,
			" hud=", hud_ok, " hint=", hint_ok and hint_visible, " view=", view_ok)

	if menu_ok and lobby_ok and race_ok and police_ok and row_ok and hud_ok and hint_ok and hint_visible and view_ok:
		print("LOBBY_OK")
		get_tree().quit(0)
	else:
		print("LOBBY_FAIL")
		get_tree().quit(1)
