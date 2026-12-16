class_name QuestionBuilder
extends RefCounted
## Builds question sets for a level out of the JSON content database.
## Pure logic (no scene dependencies) so it can be unit tested head-less.


static func build(level: Dictionary, content: Dictionary, count: int, rng: RandomNumberGenerator) -> Array:
	var kind := String(level.get("madd", "alif"))
	var questions: Array = []
	if kind == "words":
		questions = _build_words(level, content, count, rng)
	elif kind == "mixed":
		questions = _build_mixed(level, content, count, rng)
	else:
		questions = _build_madd(level, kind, content, count, rng)
	return questions


static func _shuffled(source: Array, rng: RandomNumberGenerator) -> Array:
	var copy := source.duplicate()
	for i in range(copy.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp: Variant = copy[i]
		copy[i] = copy[j]
		copy[j] = tmp
	return copy


static func _option_from(item: Dictionary, correct: bool) -> Dictionary:
	return {
		"text": String(item.get("text", "")),
		"audio": String(item.get("audio", "")),
		"madd": String(item.get("madd", "")),
		"correct": correct,
	}


static func _explain(kind: String, item: Dictionary, content: Dictionary) -> String:
	var madd := String(item.get("madd", ""))
	var hint := "المد"
	for m in content.get("madds", []):
		if String(m.get("id", "")) == madd:
			hint = String(m.get("hint", ""))
	if kind == "word":
		return "كلمة %s فيها %s" % [String(item.get("text", "")), hint]
	return "المقطع %s فيه %s" % [String(item.get("text", "")), hint]


static func _pick_distractors_same_letter(item: Dictionary, pool: Array, rng: RandomNumberGenerator) -> Array:
	var letter := String(item.get("letter", ""))
	var others: Array = []
	for s in pool:
		if String(s.get("letter", "")) == letter and String(s.get("text", "")) != String(item.get("text", "")):
			others.append(s)
	others = _shuffled(others, rng)
	return others


static func _build_madd(level: Dictionary, madd_id: String, content: Dictionary, count: int, rng: RandomNumberGenerator) -> Array:
	var pool: Array = []
	for s in content.get("syllables", []):
		if String(s.get("madd", "")) == madd_id:
			pool.append(s)
	if pool.is_empty():
		return []
	var all_syllables: Array = content.get("syllables", [])
	var chosen := _shuffled(pool, rng)
	var questions: Array = []
	var total := maxi(count, 1)
	for i in total:
		var item: Dictionary = chosen[i % chosen.size()]
		var distractors := _pick_distractors_same_letter(item, all_syllables, rng)
		while distractors.size() < 2:
			var extra: Dictionary = all_syllables[rng.randi_range(0, all_syllables.size() - 1)]
			if String(extra.get("text", "")) != String(item.get("text", "")) and not distractors.has(extra):
				distractors.append(extra)
		var options := [_option_from(item, true), _option_from(distractors[0], false), _option_from(distractors[1], false)]
		questions.append({
			"kind": "syllable",
			"prompt_audio": String(level.get("prompt_audio", "ui_prompt_mixed")),
			"target_text": String(item.get("text", "")),
			"target_audio": String(item.get("audio", "")),
			"madd": madd_id,
			"options": _shuffled(options, rng),
			"explain": _explain("syllable", item, content),
		})
	return questions


static func _build_mixed(level: Dictionary, content: Dictionary, count: int, rng: RandomNumberGenerator) -> Array:
	var all_syllables: Array = content.get("syllables", [])
	if all_syllables.is_empty():
		return []
	var chosen := _shuffled(all_syllables, rng)
	var questions: Array = []
	for i in maxi(count, 1):
		var item: Dictionary = chosen[i % chosen.size()]
		var distractors := _pick_distractors_same_letter(item, all_syllables, rng)
		var options := [_option_from(item, true)]
		for d in distractors.slice(0, 2):
			options.append(_option_from(d, false))
		if options.size() < 3:
			for s in all_syllables:
				if options.size() >= 3:
					break
				if String(s.get("text", "")) != String(item.get("text", "")):
					options.append(_option_from(s, false))
		questions.append({
			"kind": "syllable",
			"prompt_audio": String(level.get("prompt_audio", "ui_prompt_mixed")),
			"target_text": String(item.get("text", "")),
			"target_audio": String(item.get("audio", "")),
			"madd": String(item.get("madd", "")),
			"options": _shuffled(options, rng),
			"explain": _explain("syllable", item, content),
		})
	return questions


static func _build_words(level: Dictionary, content: Dictionary, count: int, rng: RandomNumberGenerator) -> Array:
	var pool: Array = content.get("words", [])
	if pool.is_empty():
		return []
	var chosen := _shuffled(pool, rng)
	var questions: Array = []
	for i in maxi(count, 1):
		var item: Dictionary = chosen[i % chosen.size()]
		var others: Array = []
		for w in pool:
			if String(w.get("id", "")) != String(item.get("id", "")):
				others.append(w)
		others = _shuffled(others, rng)
		var options := [_option_from(item, true), _option_from(others[0], false), _option_from(others[1], false)]
		questions.append({
			"kind": "word",
			"prompt_audio": String(level.get("prompt_audio", "ui_prompt_words")),
			"target_text": String(item.get("text", "")),
			"target_audio": String(item.get("audio", "")),
			"madd": String(item.get("madd", "")),
			"options": _shuffled(options, rng),
			"explain": _explain("word", item, content),
		})
	return questions
