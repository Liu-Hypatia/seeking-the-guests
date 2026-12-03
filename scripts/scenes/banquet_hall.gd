extends Control

const OBJECT_IDS := ["invitation", "caravan_mark", "waterskin"]

var _dialogue: DialoguePanel
var _archive: ClueArchive
var _status: Label
var _trail_button: Button
var _object_buttons: Dictionary = {}
var _evidence_panel: PanelContainer
var _evidence_text: Label
var _investigate_button: Button
var _archive_list: VBoxContainer
var _active_object_id: String = ""
var _active_object: Dictionary = {}
var _pending_puzzle_briefing: bool = false


func _ready() -> void:
	var frame := CasePageFrame.build(self, "宴席调查", "壁画 · 宴会厅")
	_build_scene(frame.content, frame.footer)
	GameState.progress_changed.connect(_refresh_ui)
	_refresh_ui()


func _build_scene(content_root: Control, footer: HBoxContainer) -> void:
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 12)
	content_root.add_child(columns)

	var case_card := CasePageFrame.card("当前调查", 224)
	columns.add_child(case_card.panel)
	_status = Label.new()
	_status.name = "TaskStatus"
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_status.add_theme_color_override("font_color", Color("#f0e7d6"))
	case_card.box.add_child(_status)
	var witness := Label.new()
	witness.text = "证人\n宴会女主人\n\n对话与材料逐步解锁。"
	witness.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	witness.add_theme_color_override("font_color", Color("#c8bfaf"))
	case_card.box.add_child(witness)

	var stage := PanelContainer.new()
	stage.name = "BanquetInvestigationStage"
	stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage.add_theme_stylebox_override("panel", _stage_style())
	columns.add_child(stage)
	var stage_content := VBoxContainer.new()
	stage_content.alignment = BoxContainer.ALIGNMENT_CENTER
	stage_content.add_theme_constant_override("separation", 18)
	stage.add_child(stage_content)
	var stage_title := Label.new()
	stage_title.text = "宴席现场  ·  点击调查物件"
	stage_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stage_title.add_theme_font_size_override("font_size", 23)
	stage_title.add_theme_color_override("font_color", Color("#fff0d2"))
	stage_content.add_child(stage_title)
	var illustration := Label.new()
	illustration.text = "✦    女主人    ◇    空席    𓇼    行旅纹样    ✦"
	illustration.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	illustration.add_theme_font_size_override("font_size", 20)
	illustration.add_theme_color_override("font_color", Color("#ead9b8"))
	stage_content.add_child(illustration)
	var object_grid := GridContainer.new()
	object_grid.columns = 2
	object_grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	object_grid.add_theme_constant_override("h_separation", 12)
	object_grid.add_theme_constant_override("v_separation", 12)
	stage_content.add_child(object_grid)
	for clue_id in OBJECT_IDS:
		var clue: Dictionary = GameState.get_clue(clue_id)
		var button := Button.new()
		button.name = "Evidence_%s" % clue_id
		button.text = "调查\n%s" % clue.get("name", clue_id)
		button.custom_minimum_size = Vector2(205, 82)
		button.pressed.connect(_on_object_pressed.bind(clue_id))
		object_grid.add_child(button)
		_object_buttons[clue_id] = button

	var right_column := VBoxContainer.new()
	right_column.custom_minimum_size.x = 248
	right_column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_column.add_theme_constant_override("separation", 10)
	columns.add_child(right_column)
	var archive_card := CasePageFrame.card("证物目录", 248)
	right_column.add_child(archive_card.panel)
	var archive_scroll := ScrollContainer.new()
	archive_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	archive_card.box.add_child(archive_scroll)
	_archive_list = VBoxContainer.new()
	_archive_list.add_theme_constant_override("separation", 8)
	_archive_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	archive_scroll.add_child(_archive_list)
	var observation_card := CasePageFrame.card("观察记录", 248)
	observation_card.panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	right_column.add_child(observation_card.panel)
	var observation := Label.new()
	observation.text = "宴会请帖 · 文字尚有缺失\n商队印记 · 指向谷地旧道\n水囊痕迹 · 附着细沙"
	observation.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	observation.add_theme_color_override("font_color", Color("#c8bfaf"))
	observation_card.box.add_child(observation)

	var host_button := Button.new()
	host_button.text = "与女主人交谈"
	host_button.custom_minimum_size = Vector2(185, 48)
	host_button.pressed.connect(_on_host_pressed)
	footer.add_child(host_button)
	var archive_button := Button.new()
	archive_button.text = "打开线索档案"
	archive_button.custom_minimum_size = Vector2(185, 48)
	archive_button.pressed.connect(_on_archive_pressed)
	footer.add_child(archive_button)
	_trail_button = Button.new()
	_trail_button.text = "前往踪迹区域"
	_trail_button.custom_minimum_size = Vector2(185, 48)
	_trail_button.pressed.connect(_on_trail_pressed)
	footer.add_child(_trail_button)
	var menu_button := Button.new()
	menu_button.text = "返回修复室"
	menu_button.custom_minimum_size = Vector2(160, 48)
	menu_button.pressed.connect(func() -> void: SceneRouter.change_to("res://scenes/restoration_workshop.tscn"))
	footer.add_child(menu_button)

	_evidence_panel = PanelContainer.new()
	_evidence_panel.name = "EvidenceInspectionPanel"
	_evidence_panel.anchor_left = 0.27
	_evidence_panel.anchor_right = 0.73
	_evidence_panel.anchor_top = 0.24
	_evidence_panel.anchor_bottom = 0.72
	_evidence_panel.visible = false
	_evidence_panel.z_index = 3
	add_child(_evidence_panel)
	var evidence_box := VBoxContainer.new()
	evidence_box.alignment = BoxContainer.ALIGNMENT_CENTER
	evidence_box.add_theme_constant_override("separation", 14)
	_evidence_panel.add_child(evidence_box)
	var evidence_title := Label.new()
	evidence_title.text = "物件检视"
	evidence_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	evidence_title.add_theme_font_size_override("font_size", 24)
	evidence_box.add_child(evidence_title)
	_evidence_text = Label.new()
	_evidence_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_evidence_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_evidence_text.custom_minimum_size = Vector2(520, 90)
	evidence_box.add_child(_evidence_text)
	_investigate_button = Button.new()
	_investigate_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_investigate_button.pressed.connect(_on_collect_pressed)
	evidence_box.add_child(_investigate_button)
	var close_evidence := Button.new()
	close_evidence.text = "返回调查现场"
	close_evidence.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close_evidence.pressed.connect(func() -> void: _evidence_panel.visible = false)
	evidence_box.add_child(close_evidence)

	_dialogue = DialoguePanel.new()
	_dialogue.z_index = 4
	add_child(_dialogue)
	_dialogue.set_case_region(0.19, 0.77, 0.69, 0.94)
	_archive = ClueArchive.new()
	_archive.z_index = 5
	_archive.inference_submitted.connect(_on_inference_submitted)
	add_child(_archive)
	_dialogue.dialogue_finished.connect(_on_dialogue_finished)


