class_name UiRoot
extends CanvasLayer
## Owns every screen / overlay and forwards their signals to the game.

signal play_pressed(level_id: int)
signal pause_pressed
signal continue_pressed
signal tutorial_closed
signal listen_pressed
signal retry_pressed
signal next_pressed
signal menu_pressed
signal resume_pressed
signal car_selected(car_id: String)
signal boost_changed(active: bool)
signal camera_pressed

var menu: Control
var levels: Control
var garage: Control
var settings: Control
var profile: Control
var hud: Control
var result: Control
var pause_overlay: Control
var _fade: ColorRect

var _screens: Dictionary = {}
var _root: Control


func _ready() -> void:
	layer = 10
	_root = Control.new()
	_root.name = "UiRootControl"
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_sync_root_size()
	get_viewport().size_changed.connect(_sync_root_size)

	menu = _instantiate("res://scripts/ui/screen_menu.gd")
	levels = _instantiate("res://scripts/ui/screen_levels.gd")
	garage = _instantiate("res://scripts/ui/screen_garage.gd")
	settings = _instantiate("res://scripts/ui/screen_settings.gd")
	profile = _instantiate("res://scripts/ui/screen_profile.gd")
	hud = _instantiate("res://scripts/ui/hud.gd")
	result = _instantiate("res://scripts/ui/overlay_result.gd")
	pause_overlay = _instantiate("res://scripts/ui/overlay_pause.gd")

	_screens = {"menu": menu, "levels": levels, "garage": garage, "settings": settings,
		"profile": profile, "race": hud, "result": result, "pause": pause_overlay}

	_fade = ColorRect.new()
	_fade.color = Color(0.02, 0.03, 0.08, 0.0)
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_fade)

	menu.play_pressed.connect(func() -> void: play_pressed.emit(0))
	menu.levels_pressed.connect(func() -> void: show_only("levels"))
	menu.garage_pressed.connect(func() -> void: show_only("garage"))
	menu.settings_pressed.connect(func() -> void: show_only("settings"))
	levels.level_chosen.connect(func(id: int) -> void: play_pressed.emit(id))
	levels.back_pressed.connect(func() -> void: show_only("menu"))
	garage.back_pressed.connect(func() -> void: show_only("menu"))
	garage.car_chosen.connect(func(id: String) -> void: car_selected.emit(id))
	settings.back_pressed.connect(func() -> void: show_only("menu"))
	hud.pause_pressed.connect(func() -> void: pause_pressed.emit())
	hud.continue_pressed.connect(func() -> void: continue_pressed.emit())
	hud.tutorial_closed.connect(func() -> void: tutorial_closed.emit())
	hud.listen_pressed.connect(func() -> void: listen_pressed.emit())
	hud.boost_changed.connect(func(active: bool) -> void: boost_changed.emit(active))
	hud.camera_pressed.connect(func() -> void: camera_pressed.emit())
	profile.done.connect(func() -> void: show_only("menu"))
	result.retry_pressed.connect(func() -> void: retry_pressed.emit())
	result.next_pressed.connect(func() -> void: next_pressed.emit())
	result.menu_pressed.connect(func() -> void: menu_pressed.emit())
	pause_overlay.resume_pressed.connect(func() -> void: resume_pressed.emit())
	pause_overlay.restart_pressed.connect(func() -> void: retry_pressed.emit())
	pause_overlay.menu_pressed.connect(func() -> void: menu_pressed.emit())

	show_only("profile" if SaveGame.player_name.strip_edges() == "" else "menu")


func _instantiate(path: String) -> Control:
	var node: Control = load(path).new()
	_root.add_child(node)
	node.visible = false
	return node


func _sync_root_size() -> void:
	if _root == null:
		return
	_root.position = Vector2.ZERO
	_root.size = get_viewport().get_visible_rect().size


func show_only(name: String) -> void:
	for key in _screens:
		_screens[key].visible = (key == name)
	if name == "levels" and levels.has_method("refresh"):
		levels.refresh()
	if name == "garage" and garage.has_method("refresh"):
		garage.refresh()
	if name == "menu" and menu.has_method("refresh"):
		menu.refresh()


func current_screen() -> String:
	for key in _screens:
		if _screens[key].visible:
			return key
	return ""


func show_pause(paused: bool) -> void:
	pause_overlay.visible = paused


func fade_in(duration: float = 0.22) -> void:
	_fade.color.a = 0.0
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 0.0, duration)


func fade_out(duration: float = 0.22) -> void:
	_fade.color.a = 0.0
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, duration)
	await tw.finished
