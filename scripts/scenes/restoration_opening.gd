extends Control

var _body: Label
var _action: Button
var _guest_figures: Array[Control] = []
var _step: int = 0


func _ready() -> void:
	var frame := CasePageFrame.build(self, "修复现场", "现代 · 敦煌壁画修复室")
	_build_scene(frame.content, frame.footer)
	_show_initial_text()


func _build_scene(content_root: Control, footer: HBoxContainer) -> void:
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 14)
	content_root.add_child(columns)

	var file_card := CasePageFrame.card("修复记录", 220)
	columns.add_child(file_card.panel)
	var notes := Label.new()
	notes.text = "工作对象\n宴会场景壁画\n\n当前异常\n画中宾客轮廓正在淡去。"
	notes.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	file_card.box.add_child(notes)

	var wall := PanelContainer.new()
	wall.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wall.add_theme_stylebox_override("panel", _mural_style())
	columns.add_child(wall)
	var tableau := VBoxContainer.new()
	tableau.alignment = BoxContainer.ALIGNMENT_CENTER
	tableau.add_theme_constant_override("separation", 18)
	wall.add_child(tableau)
	var ornament := Label.new()
	ornament.text = "✦    ◇    𓇼    ◇    ✦"
	ornament.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ornament.add_theme_font_size_override("font_size", 28)
	ornament.add_theme_color_override("font_color", Color("#e5c97f"))
	tableau.add_child(ornament)
	var figures := HBoxContainer.new()
	figures.alignment = BoxContainer.ALIGNMENT_CENTER
	figures.add_theme_constant_override("separation", 28)
	tableau.add_child(figures)
	for index in range(5):
		var figure := Label.new()
		figure.text = "◉\n宾客" if index < 4 else "♕\n女主人"
		figure.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		figure.add_theme_font_size_override("font_size", 26)
		figure.add_theme_color_override("font_color", Color("#f0e7d6"))
		figures.add_child(figure)
		if index < 4:
			_guest_figures.append(figure)
	var lower_ornament := Label.new()
	lower_ornament.text = "༺    壁画宴席图    ༻"
	lower_ornament.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lower_ornament.add_theme_color_override("font_color", Color("#f0e7d6"))
	tableau.add_child(lower_ornament)

	var progress_card := CasePageFrame.card("调查步骤", 220)
	columns.add_child(progress_card.panel)
	var steps := Label.new()
	steps.text = "01  检视异常\n\n02  观察宴席变化\n\n03  进入壁画世界"
	steps.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	progress_card.box.add_child(steps)

	_body = Label.new()
	_body.name = "OpeningNarration"
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_color_override("font_color", Color("#f0e7d6"))
	_body.add_theme_font_size_override("font_size", 17)
	var narration := PanelContainer.new()
	narration.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	narration.add_theme_stylebox_override("panel", CasePageFrame.row_style())
	narration.add_child(_body)
	footer.add_child(narration)
	_action = Button.new()
	_action.name = "ObserveAnomaly"
	_action.custom_minimum_size = Vector2(250, 48)
	_action.pressed.connect(_on_action_pressed)
	footer.add_child(_action)
	var menu := Button.new()
	menu.text = "返回主菜单"
	menu.pressed.connect(func() -> void: SceneRouter.change_to("res://scenes/main_menu.tscn"))
	footer.add_child(menu)


func _show_initial_text() -> void:
	var opening: Dictionary = GameState.dialogue_catalog.get("opening", {})
	_body.text = opening.get("intro", "修复工作接近尾声时，宴会壁画中的宾客轮廓开始淡去。")
	_action.text = "检视壁画异常"


func _on_action_pressed() -> void:
	var opening: Dictionary = GameState.dialogue_catalog.get("opening", {})
	match _step:
		0:
			_body.text = opening.get("anomaly", "你重新检视壁面，宴席中的宾客正一个接一个消失。")
			_action.disabled = true
			for index in range(_guest_figures.size()):
				var tween := create_tween()
				tween.tween_interval(0.35 * index)
				tween.tween_property(_guest_figures[index], "modulate:a", 0.0, 0.45)
			await get_tree().create_timer(0.35 * _guest_figures.size() + 0.5).timeout
			_action.disabled = false
			_action.text = "继续观察"
			_step = 1
		1:
			_body.text = opening.get("only_host", "最后，只剩女主人仍留在壁画之中。她似乎看见了画外的你。")
			_action.text = "触碰壁画，进入宴会厅"
			_step = 2
		_:
			SceneRouter.change_to("res://scenes/banquet_hall.tscn")


func _mural_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#70483d")
	style.border_color = Color("#c2a96d")
	style.set_border_width_all(3)
	style.set_corner_radius_all(2)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 20
	style.content_margin_bottom = 20
	return style