func _on_host_pressed() -> void:
	if _evidence_panel.visible:
		_evidence_panel.visible = false
	var lines: Array[String]
	if not GameState.host_spoken_to:
		lines = GameState.get_dialogue("host_initial")
		GameState.mark_host_spoken_to()
	elif GameState.relationship_puzzle_solved:
		lines = GameState.get_dialogue("host_after_relationship")
	elif GameState.collected_clues.size() >= 3 and not GameState.puzzle_briefing_complete:
		lines = GameState.get_dialogue("host_puzzle_briefing")
		_pending_puzzle_briefing = true
	else:
		if GameState.trust_level >= 3:
			lines = GameState.get_dialogue("host_trust_growing")
		else:
			lines = GameState.get_dialogue("host_repeat")
	_dialogue.show_lines("女主人", lines)


func _on_object_pressed(clue_id: String) -> void:
	if not GameState.host_spoken_to:
		_dialogue.show_lines("女主人", GameState.get_dialogue("not_yet_spoken"))
		return
	_active_object_id = clue_id
	_active_object = GameState.get_clue(clue_id)
	_evidence_text.text = _active_object.get("investigation", "这件物品尚无可辨认的信息。")
	_evidence_panel.visible = true
	_investigate_button.text = "已收入档案" if GameState.has_clue(clue_id) else "记录为线索"
	_investigate_button.disabled = GameState.has_clue(clue_id)


