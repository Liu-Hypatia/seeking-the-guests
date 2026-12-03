extends SceneTree

const SCENES := [
	"res://scenes/main_menu.tscn",
	"res://scenes/restoration_workshop.tscn",
	"res://scenes/banquet_hall.tscn",
	"res://scenes/trail_area.tscn",
]


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	for scene_path in SCENES:
		var packed_scene := load(scene_path) as PackedScene
		if packed_scene == null:
			push_error("Failed to load scene: %s" % scene_path)
			quit(1)
			return
		var scene := packed_scene.instantiate()
		root.add_child(scene)
		await process_frame
		if not scene.is_inside_tree():
			push_error("Scene did not enter the tree: %s" % scene_path)
			quit(1)
			return
		print("Loaded: ", scene_path)
		root.remove_child(scene)
		scene.queue_free()

	var menu: Node = load(SCENES[0]).instantiate()
	root.add_child(menu)
	await process_frame
	if not _press_button(menu, 0):
		push_error("Main menu start button was not available.")
		quit(1)
		return
	await _wait_for_scene()
	if not _has_scene("RestorationWorkshop"):
		push_error("Main menu did not open the restoration workshop.")
		quit(1)
		return
	print("Transitioned: main menu -> restoration workshop")

	var workshop := root.find_child("RestorationWorkshop", true, false)
	if not _press_named_button(workshop, "ObserveAnomaly"):
		push_error("Opening anomaly interaction was not available.")
		quit(1)
		return
	await create_timer(2.4).timeout
	if not _press_button_with_text(workshop, "继续观察"):
		push_error("Opening did not reveal the hostess as the last remaining figure.")
		quit(1)
		return
	if not _press_button_with_text(workshop, "触碰壁画，进入宴会厅"):
		push_error("Opening did not offer entry into the mural.")
		quit(1)
		return
	await _wait_for_scene()
	if not _has_scene("BanquetHall"):
		push_error("Workshop did not open the banquet hall.")
		quit(1)
		return
	print("Transitioned: restoration workshop -> banquet hall")
	var banquet := root.find_child("BanquetHall", true, false)
	if not _press_button_with_text(banquet, "与女主人交谈"):
		push_error("Host dialogue button was not available.")
		quit(1)
		return
	if not _click_dialogue_anywhere(banquet._dialogue):
		push_error("Clicking the dialogue area did not advance the conversation.")
		quit(1)
		return
	for _line in range(2):
		await process_frame
		if not _press_button_with_text(banquet, "继续") and not _press_button_with_text(banquet, "结束"):
			push_error("Host dialogue could not advance.")
			quit(1)
			return
		await process_frame
	if not _game_state().host_spoken_to:
		push_error("Speaking with the host did not update the task state.")	
		quit(1)
		return
	if _game_state().trust_level < 1:
		push_error("Initial conversation did not establish trust progress.")
		quit(1)
		return
	print("Passed: host dialogue and task update")

	for clue_id in ["invitation", "caravan_mark", "waterskin"]:
		var clue_name: String = _game_state().get_clue(clue_id).get("name", "")
		if not _press_button_with_text(banquet, "调查\n%s" % clue_name):
			push_error("Could not open investigation for %s." % clue_id)
			quit(1)
			return
		await process_frame
		if not _press_button_with_text(banquet, "记录为线索"):
			push_error("Could not record clue %s." % clue_id)
			quit(1)
			return
		await process_frame
	if _game_state().collected_clues.size() != 3:
		push_error("Expected three collected clues, got %d." % _game_state().collected_clues.size())
		quit(1)
		return
	print("Passed: all three clues collected")
	var early_guess: Array[String] = ["caravan_mark", "waterskin"]
	if _game_state().solve_inference(early_guess):
		push_error("Location inference opened before the hostess briefing.")
		quit(1)
		return
	if not _press_button_with_text(banquet, "与女主人交谈"):
		push_error("Pre-puzzle hostess conversation was unavailable.")
		quit(1)
		return
	for _line in range(3):
		await process_frame
		if not _press_button_with_text(banquet, "继续") and not _press_button_with_text(banquet, "结束"):
			push_error("Pre-puzzle hostess conversation could not advance.")
			quit(1)
			return
		await process_frame
	if not _game_state().puzzle_briefing_complete:
		push_error("Puzzle sequence opened before the hostess finished the briefing.")
		quit(1)
		return
	print("Passed: hostess story briefing gates the puzzle sequence")

	if not _press_button_with_text(banquet, "打开线索档案"):
		push_error("Could not open the clue archive.")
		quit(1)
		return
	await process_frame
	if not _select_clues(["invitation", "waterskin"]):
		push_error("Could not select the initial inference pair.")
		quit(1)
		return
	if not _press_named_button(root, "SubmitInference"):
		push_error("Could not submit the inference.")
		quit(1)
		return
	await process_frame
	if _game_state().trail_unlocked:
		push_error("An unsupported inference unexpectedly unlocked the trail.")
		quit(1)
		return
	print("Passed: unsupported inference rejected and retry allowed")

	if not _select_clues(["caravan_mark", "waterskin"]):
		push_error("Could not select the supported inference pair.")
		quit(1)
		return
	_press_named_button(root, "SubmitInference")
	await process_frame
	if not _game_state().trail_unlocked:
		push_error("Supported inference did not unlock the trail.")
		quit(1)
		return
	if not _press_button_with_text(banquet, "前往踪迹区域"):
		push_error("Unlocked trail button was not available.")
		quit(1)
		return
	await _wait_for_scene()
	if not _has_scene("TrailArea"):
		push_error("Unlocked trail did not open the trail area.")
		quit(1)
		return
	print("Passed: preliminary inference unlocked trail area")
	var trail := root.find_child("TrailArea", true, false)
	if not _press_named_button(trail, "Puzzle_visual"):
		push_error("Visual puzzle was not unlocked.")
		quit(1)
		return
	await process_frame
	var visual: Node = trail._active_puzzle
	if visual == null or not _solve_visual(visual):
		push_error("Visual puzzle drag and rotation could not be completed.")
		quit(1)
		return
	await process_frame
	if not _game_state().visual_puzzle_solved or not _game_state().has_clue("mural_route"):
		push_error("Visual puzzle completion did not award its clue.")
		quit(1)
		return
	print("Passed: visual fragment drag and rotation puzzle")
	if not _press_button_with_text(visual, "返回谜题桌"):
		push_error("Visual puzzle could not be closed after completion.")
		quit(1)
		return
	await process_frame
	if not _press_named_button(trail, "Puzzle_cipher"):
		push_error("Cipher puzzle did not unlock after visual restoration.")
		quit(1)
		return
	await process_frame
	var cipher: Node = trail._active_puzzle
	if cipher == null or not _solve_cipher(cipher):
		push_error("Cipher puzzle mapping and decoding failed.")
		quit(1)
		return
	await process_frame
	if not _game_state().cipher_puzzle_solved or not _game_state().has_clue("decoded_message"):
		push_error("Cipher completion did not award its clue.")
		quit(1)
		return
	print("Passed: repeated text and symbol mapping puzzle")
	if not _press_button_with_text(cipher, "返回谜题桌"):
		push_error("Cipher puzzle could not be closed after completion.")
		quit(1)
		return
	await process_frame
	if not _press_named_button(trail, "Puzzle_logic"):
		push_error("Logic puzzle did not unlock after decoding.")
		quit(1)
		return
	await process_frame
	var logic: Node = trail._active_puzzle
	if logic == null or not _solve_logic(logic):
		push_error("Evidence map logic puzzle failed.")
		quit(1)
		return
	await process_frame
	if not _game_state().logic_puzzle_solved or not _game_state().has_clue("meeting_place"):
		push_error("Logic puzzle completion did not award its clue.")
		quit(1)
		return
	print("Passed: map and multi-evidence location puzzle")
	if not _press_button_with_text(logic, "返回谜题桌"):
		push_error("Logic puzzle could not be closed after completion.")
		quit(1)
		return
	await process_frame
	if not _press_named_button(trail, "InspectDiscovery"):
		push_error("Trail area discovery was not available after location reasoning.")
		quit(1)
		return
	var discovery_dialog := trail.find_child("TrailDiscoveryDialog", true, false) as ConfirmationDialog
	if discovery_dialog == null:
		push_error("Trail discovery dialogue did not open.")
		quit(1)
		return
	discovery_dialog.confirmed.emit()
	await process_frame
	if not _game_state().has_clue("wrapped_bundle"):
		push_error("Trail discovery did not enter the clue archive.")
		quit(1)
		return
	print("Passed: trail discovery and new clue")
	if not _press_named_button(trail, "Puzzle_relationship"):
		push_error("Relationship puzzle did not unlock after location reasoning.")
		quit(1)
		return
	await process_frame
	var relationship: Node = trail._active_puzzle
	if relationship == null or not _solve_relationship(relationship):
		push_error("Relationship evidence reasoning failed.")
		quit(1)
		return
	await process_frame
	if not _game_state().relationship_puzzle_solved:
		push_error("Relationship puzzle did not complete.")
		quit(1)
		return
	if _game_state().trust_level < 3:
		push_error("Trust progression did not reflect the completed investigation.")
		quit(1)
		return
	print("Passed: evidence-based relationship puzzle and trust progression")
	if not _press_button_with_text(relationship, "返回谜题桌"):
		push_error("Relationship puzzle could not be closed after completion.")
		quit(1)
		return
	await process_frame
	if not _press_named_button(trail, "ViewEnding"):
		push_error("Stage ending did not unlock after the relationship puzzle.")
		quit(1)
		return
	var ending: Node = trail.get_children().back()
	for _line in range(2):
		if not _press_button_with_text(ending, "继续"):
			push_error("Stage ending dialogue could not advance.")
			quit(1)
			return
	if not _press_button_with_text(ending, "结束本阶段"):
		push_error("Stage ending could not be closed.")
		quit(1)
		return
	await process_frame
	if not _game_state().ending_seen:
		push_error("Stage ending completion was not recorded.")
		quit(1)
		return
	print("Passed: stage ending presentation")
	if not _press_button_with_text(trail, "返回宴会厅"):
		push_error("Could not return to the hostess after the stage ending.")
		quit(1)
		return
	await _wait_for_scene()
	var return_hall := root.find_child("BanquetHall", true, false)
	if not _press_button_with_text(return_hall, "与女主人交谈"):
		push_error("Could not trigger the post-search hostess dialogue.")
		quit(1)
		return
	return_hall._on_host_pressed()
	var dialogue: Node = return_hall._dialogue
	if dialogue == null or not str(dialogue._text_label.text).contains("猜测当成答案"):
		push_error("Post-search dialogue did not reflect the completed relationship investigation.")
		quit(1)
		return
	print("Passed: post-search trust dialogue")
	quit(0)


