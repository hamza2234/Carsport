extends Control
## In-race HUD: hearts, score, question counter, listen button, feedback panels.

signal pause_pressed
signal continue_pressed
signal tutorial_closed
signal listen_pressed
signal boost_changed(active: bool)
signal camera_pressed

var _hearts: Array[TextureRect] = []
var _avatar: TextureRect
var _name_label: Label
var _score_label: Label
var _counter_label: Label
var _listen_btn: Button
var _feedback: PanelContainer
var _feedback_title: Label
var _feedback_text: Label
var _feedback_hint: Label
var _feedback_button: Button
var _countdown: Label
var _streak_label: Label
var _option_cards: Array[PanelContainer] = []
var _option_labels: Array[Label] = []
var _option_marks: Array[Label] = []
var _option_audio: Array[String] = ["", "", ""]
var _option_texts: Array[String] = ["", "", ""]
var _options_hidden := false
var _audio_only := false
var _tutorial_open := false
var _strip: Control
var _reveal_pending := false
var _hint_timer := 0.0
var _hint_shown := false
var _current_target := ""
var _toast: Label
var _auto_hide_timer := -1.0
var _pedal: Button
var _pedal_hint: Label
var _cam_btn: Button
var _target_chip: PanelContainer
var _target_label: Label
var _speed_fx: ColorRect

const SPEED_FX_SHADER := """
shader_type canvas_item;
uniform float intensity : hint_range(0.0, 1.0) = 0.0;
float hash(vec2 p) {
	return fract(sin(dot(p, vec2(41.0, 289.0))) * 43758.5453);
}
void fragment() {
	vec2 uv = UV - 0.5;
	float r = length(uv);
	float a = atan(uv.y, uv.x) / 6.28318 + 0.5;
	float seg = floor(a * 96.0);
	float rnd = hash(vec2(seg, 7.0));
	float streak = step(0.78, fract(r * (2.0 + rnd * 2.0) + rnd));
	float mask = smoothstep(0.20, 0.72, r);
	COLOR = vec4(vec3(1.0), streak * mask * intensity * 0.22);
}
"""


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_PASS
	_build()


