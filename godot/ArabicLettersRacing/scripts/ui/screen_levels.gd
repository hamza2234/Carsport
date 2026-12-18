extends Control
## Level picker: 5 levels with star progress and locking.

signal level_chosen(level_id: int)
signal back_pressed

var _list: VBoxContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := UiTheme.gradient_bg(Color(0.03, 0.05, 0.12, 0.55), Color(0.02, 0.03, 0.09, 0.97))
	add_child(bg)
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
	head.add_child(UiTheme.label("المراحل", 42, UiTheme.COL_TEXT, "heavy", HORIZONTAL_ALIGNMENT_RIGHT))
	head.add_child(UiTheme.spacer())
	var total := UiTheme.hbox(6)
	total.add_child(UiTheme.icon_texture("star", 30, UiTheme.COL_ACCENT))
	var stars_lbl := UiTheme.label(str(SaveGame.total_stars()), 26, UiTheme.COL_ACCENT, "heavy", HORIZONTAL_ALIGNMENT_LEFT)
	total.add_child(stars_lbl)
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
	for i in Content.levels.size():
		var lv: Dictionary = Content.levels[i]
		var id := int(lv.get("id", i + 1))
		var unlocked := SaveGame.is_level_unlocked(id)
		var stars := SaveGame.stars_for(id)
		var card := UiTheme.panel(UiTheme.COL_CARD if unlocked else Color(0.09, 0.11, 0.2, 0.9), 26,
			UiTheme.COL_ACCENT if unlocked and stars > 0 else Color(1, 1, 1, 0.08))
		var h := UiTheme.hbox(16)

		var badge := UiTheme.panel(UiTheme.COL_ACCENT if unlocked else Color(0.2, 0.22, 0.3), 22)
		badge.custom_minimum_size = Vector2(74, 74)
		var num := UiTheme.label(str(id), 36, UiTheme.COL_BG if unlocked else Color(1, 1, 1, 0.4), "heavy", HORIZONTAL_ALIGNMENT_CENTER)
		num.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		badge.add_child(num)
		h.add_child(badge)

		var info := UiTheme.vbox(4)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var title := UiTheme.label(String(lv.get("title", "")), 30, UiTheme.COL_TEXT if unlocked else Color(1, 1, 1, 0.45), "bold", HORIZONTAL_ALIGNMENT_RIGHT)
		title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		title.clip_text = true
		info.add_child(title)
		var sub := String(lv.get("subtitle", ""))
		var best := int(SaveGame.best_score.get(str(id), 0))
		if best > 0:
			sub += "  •  أفضل نتيجة: %d" % best
		var sub_label := UiTheme.label(sub, 21, UiTheme.COL_MUTED, "regular", HORIZONTAL_ALIGNMENT_RIGHT)
		sub_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sub_label.max_lines_visible = 2
		sub_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		info.add_child(sub_label)

		var tags := "%s  •  %s" % [Content.mode_title(String(lv.get("mode", "listen"))), Content.world_title(String(lv.get("environment", "city")))]
		info.add_child(UiTheme.label(tags, 19, UiTheme.COL_ACCENT if unlocked else Color(1, 1, 1, 0.3), "bold", HORIZONTAL_ALIGNMENT_RIGHT))
		h.add_child(info)

		if unlocked:
			h.add_child(UiTheme.star_row(stars, 3, 28))
			var go := UiTheme.icon_button("play", 58)
			go.pressed.connect(func() -> void:
				Sound.play_sfx("click")
				level_chosen.emit(id))
			h.add_child(go)
		else:
			h.add_child(UiTheme.icon_texture("lock", 40, Color(1, 1, 1, 0.35)))
		card.add_child(h)
		if unlocked:
			card.gui_input.connect(func(event: InputEvent) -> void:
				if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
					Sound.play_sfx("click")
					level_chosen.emit(id))
		_list.add_child(card)


func refresh() -> void:
	if _list != null:
		_populate()