func _press_button(scene: Node, index: int) -> bool:
	if scene == null:
		return false
	var buttons := scene.find_children("*", "Button", true, false)
	if buttons.size() <= index:
		return false
	buttons[index].pressed.emit()
	return true


func _press_button_with_text(scene: Node, button_text: String) -> bool:
	if scene == null:
		return false
	for button in scene.find_children("*", "Button", true, false):
		if button.text == button_text and not button.disabled:
			button.pressed.emit()
			return true
	return false


func _click_dialogue_anywhere(dialogue: DialoguePanel) -> bool:
	if dialogue == null or not dialogue.visible:
		return false
	var previous_line: int = dialogue._line_index
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	dialogue._on_click_anywhere(click)
	return dialogue._line_index == previous_line + 1


func _press_named_button(scene: Node, node_name: String) -> bool:
	if scene == null:
		return false
	var button := scene.find_child(node_name, true, false) as Button
	if button == null or button.disabled:
		return false
	button.pressed.emit()
	return true


func _select_clues(clue_ids: Array) -> bool:
	for checkbox in root.find_children("*", "CheckBox", true, false):
		if checkbox.button_pressed:
			checkbox.button_pressed = false
			checkbox.toggled.emit(false)
	for clue_id in clue_ids:
		var clue_name: String = _game_state().get_clue(clue_id).get("name", "")
		var found := false
		for checkbox in root.find_children("*", "CheckBox", true, false):
			if checkbox.text.begins_with(clue_name):
				checkbox.button_pressed = true
				checkbox.toggled.emit(true)
				found = true
				break
		if not found:
			return false
	return true


