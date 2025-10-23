extends Area3D

@onready var light: SpotLight3D = $SpotLight3D

var tween: Tween

var mouse_on = false

func _on_mouse_entered():
	if tween:
		tween.kill()
	mouse_on = true
	tween = create_tween()
	tween.tween_property(light, "light_energy", 10, 0.5)

func _on_mouse_exited():
	mouse_on = false
	if tween:
		tween.kill()
	tween = create_tween()
	tween.tween_property(light, "light_energy", 0, 0.25)

func _on_input_event(camera, event, event_position, normal, shape_idx):
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			get_tree().change_scene_to_file("res://Scenes/level.tscn")
