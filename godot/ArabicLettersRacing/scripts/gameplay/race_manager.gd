class_name RaceManager
extends Node3D
## Owns the question flow: spawns rows ahead, plays prompts, judges answers.

signal prompt_started(question: Dictionary, index: int, total: int)
signal answer_resolved(correct: bool, question: Dictionary, chosen_text: String, gained: int)
signal race_completed(summary: Dictionary)
signal countdown_tick(step: int)
signal level_restarted
signal reward_collected(points: int)
signal options_revealed

const ROW_SPACING := 150.0
const ROW_COUNT := 4
const FIRST_ROW_Z := -110.0
const PROMPT_DISTANCE := 28.0
const REVEAL_DISTANCE := 22.0
const THINK_STOP_TIME := 0.9
const THINK_CRAWL := 0.62
const RECYCLE_BEHIND := 24.0
const RETRY_GAP := 90.0
const NEXT_GAP := 62.0

var car: CarController
var camera: CameraRig
var world: WorldBuilder
var rows: Array = []
var active := false
var paused := false
var awaiting_continue := false

var _next_assign := 0
var _countdown := 0.0
var _countdown_step := -1
var _finish_z := 0.0
var _finish_spawned := false
var _finish_arch: Node3D
var _last_wrong_row: QuestionRow
var _finish_pending := false
var _hint_elapsed := 0.0
var _think_timer := 0.0
var _hold_time := 0.0
var _crawl := THINK_CRAWL
var companion: Companion
var _reward_gate: RewardGate
var _reward_pending := false
const REWARD_STREAK := 3

## Presents scattered along the road, independent of the questions.
var _gifts: Array[Gift] = []
var _next_gift_z := 0.0
const GIFT_EVERY := 95.0
const GIFT_AHEAD := 260.0

## Roadside boards that repeat the element being asked, so the sound the child
## hears is also the shape the child sees while driving to the gates.
const LessonSignScript := preload("res://scripts/world/lesson_sign.gd")
## Traffic police car parked on the shoulder beside the question being asked.
const PoliceScript := preload("res://scripts/gameplay/police_checkpoint.gd")

var _police: Node3D
var _police_side := 1.0

var _signs: Array = []
var _sign_next_z := 0.0
const SIGN_EVERY := 118.0
const SIGN_AHEAD := 72.0
const SIGN_SIDE := 7.2


func setup(car_ref: CarController, cam: CameraRig, world_ref: WorldBuilder) -> void:
	car = car_ref
	camera = cam
	world = world_ref
	car.hit_gate.connect(_on_car_hit_gate)
	car.hit_traffic.connect(_on_car_hit_traffic)
	companion = Companion.new()
	companion.name = "Companion"
	add_child(companion)
	companion.setup(car)
	companion.global_position = car.global_position + Vector3(2.4, 2.0, -0.4)


func start_level(level: Dictionary) -> void:
	_clear_rows()
	GameState.start_level(level)
	world.apply_environment(String(level.get("environment", "city")))
	car.reset_to_start()
	car.hold = false
	for g in _gifts:
		if is_instance_valid(g):
			g.queue_free()
	_gifts.clear()
	_next_gift_z = 0.0
	car.target_speed = 0.0
	car.stopped = true
	active = true
	paused = false
	awaiting_continue = false
	_finish_pending = false
	_finish_spawned = false
	_finish_z = 0.0
	_next_assign = 0
	_last_wrong_row = null
	_hint_elapsed = 0.0
	_think_timer = 0.0
	_hold_time = 0.0
	_crawl = float(level.get("crawl", THINK_CRAWL))
	_reward_pending = false
	if is_instance_valid(_reward_gate):
		_reward_gate.queue_free()
	_reward_gate = null
	Sound.play_track(String(level.get("music", "city")))
	Sound.play_voice_queue(["cast_level_start"])

	for i in ROW_COUNT:
		var row := QuestionRow.new()
		row.name = "Row%d" % i
		row.position = Vector3(0, 0, FIRST_ROW_Z - float(i) * ROW_SPACING)
		add_child(row)
		rows.append(row)

	var color := Content.level_color(level)
	for i in ROW_COUNT:
		if i < GameState.questions.size():
			rows[i].setup(GameState.questions[i], color, i)
		else:
			rows[i].hide_row()
	_next_assign = ROW_COUNT

	_countdown = 3.4
	_countdown_step = -1
	Sound.start_engine()
	Sound.duck_music(false)
	_spawn_lesson_signs(Content.level_color(level))
	_reset_police()


func stop_level() -> void:
	active = false
	paused = false
	Sound.stop_engine()
	_clear_rows()
	if is_instance_valid(_police):
		_police.visible = false


