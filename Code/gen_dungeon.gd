extends Node3D

class_name GenerateDungeon

@export var spawn_actors = true
@export var spawn_player = true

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

var use_multimesh = true

var rooms = []
var edges = []

var grid = []

func _ready():
	if use_multimesh:
		#mm_body = StaticBody3D.new()
		#mm_body.collision_layer = 9
		#add_child(mm_body)
		#var coll = CollisionShape3D.new()
		#var box = BoxShape3D.new()
		## just one massive box as the floor collider lol
		## but im probably just going to use individual boxes for each floor tile
		#coll.shape = box
		#box.size.x = 400
		#box.size.z = 400
		#coll.position.x = width*2
		#coll.position.z = length*2
		#mm_body.add_child(coll)
		$Floors.multimesh.instance_count = width * length * 4 # because the floor tiles are 2m in length
	generate_graph(number_of_rooms)
	carve_grid()
	build_dungeon()
	
func _input(event):
	if event is InputEventKey:
		if event.pressed and event.keycode == KEY_R:
			get_tree().reload_current_scene()

class RoomData:
	var pos = Vector3i()
	var size = Vector3()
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
		var x = randi_range(room_size_min/2.0, width - room_size_max/2.0)
		var z = randi_range(room_size_min/2.0, length - room_size_max/2.0)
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

func carve_room(pos:Vector3i, room_width: int, room_length: int):
	var w = room_width
	var l = room_length
	for z in range(-l, l):
		for x in range(-w, w):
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
			grid[z][x] = 1
		x += sign(q.x - x)
	while z != q.z:
		if x >= 0 and x < width and z >= 0 and z < length:
			grid[z][x] = 1
		z += sign(q.z - z)
	
func carve_grid():
	grid.resize(length+room_size_max)
	for y in range(length+room_size_max):
		grid[y] = []
		for x in range(width+room_size_max):
			grid[y].append(0)
	
	for i in range(len(rooms)):
		var rmin = int(round(room_size_min/2.0))
		var rmax = int(round(room_size_max/2.0))
		var w = randi_range(rmin, rmax)
		var l = randi_range(rmin, rmax)
		rooms[i].size = Vector3(w, 1, l)
		carve_room(rooms[i].pos, w, l)
	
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

func place(x, z, rot, object: Node3D):
	var obj = object.duplicate()
	add_child(obj)
	obj.rotation.y = rot
	obj.global_position = Vector3(x, 0, z) * 4

var floor_instance = 0
func place_floor(x, z):
	grid[z][x] = 1
	if use_multimesh:
		var mm:MultiMesh = $Floors.multimesh
		var offset = Vector3(-1, 0, -1)
		#offset = Vector3.ZERO
		# one real tile is 4 small floor tiles
		var body = StaticBody3D.new()
		body.collision_layer = 9
		add_child(body)
		var coll = CollisionShape3D.new()
		var box = BoxShape3D.new()
		coll.debug_fill = false
		box.size.x = 4
		box.size.z = 4
		box.size.y = 1
		coll.shape = box
		body.add_child(coll)
		coll.position = Vector3(x, 0, z) * 4 + Vector3(0, -0.45, 0)
		for i in range(0, 2, 1):
			for j in range(0, 2, 1):
				var a = 2
				var pos = Vector3(x, 0, z) * 4 + Vector3(i*a, 0, j*a)
				var trans = Transform3D(Basis(), pos + offset)
				mm.set_instance_transform(floor_instance, trans)
				floor_instance += 1
	else:
		place(x, z, 0, floor_scene_dup)
func place_corner(x, z, rot=0.0):
	place(x, z, rot, corner_scene_dup)
func place_door(x, z, rot=0.0):
	place(x, z, rot, doorwal_scene_dup)
func place_wall(x, z, rot=0.0):
	place(x, z, rot, wall_scene_dup)
func place_tsplit(x, z, rot=0.0):
	place(x, z, rot, tsplit_scene_dup)
func place_cross(x, z):
	place(x, z, 0, crossing_scene_dup)

func place_logic(x:int, z:int):
	var n: Dictionary = get_all_neighbors(x, z)
	
	var N = int(n["N"])
	var W = int(n["W"])
	var S = int(n["S"])
	var E = int(n["E"])

	var NE = int(n["NE"])
	var NW = int(n["NW"])
	var SE = int(n["SE"])
	var SW = int(n["SW"])
	
	var SELF = int(n["SELF"])
	
	var cardinals = N+S+W+E
	var corners = NW+NE+SW+SE
	
	var size = corners + cardinals
	
	if size == 0:
		return
	
	if not SELF:
		if size >= 6:
			place_floor(x, z)
		elif size == 4 and corners == 3:
			if not NW:
				place_corner(x, z, -PI/2)
			elif not NE:
				place_corner(x, z, PI)
			elif not SW:
				place_corner(x, z)
			elif not SE: 
				place_corner(x, z, PI/2)
		elif size >= 3 and corners >= 1 and cardinals == 2:
			if not NW and (S and E):
				place_corner(x, z, -PI/2)
			elif not NE and (S and W):
				place_corner(x, z, PI)
			elif not SW and (N and E):
				place_corner(x, z)
			elif not SE and (W and N): 
				place_corner(x, z, PI/2)
			else:
				place_floor(x, z)
		elif size == 3 and cardinals == 1 and corners == 2:
			if N and NW and SE:
				place_tsplit(x, z)
			elif S and NW and SE:
				place_tsplit(x, z)
			if N and NE and NW:
				place_wall(x, z, 0)
			elif S and SW and SE:
				place_wall(x, z, PI)
			elif W and NW and SW:
				place_wall(x, z, PI/2)
			elif E and NE and SE:
				place_wall(x, z, -PI/2)
		elif size == 2:
			if corners == 2:
				if NW and SE or SW and NE:
					place_cross(x, z)
				elif SE and SW:
					place_tsplit(x, z)
			elif cardinals == 1 and corners == 1:
				if N:
					place_wall(x, z, 0)
				elif S:
					place_wall(x, z, PI)
				elif W:
					place_wall(x, z, PI/2)
				elif E:
					place_wall(x, z, -PI/2)
		# corners
		elif size == 1:
			if SE:
				place_corner(x, z, PI/2)
			elif SW:
				place_corner(x, z, 0)
			elif NE:
				place_corner(x, z, PI)
			elif NW:
				place_corner(x, z, -PI/2)
	else:
		if size == 4 and cardinals == 2:
			if N and S:
				if SW and SE:
					place_door(x, z)
				elif NW and NE:
					place_door(x, z)
			elif E and W:
				if NW and SW:
					place_door(x, z, PI/2)
				elif NE and SE:
					place_door(x, z, PI/2)
			place_floor(x,z)
		else: 
			place_floor(x, z)

func build_dungeon():
	for z in range(length):
		for x in range(width):
			if grid[z][x] == 0:
				place_logic(x, z)
	for z in range(length):
		for x in range(width):
			if grid[z][x] == 1:
				place_logic(x, z)
	
	# scale the roomdata so that the enemy doesnt need that data
	for room in rooms:
		room.pos *= 4
	
	if spawn_actors:
		if spawn_player:
			var player = preload("res://Scenes/player.tscn").instantiate()
			var pos = rooms[0].pos
			
			add_child(player)
			player.global_position = (pos) + Vector3i(0, 2, 0)
		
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
			
		enemy_instance.global_position = Vector3(x, 0, z) * 4 + Vector3(0, 2, 0)
