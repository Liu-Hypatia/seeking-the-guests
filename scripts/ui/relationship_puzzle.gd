extends Control
class_name RelationshipPuzzle

signal puzzle_solved
signal puzzle_closed

var _selected_evidence: Dictionary = {}
var _conclusion: OptionButton
var _feedback: Label
var _submit: Button
var _cards: Dictionary = {}


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var puzzle: Dictionary = GameState.get_puzzle("relationship")
	var panel := PanelContainer.new()
	panel.anchor_left = 0.08
	panel.anchor_right = 0.92
	panel.anchor_top = 0.08
	panel.anchor_bottom = 0.92
	add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	panel.add_child(content)
	_add_label(content, puzzle.get("title", "人物关系分析"), 25, true)
	_add_label(content, puzzle.get("instruction", ""), 16)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(scroll)
	var cards := GridContainer.new()
	cards.columns = 2
	cards.add_theme_constant_override("h_separation", 10)
	cards.add_theme_constant_override("v_separation", 10)
	scroll.add_child(cards)
	for evidence in puzzle.get("evidence", []):
		var card := Button.new()
		card.text = "%s\n%s" % [evidence.title, evidence.text]
		card.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		card.custom_minimum_size = Vector2(320, 78)
		card.toggle_mode = true
		card.toggled.connect(_on_card_toggled.bind(str(evidence.id)))
		cards.add_child(card)
		_cards[evidence.id] = card
	_add_label(content, "你认为材料支持哪个结论？", 17)
	_conclusion = OptionButton.new()
	_conclusion.add_item("选择一项结论")
	for option in puzzle.get("conclusions", []):
		_conclusion.add_item(str(option))
	content.add_child(_conclusion)
	_submit = Button.new()
	_submit.name = "SubmitRelationship"
	_submit.text = "整理证据并提交推断"
	_submit.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_submit.pressed.connect(_on_submit_pressed)
	content.add_child(_submit)
	_feedback = Label.new()
	_feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_feedback.custom_minimum_size.y = 50
	_feedback.add_theme_color_override("font_color", Color("#f0e7d6"))
	content.add_child(_feedback)
	var note := Label.new()
	note.text = "本人物关系推理仅根据本关虚构材料成立，不代表已定剧情或历史事实。"
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_color_override("font_color", Color("#c8bfaf"))
	content.add_child(note)
	var close := Button.new()
	close.text = "返回谜题桌"
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(func() -> void: puzzle_closed.emit())
	content.add_child(close)


func _on_card_toggled(pressed: bool, evidence_id: String) -> void:
	if pressed:
		_selected_evidence[evidence_id] = true
	else:
		_selected_evidence.erase(evidence_id)
	_feedback.text = "已整理 %d 份材料。" % _selected_evidence.size()


func _on_submit_pressed() -> void:
	if _conclusion.selected <= 0:
		_feedback.text = "先阅读材料并选择一项人物关系结论。"
		return
	var puzzle: Dictionary = GameState.get_puzzle("relationship")
	var evidence_ok := true
	for evidence_id in puzzle.get("required_evidence", []):
		if not _selected_evidence.has(evidence_id):
			evidence_ok = false
	var answer: String = _conclusion.get_item_text(_conclusion.selected)
	if not evidence_ok or answer != puzzle.get("correct_conclusion", ""):
		var attempt := GameState.record_puzzle_attempt("relationship")
		var hints: Array = puzzle.get("feedback", [])
		_feedback.text = str(hints[min(attempt - 1, hints.size() - 1)]) if not hints.is_empty() else "重新比较不同材料中的共同信息。"
		return
	GameState.complete_puzzle("relationship")
	_feedback.text = "材料相互印证：他们曾持续往来，且有一件尚未了结的事。女主人愿意把记得的部分交给你。"
	_submit.disabled = true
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