func _clear_rows() -> void:
	for r in rows:
		if is_instance_valid(r):
			r.queue_free()
	rows.clear()
	if is_instance_valid(_finish_arch):
		_finish_arch.queue_free()
	_finish_arch = null
	for s in _signs:
		if is_instance_valid(s):
			s.queue_free()
	_signs.clear()


func _spawn_lesson_signs(color: Color) -> void:
	for s in _signs:
		if is_instance_valid(s):
			s.queue_free()
	_signs.clear()
	_sign_next_z = car.global_position.z - SIGN_AHEAD - SIGN_EVERY * 2.0
	for i in 2:
		var sign := LessonSignScript.new()
		sign.name = "LessonSign%d" % i
		sign.build(color)
		add_child(sign)
		sign.position = Vector3(SIGN_SIDE if i % 2 == 0 else -SIGN_SIDE, 0.0,
			car.global_position.z - SIGN_AHEAD - float(i) * SIGN_EVERY)
		_signs.append(sign)


func _reset_police() -> void:
	if not is_instance_valid(_police):
		_police = PoliceScript.new()
		_police.name = "Police"
		add_child(_police)
	_police.visible = false


## Parks the police car on the shoulder of the question the child is driving to and
## moves it to the next question once the car is 12 m past the old one.
func _tick_police() -> void:
	if not is_instance_valid(_police):
		return
	var row := _police_row()
	if row == null:
		_police.visible = false
		return
	var target_z := row.position.z + 6.0
	if absf(_police.position.z - target_z) > 0.5:
		_police_side = -_police_side
		_police.place(target_z, _police_side)
	else:
		_police.visible = true


func _police_row() -> QuestionRow:
	var car_z := car.global_position.z
	var best: QuestionRow = null
	for row in rows:
		var r: QuestionRow = row
		if r.state == 2 or not r.visible:
			continue
		# Still the question being asked while the car is within 12 m past it.
		if r.position.z > car_z + 12.0:
			continue
		if best == null or r.position.z > best.position.z:
			best = r
	return best


func _play_siren() -> void:
	# Two short police beeps on the prompt, so the stop reads as a checkpoint.
	Sound.play_sfx("beep", -2.0, 0.62)
	await get_tree().create_timer(0.18).timeout
	Sound.play_sfx("beep", -2.0, 0.74)


func _set_lesson_text(text: String) -> void:
	for s in _signs:
		if is_instance_valid(s):
			s.set_text(text)


func _tick_lesson_signs() -> void:
	for s in _signs:
		if not is_instance_valid(s):
			continue
		var sign: Node3D = s
		# The car drives towards -z, so a sign is still ahead while its z is lower.
		if sign.position.z <= car.global_position.z:
			continue
		# Passed: recycle it far ahead, on the other side of the road so the boards
		# never look like a wall of identical signs.
		sign.position = Vector3(-sign.position.x, 0.0, _sign_next_z)
		_sign_next_z -= SIGN_EVERY


func _process(delta: float) -> void:
	if not active:
		return
	if paused:
		return
	if _countdown > 0.0:
		_tick_countdown(delta)
		_tick_police()
		return

	_tick_thinking(delta)
	world.update_for_car(car.global_position.z)
	_tick_lesson_signs()
	_tick_police()
	var car_z := car.global_position.z
	var car_lane := _car_lane()
	_tick_reward_gate()
	_tick_gifts()

	for row in rows:
		var r: QuestionRow = row
		if r.state == 2:
			continue
		# Signed distance: negative while the row is still ahead of the car.
		var dist := r.position.z - car_z
		if r.state == 1:
			# Hide a resolved row as soon as it slips behind the chase camera so the
			# gate panels never fill the screen.
			if dist > 2.5 and r.visible:
				r.visible = false
			if dist > RECYCLE_BEHIND:
				_recycle(r)
			continue
		if not r.prompted and dist >= -PROMPT_DISTANCE:
			r.prompted = true
			_play_prompt(r)
		# Hidden labels come back only once the prompt is up, so the HUD has the options.
		if r.hidden and not r.revealed and dist >= -REVEAL_DISTANCE:
			r.reveal()
			options_revealed.emit()
		# A prompted row that the car reached (or slipped past) is judged once, and
		# only after the question has been heard from beginning to end.
		if r.prompted and dist >= -0.9:
			if Sound.is_voice_playing() or car.hold:
				continue
			_resolve(r, car_lane)

	if _finish_spawned and _finish_z != 0.0 and car_z < _finish_z:
		_complete_race()

	Sound.set_engine_pitch(0.72 + clampf(car.current_speed / 34.0, 0.0, 0.9))


