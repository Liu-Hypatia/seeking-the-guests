extends Control

@export var stage_title: String = ""
@export_multiline var stage_description: String = ""
@export var action_text: String = ""
@export_file("*.tscn") var next_scene: String = ""


func _ready() -> void:
	var background := ColorRect.new()
	background.color = Color("#142c2a")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(780, 360)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#203d39")
	panel_style.border_color = Color("#bda36d")
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(4)
	panel_style.content_margin_left = 36
	panel_style.content_margin_right = 36
	panel_style.content_margin_top = 30
	panel_style.content_margin_bottom = 30
	panel.add_theme_stylebox_override("panel", panel_style)
	center.add_child(panel)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 18)
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(content)

	var title := Label.new()
	title.text = stage_title
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", Color("#e8c978"))
	content.add_child(title)

	var description := Label.new()
	description.text = stage_description
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	description.custom_minimum_size = Vector2(680, 90)
	description.add_theme_font_size_override("font_size", 19)
	description.add_theme_color_override("font_color", Color("#f0e7d6"))
	content.add_child(description)

	var action_button := Button.new()
	action_button.text = action_text
	action_button.custom_minimum_size = Vector2(280, 48)
	action_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	action_button.pressed.connect(_on_action_pressed)
	content.add_child(action_button)

	var menu_button := Button.new()
	menu_button.text = "返回主菜单"
	menu_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	menu_button.pressed.connect(_on_menu_pressed)
	content.add_child(menu_button)


func _on_action_pressed() -> void:
	if not next_scene.is_empty():
		SceneRouter.change_to(next_scene)


func _on_menu_pressed() -> void:
	SceneRouter.change_to("res://scenes/main_menu.tscn")
