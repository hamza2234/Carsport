extends Control
## Pause overlay.

signal resume_pressed
signal restart_pressed
signal menu_pressed


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.02, 0.03, 0.08, 0.75)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var card := UiTheme.panel(UiTheme.COL_PANEL, 34, UiTheme.COL_BLUE)
	card.custom_minimum_size = Vector2(520, 0)
	center.add_child(card)

	var v := UiTheme.vbox(18)
	v.add_child(UiTheme.label("إيقاف مؤقت", 40, UiTheme.COL_TEXT, "heavy", HORIZONTAL_ALIGNMENT_CENTER))

	var resume := UiTheme.button("متابعة اللعب", 32, true, 84)
	resume.pressed.connect(func() -> void:
		Sound.play_sfx("click")
		resume_pressed.emit())
	v.add_child(resume)

	var restart := UiTheme.button("إعادة المرحلة", 28, false, 74)
	restart.pressed.connect(func() -> void:
		Sound.play_sfx("click")
		restart_pressed.emit())
	v.add_child(restart)

	var menu := UiTheme.button("القائمة الرئيسية", 28, false, 74)
	menu.pressed.connect(func() -> void:
		Sound.play_sfx("click")
		menu_pressed.emit())
	v.add_child(menu)

	card.add_child(v)
