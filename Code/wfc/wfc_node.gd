extends Node3D
class_name WFCNode

@export var options: Array[WFCTileData]

var collapsed = false

func pick_one_random():
	var td = options.pick_random()
	options = [td]
	var instance = td.scene.instantiate()
	instance.position = position
	get_tree().current_scene.add_child(instance)
	collapsed = true
	
func pick(neighbors):
	for n in neighbors:
		pass
	
	