func _build() -> void:
	_speed_fx = ColorRect.new()
	_speed_fx.name = "SpeedFX"
	_speed_fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_speed_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fx_mat := ShaderMaterial.new()
	var fx_shader := Shader.new()
	fx_shader.code = SPEED_FX_SHADER
	fx_mat.shader = fx_shader
	_speed_fx.material = fx_mat
	_speed_fx.visible = false
	add_child(_speed_fx)

	var top := UiTheme.hbox(12)
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 20
	top.offset_right = -20
	top.offset_top = 22
	top.offset_bottom = 96
	add_child(top)

	var player := UiTheme.hbox(10)
	player.add_child(_build_avatar())
	_name_label = UiTheme.label("", 26, UiTheme.COL_TEXT, "heavy", HORIZONTAL_ALIGNMENT_LEFT)
	player.add_child(_name_label)
	top.add_child(player)

	var score_pill := UiTheme.panel(UiTheme.COL_PANEL_SOFT, 24)
	var score_h := UiTheme.hbox(8)
	score_h.add_child(UiTheme.icon_texture("star", 26, UiTheme.COL_ACCENT))
	_score_label = UiTheme.label("0", 28, UiTheme.COL_ACCENT, "heavy", HORIZONTAL_ALIGNMENT_LEFT)
	score_h.add_child(_score_label)
	score_pill.add_child(score_h)
	top.add_child(score_pill)

	_streak_label = UiTheme.label("", 22, UiTheme.COL_GREEN, "bold", HORIZONTAL_ALIGNMENT_LEFT)
	top.add_child(_streak_label)
	top.add_child(UiTheme.spacer())

	var side := VBoxContainer.new()
	side.add_theme_constant_override("separation", 10)
	side.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	side.offset_left = -96
	side.offset_top = 22
	side.offset_right = -20
	side.offset_bottom = 190
	side.alignment = BoxContainer.ALIGNMENT_BEGIN
	add_child(side)

	var pause := UiTheme.icon_button("pause", 64)
	pause.pressed.connect(func() -> void:
		Sound.play_sfx("click")
		pause_pressed.emit())
	side.add_child(pause)

	_cam_btn = UiTheme.icon_button("camera", 70)
	_cam_btn.pressed.connect(func() -> void:
		Sound.play_sfx("click")
		camera_pressed.emit())
	side.add_child(_cam_btn)

	var question_row := UiTheme.hbox(10)
	question_row.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	question_row.offset_left = 24
	question_row.offset_right = -24
	question_row.offset_top = 104
	question_row.offset_bottom = 158
	question_row.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(question_row)

	_counter_label = UiTheme.label("", 22, UiTheme.COL_TEXT, "bold", HORIZONTAL_ALIGNMENT_CENTER)
	_counter_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	question_row.add_child(_counter_label)

	_target_chip = UiTheme.panel(UiTheme.COL_PANEL_SOFT, 18, Color(1, 1, 1, 0.14))
	_target_chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_target_chip.visible = false
	_target_label = UiTheme.label("", 28, UiTheme.COL_ACCENT, "heavy", HORIZONTAL_ALIGNMENT_CENTER)
	_target_label.custom_minimum_size = Vector2(66, 40)
	_target_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_target_chip.add_child(_target_label)
	question_row.add_child(_target_chip)

	# bottom: listen button + swipe hint
	var bottom := UiTheme.hbox(12)
	bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_left = 24
	bottom.offset_right = -24
	bottom.offset_top = -244
	bottom.offset_bottom = -188
	bottom.offset_right = -206
	add_child(bottom)

	var hint := UiTheme.label("اسحب للقيادة", 19, Color(1, 1, 1, 0.55), "regular", HORIZONTAL_ALIGNMENT_RIGHT)
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_OFF
	hint.clip_text = true
	bottom.add_child(hint)

	_listen_btn = UiTheme.icon_button("speaker", 96)
	_listen_btn.pressed.connect(func() -> void:
		Sound.play_sfx("click")
		listen_pressed.emit())
	bottom.add_child(_listen_btn)

	# countdown
	_countdown = UiTheme.label("", 140, UiTheme.COL_ACCENT, "heavy", HORIZONTAL_ALIGNMENT_CENTER)
	_countdown.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_countdown.offset_left = -200
	_countdown.offset_right = 200
	_countdown.offset_top = -140
	_countdown.offset_bottom = 140
	_countdown.modulate = Color(1, 1, 1, 0)
	add_child(_countdown)

	# option strip: mirrors the three 3D gates so the choices stay readable at distance
	var strip := UiTheme.hbox(14)
	strip.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	strip.offset_left = 26
	strip.offset_right = -26
	strip.offset_top = -400
	strip.offset_bottom = -236
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(strip)
	_strip = strip

	var arrows := ["◀", "▲", "▶"]
	for i in 3:
		var card := UiTheme.panel(UiTheme.COL_PANEL_SOFT, 26, Color(1, 1, 1, 0.10))
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.size_flags_vertical = Control.SIZE_EXPAND_FILL
		card.modulate = Color(1, 1, 1, 0)
		var v := UiTheme.vbox(2)
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		var lbl := UiTheme.label("", 46, UiTheme.COL_TEXT, "heavy", HORIZONTAL_ALIGNMENT_CENTER)
		lbl.text_direction = Control.TEXT_DIRECTION_RTL
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		v.add_child(lbl)
		var mark := UiTheme.label(arrows[i], 18, UiTheme.COL_MUTED, "bold", HORIZONTAL_ALIGNMENT_CENTER)
		v.add_child(mark)
		card.add_child(v)
		strip.add_child(card)
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.gui_input.connect(_on_card_input.bind(i))
		_option_cards.append(card)
		_option_labels.append(lbl)
		_option_marks.append(mark)

	# feedback card
	_feedback = UiTheme.panel(UiTheme.COL_PANEL, 32, UiTheme.COL_GREEN)
	_feedback.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_feedback.offset_left = 36
	_feedback.offset_right = -36
	_feedback.offset_top = 166
	_feedback.offset_bottom = 166
	_feedback.grow_vertical = Control.GROW_DIRECTION_END
	_feedback.visible = false
	add_child(_feedback)

	var fv := UiTheme.vbox(10)
	fv.alignment = BoxContainer.ALIGNMENT_CENTER
	_feedback_title = UiTheme.label("", 34, UiTheme.COL_GREEN, "heavy", HORIZONTAL_ALIGNMENT_CENTER)
	fv.add_child(_feedback_title)
	_feedback_text = UiTheme.label("", 42, UiTheme.COL_ACCENT, "heavy", HORIZONTAL_ALIGNMENT_CENTER)
	fv.add_child(_feedback_text)
	_feedback_hint = UiTheme.label("", 24, UiTheme.COL_TEXT, "regular", HORIZONTAL_ALIGNMENT_CENTER)
	_feedback_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_feedback_hint.custom_minimum_size = Vector2(0, 52)
	fv.add_child(_feedback_hint)
	_feedback_button = UiTheme.button("متابعة", 28, true, 66)
	_feedback_button.pressed.connect(func() -> void:
		Sound.play_sfx("click")
		_hide_feedback()
		if _tutorial_open:
			_tutorial_open = false
			tutorial_closed.emit()
		else:
			continue_pressed.emit())
	fv.add_child(_feedback_button)
	_feedback.add_child(fv)

	_toast = UiTheme.label("", 34, UiTheme.COL_ACCENT, "heavy", HORIZONTAL_ALIGNMENT_CENTER)
	_toast.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_toast.offset_top = 176
	_toast.offset_left = -260
	_toast.offset_right = 260
	_toast.modulate.a = 0.0
	add_child(_toast)

	_build_pedal()


