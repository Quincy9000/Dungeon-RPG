extends Node3D

class_name GenerateDungeon2

@export var spawn_actors = true

@export var width = 80
@export var length = 80

@export var room_size_min = 4
@export var room_size_max = 8

@export var number_of_rooms = 16
@export var spacing = 12

@export var floor_scene: PackedScene
@export var wall_scene: PackedScene
@export var corner_scene: PackedScene
@export var tsplit_scene: PackedScene
@export var crossing_scene: PackedScene
@export var doorwal_scene: PackedScene

@export var block: PackedScene

@export var enemy: PackedScene

@export var enemy_count = 20

@onready var floor_scene_dup = floor_scene.instantiate()
@onready var wall_scene_dup = wall_scene.instantiate()
@onready var corner_scene_dup = corner_scene.instantiate()
@onready var tsplit_scene_dup = tsplit_scene.instantiate()
@onready var doorwal_scene_dup = doorwal_scene.instantiate()
@onready var crossing_scene_dup = crossing_scene.instantiate()

var rooms = []
var edges = []

var grid = []

func _ready():
	generate_graph(number_of_rooms)
	carve_grid()
	build_dungeon()
	
func _input(event):
	if event is InputEventKey:
		if event.pressed and event.keycode == KEY_R:
			get_tree().reload_current_scene()

class RoomData:
	var pos = Vector3i()
	var connections = []
	
func build_mst():
	var connected = [rooms[0]]
	var edge_list = []

	while connected.size() < rooms.size():
		var best_a
		var best_b
		var best_dist = INF
		
		for a in connected:
			for b in rooms:
				if b in connected:
					continue
				var d = a.pos.distance_to(b.pos)
				if d < best_dist:
					best_dist = d
					best_a = a
					best_b = b
		
		# connect best_a → best_b
		best_a.connections.append(best_b)
		best_b.connections.append(best_a)
		edge_list.append([best_a, best_b])
		connected.append(best_b)
	
	return edge_list

func generate_graph(room_count: int):
	for i in range(room_count):
		var r = RoomData.new()
		var x = randi_range(room_size_min/2.0 + spacing, width - room_size_max/2.0)
		var z = randi_range(room_size_min/2.0 + spacing, length - room_size_max/2.0)
		r.pos = Vector3i(x, 0, z)
		rooms.append(r)
	
	edges = build_mst()
	#add_extra_edges(edges, 2)
		
func add_extra_edges(edge_list, edge_count):
	for i in range(edge_count):
		var a = rooms[randi() % rooms.size()]
		var b = rooms[randi() % rooms.size()]
		
		if a!=b and not edge_list.has([a,b]) and not edge_list.has([b, a]):
			a.connections.append(b)
			b.connections.append(a)
			edge_list.append([a,b])

func carve_room(pos:Vector3i, room_min, room_max):
	var rmin = room_min/2
	var rmax = room_max/2
	var w = (randi() % rmax) + rmin
	var l = (randi() % rmax) + rmin
	for z in range(-l - 1, l):
		for x in range(-w - 1, w):
			var gx = pos.x + x
			var gz = pos.z + z
			if gx > 1 and gz > 1 and gx < width-1 and gz < length-1:
				grid[gz][gx] = 1 # floor

func carve_corridor(a:Vector3i, b:Vector3i):
	var p = a
	var q = b
	
	var x = p.x 
	var z = p.z
	
	 
	while x != q.x:
		if x >= 0 and x < width and z >= 0 and z < length:
			if grid[z][x] != 2:
				grid[z][x] = 1
		x += sign(q.x - x)
	while z != q.z:
		if x >= 0 and x < width and z >= 0 and z < length:
			if grid[z][x] != 2:
				grid[z][x] = 1
		z += sign(q.z - z)
	
func carve_grid():
	grid.resize(length+room_size_max)
	for y in range(length+room_size_max):
		grid[y] = []
		for x in range(width+room_size_max):
			grid[y].append(0)
	
	for room in rooms:
		carve_room(room.pos, room_size_min, room_size_max)
	
	for e in edges:
		carve_corridor(e[0].pos, e[1].pos)
		
func direction_to_angle(dir:Vector2) -> float:
	if dir == Vector2(1,0): return deg_to_rad(90)
	if dir == Vector2(-1,0): return deg_to_rad(-90)
	if dir == Vector2(0,1): return deg_to_rad(0)
	if dir == Vector2(0,-1): return deg_to_rad(180)
	return 0.0
	
