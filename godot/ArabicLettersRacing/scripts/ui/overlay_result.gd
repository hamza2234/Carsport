extends Control
## End-of-level result card with animated stars.

signal retry_pressed
signal next_pressed
signal menu_pressed

var _title: Label
var _stars: Array[TextureRect] = []
var _score: Label
var _details: Label
var _next_btn: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.02, 0.03, 0.08, 0.72)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var card := UiTheme.panel(UiTheme.COL_PANEL, 34, UiTheme.COL_ACCENT)
	card.custom_minimum_size = Vector2(600, 0)
	center.add_child(card)

	var v := UiTheme.vbox(18)
	_title = UiTheme.label("", 42, UiTheme.COL_ACCENT, "heavy", HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(_title)

	var stars_row := UiTheme.hbox(10)
	stars_row.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in 3:
		var s := UiTheme.icon_texture("star", 92, Color(1, 1, 1, 0.18))
		_stars.append(s)
		stars_row.add_child(s)
	v.add_child(stars_row)

	_score = UiTheme.label("", 36, UiTheme.COL_TEXT, "heavy", HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(_score)
	_details = UiTheme.label("", 24, UiTheme.COL_MUTED, "regular", HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(_details)

	_next_btn = UiTheme.button("المرحلة التالية", 32, true, 84)
	_next_btn.pressed.connect(func() -> void:
		Sound.play_sfx("click")
		next_pressed.emit())
	v.add_child(_next_btn)

	var row := UiTheme.hbox(12)
	var retry := UiTheme.button("إعادة", 28, false, 74)
	retry.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	retry.pressed.connect(func() -> void:
		Sound.play_sfx("click")
		retry_pressed.emit())
	row.add_child(retry)
	var menu := UiTheme.button("القائمة", 28, false, 74)
	menu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	menu.pressed.connect(func() -> void:
		Sound.play_sfx("click")
		menu_pressed.emit())
	row.add_child(menu)
	v.add_child(row)

	card.add_child(v)


func show_summary(summary: Dictionary) -> void:
	var stars := int(summary.get("stars", 0))
	var completed := bool(summary.get("completed", false))
	_title.text = "أحسنت يا %s!" % SaveGame.display_name() if completed else "انتهت المحاولات"
	_title.add_theme_color_override("font_color", UiTheme.COL_ACCENT if completed else UiTheme.COL_RED)
	_score.text = "%d نقطة" % int(summary.get("score", 0))
	_details.text = "صحيحة من أول محاولة: %d من %d   •   خاطئة: %d   •   أفضل سلسلة: %d" % [
		int(summary.get("correct", 0)), int(summary.get("total", 0)), int(summary.get("wrong", 0)), int(summary.get("best_streak", 0))
	]
	var level_id := int(summary.get("level_id", 1))
	var has_next := level_id < Content.levels.size()
	_next_btn.visible = has_next and completed

	for i in _stars.size():
		_stars[i].modulate = Color(1, 1, 1, 0.18)
		_stars[i].scale = Vector2(0.6, 0.6)
	visible = true
	modulate = Color(1, 1, 1, 0)
	var tw := create_tween()
	tw.tween_property(self, "modulate", Color(1, 1, 1, 1), 0.25)
	for i in stars:
		var t2 := create_tween()
		t2.tween_interval(0.25 + 0.22 * float(i))
		t2.tween_callback(func() -> void:
			Sound.play_sfx("star", -2.0, 1.0 + 0.12 * float(i)))
		t2.tween_property(_stars[i], "modulate", UiTheme.COL_ACCENT, 0.18)
		t2.parallel().tween_property(_stars[i], "scale", Vector2(1.15, 1.15), 0.22).set_trans(Tween.TRANS_BACK)
		t2.tween_property(_stars[i], "scale", Vector2.ONE, 0.12)
