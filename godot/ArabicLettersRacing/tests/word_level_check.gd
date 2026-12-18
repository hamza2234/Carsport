extends Node

## Answers every question of a "words start with" level through the real resolve
## path, then crosses the finish arch, so the whole level flow is exercised.


var main: Node


func _ready() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(1.5).timeout
	var mode := "word_start"
	for arg in OS.get_cmdline_user_args():
		mode = String(arg)
	var level_id := 0
	for lv in Content.levels:
		if String((lv as Dictionary).get("mode", "")) == mode:
			level_id = int((lv as Dictionary).get("id", 0))
			break
	assert(level_id > 0, "no word_start level in the content")
	main.start_level(level_id)
	await get_tree().create_timer(0.8).timeout
	if main.race.paused:
		main.ui.hud.hide_feedback_panel()
		main._on_tutorial_closed()
	await get_tree().create_timer(1.2).timeout
	print("WORD_LEVEL questions=%d mode=%s" % [
		GameState.questions.size(), String(GameState.current_level.get("mode", ""))])

	var total := GameState.questions.size()
	for i in total:
		var row: QuestionRow = null
		for r in main.race.rows:
			var rr: QuestionRow = r
			if rr.state == 0 and (row == null or rr.position.z > row.position.z):
				row = rr
		assert(row != null, "a pending row must exist for question %d" % i)
		main.car.global_position.z = row.position.z + 1.0
		main.race._resolve(row, row.correct_lane())
		if main.race.awaiting_continue:
			main.race.resume_after_feedback()
		# Slip past the answered row so the manager recycles it for the next question.
		main.car.global_position.z = row.position.z - 30.0
		await get_tree().process_frame
		await get_tree().process_frame
		await get_tree().create_timer(0.15).timeout

	assert(GameState.question_index == total, "every question must be answered")
	assert(GameState.correct_count == total, "all answers were the correct gate")
	assert(main.race._finish_arch != null, "the finish arch must appear after the last answer")

	main.car.global_position.z = main.race._finish_z - 6.0
	main.car.speed_scale = 1.0
	var waited := 0
	while main.race.active and waited < 1200:
		main.car.global_position.z -= 0.4
		waited += 1
		await get_tree().process_frame
	var stars := SaveGame.stars_for(level_id)
	print("WORD_LEVEL level=%d active=%s correct=%d wrong=%d stars=%d" % [
		level_id, str(main.race.active), GameState.correct_count, GameState.wrong_count, stars])
	assert(not main.race.active, "crossing the arch must end the race")
	assert(stars == 3, "a clean run must earn three stars")
	print("WORD_LEVEL_OK")
	get_tree().quit()