func _solve_visual(puzzle: Node) -> bool:
	var fragments := puzzle.find_children("*", "PuzzleFragment", true, false)
	var slots := puzzle.find_children("*", "PuzzleDropSlot", true, false)
	if fragments.size() != 4 or slots.size() != 4:
		return false
	var solution_slots: Array = _game_state().get_puzzle("visual").get("solution_slots", [])
	var solution_rotations: Array = _game_state().get_puzzle("visual").get("solution_rotations", [])
	var wrong_assignment := [0, 1, 2, 3]
	for slot_index in range(4):
		var wrong_fragment: int = wrong_assignment[slot_index]
		slots[slot_index]._drop_data(Vector2.ZERO, {"fragment_id": wrong_fragment, "rotation": 0})
	if _game_state().visual_puzzle_solved:
		return false
	for slot_index in range(4):
		var fragment_id: int = solution_slots[slot_index]
		fragments[fragment_id].rotation_step = solution_rotations[slot_index]
		var drag_data := {"fragment_id": fragment_id, "rotation": solution_rotations[slot_index]}
		slots[slot_index]._drop_data(Vector2.ZERO, drag_data)
	return true


func _solve_cipher(puzzle: Node) -> bool:
	var symbols: Array = _game_state().get_puzzle("cipher").get("symbols", [])
	for symbol in symbols:
		if not _press_named_button(puzzle, "Rub_%s" % symbol.id):
			return false
	for symbol in symbols:
		var selector: OptionButton = puzzle._selectors[symbol.id]
		selector.select(1)
	if not _press_named_button(puzzle, "DecodeSymbols") or _game_state().cipher_puzzle_solved:
		return false
	for symbol in symbols:
		var selector: OptionButton = puzzle._selectors[symbol.id]
		var found := false
		for index in range(selector.item_count):
			if selector.get_item_text(index) == symbol.answer:
				selector.select(index)
				found = true
				break
		if not found:
			return false
	return _press_named_button(puzzle, "DecodeSymbols")


