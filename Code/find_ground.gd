extends RayCast3D

@export var target_move_to_ground: Character

func _process(delta):
	if is_colliding():
		target_move_to_ground.global_position = get_collision_point()
		target_move_to_ground.target = get_collision_point()
		queue_free()
