extends Node
## Local player profile: name, stars, best scores, unlocked cars, audio settings.

const SAVE_PATH := "user://player_save.json"
const DEFAULT_NAME := "بطل"

var player_name: String = ""
var stars: Dictionary = {}
var best_score: Dictionary = {}
var unlocked_cars: Array = ["falcon"]
var selected_car: String = "falcon"
var music_volume: float = 0.55
var sfx_volume: float = 0.85
var voice_volume: float = 1.0
var drag_sensitivity: float = 1.0
var gender: String = "boy"
var seen_tutorial := false
const AVATAR_PATH := "user://avatar.png"

signal profile_changed


func _ready() -> void:
	load_profile()


func display_name() -> String:
	return player_name if player_name.strip_edges() != "" else DEFAULT_NAME


func total_stars() -> int:
	var sum := 0
	for k in stars:
		sum += int(stars[k])
	return sum


func max_stars() -> int:
	return Content.levels.size() * 3


func stars_for(level_id: int) -> int:
	return int(stars.get(str(level_id), stars.get(level_id, 0)))


func is_level_unlocked(level_id: int) -> bool:
	if level_id <= 1:
		return true
	return stars_for(level_id - 1) > 0


func record_level(level_id: int, earned_stars: int, score: int) -> void:
	var key := str(level_id)
	var prev_stars := stars_for(level_id)
	if earned_stars > prev_stars:
		stars[key] = earned_stars
	if score > int(best_score.get(key, 0)):
		best_score[key] = score
	for c in Content.cars:
		var cid := String(c.get("id", ""))
		var need := int(c.get("unlock_level", 0))
		if not unlocked_cars.has(cid) and need > 0 and stars_for(need) > 0:
			unlocked_cars.append(cid)
	save_profile()
	profile_changed.emit()


func is_car_unlocked(car_id: String) -> bool:
	return unlocked_cars.has(car_id)


func set_player_name(value: String) -> void:
	player_name = value.strip_edges()
	save_profile()
	profile_changed.emit()


func set_gender(value: String) -> void:
	gender = "girl" if value == "girl" else "boy"
	save_profile()
	profile_changed.emit()


func has_avatar() -> bool:
	return FileAccess.file_exists(AVATAR_PATH)


func save_avatar(source_path: String) -> bool:
	var img := Image.new()
	if img.load(source_path) != OK:
		return false
	var side := mini(img.get_width(), img.get_height())
	img = img.get_region(Rect2i((img.get_width() - side) / 2, (img.get_height() - side) / 2, side, side))
	img.resize(256, 256, Image.INTERPOLATE_LANCZOS)
	if img.save_png(AVATAR_PATH) != OK:
		return false
	profile_changed.emit()
	return true


func avatar_texture() -> Texture2D:
	if not has_avatar():
		return null
	var img := Image.new()
	if img.load(AVATAR_PATH) != OK:
		return null
	return ImageTexture.create_from_image(img)


func set_volumes(music: float, sfx: float, voice: float) -> void:
	music_volume = clampf(music, 0.0, 1.0)
	sfx_volume = clampf(sfx, 0.0, 1.0)
	voice_volume = clampf(voice, 0.0, 1.0)
	save_profile()


func reset_progress() -> void:
	stars.clear()
	best_score.clear()
	unlocked_cars = ["falcon"]
	selected_car = "falcon"
	save_profile()
	profile_changed.emit()


func save_profile() -> void:
	var payload := {
		"version": 1,
		"player_name": player_name,
		"stars": stars,
		"best_score": best_score,
		"unlocked_cars": unlocked_cars,
		"selected_car": selected_car,
		"music_volume": music_volume,
		"sfx_volume": sfx_volume,
		"voice_volume": voice_volume,
		"drag_sensitivity": drag_sensitivity,
"gender": gender,
	}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		push_warning("could not write save file")
		return
	f.store_string(JSON.stringify(payload, "\t"))
	f.close()


func load_profile() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	player_name = String(parsed.get("player_name", ""))
	stars = parsed.get("stars", {})
	best_score = parsed.get("best_score", {})
	unlocked_cars = parsed.get("unlocked_cars", ["falcon"])
	selected_car = String(parsed.get("selected_car", "falcon"))
	music_volume = float(parsed.get("music_volume", 0.55))
	sfx_volume = float(parsed.get("sfx_volume", 0.85))
	voice_volume = float(parsed.get("voice_volume", 1.0))
	drag_sensitivity = float(parsed.get("drag_sensitivity", 1.0))
	gender = String(parsed.get("gender", "boy"))
