extends PanelContainer
class_name ClueArchive

signal inference_submitted(selected_ids: Array[String])

var _list: VBoxContainer
var _selection: Dictionary = {}
var _checks: Dictionary = {}
var _feedback: Label
var _submit_button: Button


func _ready() -> void:
	visible = false
	anchor_left = 0.18
	anchor_right = 0.82
	anchor_top = 0.12
	anchor_bottom = 0.86
	offset_left = 0
	offset_right = 0
	offset_top = 0
	offset_bottom = 0
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#193633")
	style.border_color = Color("#bda36d")
	style.set_border_width_all(2)
	style.set_corner_radius_all(5)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 20
	style.content_margin_bottom = 20
	add_theme_stylebox_override("panel", style)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 10)
	add_child(content)
	var title := Label.new()
	title.text = "线索档案 · 选择两条线索建立联系"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color("#e1c47e"))
	content.add_child(title)
	var help := Label.new()
	help.text = "请帖帮助辨认人物与往来；要推断他去了哪里，还需要让路线和旅途需求互相印证。"
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	help.add_theme_color_override("font_color", Color("#f0e7d6"))
	content.add_child(help)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 8)
	scroll.add_child(_list)
	_feedback = Label.new()
	_feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_feedback.custom_minimum_size.y = 46
	_feedback.add_theme_color_override("font_color", Color("#e8dfcf"))
	content.add_child(_feedback)
	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 14)
	content.add_child(actions)
	_submit_button = Button.new()
	_submit_button.name = "SubmitInference"
	_submit_button.text = "关联选中的线索"
	_submit_button.pressed.connect(_on_submit_pressed)
	actions.add_child(_submit_button)
	var close_button := Button.new()
	close_button.text = "返回探索"
	close_button.pressed.connect(func() -> void: visible = false)
	actions.add_child(close_button)


func refresh() -> void:
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	_selection.clear()
	_checks.clear()
	_feedback.text = ""
	for clue in GameState.get_collected_clue_data():
		var clue_id: String = clue.get("id", "")
		var check := CheckBox.new()
		check.text = "%s  ·  %s" % [clue.get("name", "未命名线索"), clue.get("description", "")]
		check.tooltip_text = clue.get("category", "")
		check.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		check.custom_minimum_size.y = 58
		check.toggled.connect(_on_clue_toggled.bind(clue_id))
		_list.add_child(check)
		_checks[clue_id] = check
	if GameState.inference_solved:
		_feedback.text = "已建立联系：商队路线与补水需求共同指向低处谷地。踪迹区域已开放。"


func _on_clue_toggled(pressed: bool, clue_id: String) -> void:
	if pressed:
		if _selection.size() >= 2:
			_checks[clue_id].set_pressed_no_signal(false)
			_feedback.text = "一次关联只能选择两条线索。"
			return
		_selection[clue_id] = true
	else:
		_selection.erase(clue_id)
	_feedback.text = "已选择 %d / 2 条线索。" % _selection.size()


func _on_submit_pressed() -> void:
	var selected: Array[String] = []
	for clue_id in _selection:
		selected.append(clue_id)
	if selected.size() != 2:
		_feedback.text = "请选择两条已收集的线索，再尝试建立联系。"
		return
	inference_submitted.emit(selected)


func show_feedback(message: String) -> void:
	_feedback.text = message
