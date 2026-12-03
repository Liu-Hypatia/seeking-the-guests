extends Control

var _status: Label
var _launch_buttons: Dictionary = {}
var _active_puzzle: Control
var _content: VBoxContainer
var _discovery_button: Button
var _ending_button: Button
var _clue_list: VBoxContainer
var _step_status_labels: Dictionary = {}
var _trust_label: Label


func _ready() -> void:
	var frame := CasePageFrame.build(self, "行旅调查档案", "旧道 · 绿洲石亭")
	_build_hub(frame.content, frame.footer)
	GameState.progress_changed.connect(_refresh_hub)
	_refresh_hub()


func _build_hub(content_root: Control, footer: HBoxContainer) -> void:
	_content = VBoxContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override("separation", 12)
	content_root.add_child(_content)
	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 16)
	_content.add_child(title_row)
	var title := Label.new()
	title.text = "于阗商人 · 踪迹调查"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", Color("#e8c978"))
	title_row.add_child(title)
	var note := Label.new()
	note.text = "原型案件 / 证据均为虚构设计"
	note.add_theme_color_override("font_color", Color("#c8bfaf"))
	title_row.add_child(note)
	var columns := HBoxContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 12)
	_content.add_child(columns)
	var brief_panel := _make_card()
	brief_panel.custom_minimum_size.x = 236
	columns.add_child(brief_panel)
	var brief := VBoxContainer.new()
	brief.add_theme_constant_override("separation", 12)
	brief_panel.add_child(brief)
	_add_section_label(brief, "案情简报")
	var description := Label.new()
	description.text = "商队印记与水囊将调查带到旧道。沿着画面、拓印与行旅记录，逐步核实商人的可能去向。"
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	brief.add_child(description)
	var lead := Label.new()
	lead.text = "调查原则\n先看图像，再读符号；位置有据后，才分析人物材料。"
	lead.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lead.add_theme_color_override("font_color", Color("#f0e7d6"))
	brief.add_child(lead)
	_discovery_button = Button.new()
	_discovery_button.name = "InspectDiscovery"
	_discovery_button.text = "检查石亭遗留物"
	_discovery_button.pressed.connect(_show_discovery)
	brief.add_child(_discovery_button)
	_ending_button = Button.new()
	_ending_button.name = "ViewEnding"
	_ending_button.text = "查看阶段性结尾"
	_ending_button.pressed.connect(_open_ending)
	brief.add_child(_ending_button)
	var center_panel := _make_card()
	center_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(center_panel)
	var center := VBoxContainer.new()
	center.add_theme_constant_override("separation", 10)
	center_panel.add_child(center)
	_add_section_label(center, "调查流程")
	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.custom_minimum_size.y = 42
	_status.add_theme_color_override("font_color", Color("#f0e7d6"))
	center.add_child(_status)
	for puzzle_id in ["visual", "cipher", "logic", "relationship"]:
		var row := PanelContainer.new()
		row.add_theme_stylebox_override("panel", _row_style())
		center.add_child(row)
		var row_content := HBoxContainer.new()
		row_content.add_theme_constant_override("separation", 10)
		row.add_child(row_content)
		var step := Label.new()
		step.text = _step_number(puzzle_id)
		step.custom_minimum_size.x = 38
		step.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		step.add_theme_font_size_override("font_size", 22)
		step.add_theme_color_override("font_color", Color("#d8bd79"))
		row_content.add_child(step)
		var puzzle_text := VBoxContainer.new()
		puzzle_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row_content.add_child(puzzle_text)
		var puzzle: Dictionary = GameState.get_puzzle(puzzle_id)
		var puzzle_title := Label.new()
		puzzle_title.text = puzzle.get("title", puzzle_id)
		puzzle_title.add_theme_font_size_override("font_size", 17)
		puzzle_title.add_theme_color_override("font_color", Color("#f0e7d6"))
		puzzle_text.add_child(puzzle_title)
		var step_status := Label.new()
		step_status.add_theme_font_size_override("font_size", 15)
		step_status.add_theme_color_override("font_color", Color("#c8bfaf"))
		puzzle_text.add_child(step_status)
		_step_status_labels[puzzle_id] = step_status
		var button := Button.new()
		button.name = "Puzzle_%s" % puzzle_id
		button.custom_minimum_size = Vector2(112, 42)
		button.pressed.connect(_open_puzzle.bind(puzzle_id))
		row_content.add_child(button)
		_launch_buttons[puzzle_id] = button
	var return_button := Button.new()
	return_button.text = "返回宴会厅"
	return_button.pressed.connect(func() -> void: SceneRouter.change_to("res://scenes/banquet_hall.tscn"))
	footer.add_child(return_button)
	var evidence_panel := _make_card()
	evidence_panel.custom_minimum_size.x = 270
	columns.add_child(evidence_panel)
	var evidence_box := VBoxContainer.new()
	evidence_box.add_theme_constant_override("separation", 8)
	evidence_panel.add_child(evidence_box)
	_add_section_label(evidence_box, "证物目录")
	var evidence_scroll := ScrollContainer.new()
	evidence_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	evidence_box.add_child(evidence_scroll)
	_clue_list = VBoxContainer.new()
	_clue_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_clue_list.add_theme_constant_override("separation", 5)
	evidence_scroll.add_child(_clue_list)
	_trust_label = Label.new()
	_trust_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_trust_label.add_theme_color_override("font_color", Color("#e8dfcf"))
	evidence_box.add_child(_trust_label)
	var file_note := Label.new()
	file_note.text = "关系材料仅代表本案推断，不视为已确认史实。"
	file_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	file_note.add_theme_font_size_override("font_size", 15)
	file_note.add_theme_color_override("font_color", Color("#c8bfaf"))
	evidence_box.add_child(file_note)


