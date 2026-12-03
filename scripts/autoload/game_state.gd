extends Node

signal progress_changed

var collected_clues: Array[String] = []
var current_task: String = "meet_the_host"
var host_spoken_to: bool = false
var puzzle_briefing_complete: bool = false
var trail_unlocked: bool = false
var inference_solved: bool = false
var visual_puzzle_solved: bool = false
var cipher_puzzle_solved: bool = false
var logic_puzzle_solved: bool = false
var relationship_puzzle_solved: bool = false
var trust_level: int = 0
var ending_seen: bool = false
var puzzle_attempts: Dictionary = {}
var rubbed_symbols: Array[String] = []
var puzzle_catalog: Dictionary = {}

const CLUE_DATA_PATH := "res://data/clues.json"
var clue_catalog: Dictionary = {}
var dialogue_catalog: Dictionary = {}


func _ready() -> void:
	var file := FileAccess.open(CLUE_DATA_PATH, FileAccess.READ)
	if file == null:
		push_error("Unable to open clue data: %s" % CLUE_DATA_PATH)
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		push_error("Clue data must contain a JSON object.")
		return
	for clue in parsed.get("clues", []):
		if clue is Dictionary and clue.has("id"):
			clue_catalog[clue["id"]] = clue
	var dialogue_file := FileAccess.open("res://data/dialogue.json", FileAccess.READ)
	if dialogue_file != null:
		var dialogue_json: Variant = JSON.parse_string(dialogue_file.get_as_text())
		if dialogue_json is Dictionary:
			dialogue_catalog = dialogue_json
	var puzzle_file := FileAccess.open("res://data/puzzles.json", FileAccess.READ)
	if puzzle_file != null:
		var puzzle_json: Variant = JSON.parse_string(puzzle_file.get_as_text())
		if puzzle_json is Dictionary:
			puzzle_catalog = puzzle_json
			for clue in puzzle_json.get("clues", []):
				if clue is Dictionary and clue.has("id"):
					clue_catalog[clue["id"]] = clue


func begin_new_game() -> void:
	collected_clues.clear()
	current_task = "meet_the_host"
	host_spoken_to = false
	puzzle_briefing_complete = false
	trail_unlocked = false
	inference_solved = false
	visual_puzzle_solved = false
	cipher_puzzle_solved = false
	logic_puzzle_solved = false
	relationship_puzzle_solved = false
	trust_level = 0
	ending_seen = false
	puzzle_attempts.clear()
	rubbed_symbols.clear()
	progress_changed.emit()


func collect_clue(clue_id: String) -> bool:
	if collected_clues.has(clue_id):
		return false
	collected_clues.append(clue_id)
	if host_spoken_to:
		trust_level = mini(trust_level + 1, 5)
	progress_changed.emit()
	return true


func has_clue(clue_id: String) -> bool:
	return collected_clues.has(clue_id)


func get_clue(clue_id: String) -> Dictionary:
	return clue_catalog.get(clue_id, {})


func get_dialogue(key: String) -> Array[String]:
	var lines: Array[String] = []
	for line in dialogue_catalog.get(key, []):
		lines.append(str(line))
	return lines


func get_puzzle(puzzle_id: String) -> Dictionary:
	return puzzle_catalog.get(puzzle_id, {})


func get_collected_clue_data() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for clue_id in collected_clues:
		var clue: Dictionary = get_clue(clue_id)
		if not clue.is_empty():
			result.append(clue)
	return result


func mark_host_spoken_to() -> void:
	if host_spoken_to:
		return
	host_spoken_to = true
	trust_level = mini(trust_level + 1, 5)
	current_task = "investigate_banquet"
	progress_changed.emit()


func mark_puzzle_briefing_complete() -> void:
	if puzzle_briefing_complete:
		return
	puzzle_briefing_complete = true
	current_task = "connect_banquet_clues"
	progress_changed.emit()


func solve_inference(selected_ids: Array[String]) -> bool:
	if not puzzle_briefing_complete:
		return false
	var required: Array = ["caravan_mark", "waterskin"]
	if selected_ids.size() != required.size():
		return false
	if not selected_ids.has(required[0]) or not selected_ids.has(required[1]):
		return false
	inference_solved = true
	trail_unlocked = true
	current_task = "visit_trail"
	progress_changed.emit()
	return true


func is_puzzle_unlocked(puzzle_id: String) -> bool:
	match puzzle_id:
		"visual":
			return trail_unlocked
		"cipher":
			return visual_puzzle_solved
		"logic":
			return cipher_puzzle_solved
		"relationship":
			return logic_puzzle_solved
	return false


func complete_puzzle(puzzle_id: String) -> void:
	match puzzle_id:
		"visual":
			visual_puzzle_solved = true
			_collect_clue_from_puzzle("visual", "revealed_clue")
		"cipher":
			cipher_puzzle_solved = true
			_collect_clue_from_puzzle("cipher", "decoded_clue")
		"logic":
			logic_puzzle_solved = true
			_collect_clue_from_puzzle("logic", "revealed_clue")
		"relationship":
			relationship_puzzle_solved = true
			trust_level = mini(trust_level + 2, 5)
	current_task = "solve_%s_puzzle" % _next_puzzle_id(puzzle_id)
	progress_changed.emit()


func _collect_clue_from_puzzle(puzzle_id: String, clue_key: String) -> void:
	var clue: Dictionary = get_puzzle(puzzle_id).get(clue_key, {})
	if clue.is_empty():
		return
	var clue_id: String = clue.get("id", "")
	clue_catalog[clue_id] = clue
	collect_clue(clue_id)


func record_puzzle_attempt(puzzle_id: String) -> int:
	var attempt: int = puzzle_attempts.get(puzzle_id, 0) + 1
	puzzle_attempts[puzzle_id] = attempt
	return attempt


func rub_symbol(symbol_id: String) -> bool:
	if rubbed_symbols.has(symbol_id):
		return false
	rubbed_symbols.append(symbol_id)
	for symbol in get_puzzle("cipher").get("symbols", []):
		if symbol.get("id") == symbol_id:
			collect_clue(str(symbol.get("clue_id", "")))
			break
	progress_changed.emit()
	return true


func mark_ending_seen() -> void:
	ending_seen = true
	progress_changed.emit()


func _next_puzzle_id(puzzle_id: String) -> String:
	match puzzle_id:
		"visual": return "cipher"
		"cipher": return "logic"
		"logic": return "relationship"
		_: return "complete"