func _build_pedal() -> void:
	_pedal = Button.new()
	_pedal.text = "بانزين"
	_pedal.focus_mode = Control.FOCUS_NONE
	_pedal.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_pedal.offset_left = -186
	_pedal.offset_top = -186
	_pedal.offset_right = -22
	_pedal.offset_bottom = -22
	_pedal.add_theme_font_override("font", UiTheme.font("heavy"))
	_pedal.add_theme_font_size_override("font_size", 34)
	_pedal.add_theme_color_override("font_color", Color.WHITE)
	_pedal.add_theme_stylebox_override("normal", UiTheme.stylebox(Color(0.10, 0.62, 0.32, 0.92), 999, Color(1, 1, 1, 0.30), 3))
	_pedal.add_theme_stylebox_override("hover", UiTheme.stylebox(Color(0.12, 0.70, 0.36, 0.95), 999, Color(1, 1, 1, 0.36), 3))
	_pedal.add_theme_stylebox_override("pressed", UiTheme.stylebox(Color(0.06, 0.48, 0.24, 1.0), 999, Color(1, 1, 1, 0.5), 4))
	_pedal.button_down.connect(func() -> void: boost_changed.emit(true))
	_pedal.button_up.connect(func() -> void: boost_changed.emit(false))
	add_child(_pedal)

	_pedal_hint = UiTheme.label("اضغط بانزين للانطلاق", 22, Color(1, 1, 1, 0.92), "bold", HORIZONTAL_ALIGNMENT_RIGHT)
	_pedal_hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_pedal_hint.offset_left = -300
	_pedal_hint.offset_top = -232
	_pedal_hint.offset_right = -22
	_pedal_hint.offset_bottom = -196
	_pedal_hint.visible = false
	add_child(_pedal_hint)


func set_pedal_hint(visible_now: bool) -> void:
	if _pedal_hint != null:
		_pedal_hint.visible = visible_now


func _build_avatar() -> Control:
	var ring := UiTheme.panel(UiTheme.COL_PANEL_SOFT, 999, Color(1, 1, 1, 0.16))
	ring.custom_minimum_size = Vector2(62, 62)
	ring.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	_avatar = TextureRect.new()
	_avatar.custom_minimum_size = Vector2(62, 62)
	_avatar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_avatar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	ring.add_child(_avatar)
	return ring


func refresh_profile() -> void:
	_name_label.text = SaveGame.display_name()
	_avatar.texture = SaveGame.avatar_texture()
	if _avatar.texture == null:
		_avatar.texture = UiTheme.icon_texture("user", 40, UiTheme.COL_MUTED).texture


func reset() -> void:
	_tutorial_open = false
	refresh_profile()
	set_hearts(3)
	set_score(0, 0)
	_hide_feedback()
	_countdown.modulate = Color(1, 1, 1, 0)
	_counter_label.text = ""
	_target_chip.visible = false
	_hint_shown = false
	_hint_timer = 0.0
	_current_target = ""
	hide_options()