func _tick_countdown(delta: float) -> void:
	_countdown -= delta
	var step := int(ceil(_countdown))
	if step != _countdown_step and step <= 3 and step >= 1:
		_countdown_step = step
		Sound.play_sfx("beep", 0.0, 1.0 + (3 - step) * 0.08)
		countdown_tick.emit(step)
	if _countdown <= 0.0:
		countdown_tick.emit(0)
		Sound.play_voice("ui_go")
		Sound.play_sfx("whoosh", 2.0, 1.2)
		car.stopped = false
		car.speed_scale = 1.0
		car.target_speed = GameState.level_speed_for(0)
		car.current_speed = maxf(car.current_speed, 2.0)


func _car_lane() -> int:
	var lane := int(round(car.global_position.x / 3.0)) + 1
	return clampi(lane, 0, 2)


func _prompt_clips(q: Dictionary) -> Array:
	# The builder names the exact clips a question needs, so the voice can never ask
	# for something the boards do not show. Missing clips are skipped instead of
	# muting the whole question.
	var explicit: Array = []
	for id in q.get("prompt", []):
		var clip := String(id)
		if clip != "" and Sound.has_voice(clip):
			explicit.append(clip)
	if not explicit.is_empty():
		return explicit
	var target := String(q.get("target_audio", ""))
	var ask := "ask_" + target
	if Sound.has_voice(ask):
		# "ذَا، ذَا. اذهب إلى طريق ذَا" - repeats the target and says what to do.
		return [ask]
	var clips: Array = [target]
	var first := true
	for o in q.get("options", []):
		var a := String((o as Dictionary).get("audio", ""))
		if a == "":
			continue
		if not first:
			clips.append("ui_or")
		clips.append(a)
		first = false
	return clips


func _play_prompt(row: QuestionRow) -> void:
	var q := row.question
	# Speaks "با ... با، أو، بو، أو، بي" instead of a long instruction sentence.
	var clips := _prompt_clips(q)
	Sound.play_voice_queue(clips)
	_hold_time = Sound.voice_queue_length(clips)
	_set_lesson_text(String(q.get("target_text", "")))
	prompt_started.emit(q, row.index, GameState.questions.size())
	_hint_elapsed = 0.0
	_think_timer = THINK_STOP_TIME
	car.speed_scale = 0.0
	car.boost = false
	car.boost_locked = true
	car.hold = true
	_play_siren()


func _tick_thinking(delta: float) -> void:
	_hold_time = maxf(_hold_time - delta, 0.0)
	if _think_timer <= 0.0 and _hold_time <= 0.0:
		# A restart or a crash can leave the throttle at zero while no prompt is
		# active; never let that survive into free driving.
		car.hold = false
		if car.speed_scale == 0.0:
			car.speed_scale = _crawl
		return
	# The car stays frozen until the last word of the question is heard, so a
	# child can never reach the gates before knowing what is asked. The measured
	# clip length keeps the hold honest even when the driver reports no playback.
	if _hold_time > 0.0 or Sound.is_voice_playing():
		_think_timer = maxf(_think_timer, 0.3)
		car.hold = true
		return
	_think_timer -= delta
	if _think_timer <= 0.0:
		car.hold = false
		car.speed_scale = _crawl


func replay_question() -> void:
	var q := GameState.current_question()
	if q.is_empty():
		return
	Sound.play_voice_queue(_prompt_clips(q))


func _resolve(row: QuestionRow, car_lane: int) -> void:
	row.state = 1
	var gate := row.gate_for_lane(car_lane)
	if gate == null:
		return
	if gate.is_correct:
		gate.open()
		Sound.play_sfx("success", 0.0)
		camera.add_shake(0.14)
		if companion != null:
			companion.cheer()
		var gained := GameState.register_correct(String(gate.option.get("text", "")))
		GameState.advance_question()
		var milestone: Array = ["cast_stars5"] if GameState.correct_count % 5 == 0 else []
		Sound.praise_for_queue(SaveGame.display_name(), GameState.correct_count, milestone)
		answer_resolved.emit(true, row.question, String(gate.option.get("text", "")), gained)
		_after_answer()
	else:
		_handle_wrong(row, gate)


func _on_car_hit_traffic(body: Node) -> void:
	if not active or paused:
		return
	# Bumping a car is a driving mistake, not a wrong answer: crash sound only,
	# then the race carries on at a slower speed.
	camera.add_shake(0.7)
	Sound.play_sfx("crash", 3.0)
	if companion != null:
		companion.sad()
	car.current_speed *= 0.45
	car.boost = false
	var hitbox := body as TrafficHitbox
	if hitbox != null and hitbox.traffic != null:
		var shove := hitbox.get_parent() as Node3D
		hitbox.traffic.call("shove", shove)


