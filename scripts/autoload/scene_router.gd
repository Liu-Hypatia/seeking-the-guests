extends Node

var _transitioning := false


func change_to(scene_path: String) -> void:
	if _transitioning:
		return
	_transitioning = true
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	var curtain := ColorRect.new()
	curtain.name = "SceneFadeCurtain"
	curtain.color = Color(0.08, 0.055, 0.045, 0.0)
	curtain.mouse_filter = Control.MOUSE_FILTER_STOP
	curtain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(curtain)
	await _fade(curtain, 1.0, 0.14)
	var error := get_tree().change_scene_to_file(scene_path)
	if error != OK:
		push_error("Unable to open scene '%s' (error %d)." % [scene_path, error])
	else:
		await get_tree().process_frame
	await _fade(curtain, 0.0, 0.18)
	layer.queue_free()
	_transitioning = false


func _fade(curtain: ColorRect, alpha: float, duration: float) -> void:
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(curtain, "color:a", alpha, duration)
	await tween.finished
