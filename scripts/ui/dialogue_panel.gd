extends Control
class_name DialoguePanel

signal dialogue_finished

var _lines: Array[String] = []
var _line_index: int = 0
var _speaker_label: Label
var _text_label: Label
var _next_button: Button
var _dialogue_box: PanelContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_dialogue_box = PanelContainer.new()
	_dialogue_box.anchor_left = 0.12
	_dialogue_box.anchor_right = 0.88
	_dialogue_box.anchor_top = 0.68
	_dialogue_box.anchor_bottom = 0.96
	_dialogue_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_dialogue_box)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#193633")
	style.border_color = Color("#bda36d")
	style.set_border_width_all(2)
	style.set_corner_radius_all(5)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 16
	style.content_margin_bottom = 14
	_dialogue_box.add_theme_stylebox_override("panel", style)

	var content := VBoxContainer.new()
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_theme_constant_override("separation", 8)
	_dialogue_box.add_child(content)
	_speaker_label = Label.new()
	_speaker_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_speaker_label.add_theme_font_size_override("font_size", 20)
	_speaker_label.add_theme_color_override("font_color", Color("#e1c47e"))
	content.add_child(_speaker_label)
	_text_label = Label.new()
	_text_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text_label.add_theme_font_size_override("font_size", 18)
	_text_label.add_theme_color_override("font_color", Color("#f0e7d6"))
	_text_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(_text_label)
	_next_button = Button.new()
	_next_button.text = "继续"
	_next_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	_next_button.pressed.connect(_on_next_pressed)
	content.add_child(_next_button)
	gui_input.connect(_on_click_anywhere)


func show_lines(speaker: String, lines: Array[String]) -> void:
	_lines = lines
	_line_index = 0
	_speaker_label.text = speaker
	visible = not _lines.is_empty()
	_show_current_line()


func set_case_region(left: float, right: float, top: float, bottom: float) -> void:
	_dialogue_box.anchor_left = left
	_dialogue_box.anchor_right = right
	_dialogue_box.anchor_top = top
	_dialogue_box.anchor_bottom = bottom


func _show_current_line() -> void:
	if _line_index >= _lines.size():
		visible = false
		dialogue_finished.emit()
		return
	_text_label.text = _lines[_line_index]
	_next_button.text = "结束" if _line_index == _lines.size() - 1 else "继续"


func _on_next_pressed() -> void:
	_line_index += 1
	_show_current_line()


func _on_click_anywhere(event: InputEvent) -> void:
	if not visible or not event is InputEventMouseButton:
		return
	var mouse_event := event as InputEventMouseButton
	if mouse_event.button_index == MOUSE_BUTTON_LEFT and mouse_event.pressed:
		_on_next_pressed()
		accept_event()
