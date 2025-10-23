extends Node3D

@export var static_objects: Array[Mesh]
@export var scene_objects: Array[PackedScene]

@export var items_to_spawn: int = 100

@export var width: int = 100
@export var length: int = 100
@export var world_scale: float = 1

func ray(from, to):
	var query = PhysicsRayQueryParameters3D.new()
	query.from = from
	query.to = to
	query.collide_with_bodies = true
	return get_world_3d().direct_space_state.intersect_ray(query)

func _ready():
	if static_objects.size() == 0:
		return
	#if scene_objects.size() == 0:
		#return

	var items = 0
	
	while items < items_to_spawn:
		
		var x = randi_range(0, width) * world_scale
		var z = randi_range(0, length) * world_scale
		var rayinfo = ray(Vector3(x, 10, z), Vector3(x, -10, z))
		if rayinfo:
			var mesh = static_objects.pick_random()
			if mesh:
				var mi = MeshInstance3D.new()
				mi.mesh = mesh
				var body = StaticBody3D.new()
				var coll = CollisionShape3D.new()
				var shape = ConvexPolygonShape3D.new()
				shape.points = mesh.get_faces()
				coll.shape = shape
				add_child(body)
				body.add_child(mi)
				body.add_child(coll)
				body.add_to_group("item")
				
				var xr = randf_range(-1, 1)
				var zr = randf_range(-1, 1)
				body.global_position = Vector3(x, 0.1, z) + Vector3(xr,0,zr)
				body.rotation.y = randf_range(0, TAU)
			items += 1
		
