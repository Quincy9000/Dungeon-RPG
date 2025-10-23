extends Node3D


signal mouse_config(exclude: Array)

signal mouse_clicked(body, position)

signal mouse_hovered_enter(body, position)

signal mouse_hovered_exit(body)

const FPS = 1/30.0

@export var normal: Texture2D
@export var interact: Texture2D
@export var combat: Texture2D

var collider = null

func get_ray():
	mouse_config.emit()
	var camera = get_viewport().get_camera_3d()
	if not camera:
		return
	var mouse_pos = get_viewport().get_mouse_position()
	var origin = camera.project_ray_origin(mouse_pos)
	var norm = camera.project_ray_normal(mouse_pos)
	var ray_query = PhysicsRayQueryParameters3D.new()
	ray_query.from = origin
	ray_query.to = origin + (norm * 2000)
	ray_query.collision_mask = Layers.get_layers([1, 3, 4])
	ray_query.collide_with_areas = true
	ray_query.collide_with_bodies = true
	var ray_info = get_world_3d().direct_space_state.intersect_ray(ray_query)
	return ray_info
	
var mouse_down = false

func _unhandled_input(event):
	if event is InputEventMouseButton:
		if event.pressed:
			if event.button_index == MOUSE_BUTTON_LEFT:
				mouse_down = true
		else:
			if event.button_index == MOUSE_BUTTON_LEFT:
				mouse_down = false
					
	if event is InputEventMouseMotion:
		var ray = get_ray()
		if ray:
			if ray.collider.is_in_group("interact"):
				Input.set_custom_mouse_cursor(interact)
			elif ray.collider.is_in_group("combat") and not ray.collider.is_in_group("player"):
				Input.set_custom_mouse_cursor(combat)
			else:
				Input.set_custom_mouse_cursor(normal)
var timer = 0
func _process(_delta):
	timer += _delta
	if mouse_down and timer > FPS:
		timer = 0
		var ray = get_ray()
		if ray:
			mouse_clicked.emit(ray.collider, ray.position)

func _on_leave(body):
	mouse_hovered_exit.emit(body)
	collider = null

func _on_hover(ray):
	# only emit the signal the first time you enter the area
	if ray.collider != collider:
		collider = ray.collider
		mouse_hovered_enter.emit(ray.collider, ray.position)