func _on_car_hit_gate(gate_node: Node) -> void:
	if not active or paused:
		return
	var gate := gate_node as Gate
	if gate == null or gate.is_correct:
		return
	var row := gate.get_parent() as QuestionRow
	if row == null or row.state != 0:
		return
	row.state = 1
	_handle_wrong(row, gate)


func _handle_wrong(row: QuestionRow, gate: Gate) -> void:
	paused = true
	awaiting_continue = true
	_last_wrong_row = row
	gate.explode()
	car.stop_car()
	car.speed_scale = 1.0
	camera.add_shake(0.65)
	Sound.play_sfx("crash", 3.0)
	if companion != null:
		companion.sad()
	GameState.register_wrong(String(gate.option.get("text", "")))
	var cg := row.correct_gate()
	if cg != null:
		cg.highlight_correct()
	var repeat: Array = _prompt_clips(row.question)
	Sound.play_voice_queue(["ui_wrong", "cast_wrong_retry"] + repeat)
	answer_resolved.emit(false, row.question, String(gate.option.get("text", "")), 0)


func restart_level() -> void:
	awaiting_continue = false
	_last_wrong_row = null
	var level: Dictionary = GameState.current_level
	if level.is_empty():
		return
	start_level(level)
	level_restarted.emit()


func resume_after_feedback() -> void:
	if not awaiting_continue:
		return
	awaiting_continue = false
	paused = false
	var row := _last_wrong_row
	_last_wrong_row = null
	if GameState.out_of_hearts():
		_complete_race()
		return
	# A traffic crash has no row to rebuild: resume the run on the open road.
	if is_instance_valid(row):
		_retry_row(row)
	car.boost_locked = false
	car.speed_scale = 1.0
	car.resume_car(GameState.level_speed_for(GameState.question_index))


func _retry_row(row: QuestionRow) -> void:
	var color := Content.level_color(GameState.current_level)
	row.setup(row.question, color, row.index)
	var pending: Array = []
	for r in rows:
		var rr: QuestionRow = r
		if rr != row and rr.state == 0:
			pending.append(rr)
	pending.sort_custom(func(a, b): return a.position.z > b.position.z)
	var z := car.global_position.z - RETRY_GAP
	row.position.z = z
	row.visible = true
	for rr in pending:
		rr.position.z = z - ROW_SPACING
		z -= ROW_SPACING


func _after_answer() -> void:
	if GameState.streak > 0 and GameState.streak % REWARD_STREAK == 0 and not _reward_pending:
		_spawn_reward_gate()
	var answered := GameState.question_index
	if answered >= GameState.questions.size():
		_spawn_finish()
		return
	var speed := GameState.level_speed_for(answered)
	# Full throttle again after a correct answer, with a short boost for the win.
	car.boost_locked = false
	car.speed_scale = 1.0
	car.target_speed = speed + 2.5
	_pull_next_row()


## The next question must not wait for a 200 m drive: as soon as a gate is behind
## the car, the pending rows slide forward so the next prompt starts within seconds.
func _pull_next_row() -> void:
	var next: QuestionRow = null
	for r in rows:
		var rr: QuestionRow = r
		if rr.state == 0 and (next == null or rr.position.z > next.position.z):
			next = rr
	if next == null:
		return
	var shift := (car.global_position.z - NEXT_GAP) - next.position.z
	if shift <= 0.0:
		return
	for r in rows:
		var rr: QuestionRow = r
		if rr.state == 0:
			rr.position.z += shift
	if is_instance_valid(_reward_gate) and _reward_pending:
		_reward_gate.position.z = maxf(_reward_gate.position.z, car.global_position.z - 26.0)


func _spawn_reward_gate() -> void:
	_reward_pending = true
	_reward_gate = RewardGate.new()
	_reward_gate.name = "RewardGate"
	add_child(_reward_gate)
	var gate_z := car.global_position.z - 30.0
	for r in rows:
		var rr: QuestionRow = r
		if rr.state == 0:
			# Keep the bonus arch in the gap before the next row so it never overlaps a question.
			gate_z = maxf(gate_z, rr.position.z + 20.0)
			break
	_reward_gate.position = Vector3(0, 0, gate_z)
	_reward_gate.collected.connect(_on_reward_collected)
	Sound.play_voice_queue(["cast_reward"])


func _on_reward_collected(points: int) -> void:
	_reward_pending = false
	GameState.score += points
	GameState.score_changed.emit(GameState.score, GameState.streak)
	Sound.play_sfx("reward", 0.0)
	if companion != null:
		companion.cheer()
	reward_collected.emit(points)


