extends Control
## Main menu: player name entry, play, levels, garage, settings.

signal play_pressed
signal levels_pressed
signal garage_pressed
signal settings_pressed

var _name_edit: LineEdit
var _stars_label: Label
var _title: Label
var _avatar: TextureRect
var _boy_btn: Button
var _girl_btn: Button
var _photo_dialog: FileDialog


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()
	SaveGame.profile_changed.connect(refresh)
	refresh()


func _build() -> void:
	var shade := UiTheme.gradient_bg(Color(0.02, 0.04, 0.10, 0.0), Color(0.02, 0.04, 0.10, 0.92))
	shade.anchor_top = 0.36
	add_child(shade)

	# top bar
	var top := UiTheme.hbox(12)
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 24
	top.offset_right = -24
	top.offset_top = 26
	top.offset_bottom = 96
	add_child(top)

	var stars_pill := UiTheme.panel(UiTheme.COL_PANEL_SOFT, 26)
	stars_pill.custom_minimum_size = Vector2(150, 60)
	var stars_h := UiTheme.hbox(8)
	stars_h.alignment = BoxContainer.ALIGNMENT_CENTER
	stars_h.add_child(UiTheme.icon_texture("star", 34, UiTheme.COL_ACCENT))
	_stars_label = UiTheme.label("0", 30, UiTheme.COL_ACCENT, "heavy", HORIZONTAL_ALIGNMENT_LEFT)
	stars_h.add_child(_stars_label)
	stars_pill.add_child(stars_h)
	top.add_child(stars_pill)
	top.add_child(UiTheme.spacer())
	var settings_btn := UiTheme.icon_button("menu", 66)
	settings_btn.pressed.connect(func() -> void: settings_pressed.emit())
	top.add_child(settings_btn)

	# bottom stack
	var bottom := UiTheme.vbox(16)
	bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_left = 34
	bottom.offset_right = -34
	bottom.offset_top = -760
	bottom.offset_bottom = -34
	add_child(bottom)

	_title = UiTheme.label("سباق الحروف العربية", 52, UiTheme.COL_ACCENT, "heavy", HORIZONTAL_ALIGNMENT_CENTER)
	bottom.add_child(_title)
	var sub := UiTheme.label("تعلّم المدود الثلاثة: الألف والواو والياء", 24, UiTheme.COL_MUTED, "regular", HORIZONTAL_ALIGNMENT_CENTER)
	bottom.add_child(sub)

	var name_panel := UiTheme.panel(UiTheme.COL_PANEL_SOFT, 26)
	var name_v := UiTheme.vbox(8)
	name_v.add_child(UiTheme.label("ما اسمك يا بطل؟", 24, UiTheme.COL_TEXT, "bold", HORIZONTAL_ALIGNMENT_RIGHT))
	_name_edit = LineEdit.new()
	_name_edit.placeholder_text = "اكتب اسمك هنا"
	_name_edit.add_theme_font_override("font", UiTheme.font("bold"))
	_name_edit.add_theme_font_size_override("font_size", 30)
	_name_edit.add_theme_color_override("font_color", UiTheme.COL_TEXT)
	_name_edit.add_theme_color_override("font_placeholder_color", Color(1, 1, 1, 0.35))
	_name_edit.alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_name_edit.custom_minimum_size = Vector2(0, 70)
	_name_edit.add_theme_stylebox_override("normal", UiTheme.stylebox(Color(0.05, 0.08, 0.18, 1.0), 18, Color(1, 1, 1, 0.12), 2))
	_name_edit.add_theme_stylebox_override("focus", UiTheme.stylebox(Color(0.05, 0.08, 0.18, 1.0), 18, UiTheme.COL_BLUE, 3))
	_name_edit.text_submitted.connect(_on_name_submitted)
	_name_edit.focus_exited.connect(_on_name_submitted.bind(""))
	_name_edit.text_direction = Control.TEXT_DIRECTION_RTL
	name_v.add_child(_name_edit)
	name_v.add_child(_build_name_chips())
	name_v.add_child(_build_profile_row())
	name_panel.add_child(name_v)
	bottom.add_child(name_panel)

	var play := UiTheme.button("ابدأ اللعب", 38, true, 96)
	play.pressed.connect(func() -> void:
		_commit_name()
		Sound.play_sfx("click")
		play_pressed.emit())
	bottom.add_child(play)

	var row := UiTheme.hbox(14)
	var levels_btn := UiTheme.button("المراحل", 28, false, 76)
	levels_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	levels_btn.pressed.connect(func() -> void:
		Sound.play_sfx("click")
		levels_pressed.emit())
	row.add_child(levels_btn)
	var garage_btn := UiTheme.button("السيارات", 28, false, 76)
	garage_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	garage_btn.pressed.connect(func() -> void:
		Sound.play_sfx("click")
		garage_pressed.emit())
	row.add_child(garage_btn)
	bottom.add_child(row)

	bottom.add_child(UiTheme.label("اسحب يميناً أو يساراً لتغيير المسار", 20, UiTheme.COL_MUTED, "regular", HORIZONTAL_ALIGNMENT_CENTER))


