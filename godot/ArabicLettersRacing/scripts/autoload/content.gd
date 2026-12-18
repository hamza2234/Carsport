extends Node
## Loads the shared content database (letters, syllables, words, levels, cars, UI strings).

const DATA_PATH := "res://assets/data/content.json"

var data: Dictionary = {}
var levels: Array = []
var syllables: Array = []
var words: Array = []
var cars: Array = []
var names: Array = []
var madds: Array = []
var modes: Array = []
var worlds: Array = []
var ui: Dictionary = {}


func _ready() -> void:
	reload()


func reload() -> void:
	var f := FileAccess.open(DATA_PATH, FileAccess.READ)
	if f == null:
		push_error("content.json not found at %s" % DATA_PATH)
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("content.json is not valid JSON")
		return
	data = parsed
	levels = data.get("levels", [])
	syllables = data.get("syllables", [])
	words = data.get("words", [])
	cars = data.get("cars", [])
	names = data.get("names", [])
	madds = data.get("madds", [])
	modes = data.get("modes", [])
	worlds = data.get("worlds", [])
	ui = data.get("ui_texts", {})


func t(key: String, fallback: String = "") -> String:
	return String(ui.get(key, fallback if fallback != "" else key))


func level(index: int) -> Dictionary:
	if index < 0 or index >= levels.size():
		return {}
	return levels[index]


func level_by_id(id: int) -> Dictionary:
	for lv in levels:
		if int(lv.get("id", -1)) == id:
			return lv
	return {}


func name_entry(value: String) -> Dictionary:
	for n in names:
		if String((n as Dictionary).get("name", "")) == value:
			return n
	return {}


func name_gender(value: String) -> String:
	var entry := name_entry(value)
	if not entry.is_empty():
		return String(entry.get("gender", "boy"))
	return SaveGame.gender


func has_name_voice(value: String) -> bool:
	return ResourceLoader.exists("res://assets/audio/voice/praise_%s.mp3" % value)


func car_by_id(id: String) -> Dictionary:
	for c in cars:
		if String(c.get("id", "")) == id:
			return c
	return cars[0] if cars.size() > 0 else {}


func syllables_for_madd(madd_id: String) -> Array:
	var out: Array = []
	for s in syllables:
		if String(s.get("madd", "")) == madd_id:
			out.append(s)
	return out


## The letters a level teaches: its unit letters, plus its own letter when the
## stage belongs to a single letter. Used by the traffic tags and lesson signs.
func letters_for_level(level: Dictionary) -> Array:
	var out: Array = []
	var allowed: Array = level.get("letters", [])
	for l in data.get("letters", []):
		var ch := String((l as Dictionary).get("char", ""))
		if ch == "":
			continue
		if allowed.is_empty() or allowed.has(ch):
			out.append(ch)
	var single := String(level.get("letter", ""))
	if not single.is_empty() and not out.has(single):
		out.append(single)
	return out


func madd_name(madd_id: String) -> String:
	for m in madds:
		if String(m.get("id", "")) == madd_id:
			return String(m.get("name", madd_id))
	return madd_id


func madd_color(madd_id: String) -> Color:
	for m in madds:
		if String(m.get("id", "")) == madd_id:
			return Color(String(m.get("color", "#4FC3F7")))
	return Color.WHITE


## Colour for a level. Word stages carry the pseudo-madd "words", which has no
## colour of its own, so they fall back to a steady teal instead of plain white.
func level_color(level: Dictionary) -> Color:
	var madd_id := String(level.get("madd", ""))
	for m in madds:
		if String(m.get("id", "")) == madd_id:
			return Color(String(m.get("color", "#4FC3F7")))
	return Color("#2FA8A0")


func madd_hint(madd_id: String) -> String:
	match madd_id:
		"alif":
			return "المد بالألف: فتحة ثم ألف ( ـَا )"
		"waw":
			return "المد بالواو: ضمة ثم واو ( ـُو )"
		"ya":
			return "المد بالياء: كسرة ثم ياء ( ـِي )"
		"short":
			return "الحركة القصيرة: فتحة أو ضمة أو كسرة ( ـَ ـُ ـِ )"
		"long":
			return "المد الطويل: بَا بُو بِي ( ـَا ـُو ـِي )"
		_:
			return ""


func has_voice(id: String) -> bool:
	return ResourceLoader.exists("res://assets/audio/voice/%s.mp3" % id)


func mode_title(id: String) -> String:
	for m in modes:
		if String((m as Dictionary).get("id", "")) == id:
			return String((m as Dictionary).get("title", id))
	return id


func world_title(id: String) -> String:
	for w in worlds:
		if String((w as Dictionary).get("id", "")) == id:
			return String((w as Dictionary).get("title", id))
	return id
