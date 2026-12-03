extends Button
class_name PuzzleFragment

signal fragment_pressed(fragment_id: int)

var fragment_id: int = -1
var rotation_step: int = 0


func _ready() -> void:
	pressed.connect(func() -> void: fragment_pressed.emit(fragment_id))


func _get_drag_data(_at_position: Vector2) -> Variant:
	var preview := Label.new()
	preview.text = text
	preview.add_theme_font_size_override("font_size", 18)
	set_drag_preview(preview)
	return {"fragment_id": fragment_id, "rotation": rotation_step}
