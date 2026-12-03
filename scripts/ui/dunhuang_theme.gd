extends RefCounted
class_name DunhuangTheme

const INK := Color("#f0e7d6")
const PARCHMENT := Color("#e8ddc8")
const CINNABAR := Color("#974b3b")
const CINNABAR_HOVER := Color("#ad5d49")
const CINNABAR_PRESSED := Color("#71372f")
const GOLD := Color("#bda36d")


static func build() -> Theme:
	var theme := Theme.new()
	theme.default_font = load("res://assets/fonts/NotoSerifSC-VF.ttf")
	theme.set_color("font_color", "Label", INK)
	theme.set_color("font_color", "Button", PARCHMENT)
	theme.set_color("font_hover_color", "Button", Color.WHITE)
	theme.set_color("font_pressed_color", "Button", Color.WHITE)
	theme.set_color("font_disabled_color", "Button", Color("#b2aa9a"))
	theme.set_color("font_color", "CheckBox", INK)
	theme.set_color("font_color", "OptionButton", PARCHMENT)
	theme.set_font_size("font_size", "Label", 18)
	theme.set_font_size("font_size", "Button", 17)
	theme.set_stylebox("normal", "Button", _button_style(CINNABAR, GOLD))
	theme.set_stylebox("hover", "Button", _button_style(CINNABAR_HOVER, Color("#dfc47f")))
	theme.set_stylebox("pressed", "Button", _button_style(CINNABAR_PRESSED, GOLD))
	theme.set_stylebox("disabled", "Button", _button_style(Color("#66584c"), Color("#89785f")))
	theme.set_stylebox("focus", "Button", _button_style(CINNABAR_HOVER, Color("#f0d8a3")))
	theme.set_stylebox("hover_pressed", "Button", _button_style(CINNABAR_PRESSED, GOLD))
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color("#203d39")
	panel.border_color = Color("#8f805d")
	panel.set_border_width_all(2)
	panel.set_corner_radius_all(5)
	panel.content_margin_left = 22
	panel.content_margin_right = 22
	panel.content_margin_top = 18
	panel.content_margin_bottom = 18
	theme.set_stylebox("panel", "PanelContainer", panel)
	return theme


static func _button_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	return style