func _refresh_hub() -> void:
	var completed := 0
	var puzzle_flags := {
		"visual": GameState.visual_puzzle_solved,
		"cipher": GameState.cipher_puzzle_solved,
		"logic": GameState.logic_puzzle_solved,
		"relationship": GameState.relationship_puzzle_solved,
	}
	var step_index := 0
	for puzzle_id in ["visual", "cipher", "logic", "relationship"]:
		step_index += 1
		var is_complete: bool = puzzle_flags[puzzle_id]
		var is_open: bool = GameState.is_puzzle_unlocked(puzzle_id)
		if is_complete:
			completed += 1
		var button: Button = _launch_buttons.get(puzzle_id)
		if button != null:
			button.disabled = not is_open or is_complete
			button.text = "已完成" if is_complete else ("开始" if is_open else "未解锁")
		var step_label: Label = _step_status_labels.get(puzzle_id)
		if step_label != null:
			step_label.text = "已完成 · 证据已归档" if is_complete else ("当前调查 · 可进入" if is_open else "待前序证据完成后开放")
	if completed == 4:
		_status.text = "四关调查完成。材料仅支持两人曾保持往来、尚有未了事项；身份与经过仍不能确认。"
	elif GameState.logic_puzzle_solved:
		_status.text = "推理把你带到西侧绿洲石亭。周围没有商人身影，但石亭旁留有一件未辨认的物品。"
	else:
		_status.text = "调查进度：%d / 4 · 按档案顺序逐关推进。" % completed
	_discovery_button.disabled = not GameState.logic_puzzle_solved or GameState.has_clue("wrapped_bundle")
	if GameState.has_clue("wrapped_bundle"):
		_discovery_button.text = "遗留物已归档"
	_ending_button.disabled = not GameState.relationship_puzzle_solved
	_ending_button.text = "重看阶段性结尾" if GameState.ending_seen else "查看阶段性结尾"
	for child in _clue_list.get_children():
		_clue_list.remove_child(child)
		child.queue_free()
	var clues: Array[Dictionary] = GameState.get_collected_clue_data()
	if clues.is_empty():
		var empty := Label.new()
		empty.text = "尚无证物记录。"
		_clue_list.add_child(empty)
	else:
		for clue in clues:
			var entry := Label.new()
			entry.text = "◆  %s\n   %s" % [clue.get("name", "未命名线索"), clue.get("category", "线索")]
			entry.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			_clue_list.add_child(entry)
	_trust_label.text = "女主人对你的信任：%d / 5" % GameState.trust_level


func _open_puzzle(puzzle_id: String) -> void:
	if not GameState.is_puzzle_unlocked(puzzle_id):
		return
	match puzzle_id:
		"visual": _active_puzzle = VisualPuzzle.new()
		"cipher": _active_puzzle = CipherPuzzle.new()
		"logic": _active_puzzle = LogicPuzzle.new()
		"relationship": _active_puzzle = RelationshipPuzzle.new()
	if _active_puzzle == null:
		return
	_active_puzzle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_active_puzzle.z_index = 2
	add_child(_active_puzzle)
	_active_puzzle.puzzle_closed.connect(_close_puzzle)
	_active_puzzle.puzzle_solved.connect(_refresh_hub)


func _close_puzzle() -> void:
	if _active_puzzle != null:
		_active_puzzle.queue_free()
		_active_puzzle = null
		_refresh_hub()


func _show_discovery() -> void:
	if not GameState.logic_puzzle_solved:
		return
	var dialog := ConfirmationDialog.new()
	dialog.name = "TrailDiscoveryDialog"
	dialog.title = "石亭旁的发现"
	dialog.dialog_text = "折痕明显的包布上沾着细沙，没有姓名或印记。它不能确认物主，只补充了有人曾在此停留的线索。\n\n这是虚构谜题原型中的区域发现。"
	dialog.ok_button_text = "收入线索档案"
	dialog.confirmed.connect(func() -> void:
		GameState.collect_clue("wrapped_bundle")
		_refresh_hub()
	)
	add_child(dialog)
	dialog.popup_centered(Vector2i(660, 260))


func _open_ending() -> void:
	if not GameState.relationship_puzzle_solved:
		return
	var ending := EndingPanel.new()
	ending.lines = GameState.dialogue_catalog.get("ending", [])
	ending.finished.connect(_on_ending_finished)
	add_child(ending)


func _on_ending_finished() -> void:
	GameState.mark_ending_seen()
	_refresh_hub()


func _make_card() -> PanelContainer:
	var card := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#203d39")
	style.border_color = Color("#8f805d")
	style.set_border_width_all(2)
	style.set_corner_radius_all(4)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	card.add_theme_stylebox_override("panel", style)
	return card


func _row_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#294743")
	style.border_color = Color("#75694e")
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 7
	style.content_margin_bottom = 7
	return style


func _add_section_label(parent: Node, text_value: String) -> void:
	var label := Label.new()
	label.text = text_value
	label.add_theme_font_size_override("font_size", 19)
	label.add_theme_color_override("font_color", Color("#e1c47e"))
	parent.add_child(label)


func _step_number(puzzle_id: String) -> String:
	match puzzle_id:
		"visual": return "壹"
		"cipher": return "贰"
		"logic": return "叁"
		_: return "肆"
