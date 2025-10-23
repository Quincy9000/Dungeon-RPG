extends Node3D
class_name Room

var mmesh = MultiMeshInstance3D.new()

@export var floormesh: Mesh = preload("res://Models/Dungeon/Meshes/dungeon_floor_tile_small.res")
@export var wallmesh: Mesh = preload("res://Models/Dungeon/Meshes/dungeon_wall.res")
@export var cornermesh: Mesh = preload("res://Models/Dungeon/Meshes/dungeon_wall_corner.res")

@export var width = 15
@export var length = 15

func make_corner(x, y, rot=0):
	var corner_instance = MeshInstance3D.new()
	add_child(corner_instance)
	corner_instance.name = "corner"
	corner_instance.global_position = global_position + Vector3(x * 4, 0, y*4)
	corner_instance.mesh = cornermesh
	corner_instance.rotation.y = rot * (PI/2)

func make_wall(x, y, rot=0):
	var wall_instance = MeshInstance3D.new()
	add_child(wall_instance)
	wall_instance.name = "wall"
	wall_instance.global_position = global_position + Vector3(x * 4, 0, y*4)
	wall_instance.mesh = wallmesh
	wall_instance.rotation.y = rot * (PI/2)
	
func make_floor(x, y):
	var floor_instance = MeshInstance3D.new()
	add_child(floor_instance)
	floor_instance.name = "floor"
	floor_instance.global_position = global_position + Vector3(x * 2, 0, y*2)
	floor_instance.mesh = floormesh

func _ready():
	global_position.x -= width * 2
	global_position.z -= length * 2
	
	var wi = width
	var le = length
	
	for w in range(wi*2-1):
		for l in range(le*2-1):
			make_floor(w, l)
	
	for w in range(wi):
		for l in range(le):
			if l == 0 and w == 0:
				make_corner(w, l, 1)
			elif l == le-1 and w == 0:
				make_corner(w, l, 2)
			elif l == le-1 and w == wi-1:
				make_corner(w, l,3)
			elif l == 0 and w == wi-1:
				make_corner(w, l)
			elif l == 0:
				make_wall(w, l,0)
			elif l == le-1:
				make_wall(w, l,0)
			elif w == 0:
				make_wall(w, l, 1)
			elif w == wi-1:
				make_wall(w, l,1)