func get_all_neighbors(x:int, y:int) -> Dictionary:
	var n = {
		"N": false, "S": false, "E": false, "W": false,
		"NE": false, "NW": false, "SE": false, "SW": false,
		"SELF": false
	}
	
	if grid[y][x] != 0: n["SELF"] = true

	# true = occupied
	if y > 0: n["N"] = grid[y-1][x] != 0
	if y < length-1: n["S"] = grid[y+1][x] != 0
	if x < width-1: n["E"] = grid[y][x+1] != 0
	if x > 0: n["W"] = grid[y][x-1] != 0

	if y > 0 and x < width-1: n["NE"] = grid[y-1][x+1] != 0
	if y > 0 and x > 0: n["NW"] = grid[y-1][x-1] != 0
	if y < length-1 and x < width-1: n["SE"] = grid[y+1][x+1] != 0
	if y < length-1 and x > 0: n["SW"] = grid[y+1][x-1] != 0

	return n
		
func place_floor(x, z):
	var floor_instance = floor_scene_dup.duplicate()
	add_child(floor_instance)
	floor_instance.global_position.x = x * 4
	floor_instance.global_position.z = z * 4

func place_corner(x:int, y:int):
	var n = get_all_neighbors(x, y)
	
	var N = int(n["N"])
	var W = int(n["W"])
	var S = int(n["S"])
	var E = int(n["E"])

	var NE = int(n["NE"])
	var NW = int(n["NW"])
	var SE = int(n["SE"])
	var SW = int(n["SW"])
	
	var cardinals = N+S+W+E
	var corners = NW+NE+SW+SE
	
	var size = corners + cardinals

	# skip fully surrounded
	if size == 8:
		return false

	var object: Node3D = Node3D.new()
	add_child(object)
	var placed = false

	# use helper functions
	if cardinals == 2 and corners >= 1:
		if SW and S and W:
			var corner = corner_scene_dup.duplicate()
			corner.rotation.y = deg_to_rad(180)
			placed = true
			object.add_child(corner)
		elif SE and S and E: 
			var corner = corner_scene_dup.duplicate()
			corner.rotation.y = deg_to_rad(-90)
			placed = true
			object.add_child(corner)
		elif N and E and NE: 
			var corner = corner_scene_dup.duplicate()
			corner.rotation.y = deg_to_rad(0)
			placed = true
			object.add_child(corner)
		elif NW and W and N: 
			var corner = corner_scene_dup.duplicate()
			corner.rotation.y = deg_to_rad(90)
			object.add_child(corner)
			placed = true
	elif corners == 1:#or size == 4:
		var corner = corner_scene_dup.duplicate()
		if size == 1:
			if SW: 
				corner.rotation.y = deg_to_rad(0)
				object.add_child(corner)
				placed = true
			elif SE: 
				corner.rotation.y = deg_to_rad(90)
				object.add_child(corner)
				placed = true
			elif NE: 
				corner.rotation.y = deg_to_rad(180)
				object.add_child(corner)
				placed = true
			elif NW: 
				corner.rotation.y = deg_to_rad(-90)
				object.add_child(corner)
				placed = true
	else:
		placed = false

	if not placed:
		object.queue_free()
		return false

	object.global_position = Vector3(x,0,y) * 4
	
	return true
	
func place_door(x:int , z: int):
	var n: Dictionary = get_all_neighbors(x, z)
	
	var N = int(n["N"])
	var W = int(n["W"])
	var S = int(n["S"])
	var E = int(n["E"])
	var SELF = int(n["SELF"])

	var NE = int(n["NE"])
	var NW = int(n["NW"])
	var SE = int(n["SE"])
	var SW = int(n["SW"])
	
	var cardinals = N+S+W+E
	var corners = NW+NE+SW+SE
	
	var size = corners + cardinals
	
	if not SELF or size == 0 or size > 4:
		return
	
	if cardinals == 2 and corners == 2:
		if (N and NW and NE and S):
			var door = doorwal_scene_dup.duplicate()
			add_child(door)
			door.global_position = Vector3(x, 0, z) * 4
			door.rotation.y = PI
		elif (S and SW and SE and N):
			var door = doorwal_scene_dup.duplicate()
			add_child(door)
			door.global_position = Vector3(x, 0, z) * 4
			door.rotation.y = 0
		elif (E and NE and SE and W):
			var door = doorwal_scene_dup.duplicate()
			add_child(door)
			door.global_position = Vector3(x, 0, z) * 4
			door.rotation.y = PI/2
		elif (W and NW and SW and E):
			var door = doorwal_scene_dup.duplicate()
			add_child(door)
			door.global_position = Vector3(x, 0, z) * 4
			door.rotation.y = -PI/2

