extends Node3D
## Bootstraps the 3D world, the car, the camera, the race flow and the UI.

var world: WorldBuilder
var car: CarController
var camera: CameraRig
var race: RaceManager
var ui: UiRoot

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

	camera = CameraRig.new()
	camera.name = "ChaseCamera"
	camera.target = car
	add_child(camera)

	race = RaceManager.new()
	race.name = "RaceManager"
	add_child(race)
	race.setup(car, camera, world)
	race.prompt_started.connect(_on_prompt_started)
	race.answer_resolved.connect(_on_answer_resolved)
	race.race_completed.connect(_on_race_completed)
	race.countdown_tick.connect(_on_countdown_tick)

	ui = UiRoot.new()
	ui.name = "UI"
	add_child(ui)
	_connect_ui()

	GameState.score_changed.connect(_on_score_changed)
	GameState.hearts_changed.connect(_on_hearts_changed)

	Sound.play_music()
	_enter_menu()


func _connect_ui() -> void:
	ui.play_pressed.connect(_on_play_pressed)
	ui.pause_pressed.connect(_on_pause_pressed)
	ui.resume_pressed.connect(_on_resume_pressed)
	ui.continue_pressed.connect(_on_continue_pressed)
	ui.listen_pressed.connect(_on_listen_pressed)
	ui.retry_pressed.connect(_on_retry_pressed)
	ui.next_pressed.connect(_on_next_pressed)
	ui.menu_pressed.connect(_on_menu_pressed)
	ui.car_selected.connect(_on_car_selected)


# ------------------------------------------------------------------ screens
func _enter_menu() -> void:
	in_race = false
	paused = false
	race.stop_level()
	car.reset_to_start()
	car.stopped = true
	car.target_speed = 0.0
	world.apply_environment("city")
	camera.attract = true
	ui.show_only("menu")
	ui.show_pause(false)
	ui.hud.reset()
	Sound.duck_music(false)


func start_level(level_id: int) -> void:
	var level := Content.level_by_id(level_id)
	if level.is_empty():
		return
	current_level_id = level_id
	in_race = true
	paused = false
	camera.attract = false
	ui.show_only("race")
	ui.hud.reset()
	camera.snap()
	race.start_level(level)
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
	ui.garage.refresh()


# ------------------------------------------------------------------ race events
func _on_prompt_started(question: Dictionary, index: int, total: int) -> void:
	ui.hud.set_question(index, total, question)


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


func _on_countdown_tick(step: int) -> void:
	if step > 0:
		ui.hud.show_countdown(str(step))
	else:
		ui.hud.show_countdown("انطلق!")


func _on_race_completed(summary: Dictionary) -> void:
	in_race = false
	paused = false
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
	elif event is InputEventScreenDrag and _dragging:
		_accumulate_drag(event.relative.x)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = event.pressed
		_drag_accum = 0.0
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
	_drag_accum += dx
	var threshold := 58.0 / clampf(SaveGame.drag_sensitivity, 0.25, 3.0)
	if absf(_drag_accum) >= threshold:
		car.request_lane(1 if _drag_accum > 0.0 else -1)
		_drag_accum = 0.0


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