func _build_profile_row() -> Control:
	var row := UiTheme.hbox(12)
	row.alignment = BoxContainer.ALIGNMENT_CENTER

	var ring := UiTheme.panel(UiTheme.COL_PANEL_SOFT, 999, Color(1, 1, 1, 0.16))
	ring.custom_minimum_size = Vector2(72, 72)
	ring.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	_avatar = TextureRect.new()
	_avatar.custom_minimum_size = Vector2(72, 72)
	_avatar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_avatar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	ring.add_child(_avatar)
	row.add_child(ring)

	_boy_btn = UiTheme.button("ولد", 24, false, 62)
	_boy_btn.pressed.connect(_set_gender.bind("boy"))
	row.add_child(_boy_btn)
	_girl_btn = UiTheme.button("بنت", 24, false, 62)
	_girl_btn.pressed.connect(_set_gender.bind("girl"))
	row.add_child(_girl_btn)

	var photo := UiTheme.button("صورتي", 24, false, 62)
	photo.pressed.connect(_open_photo_picker)
	row.add_child(photo)
	return row


func _open_photo_picker() -> void:
	if _photo_dialog == null:
		_photo_dialog = FileDialog.new()
		_photo_dialog.access = FileDialog.ACCESS_FILESYSTEM
		_photo_dialog.file_mode = FileDialog.FileMode.FILE_MODE_OPEN_FILE
		_photo_dialog.add_filter("*.png,*.jpg,*.jpeg,*.webp", "صور")
		_photo_dialog.use_native_dialog = true
		_photo_dialog.title = "اختر صورتك"
		_photo_dialog.file_selected.connect(_on_photo_selected)
		add_child(_photo_dialog)
	_photo_dialog.popup_centered_ratio(0.9)


func _on_photo_selected(path: String) -> void:
	if SaveGame.save_avatar(path):
		Sound.play_voice("ui_excellent")
		refresh()


func _set_gender(value: String) -> void:
	SaveGame.set_gender(value)
	Sound.play_sfx("click")
	refresh()


func _build_name_chips() -> Control:
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 66)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var row := UiTheme.hbox(10)
	row.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for n in Content.names:
		var name_text := String((n as Dictionary).get("name", ""))
		var chip := UiTheme.button(name_text, 22, false, 58)
		chip.pressed.connect(_pick_name.bind(name_text))
		row.add_child(chip)
	scroll.add_child(row)
	return scroll


func _pick_name(value: String) -> void:
	_name_edit.text = value
	SaveGame.set_player_name(value)
	SaveGame.set_gender(Content.name_gender(value))
	if Content.has_name_voice(value):
		Sound.play_voice("praise_%s" % value)


func _on_name_submitted(_text: String) -> void:
	_commit_name()


func _commit_name() -> void:
	var value := _name_edit.text.strip_edges()
	if value.length() > 18:
		value = value.substr(0, 18)
	if value != SaveGame.player_name:
		SaveGame.set_player_name(value)


func refresh() -> void:
	if _stars_label == null:
		return
	_stars_label.text = str(SaveGame.total_stars())
	if _name_edit != null and _name_edit.text != SaveGame.player_name and not _name_edit.has_focus():
		_name_edit.text = SaveGame.player_name
	if _avatar != null:
		_avatar.texture = SaveGame.avatar_texture()
		if _avatar.texture == null:
			_avatar.texture = UiTheme.icon_texture("user", 44, UiTheme.COL_MUTED).texture
	var is_girl: bool = SaveGame.gender == "girl"
	if _boy_btn != null:
		_boy_btn.add_theme_stylebox_override("normal", UiTheme.stylebox(UiTheme.COL_BLUE if not is_girl else UiTheme.COL_PANEL_SOFT, 18, Color(1, 1, 1, 0.14), 2))
	if _girl_btn != null:
		_girl_btn.add_theme_stylebox_override("normal", UiTheme.stylebox(Color(0.85, 0.35, 0.62) if is_girl else UiTheme.COL_PANEL_SOFT, 18, Color(1, 1, 1, 0.14), 2))


func focus_name() -> void:
	if _name_edit != null:
		_name_edit.grab_focus()
