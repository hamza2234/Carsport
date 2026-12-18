extends Node

## Photographs a roadside lesson sign once the game has spoken a prompt, so the
## board the child reads while driving is verified with real gameplay timing.

const OUT := "res://shots/sign_close.png"

var main: Node


func _ready() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(1.2).timeout
	main.start_level(_word_end_level())
	await get_tree().create_timer(1.0).timeout
	if main.race.paused:
		main.ui.hud.hide_feedback_panel()
		main._on_tutorial_closed()
	var label := await _wait_for_text(25.0)
	if label == null:
		print("SIGN_NO_TEXT")
		get_tree().quit(1)
		return
	print("level_color=", Content.level_color(GameState.current_level), " madd=", GameState.current_level.get("madd", "<none>"), " flat=", Mats.flat(Color("#2FA8A0"), 0.35, 0.35).albedo_color)
	var sign: Node3D = main.race._signs[0]
	for c in sign.get_children():
		if c is MeshInstance3D:
			var mi := c as MeshInstance3D
			var sm := mi.material_override as StandardMaterial3D
			print("mesh=", mi.name, " size=", (mi.mesh as BoxMesh).size if mi.mesh is BoxMesh else Vector3.ZERO, " color=", sm.albedo_color if sm else Color.BLACK)
	print("sign=", sign.position, " text=", label.text)
	main.car.global_position = Vector3(0.0, main.car.global_position.y, sign.position.z + 58.0)
	main.camera.snap()
	await get_tree().create_timer(1.2).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OUT)
	print("SIGN_SHOT_OK")
	get_tree().quit(0)


func _word_end_level() -> int:
	for lv in Content.levels:
		if String((lv as Dictionary).get("letter", "")) == "ط" and String((lv as Dictionary).get("stage", "")) == "words_end":
			return int((lv as Dictionary).get("id", 0))
	return 0


func _wait_for_text(timeout: float) -> Label3D:
	var elapsed := 0.0
	while elapsed < timeout:
		await get_tree().create_timer(0.5).timeout
		elapsed += 0.5
		for s in main.race._signs:
			for c in (s as Node).get_children():
				if c is Label3D and not (c as Label3D).text.is_empty():
					return c
	return null
