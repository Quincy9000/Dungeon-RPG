class_name Character extends CharacterBody3D

signal on_hit(attacker_stats: Stats)
signal on_model_ready(model: Model)

@export var agent: NavigationAgent3D

@export var model: Model

var stats: Stats:
	get:
		if model:
			return model.stats
		return null
		
var dead: bool:
	get:
		if model:
			return stats.health <= 0
		return true
		
var target: Vector3:
	get:
		return agent.get_final_position()
	set(value):
		change_target(value)

var paused = false
var gravity: Vector3 = Vector3.ZERO
var movement: Vector3 = Vector3.ZERO
var next_point: Vector3 = Vector3.ZERO

func on_child_added(child_node: Variant):
	if child_node is Model:
		on_model_ready.emit(child_node)
	
func change_target(pos: Vector3):
	paused = false
	if pos.distance_to(agent.target_position) > 0.1:
		agent.target_position = pos
	
func cancel():
	paused = false
	agent.target_position = self.global_position
	movement = Vector3.ZERO
	velocity = gravity
	
func pause():
	paused = true
	
func resume():
	paused = false
	
func look_towards(point, speed, dt):
	point.y = global_position.y
	var new_basis = global_transform.looking_at(point - global_basis.z).basis
	global_basis = global_basis.slerp(new_basis, dt * speed).orthonormalized()

func do_gravity(delta: float):
	if not is_on_floor():
		gravity += get_gravity() * delta
	elif gravity.y < 0:
		gravity = Vector3.ZERO
		
func hit(attacker_stats: Stats):
	on_hit.emit(attacker_stats)

func do_moving(delta: float):
	var dist = global_position.distance_to(target)
	var target_reached = dist < 1.5
	var moving = false
	if is_on_floor() and not paused:
		if not target_reached:
			var speed = stats.run_speed
			var turn = stats.turn_speed
			if dist < 1:
				speed *= 0.3
			
			look_towards(next_point, turn, delta)
			movement = Math.lerpdv(movement, -basis.z * speed, 10, delta)
			moving = true
	if not moving:
		movement = Math.lerpdv(movement, Vector3.ZERO, 15, delta)

func _physics_process(delta: float):
	next_point = agent.get_next_path_position()
	do_gravity(delta)
	if not dead:
		do_moving(delta)
	velocity = movement + gravity
	move_and_slide()
