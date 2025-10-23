extends MeshInstance3D

@export var chance: int = 70

func _ready():
	var c = randi_range(1, 100)
	if c < chance:
		queue_free()
