extends Node3D
## Bootstraps the 3D world, the car, the camera, the race flow and the UI.

var world: WorldBuilder
var car: CarController
var camera: CameraRig
var race: RaceManager
var traffic: Traffic
var ui: UiRoot
var showroom: Showroom

var current_level_id := 1
var in_race := false
var paused := false

var _dragging := false
var _drag_accum := 0.0


func _ready() -> void:
	randomize()
	world = WorldBuilder.new()
	world.name = "World"
	add_child(world)

	car = CarController.new()
	car.name = "Car"
	add_child(car)

	showroom = Showroom.new()
	showroom.name = "Showroom"
	add_child(showroom)
	showroom.set_active(false)

	camera = CameraRig.new()
	camera.name = "ChaseCamera"
	camera.target = car
	add_child(camera)

	race = RaceManager.new()
	race.name = "RaceManager"
	add_child(race)
	race.setup(car, camera, world)
	race.prompt_started.connect(_on_prompt_started)
	race.options_revealed.connect(_on_options_revealed)
	race.answer_resolved.connect(_on_answer_resolved)
	race.race_completed.connect(_on_race_completed)
	race.countdown_tick.connect(_on_countdown_tick)
	race.level_restarted.connect(_on_level_restarted)
	race.reward_collected.connect(_on_reward_collected)

	traffic = Traffic.new()
	traffic.name = "Traffic"
	add_child(traffic)
	traffic.setup(car)

	ui = UiRoot.new()
	ui.name = "UI"
	add_child(ui)
	_connect_ui()

	GameState.score_changed.connect(_on_score_changed)
	GameState.hearts_changed.connect(_on_hearts_changed)

	Sound.play_track("city")
	_enter_menu()
	_play_welcome()


func _process(_delta: float) -> void:
	if ui == null or car == null:
		return
	var intensity := 0.0
	if in_race and car.boost and not car.stopped:
		intensity = clampf(car.current_speed / 42.0, 0.0, 1.0)
	ui.hud.set_speed_fx(intensity)


func _on_reward_collected(points: int) -> void:
	ui.hud.show_toast("طريق المكافآت!  +%d" % points)


func _play_welcome() -> void:
	if SaveGame.display_name() != "":
		Sound.play_voice_queue(["cast_welcome", "cast_companion"])
	else:
		Sound.play_voice("cast_welcome")


func _connect_ui() -> void:
	ui.play_pressed.connect(_on_play_pressed)
	ui.pause_pressed.connect(_on_pause_pressed)
	ui.resume_pressed.connect(_on_resume_pressed)
	ui.continue_pressed.connect(_on_continue_pressed)
	ui.tutorial_closed.connect(_on_tutorial_closed)
	ui.listen_pressed.connect(_on_listen_pressed)
	ui.retry_pressed.connect(_on_retry_pressed)
	ui.next_pressed.connect(_on_next_pressed)
	ui.menu_pressed.connect(_on_menu_pressed)
	ui.car_selected.connect(_on_car_selected)
	ui.boost_changed.connect(_on_boost_changed)
	ui.camera_pressed.connect(_on_camera_pressed)


func _on_boost_changed(active: bool) -> void:
	if car != null and not car.boost_locked:
		car.boost = active


# ------------------------------------------------------------------ screens
func _enter_menu() -> void:
	in_race = false
	paused = false
	race.stop_level()
	traffic.stop()
	car.reset_to_start()
	car.stopped = true
	car.target_speed = 0.0
	world.reset_chunks()
	world.apply_environment("city")
	Sound.play_track("city")
	world.visible = false
	car.visible = false
	showroom.set_active(true)
	showroom.refresh_car(SaveGame.selected_car)
	camera.attract = false
	camera.lobby = true
	camera.snap_lobby()
	ui.show_only("menu")
	ui.show_pause(false)
	ui.hud.reset()
	ui.hud.set_pedal_hint(false)
	Sound.duck_music(false)


func start_level(level_id: int) -> void:
	var level := Content.level_by_id(level_id)
	if level.is_empty():
		return
	current_level_id = level_id
	in_race = true
	paused = false
	showroom.set_active(false)
	world.visible = true
	car.visible = true
	camera.lobby = false
	camera.attract = false
	ui.show_only("race")
	ui.hud.reset()
	car.reset_to_start()
	world.reset_chunks()
	camera.snap()
	race.start_level(level)
	traffic.start(float(level.get("base_speed", 14.0)))
	traffic.set_letters(Content.letters_for_level(level))
	var find_lines := {
		"alif": "cast_find_alif", "waw": "cast_find_waw", "ya": "cast_find_ya",
		"mixed": "cast_find_mixed", "words": "cast_find_words", "letters": "cast_find_letters",
		"hunt": "cast_find_letters", "train": "cast_find_train", "memory": "cast_find_memory",
		"word_start": "cast_find_start", "word_end": "cast_find_end",
	}
	var find_line: String = String(find_lines.get(String(level.get("mode", "listen")), "cast_ready"))
	Sound.play_voice_queue(["cast_ready", find_line])
	ui.hud.set_cards_visible(not bool(level.get("hide_cards", false)))
	if current_level_id == 1 and not SaveGame.seen_tutorial:
		SaveGame.seen_tutorial = true
		SaveGame.save_profile()
		ui.hud.show_tutorial()
		race.paused = true
	ui.hud.set_question(0, GameState.questions.size(), {})
	Sound.duck_music(false)


