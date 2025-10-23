extends Node3D

@export var objects: Array[Mesh]

@export var chance = 0

@export var chance_for_treasure = 5

func _ready():
	var r = randi_range(1, 100)
	if r < chance_for_treasure:
		add_child(load("res://Scenes/treasure_chest.tscn").instantiate())
	elif r < chance:
		var o = objects.pick_random()
		if o is Mesh:
			var sb = StaticBody3D.new()
			add_child(sb)
			var mi = MeshInstance3D.new()
			mi.mesh = o
			sb.add_child(mi)
			var coll = CollisionShape3D.new()
			var shape: Shape3D = ConcavePolygonShape3D.new()
			shape.set_faces(mi.mesh.get_faces())
			coll.shape = shape
			sb.add_child(coll)
