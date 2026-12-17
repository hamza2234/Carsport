extends Control
## First-run profile: the child types their name once and picks boy/girl.
## Every later praise line uses that name ("أحسنتَ يا محمد" / "أحسنتِ يا مريم").

signal done

var _edit: LineEdit
var _boy: Button
var _girl: Button
var _hint: Label
var _avatar: TextureRect
var _photo_dialog: FileDialog
var _gender := "boy"


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout_direction = Control.LAYOUT_DIRECTION_RTL
	add_child(UiTheme.gradient_bg(Color(0.04, 0.07, 0.18, 0.80), Color(0.02, 0.03, 0.09, 0.99)))
	_build()
	_refresh_avatar()


func _build() -> void:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var card := UiTheme.panel(UiTheme.COL_CARD, 34)
	center.add_child(card)

	var v := UiTheme.vbox(16)
	v.custom_minimum_size = Vector2(560, 0)
	card.add_child(v)

	v.add_child(UiTheme.label("أهلاً بك في سباق الحروف", 38, UiTheme.COL_TEXT, "heavy", HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(UiTheme.label("اكتب اسمك وأضف صورتك مرة واحدة فقط", 22,
		UiTheme.COL_MUTED, "bold", HORIZONTAL_ALIGNMENT_CENTER))

	var avatar_row := UiTheme.hbox(16)
	avatar_row.alignment = BoxContainer.ALIGNMENT_CENTER
	var ring := UiTheme.panel(UiTheme.COL_PANEL_SOFT, 999, Color(1, 1, 1, 0.20))
	ring.custom_minimum_size = Vector2(118, 118)
	ring.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	_avatar = TextureRect.new()
	_avatar.custom_minimum_size = Vector2(118, 118)
	_avatar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_avatar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	ring.add_child(_avatar)
	avatar_row.add_child(ring)
	var photo := UiTheme.button("صورتي", 26, false, 74)
	photo.pressed.connect(_open_photo_picker)
	avatar_row.add_child(photo)
	v.add_child(avatar_row)

	_edit = LineEdit.new()
	_edit.placeholder_text = "اسمك هنا"
	_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_edit.text_direction = Control.TEXT_DIRECTION_RTL
	_edit.custom_minimum_size = Vector2(0, 82)
	_edit.add_theme_font_override("font", UiTheme.font("bold"))
	_edit.add_theme_font_size_override("font_size", 34)
	_edit.add_theme_stylebox_override("normal", UiTheme.stylebox(UiTheme.COL_PANEL_SOFT, 22, Color(1, 1, 1, 0.16), 2))
	_edit.add_theme_stylebox_override("focus", UiTheme.stylebox(UiTheme.COL_PANEL_SOFT, 22, UiTheme.COL_ACCENT, 3))
	_edit.text_submitted.connect(func(_t: String) -> void: _start())
	_edit.text_changed.connect(func(_t: String) -> void: _refresh())
	v.add_child(_edit)

	var row := UiTheme.hbox(14)
	_boy = UiTheme.button("ولد", 30, false, 84)
	_girl = UiTheme.button("بنت", 30, false, 84)
	_boy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_girl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_boy.pressed.connect(func() -> void: _set_gender("boy"))
	_girl.pressed.connect(func() -> void: _set_gender("girl"))
	row.add_child(_boy)
	row.add_child(_girl)
	v.add_child(row)

	_hint = UiTheme.label("", 20, UiTheme.COL_MUTED, "bold", HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(_hint)

	var start := UiTheme.button("هيا نلعب!", 34, true, 92)
	start.pressed.connect(_start)
	v.add_child(start)

	_refresh()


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
		_refresh_avatar()


func _refresh_avatar() -> void:
	if _avatar == null:
		return
	_avatar.texture = SaveGame.avatar_texture()
	if _avatar.texture == null:
		_avatar.texture = UiTheme.icon_texture("user", 54, UiTheme.COL_MUTED).texture


func _set_gender(value: String) -> void:
	_gender = value
	Sound.play_sfx("click")
	_refresh()


func _refresh() -> void:
	var girl := _gender == "girl"
	_boy.add_theme_stylebox_override("normal",
		UiTheme.stylebox(UiTheme.COL_BLUE if not girl else UiTheme.COL_PANEL_SOFT, 22, Color(1, 1, 1, 0.16), 2))
	_girl.add_theme_stylebox_override("normal",
		UiTheme.stylebox(Color(0.85, 0.35, 0.62) if girl else UiTheme.COL_PANEL_SOFT, 22, Color(1, 1, 1, 0.16), 2))
	var name := _edit.text.strip_edges() if _edit != null else ""
	if name.length() >= 2:
		_hint.text = ("ممتازة يا %s!" if girl else "ممتاز يا %s!") % name
	else:
		_hint.text = "اكتب اسمك ثم اختر ولد أو بنت"


func _start() -> void:
	var name := _edit.text.strip_edges()
	if name.length() < 2:
		_hint.text = "الاسم قصير جداً، اكتب اسمك من حرفين على الأقل"
		return
	if name.length() > 18:
		name = name.substr(0, 18)
	SaveGame.set_player_name(name)
	SaveGame.set_gender(_gender)
	SaveGame.save_profile()
	Sound.play_sfx("click")
	if not Sound.speak_name_praise(name, _gender == "girl"):
		Sound.praise_for(name)
	done.emit()


func focus_name() -> void:
	if _edit != null:
		_edit.grab_focus()
