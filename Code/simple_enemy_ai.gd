extends Node

signal on_death()

@onready var enemy: Character = get_parent()

@export var target_node: Node3D
@export var patrol_path : PathFollow3D
var timer = 0

var rooms = []

const IDLE = 0
const COMBAT = 1
const INTERACT = 2
var action = IDLE
var busy = false

var attack_timer = 0

const interact_distance = 3

const random_pos_time = 10
@onready var random_pos_timer = 999

var interact_cooldown = 999

var position: Vector3:
	get:
		return enemy.global_position
	set(v):
		enemy.global_position = v
var agent: NavigationAgent3D:
	get:
		return enemy.agent
var model: Model:
	get:
		return enemy.model
var stats: Stats:
	get:
		return enemy.model.stats
var health: float:
	get:
		return stats.health
	set(value):
		stats.health = value
var dead: bool:
	get:
		return stats.health < 1
		
func _ready():
	enemy.on_model_ready.connect(on_model_ready)

func on_model_ready(model: Model):
	if get_tree().has_group("dungeon"):
		rooms = get_tree().get_first_node_in_group("dungeon").rooms
	if get_tree().has_group("player"):
		target_node = get_tree().get_first_node_in_group("player")
		
	enemy.rotation.y = randf_range(0.0, TAU)
	enemy.on_hit.connect(on_hit)
	
	model.on_animation_started.connect(on_animation_started)
	model.on_animation_finished.connect(on_animation_finished)
	
	await get_tree().create_timer(.5).timeout
	
func on_hit(attacker_stats: Stats):
	var damage = attacker_stats.get_damage()
	if dead:
		return
	health -= damage
	if health < 1:
		on_death.emit()
		enemy.set_process(false)
		enemy.set_physics_process(false)
		$"../CollisionShape3D".disabled = true
	stats.posture -= attacker_stats.posture_damage
	DmgText.popup_text("-%s" % damage, position, Color.RED)
	if stats.posture <= 0:
		if not busy and not model.is_playing("Attack"):
			busy = true
			model.play("Hit_A", true, true)
		stats.posture = stats.max_posture
		await get_tree().create_timer(.5).timeout
		busy = false
	
func on_animation_started(animation_name: String):
	pass
	
func on_animation_finished(animation_name: String):
	if action == INTERACT:
		enemy.resume()
		action = IDLE
		busy = false

func get_player_ray():
	var query = PhysicsRayQueryParameters3D.new()
	query.from = enemy.global_position + Vector3.UP
	query.to = target_node.global_position + Vector3.UP
	query.collide_with_areas = true
	query.collide_with_bodies = true
	query.hit_from_inside = false
	query.collision_mask = 2+16
	
	return enemy.get_world_3d().direct_space_state.intersect_ray(query)
	
func is_looking_at(target: Node3D, fov: float):
	var a = enemy.global_position + Vector3.UP
	var b = target.global_position + Vector3.UP
	b.y = a.y # remove the y axis
	var dot = (b - a).normalized().dot(-enemy.global_basis.z)
	var angle = rad_to_deg(acos(dot))
	if angle > (fov*0.5):
		return false
	return true
	
func sees_target(dist: float, node: Node3D):
	if dist > stats.sight_range:
		return false
		
	if dist < 3 or (dist < stats.sight_range and is_looking_at(target_node, stats.field_of_view)):
		var rayinfo = get_player_ray()
		if rayinfo: 
			var collider = rayinfo.collider
			var in_group = collider.is_in_group("player")
			if in_group:
				return true
				
	return false
	
func pick_random_path(force: bool = false):
	if not rooms: return
	if random_pos_timer >= random_pos_time or force:
		random_pos_timer = 0
		var room = rooms.pick_random()
		var x = randf_range(-room.size.x / 2.0, room.size.x / 2.0)
		var z = randf_range(-room.size.z / 2.0, room.size.z / 2.0)
		enemy.change_target(room.pos)

func _process(delta):
	if dead:
		model.play("Death", true, true)
		set_process(false)
		return
	interact_cooldown += delta
	if busy: return
	if not enemy.model: return
	if not target_node: return
	
	if enemy.movement.length() > 0.5:
		enemy.model.play("Running")
	elif not COMBAT:
		action = IDLE
		attack_timer += delta
		enemy.model.play("Idle")
		
	var dist = enemy.global_position.distance_to(target_node.global_position)
	if sees_target(dist, target_node):
		action = COMBAT
		if dist <= stats.attack_range:
			enemy.look_towards(target_node.global_position, stats.turn_speed, delta)
			enemy.cancel()
			if attack_timer > stats.attack_speed:
				enemy.model.play("Attack")
				attack_timer = 0
			else:
				attack_timer += delta
				enemy.model.play("Idle")
		else:
			enemy.change_target(target_node.global_position)

func _on_agent_link_reached(details):
	var interactable = details.owner
	if interactable.is_in_group("interact") and interact_cooldown > 1:
		interact_cooldown = 0
		action = INTERACT
		enemy.model.play("Interact")
		enemy.pause()
		busy = true
		await get_tree().create_timer(0.4).timeout
		interactable.interact()
