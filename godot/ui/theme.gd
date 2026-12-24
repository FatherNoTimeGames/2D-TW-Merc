extends RefCounted

const NIGHT := Color("0d1e29")
const SLATE := Color("162e3a")
const EDGE := Color("34505a")
const CREAM := Color("fff1c9")
const MUTED := Color("a9c4be")
const GOLD := Color("ffca63")

static func box(color: Color, border := Color.TRANSPARENT, radius := 6) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = border
	style.set_border_width_all(1 if border.a > 0 else 0)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	return style

static func skin() -> Theme:
	var theme := Theme.new()
	theme.default_font_size = 18
	for kind in ["Button", "LineEdit", "CheckBox", "OptionButton"]:
		theme.set_color("font_color", kind, CREAM)
		theme.set_color("font_focus_color", kind, CREAM)
		theme.set_color("font_hover_color", kind, GOLD)
		theme.set_color("font_pressed_color", kind, GOLD)
		theme.set_color("font_hover_pressed_color", kind, GOLD)
		theme.set_color("font_disabled_color", kind, MUTED)
		theme.set_stylebox("normal", kind, box(SLATE, EDGE))
		theme.set_stylebox("hover", kind, box(Color("234454"), GOLD))
		theme.set_stylebox("pressed", kind, box(Color("305160"), GOLD))
		theme.set_stylebox("hover_pressed", kind, box(Color("305160"), GOLD))
		theme.set_stylebox("disabled", kind, box(NIGHT, EDGE))
		theme.set_stylebox("focus", kind, box(Color.TRANSPARENT, GOLD))
	theme.set_stylebox("panel", "PopupMenu", box(SLATE, EDGE))
	theme.set_stylebox("hover", "PopupMenu", box(EDGE))
	theme.set_color("font_color", "PopupMenu", CREAM)
	theme.set_color("font_hover_color", "PopupMenu", GOLD)
	theme.set_constant("v_separation", "PopupMenu", 24)
	for part in ["slider", "grabber_area", "grabber_area_highlight"]:
		var rail := box(EDGE if part == "slider" else GOLD, Color.TRANSPARENT, 4)
		rail.set_content_margin_all(4)
		theme.set_stylebox(part, "HSlider", rail)
	var knob := Image.create_empty(26, 26, false, Image.FORMAT_RGBA8)
	for y in 26:
		for x in 26:
			var radius := Vector2(x, y).distance_to(Vector2(12.5, 12.5))
			if radius < 13:
				knob.set_pixel(x, y, CREAM if radius < 10 else GOLD)
	var thumb := ImageTexture.create_from_image(knob)
	theme.set_icon("grabber", "HSlider", thumb)
	theme.set_icon("grabber_highlight", "HSlider", thumb)
	theme.set_color("caret_color", "LineEdit", GOLD)
	theme.set_constant("separation", "HBoxContainer", 10)
	theme.set_constant("separation", "VBoxContainer", 10)
	return theme

static func row(parent: Node) -> HBoxContainer:
	var h := HBoxContainer.new()
	parent.add_child(h)
	return h

static func column(parent: Node, gap := 10) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", gap)
	parent.add_child(v)
	return v

static func panel(parent: Node, color := NIGHT, pad := 18) -> PanelContainer:
	var panel_node := PanelContainer.new()
	var style := box(color, Color.TRANSPARENT, 0)
	style.content_margin_top = pad
	style.content_margin_bottom = pad
	style.content_margin_left = pad + 6
	style.content_margin_right = pad + 6
	panel_node.add_theme_stylebox_override("panel", style)
	parent.add_child(panel_node)
	return panel_node

static func label(parent: Node, caption: String, pixels := 18, color := CREAM) -> Label:
	var l := Label.new()
	l.text = caption
	l.add_theme_font_size_override("font_size", pixels)
	l.add_theme_color_override("font_color", color)
	parent.add_child(l)
	return l

static func grow(c: Control) -> void:
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL

static func button(parent: Node, caption: String, action: Callable, primary := false) -> Button:
	var b := Button.new()
	b.text = caption
	b.custom_minimum_size = Vector2(50, 50)
	if primary:
		b.add_theme_stylebox_override("normal", box(GOLD))
		b.add_theme_stylebox_override("hover", box(CREAM))
		b.add_theme_stylebox_override("pressed", box(Color("e9ad41")))
		for key in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color"]:
			b.add_theme_color_override(key, NIGHT)
	b.pressed.connect(action)
	parent.add_child(b)
	return b
