class_name QuestionBuilder
extends RefCounted
## Builds question sets for a level out of the JSON content database.
## Pure logic (no scene dependencies) so it can be unit tested head-less.


static func build(level: Dictionary, content: Dictionary, count: int, rng: RandomNumberGenerator) -> Array:
	var mode := String(level.get("mode", "listen"))
	var kind := String(level.get("madd", "alif"))
	match mode:
		"hunt":
			return _build_hunt(level, content, count, rng)
		"complete":
			return _build_complete(level, content, count, rng)
		"train":
			return _build_train(level, content, count, rng)
		"memory":
			return _build_memory(level, content, count, rng)
		"words":
			return _build_words(level, content, count, rng)
		"word_start":
			return _build_word_position(level, content, count, rng, true)
		"word_end":
			return _build_word_position(level, content, count, rng, false)
		"madd":
			return _build_mixed(level, content, count, rng)
	if kind == "words":
		return _build_words(level, content, count, rng)
	if kind == "mixed":
		return _build_mixed(level, content, count, rng)
	return _build_madd(level, kind, content, count, rng)


static func _shuffled(source: Array, rng: RandomNumberGenerator) -> Array:
	var copy := source.duplicate()
	for i in range(copy.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp: Variant = copy[i]
		copy[i] = copy[j]
		copy[j] = tmp
	return copy


## A level can restrict its pool to the letters of one book unit.
static func _allowed_letters(level: Dictionary) -> Array:
	var letters: Array = level.get("letters", [])
	return letters


static func _has_letter(text: String, letters: Array) -> bool:
	var plain := ""
	for c in text:
		var code := c.unicode_at(0)
		if code >= 0x064B and code <= 0x0652:
			continue
		plain += c
	for l in letters:
		if plain.contains(String(l)):
			return true
	return false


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


## "short" and "long" are the book stages; the long stage spans all three
## madd letters, so it cannot be matched by the madd id alone.
static func _matches_madd(item: Dictionary, madd_id: String) -> bool:
	if madd_id == "short" or madd_id == "long":
		return String(item.get("kind", "")) == madd_id
	return String(item.get("madd", "")) == madd_id


static func _build_madd(level: Dictionary, madd_id: String, content: Dictionary, count: int, rng: RandomNumberGenerator) -> Array:
	var allowed := _allowed_letters(level)
	var pool: Array = []
	for s in content.get("syllables", []):
		if not _matches_madd(s, madd_id):
			continue
		if not allowed.is_empty() and not allowed.has(String(s.get("letter", ""))):
			continue
		pool.append(s)
	if pool.is_empty():
		for s in content.get("syllables", []):
			if _matches_madd(s, madd_id):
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
			"prompt": ["ask_" + String(item.get("audio", ""))],
			"target_text": String(item.get("text", "")),
			"target_audio": String(item.get("audio", "")),
			"madd": madd_id,
			"options": _shuffled(options, rng),
			"explain": _explain("syllable", item, content),
		})
	return questions


static func _build_mixed(level: Dictionary, content: Dictionary, count: int, rng: RandomNumberGenerator) -> Array:
	var all_syllables: Array = content.get("syllables", [])
	var allowed := _allowed_letters(level)
	if not allowed.is_empty():
		var filtered: Array = []
		for s in all_syllables:
			if allowed.has(String(s.get("letter", ""))):
				filtered.append(s)
		if not filtered.is_empty():
			all_syllables = filtered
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
			"prompt": ["ask_" + String(item.get("audio", ""))],
			"target_text": String(item.get("text", "")),
			"target_audio": String(item.get("audio", "")),
			"madd": String(item.get("madd", "")),
			"options": _shuffled(options, rng),
			"explain": _explain("syllable", item, content),
		})
	return questions


static func _build_words(level: Dictionary, content: Dictionary, count: int, rng: RandomNumberGenerator) -> Array:
	var pool: Array = content.get("words", [])
	var allowed := _allowed_letters(level)
	if not allowed.is_empty():
		var filtered: Array = []
		for w in pool:
			if _has_letter(String(w.get("text", "")), allowed):
				filtered.append(w)
		if filtered.size() >= 3:
			pool = filtered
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
			"prompt": ["ask_" + String(item.get("audio", ""))],
			"target_text": String(item.get("text", "")),
			"target_audio": String(item.get("audio", "")),
			"madd": String(item.get("madd", "")),
			"options": _shuffled(options, rng),
			"explain": _explain("word", item, content),
		})
	return questions