func _tick_reward_gate() -> void:
	if not is_instance_valid(_reward_gate) or not _reward_pending:
		return
	if car.global_position.z < _reward_gate.position.z + 0.5:
		_reward_gate.collect()


## Keeps one present in view every GIFT_EVERY metres and collects the ones the
## car drives into.
func _tick_gifts() -> void:
	if not active or paused:
		return
	if _next_gift_z == 0.0:
		_next_gift_z = car.global_position.z - 60.0
	var guard := 0
	while _next_gift_z > car.global_position.z - GIFT_AHEAD and guard < 8:
		guard += 1
		var gift := Gift.new()
		gift.name = "Gift"
		add_child(gift)
		var lane: int = randi() % 3
		gift.position = Vector3(car.lane_center_x(lane), 0.0, _next_gift_z)
		gift.collected.connect(_on_gift_collected)
		_gifts.append(gift)
		_next_gift_z -= GIFT_EVERY
	var alive: Array[Gift] = []
	for g in _gifts:
		if not is_instance_valid(g):
			continue
		if g.global_position.z > car.global_position.z + 12.0:
			g.queue_free()
			continue
		if absf(g.global_position.x - car.global_position.x) < 2.1 and absf(g.global_position.z - car.global_position.z) < 2.4:
			g.collect()
			continue
		alive.append(g)
	_gifts = alive


func _on_gift_collected(points: int) -> void:
	GameState.score += points
	GameState.score_changed.emit(GameState.score, GameState.streak)
	Sound.play_sfx("star", 0.0)
	if companion != null:
		companion.cheer()


func _spawn_finish() -> void:
	if _finish_spawned:
		return
	_finish_spawned = true
	_finish_z = car.global_position.z - 58.0
	_finish_arch = _build_finish_arch()
	_finish_arch.position = Vector3(0, 0, _finish_z)
	add_child(_finish_arch)
	Sound.play_voice("ui_level_done")


func _build_finish_arch() -> Node3D:
	var root := Node3D.new()
	root.name = "FinishArch"
	var pillar := BoxMesh.new()
	pillar.size = Vector3(0.4, 5.0, 0.4)
	for side in [-1.0, 1.0]:
		var mi := MeshInstance3D.new()
		mi.mesh = pillar
		mi.material_override = Mats.frame(Color(1.0, 0.85, 0.3))
		mi.position = Vector3(side * 5.0, 2.5, 0)
		root.add_child(mi)
	var beam := MeshInstance3D.new()
	var beam_mesh := BoxMesh.new()
	beam_mesh.size = Vector3(10.4, 1.2, 0.4)
	beam.mesh = beam_mesh
	beam.material_override = Mats.flat(Color(0.95, 0.95, 0.95), 0.6)
	beam.position = Vector3(0, 5.0, 0)
	root.add_child(beam)
	var label := Label3D.new()
	label.text = "النهاية"
	label.font = load("res://assets/fonts/Almarai-ExtraBold.ttf")
	label.font_size = 180
	label.pixel_size = 0.006
	label.outline_size = 26
	label.modulate = Color(0.1, 0.15, 0.3)
	label.position = Vector3(0, 5.0, 0.24)
	root.add_child(label)
	for i in 10:
		var stripe := MeshInstance3D.new()
		var sm := BoxMesh.new()
		sm.size = Vector3(1.0, 0.3, 0.5)
		stripe.mesh = sm
		stripe.material_override = Mats.flat(Color(0.08, 0.08, 0.1) if i % 2 == 0 else Color(0.95, 0.95, 0.95), 0.7)
		stripe.position = Vector3(-4.5 + float(i), 0.15, 0)
		root.add_child(stripe)
	return root


func _recycle(row: QuestionRow) -> void:
	if _next_assign >= GameState.questions.size():
		row.hide_row()
		return
	var lowest := 1e9
	for r in rows:
		var rr: QuestionRow = r
		if rr != row and rr.state != 2:
			lowest = minf(lowest, rr.position.z)
	if lowest > 1e8:
		lowest = car.global_position.z - ROW_SPACING
	var color := Content.level_color(GameState.current_level)
	row.position.z = lowest - ROW_SPACING
	row.visible = true
	row.setup(GameState.questions[_next_assign], color, _next_assign)
	_next_assign += 1


func _complete_race() -> void:
	if not active:
		return
	active = false
	Sound.stop_engine()
	Sound.play_sfx("reward", 0.0)
	var summary := GameState.finish_level()
	race_completed.emit(summary)
