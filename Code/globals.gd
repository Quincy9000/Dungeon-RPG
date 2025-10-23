extends Node

signal rebake_scene

func _ready():
	var interacts = get_tree().get_nodes_in_group("interact")
	for i in interacts:
		if i is PhysicsBody3D:
			i.collision_layer |= 1<<4
