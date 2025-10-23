extends CharacterBody3D
class_name Actor

signal on_hit()
signal on_death()
signal on_attack()
signal on_cast_spell()
#signal on_revive()

const NOTHING = "nothing"
const COMBAT = "combat"
const INTERACT = "interact"

@export var agent: NavigationAgent3D
@export var model: Model

@onready var attack_timer = 0
var gravity = Vector3()
var movement = Vector3()
var next_point: Vector3 = Vector3()

var action = NOTHING
var target_body: Node3D = null
var busy = false

var stats: Stats:
	get:
		return model.stats

var dead: bool:
	get:
		return stats.health <= 0

var health: float:
	get:
		return stats.health
	set(value):
		stats.health = value

func _ready():
	call_deferred("start")
	
func start():
	health = stats.max_health
	# this is nice cuz you can sneak up on some enemies and get the first hit in
	attack_timer = stats.attack_speed - stats.hesitation
	agent.max_speed = stats.run_speed
	change_target(global_position + (Vector3.DOWN * 200))
	agent.set_velocity_forced(Vector3.ZERO)
	model.on_animation_finished.connect(on_animation_finished)
	model.on_animation_started.connect(on_animation_started)
	
func change_target(pos: Vector3):
	pos.y = global_position.y
	if pos.distance_to(agent.target_position) > 0.5:
		agent.target_position = pos - global_basis.z
		
func cancel_target():
	agent.target_position = global_position
	action = NOTHING
	
func is_looking_at(target: Node3D, fov: float):
	var b = target.global_position
	var a = global_position
	b.y = a.y # remove the y axis
	var dot = (b - a).normalized().dot(-global_basis.z)
	var angle = rad_to_deg(acos(dot))
	if angle > (fov*0.5):
		return false
	return true

func on_animation_started(animation: StringName):
	if animation == "Interact" and target_body and action == INTERACT:
		await get_tree().create_timer(0.5).timeout
		target_body.interact($Area3D)
		await get_tree().create_timer(0.2).timeout
		action = NOTHING
		target_body = null

func on_animation_finished(animation: StringName):
	if animation == "Interact":
		pass

func on_target_position_changed(body: Node3D, pos: Vector3):
	if body and body != self:
		change_target(pos)
		
		if body.is_in_group("interact"):
			action = INTERACT
			target_body = body
			
		elif body.is_in_group("combat"):
			var parent = body.get_parent()
			if parent.stats.team != stats.team:
				action = COMBAT
				target_body = parent
		else:
			action = NOTHING
	else:
		# no body so we just move in the direction of the mouse
		change_target(pos)

func look_towards(speed, point, dt):
	point.y = global_position.y
	var new_basis = global_transform.looking_at(point - global_basis.z).basis
	global_basis = global_basis.slerp(new_basis, dt * speed).orthonormalized()

func die():
	add_to_group("dead")
	model.play("Death", true, true)
	agent.avoidance_enabled = false
	$Area3D/CollisionShape3D.disabled = true
	$CollisionShape3D.disabled = true
	gravity = Vector3.ZERO
	velocity = Vector3.ZERO
	agent.set_velocity_forced(Vector3.ZERO)
	on_death.emit()
	set_process(false)
	set_physics_process(false)

func hit(damage: int):
	if dead:
		return
	health -= damage
	stats.posture -= 1
	DmgText.popup_text("-%s" % damage, global_position, Color.RED)
	on_hit.emit()
	if dead:
		die()
	elif stats.posture <= 0:
		if not busy and not model.is_playing("Attack"):
			busy = true
			model.play("Hit_A", true, true)
		on_hit.emit()
		stats.posture = stats.max_posture
		await get_tree().create_timer(.5).timeout
		busy = false

func _process(delta):
	if dead:
		return
	
	if not agent.is_navigation_finished() and agent.is_target_reachable() or \
				 action == INTERACT or action == COMBAT:
		var target_dist = agent.distance_to_target()
		
		if target_body:
			if target_body.is_in_group("dead"):
				target_body = null
				action = NOTHING
				return
			
			# used so that spam clicking target is consistent, so feels good for player
			var pos = target_body.global_position
			pos.y = global_position.y
			target_dist = global_position.distance_to(pos)
				
			if action == COMBAT:
				if target_dist > stats.attack_range and not model.is_playing("Attack"):
					change_target(target_body.global_position)
				else:
					var target = target_body.global_position
					target.y = global_position.y
					look_towards(stats.turn_speed, target, delta)
					change_target(global_position)
		
		var speed = stats.run_speed
		if target_dist < 1.5:
			speed = stats.run_speed / 2.0
			
		if target_body and action == INTERACT and target_dist < 3:
			look_towards(stats.turn_speed, target_body.global_position, delta)
			change_target(global_position)
			movement = Vector3.ZERO
			if not model.is_playing("Interact"):
				model.play("Interact")
		elif action == COMBAT and target_dist < stats.attack_range:
			look_towards(stats.turn_speed, target_body.global_position, delta)
			attack_timer += delta
			if attack_timer >= stats.attack_speed and not busy:
				model.play("Attack", true)
				attack_timer = 0
				on_attack.emit()
			else:
				model.play("Idle")
			movement = Vector3.ZERO
		else:
			if not busy and (model.is_playing("Idle") or model.is_playing("Running")) :
				look_towards(stats.turn_speed, next_point, delta)
				movement = -basis.z * speed
				model.play("Running")
			else:
				movement = Vector3.ZERO
	elif not agent.is_target_reachable():
		# just move as close as we can to the mouse cursor
		if agent.distance_to_target() > agent.path_desired_distance:
			look_towards(stats.turn_speed * 1, next_point, delta)
			movement = -basis.z * stats.run_speed
			model.play("Running")
	else:
		movement = Vector3.ZERO
		if not busy:
			model.play("Idle")
			attack_timer += delta

	if agent.avoidance_enabled:
		agent.velocity = movement
	else:
		_on_navigation_agent_3d_velocity_computed(movement)

func _physics_process(_delta):
	if not is_on_floor():
		gravity += get_gravity() * _delta
	else:
		gravity = Vector3.ZERO
		
	if model and not dead:
		next_point = agent.get_next_path_position()
	move_and_slide()

func _on_navigation_agent_3d_velocity_computed(safe_velocity):
	velocity = safe_velocity + gravity

func _on_tick_timeout():
	if not dead:
		health += stats.health_regeneration * $Tick.wait_time
