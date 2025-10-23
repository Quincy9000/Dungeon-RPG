extends Node3D

@export var font: Font

func popup_text(message: String, pos: Vector3, color: Color):
	var label_settings = LabelSettings.new()
	label_settings.font = font
	label_settings.font_color = color
	label_settings.font_size = 32
	label_settings.outline_size = 10
	label_settings.outline_color = Color.BLACK
	
	
	var label = Label.new()
	add_child(label)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.label_settings = label_settings
	label.text = message
	label.position = get_viewport().get_camera_3d().unproject_position(pos) - Vector2(label.size.x, 0)
	var end_pos = get_viewport().get_camera_3d().unproject_position(pos + Vector3.UP * 4)
	
	var time = 3
	var tween = get_tree().create_tween()
	tween.tween_property(label, "position", end_pos, time)
	tween.parallel()
	tween.tween_property(label, "modulate:a", 0, time)
	tween.parallel()
	tween.tween_callback(func(): label.queue_free()).set_delay(time)
