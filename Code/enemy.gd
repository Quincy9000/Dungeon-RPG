extends CharacterBody3D

@export var model: Model
@export var speed_run = 6

@export var turn_speed = 30

@onready var agent = $Agent

var next_point: Vector3 = Vector3()
var movement = Vector3()
var gravity = Vector3()

var dead: bool:
	get:
		return model.stats.health <= 0

var health: int:
	get:
		return model.stats.health
	set(value):
		model.stats.health = value

var hurt = false

func _ready():
	agent.target_position = global_position + Vector3.DOWN
	


func _process(delta):
	if dead:
		$CollisionShape3D.disabled = true
		$Agent.avoidance_enabled = false
		$Area3D/MouseHitBox.disabled = true
		return
	
	if not is_on_floor():
		gravity += get_gravity() * delta
	else:
		gravity = Vector3.ZERO
		
	if not agent.is_navigation_finished() and agent.is_target_reachable():
		var target_dist = agent.distance_to_target()
		
		var speed = speed_run
		if target_dist < 1.5:
			speed = speed_run / 2.0
		movement = -basis.z * speed
		
		next_point.y = global_position.y
		var new_basis = global_transform.looking_at(next_point - global_basis.z).basis
		global_basis = global_basis.slerp(new_basis, delta * turn_speed)
		
		model.play("Running")
	else:
		if not hurt:
			model.play("Idle")
		movement = Vector3.ZERO
		
	agent.velocity = movement + gravity

func _physics_process(_delta):
	next_point = agent.get_next_path_position()

func _on_agent_velocity_computed(safe_velocity):
	velocity = velocity.move_toward(safe_velocity, 0.25)
	move_and_slide()

func hit(damage: int):
	if dead:
		return
	hurt = true
	health -= damage
	DmgText.popup_text("-10", global_position, Color.RED)
	if health <= 0:
		model.play("Death", true, true)
	else:
		model.play("Hit", true, true)
	await get_tree().create_timer(0.5).timeout
	hurt = false

	
