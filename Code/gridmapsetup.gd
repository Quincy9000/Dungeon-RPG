extends GridMap

func _ready():
	Mouse.mouse_config.connect(func(exclude: Array): exclude.append(self))
