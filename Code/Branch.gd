extends Node
class_name Branch

var left: Branch
var right: Branch

var pos: Vector3
var size: Vector3

func _init(p, s):
	self.pos = p
	self.size = s
	
func center():
	return Vector3(pos.x + size.x/2.0, pos.y + size.y/2.0, pos.z + size.z/2.0)
	
func split(remaining):
	var split_percent = randf_range(.4, .6)
	var split_horizontal = size.z >= size.x
	
	if split_horizontal:
		var left_height = int(size.z * split_percent)
		if left_height % 2 == 1:
			left_height -= 1
		left = Branch.new(pos, Vector3(size.x, 10, left_height))
		right = Branch.new(Vector3(pos.x, 0, pos.z + left_height), \
			Vector3(size.x, 10, size.z - left_height))
	else:
		var left_width = int(size.x * split_percent)
		if left_width % 2 == 1:
			left_width -= 1
		left = Branch.new(pos, Vector3(left_width, 10, size.z))
		right = Branch.new(Vector3(pos.x + left_width, 0, pos.z), \
			Vector3(size.x - left_width, 10, size.z))
			
	if remaining > 0:
		left.split(remaining - 1)
		right.split(remaining - 1)
	
func get_leaves():
	if not (left and right):
		return [self]
	else:
		return left.get_leaves() + right.get_leaves()
