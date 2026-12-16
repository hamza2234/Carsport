extends Control
## Garage: unlock and pick a car (purely cosmetic, stars gated).

signal car_chosen(car_id: String)
signal back_pressed

var _list: VBoxContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(UiTheme.gradient_bg(Color(0.03, 0.05, 0.12, 0.5), Color(0.02, 0.03, 0.09, 0.97)))
	_build()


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
	head.add_child(UiTheme.label("السيارات", 42, UiTheme.COL_TEXT, "heavy", HORIZONTAL_ALIGNMENT_RIGHT))
	head.add_child(UiTheme.spacer())
	var total := UiTheme.hbox(6)
	total.add_child(UiTheme.icon_texture("star", 30, UiTheme.COL_ACCENT))
	total.add_child(UiTheme.label(str(SaveGame.total_stars()), 26, UiTheme.COL_ACCENT, "heavy", HORIZONTAL_ALIGNMENT_LEFT))
	head.add_child(total)
	v.add_child(head)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	_list = UiTheme.vbox(16)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)
	_populate()


func _populate() -> void:
	for c in _list.get_children():
		c.queue_free()
	for car in Content.cars:
		var cid := String(car.get("id", ""))
		var unlocked := SaveGame.is_car_unlocked(cid)
		var selected := SaveGame.selected_car == cid
		var card := UiTheme.panel(UiTheme.COL_CARD if unlocked else Color(0.09, 0.11, 0.2, 0.9), 26,
			UiTheme.COL_ACCENT if selected else Color(1, 1, 1, 0.08))
		var h := UiTheme.hbox(16)

		var swatch := Panel.new()
		swatch.custom_minimum_size = Vector2(84, 84)
		swatch.add_theme_stylebox_override("panel", UiTheme.stylebox(Color(String(car.get("color", "#E53935"))), 22,
			Color(String(car.get("accent", "#FFD54F"))), 3))
		h.add_child(swatch)

		var info := UiTheme.vbox(4)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_child(UiTheme.label(String(car.get("name", "")), 30, UiTheme.COL_TEXT if unlocked else Color(1, 1, 1, 0.45), "bold", HORIZONTAL_ALIGNMENT_RIGHT))
		var need := int(car.get("unlock_level", 0))
		var sub := "مفتوحة" if unlocked else "أكمل المرحلة %d" % need
		if selected:
			sub = "مُختارة الآن"
		info.add_child(UiTheme.label(sub, 21, UiTheme.COL_MUTED, "regular", HORIZONTAL_ALIGNMENT_RIGHT))
		h.add_child(info)

		if unlocked and not selected:
			var btn := UiTheme.button("اختيار", 24, false, 60)
			btn.pressed.connect(func() -> void:
				Sound.play_sfx("click")
				car_chosen.emit(cid))
			h.add_child(btn)
		elif not unlocked:
			h.add_child(UiTheme.icon_texture("lock", 36, Color(1, 1, 1, 0.35)))
		else:
			h.add_child(UiTheme.icon_texture("check", 34, UiTheme.COL_GREEN))
		card.add_child(h)
		_list.add_child(card)


func refresh() -> void:
	if _list != null:
		_populate()
