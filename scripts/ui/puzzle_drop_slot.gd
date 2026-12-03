extends Button
class_name PuzzleDropSlot

signal fragment_dropped(slot_index: int, fragment: Dictionary)

var slot_index: int = -1


func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	return data is Dictionary and data.has("fragment_id") and data.has("rotation")


func _drop_data(_at_position: Vector2, data: Variant) -> void:
	fragment_dropped.emit(slot_index, data)
