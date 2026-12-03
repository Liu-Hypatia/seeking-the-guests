extends Control
class_name VisualPuzzle

signal puzzle_solved
signal puzzle_closed

var _slots: Array[PuzzleDropSlot] = []
var _fragments: Array[PuzzleFragment] = []
var _placed: Array[Dictionary] = []
var _selected_fragment: int = -1
var _feedback: Label
var _rotate_button: Button
var _attempts: int = 0


func _ready() -> void:
	var puzzle: Dictionary = GameState.get_puzzle("visual")
	_build_shell(puzzle.get("title", "视觉修复"), puzzle.get("instruction", ""))
	var content := get_child(0).get_child(0) as VBoxContainer
	var workspace := HBoxContainer.new()
	workspace.alignment = BoxContainer.ALIGNMENT_CENTER
	workspace.add_theme_constant_override("separation", 26)
	content.add_child(workspace)
	var source := VBoxContainer.new()
	source.add_theme_constant_override("separation", 8)
	workspace.add_child(source)
	var source_title := Label.new()
	source_title.text = "散落的壁画碎片（可拖动）"
	source.add_theme_color_override("font_color", Color("#e8c978"))
	source.add_theme_font_size_override("font_size", 17)
	source.add_child(source_title)
	var names: Array = puzzle.get("fragment_names", [])
	for index in range(names.size()):
		var fragment := PuzzleFragment.new()
		fragment.fragment_id = index
		fragment.text = _fragment_text(index, 0)
		fragment.custom_minimum_size = Vector2(230, 76)
		fragment.fragment_pressed.connect(_on_fragment_pressed)
		source.add_child(fragment)
		_fragments.append(fragment)
	var target := VBoxContainer.new()
	target.add_theme_constant_override("separation", 8)
	workspace.add_child(target)
	var target_title := Label.new()
	target_title.text = "残缺宴席图 · 放置槽"
	target_title.add_theme_color_override("font_color", Color("#e8c978"))
	target_title.add_theme_font_size_override("font_size", 17)
	target.add_child(target_title)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	target.add_child(grid)
	for index in range(4):
		var slot := PuzzleDropSlot.new()
		slot.slot_index = index
		slot.text = _empty_slot_text(index)
		slot.custom_minimum_size = Vector2(210, 90)
		slot.fragment_dropped.connect(_on_fragment_dropped)
		slot.pressed.connect(_on_slot_pressed.bind(index))
		grid.add_child(slot)
		_slots.append(slot)
		_placed.append({"fragment_id": -1, "rotation": 0})
	_rotate_button = Button.new()
	_rotate_button.text = "旋转选中碎片 90°"
	_rotate_button.pressed.connect(_on_rotate_pressed)
	target.add_child(_rotate_button)
	_feedback = Label.new()
	_feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_feedback.custom_minimum_size.y = 44
	content.add_child(_feedback)
	var close := _add_close_button(content)
	close.pressed.connect(func() -> void: puzzle_closed.emit())


func _build_shell(title_text: String, instruction: String) -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.anchor_left = 0.05
	panel.anchor_right = 0.95
	panel.anchor_top = 0.08
	panel.anchor_bottom = 0.92
	add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 14)
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(content)
	_add_header(content, title_text, instruction)


func _add_header(content: VBoxContainer, title_text: String, instruction: String) -> void:
	var title := Label.new()
	title.text = title_text
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 25)
	title.add_theme_color_override("font_color", Color("#e8c978"))
	content.add_child(title)
	var help := Label.new()
	help.text = instruction
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help.add_theme_color_override("font_color", Color("#f0e7d6"))
	content.add_child(help)


func _add_close_button(content: VBoxContainer) -> Button:
	var close := Button.new()
	close.text = "返回谜题桌"
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	content.add_child(close)
	return close