func place_wall(x:int, y:int):
	var n: Dictionary = get_all_neighbors(x, y)
	
	var N = int(n["N"])
	var W = int(n["W"])
	var S = int(n["S"])
	var E = int(n["E"])

	var NE = int(n["NE"])
	var NW = int(n["NW"])
	var SE = int(n["SE"])
	var SW = int(n["SW"])
	
	var cardinals = N+S+W+E
	var corners = NW+NE+SW+SE
	
	var size = corners + cardinals
	
	if size == 0:
		return
	
	var object = Node3D.new()
	add_child(object)
	object.global_position = Vector3(x, 0, y) * 4
	
	#if size == 8:
		#place_floor(x, y)
	#elif size>=6:
		#object.add_child(tsplit_scene_dup.duplicate())
		#object.rotation.y = deg_to_rad(0)
	#el
	if size == 2 and cardinals == 2:
		if NW and NE:
			object.add_child(tsplit_scene_dup.duplicate())
			object.rotation.y = deg_to_rad(180)
		elif NW and SE or (NE and SW):
			object.add_child(crossing_scene_dup.duplicate())
	elif size >= 7:
		place_floor(x, y)
		grid[y][x] = 1
		object.queue_free()
		return
	elif size > 3 and corners >= 2 and cardinals == 1:
		# maybe t split
		if N:
			object.add_child(tsplit_scene_dup.duplicate())
			object.rotation.y = deg_to_rad(0)
		elif W:
			object.add_child(tsplit_scene_dup.duplicate())
			object.rotation.y = deg_to_rad(90)
		elif E:
			object.add_child(tsplit_scene_dup.duplicate())
			object.rotation.y = deg_to_rad(-90)
		elif S:
			object.add_child(tsplit_scene_dup.duplicate())
			object.rotation.y = deg_to_rad(180)
	elif size >= 4:
		# means its connecting two rooms together, we just want it to face normally
		if N and S:
			object.add_child(wall_scene_dup.duplicate())
			object.rotation.y = deg_to_rad(0)
		elif E and W:
			object.add_child(wall_scene_dup.duplicate())
			object.rotation.y = deg_to_rad(90)
	elif  size <= 3:
		# Now apply rotations (flipped)
		if N: 
			object.add_child(wall_scene_dup.duplicate())
			object.rotation.y = deg_to_rad(0)
		if S: 
			object.add_child(wall_scene_dup.duplicate())
			object.rotation.y = deg_to_rad(180)
		if E: 
			object.add_child(wall_scene_dup.duplicate())
			object.rotation.y = deg_to_rad(270)
		if W: 
			object.add_child(wall_scene_dup.duplicate())
			object.rotation.y = deg_to_rad(90)
	elif corners == 2:
		object.add_child(crossing_scene_dup.duplicate())
	else:
		object.queue_free()
		return

func build_dungeon():
	for z in range(length):
		for x in range(width):
			if grid[z][x] == 1:
				place_floor(x, z)
				place_door(x, z)
	for z in range(length):
		for x in range(width):
			if grid[z][x] == 0:
				if not place_corner(x, z):
					place_wall(x, z)
					
	if spawn_actors:
		var player = preload("res://Scenes/player.tscn").instantiate()
		var pos = rooms[0].pos
		
		add_child(player)
		player.global_position = pos * 4
		
		place_enemies()

func place_enemies():
	for i in enemy_count:
		var enemy_instance: CharacterBody3D = enemy.instantiate()
		add_child(enemy_instance)
		
		var x = randi_range(0, width)
		var z = randi_range(0, length)
		while grid[z][x] == 0:
			x = randi_range(0, width)
			z = randi_range(0, length)
			
		enemy_instance.global_position = Vector3(x, .25, z) * 4
