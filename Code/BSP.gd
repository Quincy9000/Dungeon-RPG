extends Node

@onready var grid = $Floors
@onready var walls = $Walls

@export var nav: NavigationRegion3D

var root: Branch
var tile_size: int =  16

@export var width = 200
@export var length = 200

const floor_tile_id = 6
const wall_tile_id = 8
const corner_tile_id = 14

func is_inside_padding(x, y, leaf, padding):
	return x <= padding.x or y <= padding.y or x >= leaf.size.x - padding.z or y >= leaf.size.z - padding.w
	
func is_on_padding(x, y, leaf, padding):
	return x == padding.x or y == padding.y or x == leaf.size.x - padding.z or y == leaf.size.z - padding.w
	
func is_padding_left(x, y, leaf, padding):
	return x == padding.x + 1 and y >= padding.y + 0 and y < leaf.size.z - padding.w + 0
	
func is_padding_right(x, y, leaf, padding):
	return x == leaf.size.x - padding.z - 1 and y >= padding.y+0 and y < leaf.size.z - padding.w + 0
	
func is_padding_top(x, y, leaf, padding):
	return y == padding.y + 1 and x >= padding.x + 1 and x <= leaf.size.x - padding.z - 1
	
func is_padding_bottom(x, y, leaf, padding):
	return y == leaf.size.z - padding.w - 1 and x >= padding.x + 1 and x <= leaf.size.x - padding.z - 1