func set_hearts(count: int) -> void:
	for i in _hearts.size():
		_hearts[i].modulate = UiTheme.COL_RED if i < count else Color(1, 1, 1, 0.16)


func set_score(score: int, streak: int) -> void:
	_score_label.text = str(score)
	_streak_label.text = ("سلسلة x%d" % streak) if streak > 1 else ""


## Early levels are sound-first: the letters live only on the 3D barriers.
func set_cards_visible(value: bool) -> void:
	_audio_only = not value
	if _strip != null:
		_strip.visible = value
	if not value:
		hide_options()


func reveal_options() -> void:
	if not _options_hidden:
		_reveal_pending = true
		return
	_options_hidden = false
	for i in _option_labels.size():
		_option_labels[i].text = _option_texts[i]
		_option_labels[i].scale = Vector2(0.7, 0.7)
		var tw := create_tween()
		tw.tween_property(_option_labels[i], "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func set_question(index: int, total: int, question: Dictionary) -> void:
	_counter_label.text = "السؤال %d من %d" % [index + 1, total]
	_current_target = String(question.get("target_text", ""))
	_target_label.text = _current_target
	_target_chip.visible = false
	_hint_shown = false
	_hint_timer = 0.0
	_show_options(question)


func _show_options(question: Dictionary) -> void:
	_options_hidden = bool(question.get("hidden", false))
	var options: Array = question.get("options", [])
	for i in _option_cards.size():
		var card := _option_cards[i]
		var text := String((options[i] as Dictionary).get("text", "")) if i < options.size() else ""
		_option_texts[i] = text
		_option_labels[i].text = text
		_option_labels[i].add_theme_color_override("font_color", Color(0.04, 0.07, 0.16))
		_option_marks[i].add_theme_color_override("font_color", Color(0.10, 0.16, 0.30))
		_option_audio[i] = String((options[i] as Dictionary).get("audio", "")) if i < options.size() else ""
		var kid: Color = Gate.BOARD_COLORS[i % Gate.BOARD_COLORS.size()]
		card.add_theme_stylebox_override("panel", UiTheme.stylebox(kid, 26, Color(1, 1, 1, 0.85), 3, 8))
		_option_labels[i].add_theme_font_size_override("font_size", _card_font_size(text))
		card.modulate = Color(1, 1, 1, 1 if text != "" else 0)
		if _options_hidden and text != "":
			_option_labels[i].text = "؟"
	if _reveal_pending and _options_hidden:
		_reveal_pending = false
		reveal_options()


func _card_font_size(text: String) -> int:
	var n := text.length()
	if n <= 3:
		return 46
	if n <= 5:
		return 38
	if n <= 7:
		return 32
	return 26


func _on_card_input(event: InputEvent, index: int) -> void:
	if index < 0 or index >= _option_cards.size():
		return
	if _option_cards[index].modulate.a < 0.5:
		return
	var tapped := false
	if event is InputEventScreenTouch:
		tapped = not event.pressed
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		tapped = not event.pressed
	if not tapped:
		return
	var id: String = _option_audio[index]
	if id != "":
		Sound.play_voice(id)
		var card := _option_cards[index]
		card.scale = Vector2(0.94, 0.94)
		create_tween().tween_property(card, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func highlight_option(lane: int, correct: bool) -> void:
	if lane < 0 or lane >= _option_cards.size():
		return
	var color := UiTheme.COL_GREEN if correct else UiTheme.COL_RED
	_option_labels[lane].add_theme_color_override("font_color", color)
	_option_marks[lane].add_theme_color_override("font_color", color)
	_option_cards[lane].add_theme_stylebox_override("panel", UiTheme.stylebox(UiTheme.COL_PANEL, 26, color, 3, 8))
	_option_cards[lane].scale = Vector2(1.06, 1.06)
	var tw := create_tween()
	tw.tween_property(_option_cards[lane], "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func hide_options() -> void:
	for card in _option_cards:
		card.modulate = Color(1, 1, 1, 0)


func show_countdown(text: String) -> void:
	_countdown.text = text
	_countdown.modulate = Color(1, 1, 1, 1)
	_countdown.scale = Vector2(1.4, 1.4)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(_countdown, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_countdown, "modulate", Color(1, 1, 1, 0), 0.9).set_delay(0.25)


func show_correct(gained: int, name_hint: String) -> void:
	_feedback.visible = true
	_feedback_title.text = "أحسنت يا %s!" % name_hint
	_feedback_title.add_theme_color_override("font_color", UiTheme.COL_GREEN)
	_feedback_text.text = "+%d" % gained
	_feedback_text.text_direction = Control.TEXT_DIRECTION_LTR
	_feedback_text.add_theme_color_override("font_color", UiTheme.COL_ACCENT)
	_feedback_hint.text = "إجابة صحيحة"
	_feedback_button.visible = false
	_feedback.add_theme_stylebox_override("panel", UiTheme.stylebox(UiTheme.COL_PANEL, 32, UiTheme.COL_GREEN, 3, 12))
	_feedback.modulate = Color(1, 1, 1, 0)
	var tw := create_tween()
	tw.tween_property(_feedback, "modulate", Color(1, 1, 1, 1), 0.15)
	tw.tween_interval(1.1)
	tw.tween_property(_feedback, "modulate", Color(1, 1, 1, 0), 0.3)
	_auto_hide_timer = 1.5


func show_wrong(question: Dictionary, _chosen: String) -> void:
	_feedback.visible = true
	_feedback.modulate = Color(1, 1, 1, 1)
	_feedback_title.text = "أخطأت — الإجابة الصحيحة"
	_feedback_title.add_theme_color_override("font_color", UiTheme.COL_ACCENT)
	_feedback_text.text = String(question.get("target_text", ""))
	_feedback_text.text_direction = Control.TEXT_DIRECTION_RTL
	_feedback_text.add_theme_color_override("font_color", UiTheme.COL_ACCENT)
	_feedback_hint.text = "%s\nاستمع ثم جرّب نفس السؤال من جديد" % String(question.get("explain", ""))
	_feedback_button.text = "حاول مرة أخرى"
	_feedback_button.visible = true
	_feedback.add_theme_stylebox_override("panel", UiTheme.stylebox(UiTheme.COL_PANEL, 32, UiTheme.COL_RED, 3, 12))
	_auto_hide_timer = -1.0


func set_speed_fx(value: float) -> void:
	if _speed_fx == null:
		return
	var v := clampf(value, 0.0, 1.0)
	_speed_fx.visible = v > 0.02
	(_speed_fx.material as ShaderMaterial).set_shader_parameter("intensity", v)


## First-run explainer: what the child has to do in a sound-first level.
func show_tutorial() -> void:
	_feedback.visible = true
	_feedback.modulate = Color(1, 1, 1, 1)
	_feedback_title.text = "كيف تلعب؟"
	_feedback_title.add_theme_color_override("font_color", UiTheme.COL_ACCENT)
	_feedback_text.text = "استمع جيداً"
	_feedback_text.text_direction = Control.TEXT_DIRECTION_RTL
	_tutorial_open = true
	_feedback_hint.text = "اسمع المقطع من السماعة، ثم اسحب إصبعك يميناً أو يساراً لتقود السيارة وادخل الطريق الذي يحمل نفس المقطع."
	_feedback_button.text = "فهمت، هيا بنا"
	_feedback_button.visible = true
	_feedback.offset_bottom = -40
	_feedback.add_theme_stylebox_override("panel", UiTheme.stylebox(UiTheme.COL_PANEL, 32, UiTheme.COL_ACCENT, 3, 12))
	_auto_hide_timer = -1.0


func hide_feedback_panel() -> void:
	_hide_feedback()


func _hide_feedback() -> void:
	_feedback.visible = false
	_auto_hide_timer = -1.0


func _process(delta: float) -> void:
	if _auto_hide_timer > 0.0:
		_auto_hide_timer -= delta
		if _auto_hide_timer <= 0.0:
			_hide_feedback()
	if not _hint_shown and _current_target != "" and _feedback.visible == false:
		_hint_timer += delta
		if _hint_timer > 7.0:
			_hint_shown = true
			_feedback_hint.text = ""
			_target_chip.visible = _current_target != ""


func show_toast(text: String) -> void:
	if _toast == null:
		return
	_toast.text = text
	_toast.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(1.1)
	tw.tween_property(_toast, "modulate:a", 0.0, 0.5)