static func _plain(text: String) -> String:
	var out := ""
	for c in text:
		var code := c.unicode_at(0)
		if code >= 0x064B and code <= 0x0652:
			continue
		out += c
	return out


## "Which book word starts (or ends) with this letter?" - the two stages that
## follow a letter's syllables. Distractors never satisfy the rule, so the
## answer is unambiguous.
static func _build_word_position(level: Dictionary, content: Dictionary, count: int, rng: RandomNumberGenerator, at_start: bool) -> Array:
	var letter := String(level.get("letter", ""))
	var sets: Dictionary = content.get("word_sets", {}).get(letter, {})
	var texts: Array = sets.get("start" if at_start else "end", [])
	var by_text := {}
	for w in content.get("words", []):
		by_text[String(w.get("text", ""))] = w
	var pool: Array = []
	for t in texts:
		if by_text.has(String(t)):
			pool.append(by_text[String(t)])
	if pool.size() < 3:
		return []
	var others: Array = []
	for w in content.get("words", []):
		var plain := _plain(String(w.get("text", "")))
		if plain.is_empty():
			continue
		var hit := plain.begins_with(letter) if at_start else plain.ends_with(letter)
		if not hit:
			others.append(w)
	if others.size() < 2:
		return []
	var chosen := _shuffled(pool, rng)
	var questions: Array = []
	for i in maxi(count, 1):
		var item: Dictionary = chosen[i % chosen.size()]
		var distractors := _shuffled(others, rng)
		var options: Array = [_option_from(item, true)]
		for d in distractors.slice(0, 2):
			options.append(_option_from(d, false))
		var ask := "ask_%s_%d" % ["start" if at_start else "end", letter.unicode_at(0)]
		questions.append({
			"kind": "word",
			"prompt_audio": ask,
			# The boards hold whole words, so the voice asks about the letter, never
			# about a word the child would then have to hunt for on the boards.
			"prompt": [ask],
			"target_text": letter,
			"target_audio": String(item.get("audio", "")),
			"answer_text": String(item.get("text", "")),
			"madd": String(item.get("madd", "")),
			"options": _shuffled(options, rng),
			"explain": ("تبدأ بـ " if at_start else "تنتهي بـ ") + letter + ": " + String(item.get("text", "")),
		})
	return questions


static func _build_hunt(level: Dictionary, content: Dictionary, count: int, rng: RandomNumberGenerator) -> Array:
	var letters: Array = content.get("letters", [])
	if letters.is_empty():
		return []
	var targets: Array = letters
	var allowed := _allowed_letters(level)
	if not allowed.is_empty():
		var filtered: Array = []
		for l in letters:
			if allowed.has(String(l.get("char", ""))):
				filtered.append(l)
		if not filtered.is_empty():
			targets = filtered
	var chosen := _shuffled(targets, rng)
	var questions: Array = []
	for i in maxi(count, 1):
		var item: Dictionary = chosen[i % chosen.size()]
		var others: Array = []
		for l in letters:
			if String(l.get("char", "")) != String(item.get("char", "")):
				others.append(l)
		others = _shuffled(others, rng)
		var options: Array = [
			{"text": String(item.get("char", "")), "audio": String(item.get("audio", "")), "madd": "", "correct": true},
			{"text": String(others[0].get("char", "")), "audio": String(others[0].get("audio", "")), "madd": "", "correct": false},
			{"text": String(others[1].get("char", "")), "audio": String(others[1].get("audio", "")), "madd": "", "correct": false},
		]
		questions.append({
			"kind": "letter",
			"prompt_audio": "cast_find_letters",
			"prompt": ["ask_" + String(item.get("audio", ""))],
			"target_text": String(item.get("name", "")),
			"target_audio": String(item.get("audio", "")),
			"madd": "",
			"options": _shuffled(options, rng),
			"explain": "الحرف %s هو %s" % [String(item.get("name", "")), String(item.get("char", ""))],
		})
	return questions


