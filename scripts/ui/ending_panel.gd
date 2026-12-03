extends Control
class_name EndingPanel

signal finished

var lines: Array = []
var _line_index: int = 0
var _body: Label
var _next_button: Button


func _ready() -> void:
	theme = DunhuangTheme.build()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var veil := ColorRect.new()
	veil.color = Color(0.04, 0.12, 0.11, 0.94)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(veil)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(860, 430)
	center.add_child(panel)
	var content := VBoxContainer.new()
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_theme_constant_override("separation", 22)
	panel.add_child(content)
	var heading := Label.new()
	heading.text = "第一席 · 尚未写完的故事"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 30)
	heading.add_theme_color_override("font_color", Color("#e8c978"))
	content.add_child(heading)
	_body = Label.new()
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body.custom_minimum_size = Vector2(740, 180)
	_body.add_theme_font_size_override("font_size", 19)
	content.add_child(_body)
	_next_button = Button.new()
	_next_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_next_button.pressed.connect(_advance)
	content.add_child(_next_button)
	_show_line()


func _show_line() -> void:
	if lines.is_empty():
		lines = ["这段寻找暫告一段落。商人的身份与后续去向仍留待后续探索。"]
	_body.text = str(lines[_line_index])
	_next_button.text = "继续" if _line_index < lines.size() - 1 else "结束本阶段"


func _advance() -> void:
	if _line_index < lines.size() - 1:
		_line_index += 1
		_show_line()
		return
	finished.emit()
	queue_free()
