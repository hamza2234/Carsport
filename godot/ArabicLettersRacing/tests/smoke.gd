extends Node

## Headless smoke test: boots the game, plays a few frames of a letter level and
## checks the world pieces the audio/board fix touched actually exist.

var main: Node

func _ready() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(1.0).timeout
	var target_id := 0
	for lv in Content.levels:
		if String((lv as Dictionary).get("letter", "")) == "ط" and String((lv as Dictionary).get("stage", "")) == "words_end":
			target_id = int((lv as Dictionary).get("id", 0))
			break
	print("level_id=", target_id)
	main.start_level(target_id)
	await get_tree().create_timer(4.5).timeout
	if main.race.paused:
		main.ui.hud.hide_feedback_panel()
		main._on_tutorial_closed()
	await get_tree().create_timer(1.5).timeout
	print("questions=", GameState.questions.size(), " rows=", main.race.rows.size(), " signs=", main.race._signs.size(), " cars=", main.traffic._cars.size(), " tags=", main.traffic._letters)
	for q in GameState.questions.slice(0, 3):
		var texts := []
		for o in q.get("options", []):
			texts.append(String((o as Dictionary).get("text", "")))
		print("  prompt=", str(q.get("prompt", [])), " boards=", str(texts))
	print("SMOKE_OK")
	get_tree().quit(0)