static func _build_complete(level: Dictionary, content: Dictionary, count: int, rng: RandomNumberGenerator) -> Array:
	var pool: Array = []
	for w in content.get("words", []):
		if String(w.get("lead", "")) != "":
			pool.append(w)
	if pool.is_empty():
		return _build_words(level, content, count, rng)
	var all_syllables: Array = content.get("syllables", [])
	var chosen := _shuffled(pool, rng)
	var questions: Array = []
	for i in maxi(count, 1):
		var item: Dictionary = chosen[i % chosen.size()]
		var lead := String(item.get("lead", ""))
		var correct := {"text": lead, "audio": _syllable_audio(lead, all_syllables), "madd": String(item.get("madd", "")), "correct": true}
		var distractors: Array = []
		for sy in all_syllables:
			if String(sy.get("text", "")) != lead:
				distractors.append({"text": String(sy.get("text", "")), "audio": String(sy.get("audio", "")), "madd": String(sy.get("madd", "")), "correct": false})
		distractors = _shuffled(distractors, rng)
		var options: Array = [correct]
		for d in distractors.slice(0, 2):
			options.append(d)
		questions.append({
			"kind": "complete",
			"prompt_audio": "cast_find_words",
			# The boards hold syllables, so the voice asks for the first syllable of
			# the word instead of asking where the whole word is.
			"prompt": ["cast_find_lead", String(item.get("audio", ""))],
			"target_text": String(item.get("text", "")),
			"answer_text": lead,
			"target_audio": String(item.get("audio", "")),
			"madd": String(item.get("madd", "")),
			"options": _shuffled(options, rng),
			"explain": "كلمة %s تبدأ بالمقطع %s" % [String(item.get("text", "")), lead],
		})
	return questions


## قطار الحروف: the announcer says a syllable, the barriers show words that start
## with it, so the child links sound -> word in the opposite direction of "words".
static func _build_train(level: Dictionary, content: Dictionary, count: int, rng: RandomNumberGenerator) -> Array:
	var syllables: Array = content.get("syllables", [])
	var pool: Array = []
	for w in content.get("words", []):
		if String(w.get("lead", "")) != "" and String(w.get("audio", "")) != "":
			pool.append(w)
	if pool.is_empty() or syllables.is_empty():
		return _build_words(level, content, count, rng)
	var chosen := _shuffled(pool, rng)
	var questions: Array = []
	for i in maxi(count, 1):
		var item: Dictionary = chosen[i % chosen.size()]
		var lead := String(item.get("lead", ""))
		var others: Array = []
		for w in pool:
			if String(w.get("lead", "")) != lead:
				others.append(w)
		others = _shuffled(others, rng)
		var options := [_option_from(item, true)]
		for o in others.slice(0, 2):
			options.append(_option_from(o, false))
		questions.append({
			"kind": "train",
			"prompt_audio": "cast_find_train",
			# The boards hold words, so the voice names the syllable and asks which
			# word starts with it.
			"prompt": ["cast_find_syllable", _syllable_audio(lead, syllables)],
			"target_text": lead,
			"answer_text": String(item.get("text", "")),
			"target_audio": _syllable_audio(lead, syllables),
			"madd": String(item.get("madd", "")),
			"options": _shuffled(options, rng),
			"explain": "كلمة %s تبدأ بالمقطع %s" % [String(item.get("text", "")), lead],
		})
	return questions


## ذاكرة الحروف: same syllables as "listen" but every label stays hidden until the
## row is close, so the child has to hold the sound in memory instead of scanning.
static func _build_memory(level: Dictionary, content: Dictionary, count: int, rng: RandomNumberGenerator) -> Array:
	var questions := _build_mixed(level, content, count, rng)
	for q in questions:
		var d: Dictionary = q
		d["hidden"] = true
		d["prompt_audio"] = "cast_find_memory"
	return questions


static func _syllable_audio(text: String, syllables: Array) -> String:
	for sy in syllables:
		if String(sy.get("text", "")) == text:
			return String(sy.get("audio", ""))
	return ""
