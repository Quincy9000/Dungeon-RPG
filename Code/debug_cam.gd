extends Camera3D

var mouse_dragged = false

var x_mouse = 0
var y_mouse = 0

func _unhandled_input(event):
	if event is InputEventKey:
		if event.keycode == KEY_ESCAPE:
			get_tree().quit()
			
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				mouse_dragged = true
			else:
				mouse_dragged = false

	if event is InputEventMouseMotion:
		if mouse_dragged:
			var motion = event.screen_relative * -0.0055
			basis = Basis()
			x_mouse += motion.x
			y_mouse += motion.y
			y_mouse = clampf(y_mouse, -PI/2, PI/2)
			basis = basis.rotated(Vector3.UP, x_mouse)
			basis = basis.rotated(basis.x, y_mouse)
			basis = basis.orthonormalized()

func _process(delta):
	var input = Input.get_vector("left", "right", "forward", "backward")
	global_position += basis * Vector3(input.x, 0, input.y).normalized() * 100 * delta
