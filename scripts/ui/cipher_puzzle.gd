extends Control
class_name CipherPuzzle

signal puzzle_solved
signal puzzle_closed

var _selectors: Dictionary = {}
var _feedback: Label
var _decode_button: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var puzzle: Dictionary = GameState.get_puzzle("cipher")
	var panel := PanelContainer.new()
	panel.anchor_left = 0.06
	panel.anchor_right = 0.94
	panel.anchor_top = 0.08
	panel.anchor_bottom = 0.92
	add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	panel.add_child(content)
	_add_label(content, puzzle.get("title", "符号破译"), 25, true)
	_add_label(content, puzzle.get("instruction", ""), 16)
	var records := HBoxContainer.new()
	records.add_theme_constant_override("separation", 12)
	content.add_child(records)
	for record in puzzle.get("records", []):
		var record_panel := PanelContainer.new()
		record_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		records.add_child(record_panel)
		var record_text := Label.new()
		record_text.text = "%s\n%s\n图形：%s" % [record.title, record.text, _glyph_sequence(record.symbols, puzzle)]
		record_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		record_panel.add_child(record_text)
	_add_label(content, "比较重复文字与拓印符号，为每种符号推断固定含义：", 17)
	for symbol in puzzle.get("symbols", []):
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		content.add_child(row)
		var glyph := Label.new()
		glyph.text = "拓印：%s" % symbol.glyph
		glyph.custom_minimum_size.x = 140
		glyph.add_theme_font_size_override("font_size", 21)
		row.add_child(glyph)
		var rubbing := Button.new()
		rubbing.name = "Rub_%s" % symbol.id
		rubbing.text = "已拓印" if GameState.rubbed_symbols.has(symbol.id) else "拓印此符号"
		rubbing.disabled = GameState.rubbed_symbols.has(symbol.id)
		rubbing.pressed.connect(_on_rub_pressed.bind(str(symbol.id), rubbing))
		row.add_child(rubbing)
		var selector := OptionButton.new()
		selector.add_item("选择含义")
		for option in symbol.options:
			selector.add_item(option)
		selector.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		selector.disabled = not GameState.rubbed_symbols.has(symbol.id)
		row.add_child(selector)
		_selectors[symbol.id] = selector
	_add_label(content, "待解读序列：%s   →   ？" % _glyph_sequence(puzzle.cipher_sequence, puzzle), 19, true)
	_decode_button = Button.new()
	_decode_button.name = "DecodeSymbols"
	_decode_button.text = "解读拓印序列"
	_decode_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_decode_button.pressed.connect(_on_decode_pressed)
	content.add_child(_decode_button)
	_feedback = Label.new()
	_feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_feedback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_feedback.custom_minimum_size.y = 50
	content.add_child(_feedback)
	var close := Button.new()
	close.text = "返回谜题桌"
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(func() -> void: puzzle_closed.emit())
	content.add_child(close)


func _on_decode_pressed() -> void:
	var puzzle: Dictionary = GameState.get_puzzle("cipher")
	var mismatch := false
	for symbol in puzzle.get("symbols", []):
		var selector: OptionButton = _selectors[symbol.id]
		if selector.selected <= 0:
			_feedback.text = "先为所有拓印符号建立含义，再尝试解读。"
			return
		if selector.get_item_text(selector.selected) != symbol.answer:
			mismatch = true
	if mismatch:
		var attempt := GameState.record_puzzle_attempt("cipher")
		var hints: Array = puzzle.get("feedback", ["重看两页行记中重复的文字和符号。"])
		_feedback.text = String(hints[min(attempt - 1, hints.size() - 1)])
		return
	GameState.complete_puzzle("cipher")
	_feedback.text = "解读成功：西 · 水 · 亭。这组拓印已加入线索档案。"
	_decode_button.disabled = true
	puzzle_solved.emit()


func _on_rub_pressed(symbol_id: String, button: Button) -> void:
	GameState.rub_symbol(symbol_id)
	button.text = "已拓印"
	button.disabled = true
	var selector: OptionButton = _selectors[symbol_id]
	selector.disabled = false
	_feedback.text = "拓印已收录线索档案。比较它在两页行旅记录中出现的位置，再推断含义。"


func _glyph_sequence(ids: Array, puzzle: Dictionary) -> String:
	var glyphs: Array[String] = []
	for symbol_id in ids:
		for symbol in puzzle.get("symbols", []):
			if symbol.id == symbol_id:
				glyphs.append(str(symbol.glyph))
	return " · ".join(glyphs)


func _add_label(parent: Node, text_value: String, font_size: int, centered: bool = false) -> void:
	var label := Label.new()
	label.text = text_value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	if centered:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_color_override("font_color", Color("#e8c978"))
	parent.add_child(label)
