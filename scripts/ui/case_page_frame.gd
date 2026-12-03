extends RefCounted
class_name CasePageFrame

const FRAME := Color("#142c2a")
const HEADER := Color("#1b3936")
const PARCHMENT := Color("#203d39")
const GOLD := Color("#bda36d")
const INK := Color("#f0e7d6")


static func build(root: Control, page_title: String, location: String) -> Dictionary:
	root.theme = DunhuangTheme.build()
	var background := ColorRect.new()
	background.name = "CasePageBackground"
	background.color = FRAME
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(background)
	root.move_child(background, 0)

	var header := ColorRect.new()
	header.name = "CaseHeader"
	header.color = HEADER
	header.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	header.offset_bottom = 72
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(header)
	var title := Label.new()
	title.name = "PageTitle"
	title.text = page_title
	title.position = Vector2(30, 17)
	title.add_theme_font_size_override("font_size", 27)
	title.add_theme_color_override("font_color", Color("#e1c47e"))
	root.add_child(title)
	var location_label := Label.new()
	location_label.name = "CurrentLocation"
	location_label.text = "画壁寻客  /  第一份调查档案  /  %s" % location
	location_label.anchor_left = 0.55
	location_label.anchor_right = 0.975
	location_label.anchor_top = 0.02
	location_label.anchor_bottom = 0.1
	location_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	location_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	location_label.add_theme_font_size_override("font_size", 15)
	location_label.add_theme_color_override("font_color", Color("#e8dfcf"))
	root.add_child(location_label)

	var content := MarginContainer.new()
	content.name = "CaseContent"
	content.anchor_left = 0.025
	content.anchor_right = 0.975
	content.anchor_top = 0.125
	content.anchor_bottom = 0.82
	content.add_theme_constant_override("margin_left", 0)
	content.add_theme_constant_override("margin_right", 0)
	content.add_theme_constant_override("margin_top", 0)
	content.add_theme_constant_override("margin_bottom", 0)
	root.add_child(content)

	var footer := PanelContainer.new()
	footer.name = "CaseActionBar"
	footer.anchor_left = 0.025
	footer.anchor_right = 0.975
	footer.anchor_top = 0.845
	footer.anchor_bottom = 0.98
	footer.add_theme_stylebox_override("panel", _panel_style(Color("#1b3936"), GOLD))
	root.add_child(footer)
	var footer_row := HBoxContainer.new()
	footer_row.name = "ActionBarContent"
	footer_row.add_theme_constant_override("separation", 12)
	footer_row.alignment = BoxContainer.ALIGNMENT_CENTER
	footer.add_child(footer_row)
	return {"content": content, "footer": footer_row}


static func card(title_text: String, min_width: float = 0.0) -> Dictionary:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel_style(PARCHMENT, GOLD))
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if min_width > 0.0:
		panel.custom_minimum_size.x = min_width
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	var title := Label.new()
	title.text = title_text
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color("#e8c978"))
	box.add_child(title)
	return {"panel": panel, "box": box}


static func row_style() -> StyleBoxFlat:
	return _panel_style(Color("#294743"), Color("#75694e"))


static func _panel_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(4)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	return style
