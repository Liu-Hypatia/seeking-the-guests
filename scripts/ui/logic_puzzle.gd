extends Control
class_name LogicPuzzle

signal puzzle_solved
signal puzzle_closed

var _evidence_list: VBoxContainer
var _locations: GridContainer
var _feedback: Label
var _selected_evidence: Dictionary = {}
var _location_buttons: Array[Button] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var puzzle: Dictionary = GameState.get_puzzle("logic")
	var panel := PanelContainer.new()
	panel.anchor_left = 0.08
	panel.anchor_right = 0.92
	panel.anchor_top = 0.08
	panel.anchor_bottom = 0.92
	add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	panel.add_child(content)
	_add_label(content, puzzle.get("title", "位置推理"), 25, true)
	_add_label(content, puzzle.get("instruction", ""), 16)
	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 24)
	content.add_child(body)
	var evidence_panel := VBoxContainer.new()
	evidence_panel.custom_minimum_size.x = 390
	evidence_panel.add_theme_constant_override("separation", 6)
	body.add_child(evidence_panel)
	_add_label(evidence_panel, "选择支持结论的证据", 18)
	_evidence_list = VBoxContainer.new()
	evidence_panel.add_child(_evidence_list)
	for clue_id in puzzle.get("evidence_ids", []):
		if not GameState.has_clue(clue_id):
			continue
		var clue: Dictionary = GameState.get_clue(clue_id)
		var check := CheckBox.new()
		check.text = "%s：%s" % [clue.get("name", clue_id), clue.get("description", "")]
		check.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		check.custom_minimum_size.y = 64
		check.toggled.connect(_on_evidence_toggled.bind(clue_id))
		_evidence_list.add_child(check)
	var map_panel := VBoxContainer.new()
	map_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_panel.add_theme_constant_override("separation", 10)
	body.add_child(map_panel)
	_add_label(map_panel, "路线图 · 点选推断的地点", 18, true)
	_locations = GridContainer.new()
	_locations.columns = 2
	_locations.add_theme_constant_override("h_separation", 10)
	_locations.add_theme_constant_override("v_separation", 10)
	map_panel.add_child(_locations)
	for location in puzzle.get("locations", []):
		var button := Button.new()
		button.text = str(location)
		button.custom_minimum_size = Vector2(175, 76)
		button.pressed.connect(_on_location_pressed.bind(str(location)))
		_locations.add_child(button)
		_location_buttons.append(button)
	_feedback = Label.new()
	_feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_feedback.custom_minimum_size.y = 54
	_feedback.add_theme_color_override("font_color", Color("#f0e7d6"))
	content.add_child(_feedback)
	var close := Button.new()
	close.text = "返回谜题桌"
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(func() -> void: puzzle_closed.emit())
	content.add_child(close)


func _on_evidence_toggled(pressed: bool, clue_id: String) -> void:
	if pressed:
		_selected_evidence[clue_id] = true
	else:
		_selected_evidence.erase(clue_id)
	_feedback.text = "推理欄已放入 %d 条证据。" % _selected_evidence.size()


func _on_location_pressed(location: String) -> void:
	var puzzle: Dictionary = GameState.get_puzzle("logic")
	var required: Array = puzzle.get("required_evidence", [])
	var support_count := 0
	for clue_id in required:
		if _selected_evidence.has(clue_id):
			support_count += 1
	if location != puzzle.get("correct_location", "") or support_count < required.size():
		var attempt := GameState.record_puzzle_attempt("logic")
		var hints: Array = puzzle.get("feedback", [])
		_feedback.text = str(hints[min(attempt - 1, hints.size() - 1)]) if not hints.is_empty() else "这些证据尚不足以定位。"
		return
	GameState.complete_puzzle("logic")
	_feedback.text = "证据交叉吻合：西侧绿洲石亭最符合路线、图像和拓印。关系材料已在此处发现。"
	for button in _location_buttons:
		button.disabled = true
	puzzle_solved.emit()


func _add_label(parent: Node, text_value: String, font_size: int, centered: bool = false) -> void:
	var label := Label.new()
	label.text = text_value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	if centered:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_color_override("font_color", Color("#e8c978"))
	parent.add_child(label)