func _on_collect_pressed() -> void:
	if _active_object_id.is_empty():
		return
	if GameState.collect_clue(_active_object_id):
		_evidence_text.text += "\n\n已加入证物目录。"
		_investigate_button.text = "已收入档案"
		_investigate_button.disabled = true
	_refresh_ui()


func _on_archive_pressed() -> void:
	_archive.refresh()
	_archive.visible = true


func _on_inference_submitted(selected_ids: Array[String]) -> void:
	if not GameState.puzzle_briefing_complete:
		_archive.show_feedback("先听完女主人关于调查步骤的说明，再进行位置推理。")
		return
	if not GameState.solve_inference(selected_ids):
		var selected_names: Array[String] = []
		for clue_id in selected_ids:
			selected_names.append(GameState.get_clue(clue_id).get("name", clue_id))
		_archive.show_feedback("「%s」还不足以指向具体位置。请将路线痕迹与旅途需求相互印证。" % "、".join(selected_names))
		return
	_archive.show_feedback(GameState.clue_catalog.get("inference_design", {}).get("feedback", "线索已建立关联。"))
	_refresh_ui()


func _on_trail_pressed() -> void:
	if GameState.trail_unlocked:
		SceneRouter.change_to("res://scenes/trail_area.tscn")


func _on_dialogue_finished() -> void:
	if _pending_puzzle_briefing:
		_pending_puzzle_briefing = false
		GameState.mark_puzzle_briefing_complete()
	_refresh_ui()


func _refresh_ui() -> void:
	if _status == null:
		return
	if not GameState.host_spoken_to:
		_status.text = "任务\n先与女主人交谈，了解宾客消失的异样。"
	elif GameState.collected_clues.size() >= 3 and not GameState.puzzle_briefing_complete:
		_status.text = "任务\n带着三件物品的线索，再询问女主人。"
	elif not GameState.trail_unlocked:
		_status.text = "任务\n检查宴席物件并关联线索。\n\n已记录：%d / 3" % GameState.collected_clues.size()
	else:
		_status.text = "任务\n踪迹方向已推得。\n\n调查进度：%d / 3" % GameState.collected_clues.size()
	for clue_id in OBJECT_IDS:
		var button: Button = _object_buttons.get(clue_id)
		if button != null and GameState.has_clue(clue_id):
			button.text = "✓ 已调查\n%s" % GameState.get_clue(clue_id).get("name", clue_id)
	if _trail_button != null:
		_trail_button.disabled = not GameState.trail_unlocked
	for child in _archive_list.get_children():
		_archive_list.remove_child(child)
		child.queue_free()
	var clues: Array[Dictionary] = GameState.get_collected_clue_data()
	if clues.is_empty():
		var empty := Label.new()
		empty.text = "尚无证物\n\n检视宴席上的物件后，证物会归入此处。"
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_archive_list.add_child(empty)
	else:
		for clue in clues:
			var entry := Label.new()
			entry.text = "◆  %s\n%s" % [clue.get("name", "未命名线索"), clue.get("category", "线索")]
			entry.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			_archive_list.add_child(entry)


func _stage_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#70483d")
	style.border_color = Color("#c2a96d")
	style.set_border_width_all(3)
	style.set_corner_radius_all(2)
	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 18
	style.content_margin_bottom = 18
	return style