func _on_play_pressed(level_id: int) -> void:
	if level_id <= 0:
		level_id = _first_playable_level()
	start_level(level_id)


func _first_playable_level() -> int:
	for lv in Content.levels:
		var id := int(lv.get("id", 1))
		if SaveGame.is_level_unlocked(id) and SaveGame.stars_for(id) == 0:
			return id
	return 1


func _on_pause_pressed() -> void:
	if not in_race or paused:
		return
	paused = true
	race.paused = true
	ui.show_pause(true)


func _on_resume_pressed() -> void:
	paused = false
	race.paused = false
	ui.show_pause(false)


func _on_continue_pressed() -> void:
	race.resume_after_feedback()


func _on_tutorial_closed() -> void:
	if in_race:
		race.paused = false


func _on_listen_pressed() -> void:
	race.replay_question()


func _on_retry_pressed() -> void:
	ui.show_pause(false)
	start_level(current_level_id)


func _on_next_pressed() -> void:
	var next_id := current_level_id + 1
	if next_id <= Content.levels.size():
		start_level(next_id)


func _on_menu_pressed() -> void:
	_enter_menu()


func _on_car_selected(car_id: String) -> void:
	car.set_car(car_id)
	showroom.refresh_car(car_id)
	ui.garage.refresh()


func _on_camera_pressed() -> void:
	if not in_race:
		return
	camera.cycle_view()
	ui.hud.show_toast("زاوية الكاميرا %d" % (camera.view_mode + 1))


# ------------------------------------------------------------------ race events
func _on_prompt_started(question: Dictionary, index: int, total: int) -> void:
	ui.hud.set_question(index, total, question)


func _on_options_revealed() -> void:
	ui.hud.reveal_options()


func _on_answer_resolved(correct: bool, question: Dictionary, chosen: String, gained: int) -> void:
	var options: Array = question.get("options", [])
	var correct_lane := -1
	var chosen_lane := -1
	for i in options.size():
		if bool((options[i] as Dictionary).get("correct", false)):
			correct_lane = i
		if String((options[i] as Dictionary).get("text", "")) == chosen:
			chosen_lane = i
	if correct:
		ui.hud.show_correct(gained, SaveGame.display_name())
		ui.hud.highlight_option(correct_lane, true)
		Input.vibrate_handheld(40)
	else:
		ui.hud.show_wrong(question, chosen)
		ui.hud.highlight_option(chosen_lane, false)
		ui.hud.highlight_option(correct_lane, true)
		Input.vibrate_handheld(180)
		_auto_retry_after_feedback()


func _auto_retry_after_feedback() -> void:
	# Kids should not have to hunt for a button: the same question comes back on its own.
	await get_tree().create_timer(6.0).timeout
	if not in_race or not race.awaiting_continue:
		return
	ui.hud.hide_feedback_panel()
	race.resume_after_feedback()


func _on_level_restarted() -> void:
	ui.hud.reset()
	ui.hud.set_question(0, GameState.questions.size(), {})
	camera.snap()


func _on_countdown_tick(step: int) -> void:
	if step > 0:
		ui.hud.show_countdown(str(step))
	else:
		ui.hud.show_countdown("انطلق!")
	ui.hud.set_pedal_hint(step > 0)


func _on_race_completed(summary: Dictionary) -> void:
	in_race = false
	paused = false
	traffic.stop()
	await get_tree().create_timer(0.6).timeout
	ui.show_only("result")
	ui.result.show_summary(summary)


func _on_score_changed(score: int, streak: int) -> void:
	ui.hud.set_score(score, streak)


func _on_hearts_changed(hearts: int) -> void:
	ui.hud.set_hearts(hearts)


# ------------------------------------------------------------------ input
func _unhandled_input(event: InputEvent) -> void:
	if not in_race or paused:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			_dragging = true
			_drag_accum = 0.0
		else:
			_dragging = false
			car.release_steer()
	elif event is InputEventScreenDrag and _dragging:
		_accumulate_drag(event.relative.x)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = event.pressed
		_drag_accum = 0.0
		if not event.pressed:
			car.release_steer()
	elif event is InputEventMouseMotion and _dragging:
		_accumulate_drag(event.relative.x)
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_RIGHT or event.keycode == KEY_D:
			car.request_lane(1)
		elif event.keycode == KEY_LEFT or event.keycode == KEY_A:
			car.request_lane(-1)
		elif event.keycode == KEY_SPACE:
			race.replay_question()


func _accumulate_drag(dx: float) -> void:
	# Pure continuous steering: no lane jumps, so the car can stop on the middle lane.
	car.steer_by_pixels(dx * clampf(SaveGame.drag_sensitivity, 0.25, 3.0))


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if paused:
			_on_resume_pressed()
		elif in_race:
			_on_pause_pressed()
		elif ui != null and ui.current_screen() != "menu":
			_enter_menu()
		else:
			get_tree().quit()
