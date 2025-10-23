extends Node

@onready var player: Character = get_parent()

@export var health_bar: TextureProgressBar

@onready var gameover = $Gameover

const interact_distance = 3

const IDLE = 0
const COMBAT = 1
const INTERACT = 2
const CUSTOM = 3
var action = IDLE

var position: Vector3:
	get:
		return player.global_position
	set(v):
		player.global_position = v
var agent: NavigationAgent3D:
	get:
		return player.agent
var model: Model:
	get:
		return player.model
var stats: Stats:
	get:
		return player.model.stats
var health: float:
	get:
		return stats.health
	set(value):
		stats.health = value
var dead: bool:
	get:
		return stats.health < 1

var target_node: Node3D = null

var busy = false
var attack_speed_timer = 0

func _ready():
	Mouse.mouse_clicked.connect(on_mouse_clicked)
	player.model.on_animation_started.connect(on_animation_started)
	player.model.on_animation_finished.connect(on_animation_finished)
	player.on_hit.connect(on_hit)
	
func on_animation_started(animation_name: StringName):
	if target_node:
		if action == INTERACT:
			busy = true
			await get_tree().create_timer(0.4).timeout
			target_node.interact()
			target_node = null
		elif action == COMBAT:
			pass
			
func on_animation_finished(animation_name: StringName):
	if action == INTERACT:
		busy = false
		action = IDLE
		
func on_hit(attacker_stats: Stats):
	var damage = attacker_stats.get_damage()
	if dead:
		return
	health -= damage
	stats.posture -= attacker_stats.posture_damage
	DmgText.popup_text("-%s" % damage, position, Color.RED)
	if stats.posture <= 0:
		if not busy and not model.is_playing("Attack"):
			busy = true
			model.play("Hit_A", true, true)
		stats.posture = stats.max_posture
		await get_tree().create_timer(.5).timeout
		busy = false
	
func on_mouse_clicked(body: Node3D, pos: Vector3):
	if busy: return
	
	if body != null:
		if body.is_in_group("combat"):
			action = COMBAT
			target_node = body
		elif body.is_in_group("interact"):
			action = INTERACT
			target_node = body
		else:
			action = IDLE
		player.change_target(pos)
	else:
		var cam = get_viewport().get_camera_3d()
		player.change_target(get_mouse_ground_point(cam))
	
var last_health = 100

func get_mouse_ground_point(camera: Camera3D) -> Vector3:
	var mouse_pos := get_viewport().get_mouse_position()
	var ray_origin := camera.project_ray_origin(mouse_pos)
	var ray_dir := camera.project_ray_normal(mouse_pos)

	if ray_dir.y == 0.0:
		return Vector3.ZERO  # Parallel to ground plane

	var t := -ray_origin.y / ray_dir.y
	return ray_origin + ray_dir * t

func _unhandled_input(event):
	if event is InputEventKey:
		if event.pressed and event.keycode == KEY_F11:
			if DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
			else:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

func _physics_process(delta):
	if player.movement.length() > 1:
		player.model.play("Running")
	elif action == IDLE:
		attack_speed_timer += delta
		player.model.play("Idle")
	
	if target_node:
		var dist = player.global_position.distance_to(target_node.global_position)
		if action == INTERACT and dist < interact_distance:
			player.cancel()
			player.model.play("Interact")
			
		if action == COMBAT:
			if target_node.stats.health < 1:
				action = IDLE
			if dist < stats.attack_range:
				player.cancel()
				attack_speed_timer += delta
				if attack_speed_timer > stats.attack_speed:
					player.model.play("Attack", true, true)
					attack_speed_timer = 0
				else:
					player.model.play("Idle")
				player.look_towards(target_node.global_position, stats.turn_speed, delta)
			else:
				player.change_target(target_node.global_position)
	
	if stats.health < 1:
		gameover.visible = true
		
	if stats.health != last_health:
		last_health = stats.health
		var tween = get_tree().create_tween()
		tween.tween_property(health_bar, "value", stats.health, 0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	$CanvasLayer/Health/Label.text = str(int(health_bar.value))
