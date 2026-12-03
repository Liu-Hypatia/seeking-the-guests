extends Control


func _ready() -> void:
	var frame := CasePageFrame.build(self, "画壁寻客", "调查档案 · 序章")
	_build_cover(frame.content, frame.footer)


func _build_cover(content_root: Control, footer: HBoxContainer) -> void:
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 18)
	content_root.add_child(columns)

	var case_card := CasePageFrame.card("案件档案  001", 360)
	case_card.panel.custom_minimum_size.x = 340
	columns.add_child(case_card.panel)
	var title := Label.new()
	title.text = "消失的宴席"
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color("#e8c978"))
	case_card.box.add_child(title)
	var summary := Label.new()
	summary.text = "现代壁画修复师\n\n一幅描绘古代宴会的壁画里，宾客正在逐渐消失。画面最终只留下女主人。\n\n进入壁画，调查留下的物件与记录，寻找第一位失踪的宾客。"
	summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	summary.size_flags_vertical = Control.SIZE_EXPAND_FILL
	case_card.box.add_child(summary)
	var chapter := Label.new()
	chapter.text = "第一阶段  /  于阗商人的踪迹"
	chapter.add_theme_color_override("font_color", Color("#d7a47f"))
	case_card.box.add_child(chapter)

	var mural := PanelContainer.new()
	mural.name = "MuralCoverIllustration"
	mural.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mural.add_theme_stylebox_override("panel", _cover_style())
	columns.add_child(mural)
	columns.move_child(mural, 0)
	var artwork := VBoxContainer.new()
	artwork.alignment = BoxContainer.ALIGNMENT_CENTER
	artwork.add_theme_constant_override("separation", 22)
	mural.add_child(artwork)
	var top := Label.new()
	top.text = "༺     壁画残卷     ༻"
	top.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top.add_theme_font_size_override("font_size", 24)
	top.add_theme_color_override("font_color", Color("#f0e7d6"))
	artwork.add_child(top)
	var guests := Label.new()
	guests.text = "◉     ◉     ◉     ◉\n\n✧     ◇     ♕     ◇     ✧"
	guests.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	guests.add_theme_font_size_override("font_size", 32)
	guests.add_theme_color_override("font_color", Color("#ead9b8"))
	artwork.add_child(guests)
	var caption := Label.new()
	caption.text = "宴席人物渐次淡去，只剩一席未完的故事。"
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.add_theme_color_override("font_color", Color("#f0e7d6"))
	artwork.add_child(caption)

	var footer_parent := footer.get_parent()
	footer_parent.remove_child(footer)
	footer.free()
	var start_button := Button.new()
	start_button.name = "StartGame"
	start_button.text = "开始调查   →"
	start_button.anchor_left = 0.025
	start_button.anchor_right = 0.975
	start_button.anchor_top = 0.845
	start_button.anchor_bottom = 0.98
	start_button.add_theme_font_size_override("font_size", 24)
	start_button.add_theme_color_override("font_color", Color("#fff4df"))
	start_button.add_theme_color_override("font_hover_color", Color("#fff4df"))
	start_button.add_theme_color_override("font_pressed_color", Color("#f0e4cf"))
	start_button.add_theme_stylebox_override("normal", _start_button_style(Color("#974b3b"), Color("#bda36d")))
	start_button.add_theme_stylebox_override("hover", _start_button_style(Color("#ad5d49"), Color("#dfc47f")))
	start_button.add_theme_stylebox_override("pressed", _start_button_style(Color("#71372f"), Color("#bda36d")))
	start_button.pressed.connect(_on_start_pressed)
	add_child(start_button)


func _on_start_pressed() -> void:
	GameState.begin_new_game()
	SceneRouter.change_to("res://scenes/restoration_workshop.tscn")


func _cover_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#79483b")
	style.border_color = Color("#bda36d")
	style.set_border_width_all(3)
	style.set_corner_radius_all(2)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 20
	style.content_margin_bottom = 20
	return style


func _start_button_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(3)
	style.set_corner_radius_all(4)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	return style
