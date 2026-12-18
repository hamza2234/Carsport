extends SceneTree

## Guards the rule the game broke: every question must ask for something that is
## actually on its three boards.
##   * "ask_<audio>" may only be played when <audio> is one of the board answers.
##   * "ask_start_<ord>"/"ask_end_<ord>" name a letter, so the boards are words and
##     the question must show that letter as its target text.
##   * the answer the child has to pick must exist among the options.

func _init() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/data/content.json"))
	var failures := 0
	for lv in data["levels"]:
		var rng := RandomNumberGenerator.new()
		rng.seed = 4242
		var count := int(lv.get("questions", 8))
		var qs := QuestionBuilder.build(lv, data, count, rng)
		var bad := 0
		for q in qs:
			var opts: Array = q.get("options", [])
			var texts: Array = []
			var audios: Array = []
			var correct_audio := ""
			for o in opts:
				texts.append(String((o as Dictionary).get("text", "")))
				audios.append(String((o as Dictionary).get("audio", "")))
				if bool((o as Dictionary).get("correct", false)):
					correct_audio = String((o as Dictionary).get("audio", ""))
			var kind := String(q.get("kind", ""))
			var prompt: Array = q.get("prompt", [])
			if prompt.is_empty():
				bad += 1
				print("  no prompt: %s" % kind)
				continue
			for id in prompt:
				var clip := String(id)
				if clip.begins_with("ask_start_") or clip.begins_with("ask_end_"):
					if String(q.get("target_text", "")).length() != 1:
						bad += 1
						print("  position question must show the letter, got %s" % String(q.get("target_text", "")))
					continue
				if not clip.begins_with("ask_"):
					continue
				var asked := clip.substr(4)
				if not audios.has(asked):
					bad += 1
					print("  asks %s but boards hold %s (%s)" % [asked, str(audios), kind])
			# Letter hunts show glyphs, so the answer is compared by sound.
			if kind == "letter" or kind == "hunt":
				if correct_audio != String(q.get("target_audio", "")):
					bad += 1
					print("  letter answer %s not on boards %s" % [String(q.get("target_audio", "")), str(audios)])
				continue
			var answer := String(q.get("answer_text", q.get("target_text", "")))
			if not texts.has(answer):
				bad += 1
				print("  answer %s missing from boards %s (%s)" % [answer, str(texts), kind])
		if bad > 0:
			failures += 1
			print("FAIL L%d %s mode=%s -> %d bad questions" % [
				int(lv["id"]), String(lv["title"]), String(lv.get("mode", "")), bad])
	print("levels=%d failures=%d" % [data["levels"].size(), failures])
	print("PROMPT_MATCH_OK" if failures == 0 else "PROMPT_MATCH_FAIL")
	quit(1 if failures > 0 else 0)