func _ready():
	randomize()
	root = Branch.new(Vector3.ZERO, Vector3(width, 20, length))
	root.split(3)
	
	var leaves = root.get_leaves()
	var sort = func(a, b):
		return a.pos.x < b.pos.x or a.pos.z < b.pos.z
	leaves.sort_custom(sort)
	
	for leaf in leaves:
		var padding = Vector4i.ZERO
		padding = Vector4i(
			[2, 4, 6].pick_random(), # left x
			[2, 4, 6].pick_random(), # top y 
			[2, 4, 6].pick_random(), # right z
			[2, 4, 6].pick_random() # bottom w
		)
		for x in leaf.size.x:
			for z in leaf.size.z:
				var pos = Vector3(x + leaf.pos.x, 0, z + leaf.pos.z)
				if not is_inside_padding(x, z, leaf, padding):
					grid.set_cell_item(pos, floor_tile_id)

				if is_padding_left(x, z, leaf, padding):
					var orientation = Basis(Vector3.UP, 90)
					walls.set_cell_item(pos/2 + Vector3(0,0,0), wall_tile_id, walls.get_orthogonal_index_from_basis(orientation))
				elif is_padding_right(x, z, leaf, padding):
					var orientation = Basis(Vector3.UP, 90)
					walls.set_cell_item(pos/2 + Vector3(0,0,0), wall_tile_id, walls.get_orthogonal_index_from_basis(orientation))

				if is_padding_top(x, z, leaf, padding) or is_padding_bottom(x, z, leaf, padding):
					walls.set_cell_item(pos/2 + Vector3(0, 0, 0), wall_tile_id)
					
				if is_padding_left(x, z, leaf, padding) and is_padding_top(x, z, leaf, padding):
					var orientation = Basis(Vector3.UP, 90)
					walls.set_cell_item(pos/2 + Vector3(0, 0, 0), corner_tile_id, walls.get_orthogonal_index_from_basis(orientation))
				if is_padding_right(x, z, leaf, padding) and is_padding_top(x, z, leaf, padding):
					walls.set_cell_item(pos/2 + Vector3(0, 0, 0), corner_tile_id)
				if is_padding_left(x, z, leaf, padding) and is_padding_bottom(x, z, leaf, padding):
					var orientation = Basis(Vector3.UP, PI)
					walls.set_cell_item(pos/2, corner_tile_id, walls.get_orthogonal_index_from_basis(orientation))
				if is_padding_right(x, z, leaf, padding) and is_padding_bottom(x, z, leaf, padding):
					var orientation = Basis(Vector3.UP, -90)
					walls.set_cell_item(pos/2, corner_tile_id, walls.get_orthogonal_index_from_basis(orientation))
	# bake the floors
	#if nav:
		#nav.bake_navigation_mesh()
		#
		## then we can use the path to create hallways using navregion
	#
		#for room in leaves:
			#var rand_room = leaves.pick_random()
			#if room == rand_room:
				#continue
			#
			#var query = NavigationPathQueryParameters3D.new()
			#query.map = nav.ma
			#query.start_position = room.center()
			#query.target_position = rand_room.center()
			#var result = NavigationPathQueryResult3D.new()
			#
			#var callback = func():
				#for point: Vector3 in result.path:
					#grid.set_cell_item(point, -1)
			#
			#NavigationServer3D.query_path(query, result, callback)
			
	
	var sphere = MeshInstance3D.new()
	sphere.mesh = SphereMesh.new()
	sphere.mesh.radius = 2
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color.PURPLE
	sphere.mesh.surface_set_material(0, mat)
	add_child(sphere)
	
	var room1 = leaves[0]
	for i in range(1, len(leaves), 1):
		var room2 = leaves[i]
		var center1 = room1.center()
		var center2 = room2.center()
		
		sphere.global_position = center1 * 2
		add_child(sphere.duplicate())
		
		var make_hallway = true #[0, 1, 2].pick_random() == 1
		
		if not make_hallway:
			continue
			
		var z_dist = abs(room1.pos.z - room2.pos.z)
		var x_dist = abs(room1.pos.x - room2.pos.x)
		var vertical = z_dist > x_dist
			
		var xmin = int(min(center1.x, center2.x))
		var xmax = int(max(center1.x, center2.x))
		
		var zmin = int(min(center1.z, center2.z))
		var zmax = int(max(center1.z, center2.z))
		
		if xmin % 2 == 1:
			xmin += 1
		if zmin % 2 == 1:
			zmin += -.5
		
		if vertical:
			for z in range(zmin, zmax, 1):
				var local_pos = Vector3(xmin, 0, z)
				var local_pos1 = Vector3(xmin+1, 0, z)
				
				local_pos = grid.to_local(local_pos)
				local_pos1 = grid.to_local(local_pos1)
				
				grid.set_cell_item(local_pos, floor_tile_id)
				grid.set_cell_item(local_pos1, floor_tile_id)
				
				var wall_pos = Vector3(xmin, 0, z)
				wall_pos = walls.to_local(wall_pos)/2
				walls.set_cell_item(wall_pos, -1)

			for x in range(xmin, xmax, 1):
				var local_pos = Vector3(x, 0, zmax)
				var local_pos1 = Vector3(x, 0, zmax+1)
				
				#local_pos = grid.to_local(local_pos)
				#local_pos1 = grid.to_local(local_pos1)
				grid.set_cell_item(local_pos, floor_tile_id)
				grid.set_cell_item(local_pos1, floor_tile_id)
			
				var wall_pos = Vector3(x, 0, zmax)
				wall_pos = walls.to_local(wall_pos)/2
				walls.set_cell_item(wall_pos, -1)
		else:
			for x in range(xmin, xmax, 1):
				var local_pos = Vector3(x, 0, zmin)
				var local_pos1 = Vector3(x, 0, zmin+1)
				
				#local_pos = grid.to_local(local_pos)
				#local_pos1 = grid.to_local(local_pos1)
				grid.set_cell_item(local_pos, floor_tile_id)
				grid.set_cell_item(local_pos1, floor_tile_id)
			
				var wall_pos = Vector3(x, 0, zmin)
				wall_pos = walls.to_local(wall_pos)/2
				walls.set_cell_item(wall_pos, -1)
			
			for z in range(zmin, zmax, 1):
				var local_pos = Vector3(xmax, 0, z)
				var local_pos1 = Vector3(xmax+1, 0, z)
				
				local_pos = grid.to_local(local_pos)
				local_pos1 = grid.to_local(local_pos1)
				
				grid.set_cell_item(local_pos, floor_tile_id)
				grid.set_cell_item(local_pos1, floor_tile_id)
				
				var wall_pos = Vector3(xmax, 0, z)
				wall_pos = walls.to_local(wall_pos)/2
				walls.set_cell_item(wall_pos, -1)
			
		room1 = room2
					
	#var room_center = root.get_leaves().pick_random().center()
	#var player = load("res://Scenes/player.tscn").instantiate()
	#add_child(player)
	#const GRID_MAP_SCALE = 2
	#player.global_position = room_center * GRID_MAP_SCALE
	
#func _process(delta):
	#for leaf: Branch in root.get_leaves():
		#DebugDraw3D.draw_box(leaf.pos * 2, Quaternion.IDENTITY, leaf.size * 2, Color(0.546, 0.726, 0.522, 1.0))
