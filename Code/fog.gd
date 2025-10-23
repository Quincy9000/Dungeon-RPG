extends MeshInstance3D

@onready var ray = $RayCast3D

var player: CharacterBody3D

func _ready():
	player = get_tree().get_first_node_in_group("player")

func _process(delta):
	if not player:
		set_process(false)
		return
	
	ray.target_position = ray.to_local(player.global_position + Vector3.UP)
	
	if ray.is_colliding():
		var c: Node3D = ray.get_collider()
		var glo = global_position
		glo.y = c.global_position.y
		var dist = c.global_position.distance_to(glo)
		if c.is_in_group("player") and dist < 10:
			queue_free()
