extends Control
## Settings: music / sfx / voice volume, swipe sensitivity, progress reset.

signal back_pressed

var _music: HSlider
var _sfx: HSlider
var _voice: HSlider
var _sens: HSlider
var _reset_note: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(UiTheme.gradient_bg(Color(0.03, 0.05, 0.12, 0.6), Color(0.02, 0.03, 0.09, 0.98)))
	_build()
	_sync()


func _slider_row(title: String, value: float, on_change: Callable) -> Array:
	var v := UiTheme.vbox(6)
	v.add_child(UiTheme.label(title, 24, UiTheme.COL_TEXT, "bold", HORIZONTAL_ALIGNMENT_RIGHT))
	var s := HSlider.new()
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.05
	s.value = value
	s.custom_minimum_size = Vector2(0, 46)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.value_changed.connect(on_change)
	v.add_child(s)
	return [v, s]


func _build() -> void:
	var v := UiTheme.vbox(18)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 28
	v.offset_right = -28
	v.offset_top = 28
	v.offset_bottom = -28
	add_child(v)

	var head := UiTheme.hbox(12)
	var back := UiTheme.icon_button("back", 66)
	back.pressed.connect(func() -> void:
		Sound.play_sfx("click")
		back_pressed.emit())
	head.add_child(back)
	head.add_child(UiTheme.label("الإعدادات", 42, UiTheme.COL_TEXT, "heavy", HORIZONTAL_ALIGNMENT_RIGHT))
	head.add_child(UiTheme.spacer())
	v.add_child(head)

	var card := UiTheme.panel(UiTheme.COL_CARD, 26)
	var inner := UiTheme.vbox(20)

	var rows := [
		_slider_row("الموسيقى", SaveGame.music_volume, func(val: float) -> void:
			SaveGame.music_volume = val
			Sound.apply_volumes()),
		_slider_row("المؤثرات الصوتية", SaveGame.sfx_volume, func(val: float) -> void:
			SaveGame.sfx_volume = val
			Sound.apply_volumes()
			Sound.play_sfx("click")),
		_slider_row("صوت الأسئلة والأصوات", SaveGame.voice_volume, func(val: float) -> void:
			SaveGame.voice_volume = val
			Sound.apply_volumes()),
		_slider_row("حساسية السحب", SaveGame.drag_sensitivity, func(val: float) -> void:
			SaveGame.drag_sensitivity = val),
	]
	_music = rows[0][1]
	_sfx = rows[1][1]
	_voice = rows[2][1]
	_sens = rows[3][1]
	for r in rows:
		inner.add_child(r[0])
	card.add_child(inner)
	v.add_child(card)

	var reset := UiTheme.button("إعادة تعيين التقدم", 26, false, 72)
	reset.pressed.connect(func() -> void:
		SaveGame.reset_progress()
		_reset_note.text = "تم حذف التقدم والنجوم"
		Sound.play_sfx("fail"))
	v.add_child(reset)
	_reset_note = UiTheme.label("", 22, UiTheme.COL_GREEN, "regular", HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(_reset_note)

	v.add_child(UiTheme.spacer())
	v.add_child(UiTheme.label("سباق الحروف العربية — الإصدار 1.0.0", 20, UiTheme.COL_MUTED, "regular", HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(UiTheme.label("تعليم الحروف والمدود الثلاثة للأطفال", 20, UiTheme.COL_MUTED, "regular", HORIZONTAL_ALIGNMENT_CENTER))


func _sync() -> void:
	if _music == null:
		return
	_music.set_value_no_signal(SaveGame.music_volume)
	_sfx.set_value_no_signal(SaveGame.sfx_volume)
	_voice.set_value_no_signal(SaveGame.voice_volume)
	_sens.set_value_no_signal(SaveGame.drag_sensitivity)