func _solve_logic(puzzle: Node) -> bool:
	var required: Array = _game_state().get_puzzle("logic").get("required_evidence", [])
	for clue_id in required:
		var found := false
		for check in puzzle.find_children("*", "CheckBox", true, false):
			if check.text.begins_with(_game_state().get_clue(clue_id).get("name", "")):
				check.button_pressed = true
				check.toggled.emit(true)
				found = true
				break
		if not found:
			return false
	if not _press_button_with_text(puzzle, "东侧城门") or _game_state().logic_puzzle_solved:
		return false
	return _press_button_with_text(puzzle, "西侧绿洲石亭")


func _solve_relationship(puzzle: Node) -> bool:
	var required: Array = _game_state().get_puzzle("relationship").get("required_evidence", [])
	for evidence_id in required:
		var card: Button = puzzle._cards.get(evidence_id)
		if card == null:
			return false
		card.button_pressed = true
		card.toggled.emit(true)
	var option_text: String = _game_state().get_puzzle("relationship").get("correct_conclusion", "")
	for index in range(puzzle._conclusion.item_count):
		if puzzle._conclusion.get_item_text(index) == "普通交易已经结束":
			puzzle._conclusion.select(index)
			break
	if not _press_named_button(puzzle, "SubmitRelationship") or _game_state().relationship_puzzle_solved:
		return false
	var found := false
	for index in range(puzzle._conclusion.item_count):
		if puzzle._conclusion.get_item_text(index) == option_text:
			puzzle._conclusion.select(index)
			found = true
			break
	if not found:
		return false
	return _press_named_button(puzzle, "SubmitRelationship")


func _wait_for_scene() -> void:
	await process_frame
	await process_frame
	await create_timer(0.4).timeout


func _has_scene(scene_name: String) -> bool:
	return root.find_child(scene_name, true, false) != null


func _game_state() -> Node:
	return root.get_node("GameState")

