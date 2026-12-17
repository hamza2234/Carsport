extends Node
## Global game state: current screen, active level run, score and hearts.

enum Screen { MENU, LEVELS, GARAGE, SETTINGS, RACE, RESULT }

signal screen_changed(screen: int)
signal score_changed(score: int, streak: int)
signal hearts_changed(hearts: int)
signal question_started(index: int, total: int, question: Dictionary)
signal question_answered(correct: bool, question: Dictionary, chosen_text: String)
signal race_finished(summary: Dictionary)

const MAX_HEARTS := 3

var screen: int = Screen.MENU
var current_level: Dictionary = {}
var questions: Array = []
var question_index := 0
var score := 0
var hearts := MAX_HEARTS
var correct_count := 0
var wrong_count := 0
var _missed_current := false
var streak := 0
var best_streak := 0
var speed := 0.0
var running := false


func set_screen(value: int) -> void:
	if screen == value:
		return
	screen = value
	screen_changed.emit(value)


func start_level(level: Dictionary) -> void:
	current_level = level
	var count := int(level.get("questions", 8))
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	questions = QuestionBuilder.build(level, Content.data, count, rng)
	question_index = 0
	score = 0
	hearts = MAX_HEARTS
	correct_count = 0
	wrong_count = 0
	_missed_current = false
	streak = 0
	best_streak = 0
	speed = float(level.get("base_speed", 14.0))
	running = true
	score_changed.emit(score, streak)
	hearts_changed.emit(hearts)


func current_question() -> Dictionary:
	if question_index < 0 or question_index >= questions.size():
		return {}
	return questions[question_index]


func question_total() -> int:
	return questions.size()


func announce_question() -> void:
	var q := current_question()
	if q.is_empty():
		return
	question_started.emit(question_index, questions.size(), q)


func register_correct(chosen_text: String, extra: int = 0) -> int:
	streak += 1
	best_streak = maxi(best_streak, streak)
	var gained := 100 + int(round(speed)) + (streak - 1) * 20 + extra
	score += gained
	if not _missed_current:
		correct_count += 1
	score_changed.emit(score, streak)
	question_answered.emit(true, current_question(), chosen_text)
	return gained


func register_wrong(chosen_text: String) -> void:
	streak = 0
	_missed_current = true
	wrong_count += 1
	hearts = maxi(0, hearts - 1)
	hearts_changed.emit(hearts)
	score_changed.emit(score, streak)
	question_answered.emit(false, current_question(), chosen_text)


func advance_question() -> void:
	_missed_current = false
	question_index += 1


func out_of_hearts() -> bool:
	return hearts <= 0


func finish_level() -> Dictionary:
	running = false
	var total := maxi(questions.size(), 1)
	var accuracy := float(correct_count) / float(total)
	var earned := 0
	if hearts > 0:
		if accuracy >= 0.9:
			earned = 3
		elif accuracy >= 0.65:
			earned = 2
		elif accuracy >= 0.4:
			earned = 1
	else:
		earned = 1 if accuracy >= 0.5 else 0
	var level_id := int(current_level.get("id", 1))
	SaveGame.record_level(level_id, earned, score)
	var summary := {
		"level_id": level_id,
		"level_title": String(current_level.get("title", "")),
		"score": score,
		"stars": earned,
		"correct": correct_count,
		"wrong": wrong_count,
		"total": questions.size(),
		"accuracy": accuracy,
		"best_streak": best_streak,
		"completed": hearts > 0,
	}
	race_finished.emit(summary)
	return summary


func level_speed_for(index: int) -> float:
	return float(current_level.get("base_speed", 14.0)) + float(current_level.get("speed_step", 0.8)) * float(index)
