extends SceneTree

func _init() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/data/content.json"))
	var failures := 0
	for lv in data["levels"]:
		var rng := RandomNumberGenerator.new()
		rng.seed = 1234
		var count := int(lv.get("questions", 8))
		var qs := QuestionBuilder.build(lv, data, count, rng)
		var bad := 0
		for q in qs:
			var opts: Array = q.get("options", [])
			if opts.size() < 3:
				bad += 1
				continue
			var texts := {}
			for o in opts:
				texts[String(o.get("text", ""))] = true
			if texts.size() < 3:
				bad += 1
		if qs.size() < count or bad > 0:
			failures += 1
			print("FAIL L%d %s -> %d/%d questions, bad=%d" % [int(lv["id"]), String(lv["title"]), qs.size(), count, bad])
		else:
			print("OK   L%d %s -> %d questions" % [int(lv["id"]), String(lv["title"]), qs.size()])
	print("failures=%d" % failures)
	quit(1 if failures > 0 else 0)
