class_name UiTheme
extends RefCounted
## Shared look & feel: palette, fonts, styled buttons / panels / labels (RTL aware).

const COL_BG := Color("#0A1124")
const COL_PANEL := Color("#16224A")
const COL_PANEL_SOFT := Color(0.09, 0.14, 0.30, 0.92)
const COL_CARD := Color("#1B2A57")
const COL_ACCENT := Color("#FFD166")
const COL_BLUE := Color("#4FC3F7")
const COL_GREEN := Color("#3BE477")
const COL_RED := Color("#FF5C5C")
const COL_PURPLE := Color("#BA68C8")
const COL_TEXT := Color("#F2F6FF")
const COL_MUTED := Color("#9FB2D8")

const FONT_REGULAR := "res://assets/fonts/Almarai-Regular.ttf"
const FONT_BOLD := "res://assets/fonts/Almarai-Bold.ttf"
const FONT_HEAVY := "res://assets/fonts/Almarai-ExtraBold.ttf"

static var _fonts: Dictionary = {}


static func font(kind: String = "bold") -> Font:
	if _fonts.has(kind):
		return _fonts[kind]
	var path := FONT_BOLD
	match kind:
		"regular":
			path = FONT_REGULAR
		"heavy":
			path = FONT_HEAVY
	var f: Font = load(path)
	_fonts[kind] = f
	return f


static func stylebox(bg: Color, radius: int = 22, border: Color = Color.TRANSPARENT, border_w: int = 0, shadow: int = 0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 22
	sb.content_margin_right = 22
	sb.content_margin_top = 14
	sb.content_margin_bottom = 14
	if border_w > 0:
		sb.set_border_width_all(border_w)
		sb.border_color = border
	if shadow > 0:
		sb.shadow_size = shadow
		sb.shadow_color = Color(0, 0, 0, 0.35)
		sb.shadow_offset = Vector2(0, 5)
	return sb


static func label(text: String, size: int = 28, color: Color = COL_TEXT, kind: String = "bold", align: int = HORIZONTAL_ALIGNMENT_RIGHT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font(kind))
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.45))
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", 2)
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.text_direction = Control.TEXT_DIRECTION_RTL
	return l


static func button(text: String, size: int = 32, accent: bool = false, min_height: int = 0) -> Button:
	var b := Button.new()
	b.text = text
	b.text_direction = Control.TEXT_DIRECTION_RTL
	b.add_theme_font_override("font", font("bold"))
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_color_override("font_color", COL_BG if accent else COL_TEXT)
	b.add_theme_color_override("font_hover_color", COL_BG if accent else COL_TEXT)
	b.add_theme_color_override("font_pressed_color", COL_BG if accent else COL_TEXT)
	if accent:
		b.add_theme_stylebox_override("normal", stylebox(COL_ACCENT, 24, COL_ACCENT.lightened(0.25), 2, 6))
		b.add_theme_stylebox_override("hover", stylebox(COL_ACCENT.lightened(0.08), 24, COL_ACCENT.lightened(0.35), 2, 6))
		b.add_theme_stylebox_override("pressed", stylebox(COL_ACCENT.darkened(0.10), 24, COL_ACCENT, 2, 2))
	else:
		b.add_theme_stylebox_override("normal", stylebox(COL_CARD, 24, Color(0.31, 0.44, 0.72), 2, 4))
		b.add_theme_stylebox_override("hover", stylebox(COL_CARD.lightened(0.08), 24, COL_BLUE, 2, 4))
		b.add_theme_stylebox_override("pressed", stylebox(COL_CARD.darkened(0.15), 24, COL_BLUE, 2, 1))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	if min_height > 0:
		b.custom_minimum_size.y = min_height
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	return b


static func icon_button(icon_name: String, size: int = 64) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(size, size)
	b.add_theme_stylebox_override("normal", stylebox(COL_PANEL_SOFT, int(size * 0.32), Color(1, 1, 1, 0.12), 2))
	b.add_theme_stylebox_override("hover", stylebox(COL_CARD, int(size * 0.32), COL_BLUE, 2))
	b.add_theme_stylebox_override("pressed", stylebox(COL_CARD.darkened(0.2), int(size * 0.32), COL_BLUE, 2))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var tex: Texture2D = load("res://assets/icons/%s.png" % icon_name)
	if tex != null:
		b.icon = tex
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.add_theme_constant_override("icon_max_width", int(size * 0.52))
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	return b


static func icon_texture(icon_name: String, size: float, color: Color = Color.WHITE) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = load("res://assets/icons/%s.png" % icon_name)
	tr.custom_minimum_size = Vector2(size, size)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.modulate = color
	return tr


static func panel(bg: Color = COL_PANEL_SOFT, radius: int = 28, border: Color = Color(1, 1, 1, 0.08)) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", stylebox(bg, radius, border, 2, 8))
	return p


static func vbox(sep: int = 14) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	return v


static func hbox(sep: int = 12) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	return h


static func spacer() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return c


static func gradient_bg(top: Color, bottom: Color) -> TextureRect:
	var g := Gradient.new()
	g.set_color(0, top)
	g.set_color(1, bottom)
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(0, 1)
	gt.width = 64
	gt.height = 256
	var tr := TextureRect.new()
	tr.texture = gt
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr


static func star_row(count: int, total: int = 3, star_size: float = 30.0) -> HBoxContainer:
	var h := hbox(4)
	h.alignment = BoxContainer.ALIGNMENT_END
	for i in total:
		var tr := icon_texture("star", star_size, COL_ACCENT if i < count else Color(1, 1, 1, 0.18))
		h.add_child(tr)
	return h
