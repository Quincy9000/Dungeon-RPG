extends Node3D

@export var width = 10
@export var height = 10

@export var fog: PackedScene

func _ready():
	call_deferred("build")

func build():
	for w in width:
		for h in height:
			var f = fog.instantiate()
			add_child(f)
			f.position.x = w * 10
			f.position.z = h * 10
