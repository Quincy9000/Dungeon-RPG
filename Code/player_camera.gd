extends Node3D

@export var player: CharacterBody3D

var offset = Vector3()
var rotating_camera = false

@onready var cam = $PlayerCamera

var zoom = 8

var zoom_min = 2
var zoom_max = 100

func _ready():
	offset = position
	$PlayerCamera.current = true
	await get_tree().physics_frame
	start()
	
func start():
	global_position = player.global_position + offset

func _unhandled_input(event):
	if event is InputEventMouseButton:
		if event.pressed:
			if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				zoom += 1
				zoom = clampi(zoom, zoom_min, zoom_max)
				cam.position.y = zoom
				cam.position.z = zoom
			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				zoom -= 1
				zoom = clampi(zoom, zoom_min, zoom_max)
				cam.position.y = zoom
				cam.position.z = zoom
			if event.button_index == MOUSE_BUTTON_MIDDLE or event.button_index == MOUSE_BUTTON_RIGHT:
				rotating_camera = true
		else:
			if event.button_index == MOUSE_BUTTON_MIDDLE or event.button_index == MOUSE_BUTTON_RIGHT:
				rotating_camera = false
	if event is InputEventMouseMotion:
		if rotating_camera:
			var motion = event.screen_relative * -0.003
			rotation.y += motion.x

func _process(delta):
	var pos = player.global_position + offset
	var dist_to_cam = global_position.distance_to(pos)
	if dist_to_cam > 5:
		global_position = Math.lerpdv(global_position, pos, 10, delta)
	else:
		global_position = Math.lerpdv(global_position, pos, 3, delta)