func _on_fragment_pressed(fragment_id: int) -> void:
	_selected_fragment = fragment_id
	_feedback.text = "已选中：%s。拖到合适的位置；旋转按钮可改变方向。" % GameState.get_puzzle("visual").get("fragment_names", [])[fragment_id]


func _on_slot_pressed(slot_index: int) -> void:
	if _placed[slot_index].fragment_id >= 0:
		_selected_fragment = _placed[slot_index].fragment_id
		_fragments[_selected_fragment].rotation_step = int(_placed[slot_index].rotation)
		_feedback.text = "已选中槽位碎片；旋转后可重新拖放。"


func _on_rotate_pressed() -> void:
	if _selected_fragment < 0:
		_feedback.text = "先选中一块碎片，再旋转它。"
		return
	var fragment: PuzzleFragment = _fragments[_selected_fragment]
	fragment.rotation_step = (fragment.rotation_step + 1) % 4
	fragment.text = _fragment_text(_selected_fragment, fragment.rotation_step)
	_feedback.text = "碎片已旋转。注意边缘纹样方向是否能与相邻图案接合。"


func _on_fragment_dropped(slot_index: int, data: Dictionary) -> void:
	var fragment_id: int = int(data.fragment_id)
	for previous_slot in range(_placed.size()):
		if int(_placed[previous_slot].fragment_id) == fragment_id:
			_placed[previous_slot] = {"fragment_id": -1, "rotation": 0}
			_slots[previous_slot].text = _empty_slot_text(previous_slot)
	_placed[slot_index] = {"fragment_id": fragment_id, "rotation": int(data.rotation)}
	_slots[slot_index].text = "%s\n%s · %d°" % [GameState.get_puzzle("visual").get("slot_names", [])[slot_index], GameState.get_puzzle("visual").get("fragment_names", [])[fragment_id], int(data.rotation) * 90]
	_selected_fragment = fragment_id
	_feedback.text = "碎片已放置。检查相邻边缘与方向。"
	_check_solution()


func _check_solution() -> void:
	for slot_data in _placed:
		if int(slot_data.fragment_id) < 0:
			return
	var puzzle: Dictionary = GameState.get_puzzle("visual")
	var correct_slots: Array = puzzle.get("solution_slots", [])
	var correct_rotations: Array = puzzle.get("solution_rotations", [])
	for index in range(_placed.size()):
		if int(_placed[index].fragment_id) != int(correct_slots[index]) or int(_placed[index].rotation) != int(correct_rotations[index]):
			_attempts += 1
			GameState.record_puzzle_attempt("visual")
			var hints: Array = puzzle.get("feedback", [])
			_feedback.text = str(hints[min(_attempts - 1, hints.size() - 1)]) if not hints.is_empty() else "图案还没有接合，调整碎片位置或方向。"
			return
	GameState.complete_puzzle("visual")
	_feedback.text = "残图修复完成！宴席图中显出一条朝向水源与亭状建筑的纹样。新线索已收入档案。"
	_rotate_button.disabled = true
	puzzle_solved.emit()


func _fragment_text(fragment_id: int, rotation: int) -> String:
	var puzzle: Dictionary = GameState.get_puzzle("visual")
	var edges: Array = puzzle.get("fragment_edges", [])[fragment_id]
	var names: Dictionary = puzzle.get("edge_names", {})
	var directions := ["上", "右", "下", "左"]
	var visible_edges: Array[String] = []
	for side in range(4):
		var source_side: int = (side - rotation + 4) % 4
		visible_edges.append("%s:%s" % [directions[side], names.get(edges[source_side], "金边")])
	return "%s\n%s" % [puzzle.get("fragment_names", [])[fragment_id], "  ".join(visible_edges)]


func _empty_slot_text(slot_index: int) -> String:
	var puzzle: Dictionary = GameState.get_puzzle("visual")
	return "%s\n%s\n＋残片" % [puzzle.get("slot_names", [])[slot_index], puzzle.get("slot_edge_clues", [])[slot_index]]
